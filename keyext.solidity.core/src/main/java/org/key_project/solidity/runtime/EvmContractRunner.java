/* This file is part of KeY - https://key-project.org
 * KeY is licensed under the GNU General Public License Version 2
 * SPDX-License-Identifier: GPL-2.0-only */
package org.key_project.solidity.runtime;

import java.math.BigInteger;
import java.util.Deque;
import java.util.List;
import java.util.Map;

import org.apache.tuweni.bytes.Bytes;
import org.hyperledger.besu.datatypes.Address;
import org.hyperledger.besu.datatypes.Hash;
import org.hyperledger.besu.datatypes.Wei;
import org.hyperledger.besu.evm.EVM;
import org.hyperledger.besu.evm.MainnetEVMs;
import org.hyperledger.besu.evm.fluent.SimpleBlockValues;
import org.hyperledger.besu.evm.fluent.SimpleWorld;
import org.hyperledger.besu.evm.frame.MessageFrame;
import org.hyperledger.besu.evm.internal.EvmConfiguration;
import org.hyperledger.besu.evm.precompile.PrecompileContractRegistry;
import org.hyperledger.besu.evm.processor.ContractCreationProcessor;
import org.hyperledger.besu.evm.processor.MessageCallProcessor;
import org.hyperledger.besu.evm.tracing.OperationTracer;
import org.jspecify.annotations.Nullable;

/// Executes one example contract's functions on an in-process Besu EVM.
///
/// Every [#call] runs against a freshly deployed contract, so runs are independent of each
/// other, exactly like the proof obligations. Without creation code, deployment installs the
/// runtime bytecode directly, which starts from all-zero storage; with it, every call first
/// runs the creation code (constructor and state-variable initializers) and then calls the
/// deployed contract.
public final class EvmContractRunner {

    /// The final disposition of a call: `revertData` is non-null exactly for [Status#REVERT]
    /// (and may be empty, a bare `revert`), `haltReason` exactly for
    /// [Status#EXCEPTIONAL_HALT].
    public record CallResult(Status status, Bytes revertData, String haltReason) {
        public enum Status {
            SUCCESS, REVERT, EXCEPTIONAL_HALT
        }
    }

    private static final Address SENDER =
        Address.fromHexString("0x00000000000000000000000000000000cafebabe");
    private static final Address CONTRACT =
        Address.fromHexString("0x00000000000000000000000000000000deadbeef");
    private static final long GAS_LIMIT = 30_000_000L;

    private final EVM evm = MainnetEVMs.cancun(EvmConfiguration.DEFAULT);
    private final Bytes runtimeCode;
    private final Map<Address, Bytes> libraries;
    private final @Nullable Bytes creationCode;

    public EvmContractRunner(String runtimeBinHex) {
        this(runtimeBinHex, Map.of(), null);
    }

    /// A runner whose world also holds `libraries`, the linked runtime code of each library the
    /// contract calls externally, at the address its bytecode was linked against. With
    /// `creationCode` (the creation bytecode followed by the encoded constructor arguments),
    /// each call deploys the contract by running it first.
    public EvmContractRunner(String runtimeBinHex, Map<Address, Bytes> libraries,
            @Nullable Bytes creationCode) {
        this.runtimeCode = Bytes.fromHexString(runtimeBinHex);
        this.libraries = Map.copyOf(libraries);
        this.creationCode = creationCode;
    }

    public CallResult call(String signature, List<BigInteger> args) {
        return call(Abi.encodeCall(signature, args));
    }

    /// Runs the creation code alone: what deploying the contract does. Succeeds trivially when
    /// the runner has no creation code.
    public CallResult deploy() {
        SimpleWorld world = world();
        return creationCode == null ? new CallResult(CallResult.Status.SUCCESS, null, null)
                : create(world);
    }

    public CallResult call(Bytes input) {
        SimpleWorld world = world();
        Bytes code = runtimeCode;
        if (creationCode != null) {
            CallResult deployment = create(world);
            if (deployment.status() != CallResult.Status.SUCCESS) {
                return deployment;
            }
            code = world.get(CONTRACT).getCode();
        } else {
            world.createAccount(CONTRACT, 1, Wei.ZERO).setCode(runtimeCode);
        }
        return execute(frame(MessageFrame.Type.MESSAGE_CALL, world, input, code));
    }

    private SimpleWorld world() {
        SimpleWorld world = new SimpleWorld();
        world.createAccount(SENDER, 0, Wei.of(BigInteger.TEN.pow(18)));
        libraries.forEach(
            (address, code) -> world.createAccount(address, 1, Wei.ZERO).setCode(code));
        return world;
    }

    private CallResult create(SimpleWorld world) {
        return execute(
            frame(MessageFrame.Type.CONTRACT_CREATION, world, Bytes.EMPTY, creationCode));
    }

    private MessageFrame frame(MessageFrame.Type type, SimpleWorld world, Bytes input,
            Bytes code) {
        return MessageFrame.builder()
                .type(type)
                .worldUpdater(world.updater())
                .initialGas(GAS_LIMIT)
                .address(CONTRACT)
                .contract(CONTRACT)
                .sender(SENDER)
                .originator(SENDER)
                .gasPrice(Wei.ZERO)
                .value(Wei.ZERO)
                .apparentValue(Wei.ZERO)
                .inputData(input)
                .code(evm.getCodeUncached(code))
                .blockValues(new SimpleBlockValues())
                .miningBeneficiary(Address.ZERO)
                .blockHashLookup(number -> Hash.ZERO)
                .completer(f -> {
                })
                .build();
    }

    private CallResult execute(MessageFrame frame) {
        MessageCallProcessor calls =
            new MessageCallProcessor(evm, new PrecompileContractRegistry());
        ContractCreationProcessor creations =
            new ContractCreationProcessor(evm, false, List.of(), 1);
        Deque<MessageFrame> stack = frame.getMessageFrameStack();
        while (!stack.isEmpty()) {
            MessageFrame top = stack.peekFirst();
            if (top.getType() == MessageFrame.Type.CONTRACT_CREATION) {
                creations.process(top, OperationTracer.NO_TRACING);
            } else {
                calls.process(top, OperationTracer.NO_TRACING);
            }
        }
        if (frame.getState() == MessageFrame.State.COMPLETED_SUCCESS) {
            frame.getWorldUpdater().commit();
            return new CallResult(CallResult.Status.SUCCESS, null, null);
        }
        return frame.getRevertReason()
                .map(reason -> new CallResult(CallResult.Status.REVERT, reason, null))
                .orElseGet(() -> new CallResult(CallResult.Status.EXCEPTIONAL_HALT, null,
                    frame.getExceptionalHaltReason().map(Object::toString).orElse("unknown")));
    }
}
