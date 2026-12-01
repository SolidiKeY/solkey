/* This file is part of KeY - https://key-project.org
 * KeY is licensed under the GNU General Public License Version 2
 * SPDX-License-Identifier: GPL-2.0-only */
package org.key_project.solidity.runtime;

import java.io.IOException;
import java.math.BigInteger;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

import org.key_project.solidity.program.parser.SolcAst;
import org.key_project.solidity.program.parser.SolcWrapper;
import org.key_project.solidity.program.parser.SolidityOutline;
import org.key_project.solidity.proof.init.SolidityProblemSynthesizer;

import org.apache.tuweni.bytes.Bytes;
import org.hyperledger.besu.datatypes.Address;
import org.jspecify.annotations.Nullable;
import tools.jackson.databind.JsonNode;

import static org.key_project.solidity.program.parser.SolcAst.text;

/// Runs a contract's functions on an in-process EVM and reports what each one did.
///
/// This is what answers "does the `assert` actually fail?" without a proof: solc compiles the
/// contract, the runtime bytecode is deployed on a Besu EVM with all-zero storage, and every
/// function is called. A failing `assert` reaches the caller as `Panic(0x01)`.
///
/// It is a complement to a proof, not a substitute: one call with one set of arguments says
/// nothing about the other states the proof quantifies over. It is, however, immediate — and a
/// `Panic(0x01)` here is a counterexample that no proof can talk away.
public final class SolidityRuntimeCheck {

    private static final Bytes PANIC_SELECTOR = Bytes.fromHexString("0x4e487b71");

    static final Map<Integer, String> PANIC_NAMES = Map.of(
        0x01, "assert failed",
        0x11, "arithmetic overflow",
        0x12, "division by zero",
        0x21, "invalid enum value",
        0x22, "corrupt storage byte array",
        0x31, "pop on empty array",
        0x32, "array index out of bounds",
        0x41, "allocation too large",
        0x51, "uninitialized function pointer");

    /// The panics a box proof closes on as a revert branch: on a box function they mean the
    /// call stopped where the proof assumes it does, so the run says nothing.
    public static final Set<Integer> PANICS_MODELED_AS_REVERT = Set.of(0x12, 0x31, 0x32);

    private static final long LIBRARY_BASE_ADDRESS = 0x1000;

    private static final String VACUOUS_REQUIRE = "a box require reverted";

    /// What became of one call.
    public enum Outcome {
        /// Ran to the end; every `assert` on the path held.
        OK,
        /// `Panic(0x01)`: an `assert` was violated.
        ASSERT_FAILED,
        /// Another `Panic`: checked arithmetic, a bad index, and so on.
        PANIC,
        /// A `require` (or a bare `revert`) stopped the call before any `assert` was reached.
        REVERTED,
        /// The EVM itself gave up — out of gas, a bad jump.
        HALTED,
        /// Not run, with the reason: no arguments could be synthesized, say.
        SKIPPED
    }

    /// One function's verdict. [#detail] is empty when [#outcome] says everything.
    public record Verdict(String function, Outcome outcome, String detail) {

        public String describe() {
            return detail.isEmpty() ? outcome.toString() : outcome + ": " + detail;
        }
    }

    private SolidityRuntimeCheck() {
    }

    /// Runs `function` of `contract`, or every provable function of it when `function` is null.
    ///
    /// @throws IOException if solc cannot compile `solFile`
    public static List<Verdict> run(Path solFile, @Nullable String contract,
            @Nullable String function) throws IOException {
        SolidityOutline.Contract target =
            SolidityOutline.of(solFile).requireContract(contract, solFile);

        List<SolidityOutline.Function> functions = functionsOf(target, function);
        if (functions.isEmpty()) {
            return List.of();
        }
        boolean deploys = deploymentLogicOf(solFile, target.name()) != null;
        Optional<SolidityOutline.Function> constructor =
            target.function(SolidityOutline.Function.CONSTRUCTOR);
        List<BigInteger> constructorArguments = List.of();
        boolean constructorPinned = true;
        if (deploys && constructor.isPresent() && !constructor.get().parameters().isEmpty()) {
            Optional<List<BigInteger>> pinned =
                PinnedArguments.of(solFile, target.name(), constructor.get());
            constructorPinned = pinned.isPresent();
            constructorArguments = pinned.orElseGet(() -> constructor.get().parameters()
                    .stream().map(parameter -> BigInteger.ZERO).toList());
        }
        EvmContractRunner runner = runner(solFile, target.name(), deploys, constructorArguments);
        EvmContractRunner.CallResult deployment = runner.deploy();

        List<Verdict> verdicts = new ArrayList<>();
        for (SolidityOutline.Function fn : functions) {
            String label = target.id(fn);
            if (fn.isConstructor()) {
                verdicts.add(
                    !deploys ? new Verdict(label, Outcome.SKIPPED, "runs only at deployment")
                            : !constructorPinned
                                    ? new Verdict(label, Outcome.SKIPPED,
                                        "takes parameters no leading require pins to a value")
                                    : judge(label, deployment, isBox(fn)));
            } else if (deployment.status() != EvmContractRunner.CallResult.Status.SUCCESS) {
                verdicts.add(new Verdict(label, Outcome.SKIPPED,
                    "deploying the contract did not succeed"));
            } else {
                verdicts.add(verdictFor(runner, solFile, target, fn));
            }
        }
        return verdicts;
    }

    private static List<SolidityOutline.Function> functionsOf(SolidityOutline.Contract contract,
            @Nullable String function) throws IOException {
        if (function == null) {
            return contract.provableFunctions();
        }
        return List.of(contract.function(function).orElseThrow(() -> new IOException(
            "contract " + contract.name() + " declares no function " + function)));
    }

    private static Verdict verdictFor(EvmContractRunner runner, Path solFile,
            SolidityOutline.Contract contract, SolidityOutline.Function fn) throws IOException {
        String label = contract.id(fn);
        if (fn.isConstructor()) {
            return new Verdict(label, Outcome.SKIPPED, "runs only at deployment");
        }
        List<BigInteger> arguments = List.of();
        if (!fn.parameters().isEmpty()) {
            Optional<List<BigInteger>> pinned = PinnedArguments.of(solFile, contract.name(), fn);
            if (pinned.isEmpty()) {
                return new Verdict(label, Outcome.SKIPPED,
                    "takes parameters no leading require pins to a value");
            }
            arguments = pinned.get();
        }
        Verdict verdict = judge(label, runner.call(calldata(fn, arguments)), isBox(fn));
        if (verdict.outcome() == Outcome.SKIPPED && isBox(fn)
                && endsInAssertFalse(solFile, contract.name(), fn)
                && (!verdict.detail().startsWith(VACUOUS_REQUIRE)
                        || !hasRequire(solFile, contract.name(), fn))) {
            return new Verdict(label, Outcome.OK, "stopped before its final assert(false), as"
                + " the port claims: " + verdict.detail());
        }
        return verdict;
    }

    /// Whether `fn`'s last statement is `assert(false)`: the port claims that execution never
    /// gets there, so a run that stops earlier without a failing `assert` confirms it.
    private static boolean endsInAssertFalse(Path solFile, String contract,
            SolidityOutline.Function fn) throws IOException {
        List<JsonNode> statements = PinnedArguments.bodyOf(solFile, contract, fn).valueStream()
                .toList();
        if (statements.isEmpty()) {
            return false;
        }
        JsonNode call = statements.getLast().path("expression");
        JsonNode arguments = call.path("arguments");
        return "FunctionCall".equals(text(call, "nodeType"))
                && "assert".equals(text(call.path("expression"), "name"))
                && arguments.size() == 1
                && "false".equals(text(arguments.get(0), "value"));
    }

    private static boolean hasRequire(Path solFile, String contract,
            SolidityOutline.Function fn) throws IOException {
        return PinnedArguments.bodyOf(solFile, contract, fn).valueStream()
                .map(statement -> statement.path("expression"))
                .anyMatch(call -> "require".equals(text(call.path("expression"), "name")));
    }

    private static Verdict judge(String label, EvmContractRunner.CallResult result, boolean box) {
        return switch (result.status()) {
            case SUCCESS -> new Verdict(label, Outcome.OK, "");
            case EXCEPTIONAL_HALT -> box
                    ? new Verdict(label, Outcome.SKIPPED, result.haltReason() + " in a box"
                        + " function, whose proof claims nothing about a run that does not end"
                        + " normally")
                    : new Verdict(label, Outcome.HALTED, result.haltReason());
            case REVERT -> revertVerdict(label, result.revertData(), box);
        };
    }

    /// Whether `fn` is specified with box (partial correctness) semantics.
    public static boolean isBox(SolidityOutline.Function fn) {
        return fn.documentation().contains(SolidityProblemSynthesizer.BOX_DIRECTIVE);
    }

    public static Bytes calldata(SolidityOutline.Function fn, List<BigInteger> arguments) {
        return switch (fn.name()) {
            case SolidityOutline.Function.RECEIVE -> Bytes.EMPTY;
            case SolidityOutline.Function.FALLBACK -> Bytes.fromHexString("0xffffffff");
            default -> Abi.encodeCall(Abi.signatureOf(fn), arguments);
        };
    }

    private static Verdict revertVerdict(String function, Bytes revertData, boolean box) {
        int panic = panicCode(revertData);
        if (panic < 0) {
            return box
                    ? new Verdict(function, Outcome.SKIPPED,
                        VACUOUS_REQUIRE + " on fresh storage, so the run is vacuous")
                    : new Verdict(function, Outcome.REVERTED,
                        "a require stopped the call before the end");
        }
        String named = "Panic(0x%02x %s)".formatted(panic,
            PANIC_NAMES.getOrDefault(panic, "unknown"));
        if (box && panic != 0x01) {
            return new Verdict(function, Outcome.SKIPPED, named + " in a box function, whose"
                + " proof claims nothing about a run that does not end normally");
        }
        return panic == 0x01
                ? new Verdict(function, Outcome.ASSERT_FAILED, named)
                : new Verdict(function, Outcome.PANIC, named);
    }

    /// The `Panic` code carried by `revertData`, or `-1` when it is not a `Panic` payload.
    static int panicCode(Bytes revertData) {
        if (revertData.size() != 36 || !revertData.slice(0, 4).equals(PANIC_SELECTOR)) {
            return -1;
        }
        return revertData.slice(4).toUnsignedBigInteger().intValueExact();
    }

    /// A runner for `contract` with every library it calls externally linked in: each library
    /// gets an address of its own, its runtime code is installed there, and the placeholders
    /// solc leaves in the caller's bytecode are replaced by that address.
    public static EvmContractRunner runner(Path solFile, String contract) throws IOException {
        return runner(solFile, contract, false, List.of());
    }

    private static EvmContractRunner runner(Path solFile, String contract, boolean deploys,
            List<BigInteger> constructorArguments) throws IOException {
        JsonNode contracts = contracts(solFile);
        JsonNode compiled = compiled(contracts, contract, solFile);
        Map<String, Address> addresses = new LinkedHashMap<>();
        Map<Address, Bytes> libraries = new LinkedHashMap<>();
        String code =
            linked(contracts, compiled, "deployedBytecode", solFile, addresses, libraries);
        Bytes creation = deploys
                ? Bytes.concatenate(
                    Bytes.fromHexString(linked(contracts, compiled, "bytecode", solFile,
                        addresses, libraries)),
                    Abi.encodeArguments(constructorArguments))
                : null;
        return new EvmContractRunner(code, libraries, creation);
    }

    private static String linked(JsonNode contracts, JsonNode compiled, String kind,
            Path solFile, Map<String, Address> addresses, Map<Address, Bytes> libraries)
            throws IOException {
        JsonNode deployed = compiled.get("evm").get(kind);
        StringBuilder code = new StringBuilder(deployed.get("object").asString());
        JsonNode references = deployed.path("linkReferences");
        for (Map.Entry<String, JsonNode> unit : references.properties()) {
            for (Map.Entry<String, JsonNode> library : unit.getValue().properties()) {
                Address address = library(contracts, unit.getKey(), library.getKey(), solFile,
                    addresses, libraries);
                String hex = address.toUnprefixedHexString();
                for (JsonNode reference : library.getValue().values()) {
                    int start = reference.get("start").asInt() * 2;
                    code.replace(start, start + hex.length(), hex);
                }
            }
        }
        return code.toString();
    }

    private static Address library(JsonNode contracts, String unit, String name, Path solFile,
            Map<String, Address> addresses, Map<Address, Bytes> libraries) throws IOException {
        Address known = addresses.get(unit + ":" + name);
        if (known != null) {
            return known;
        }
        Address address = Address.fromHexString(
            "0x%040x".formatted(LIBRARY_BASE_ADDRESS + addresses.size()));
        addresses.put(unit + ":" + name, address);
        JsonNode compiled = contracts.path(unit).get(name);
        if (compiled == null) {
            throw new IOException("no library " + name + " compiled from " + solFile);
        }
        String code =
            linked(contracts, compiled, "deployedBytecode", solFile, addresses, libraries);
        String guard = "73" + "0".repeat(40);
        if (code.startsWith(guard)) {
            code = "73" + address.toUnprefixedHexString() + code.substring(guard.length());
        }
        libraries.put(address, Bytes.fromHexString(code));
        return address;
    }

    private static JsonNode contracts(Path solFile) throws IOException {
        return SolcWrapper.readJson(SolcWrapper.getBinJson(solFile)).get("contracts");
    }

    private static JsonNode compiled(JsonNode contracts, String contract, Path solFile)
            throws IOException {
        for (Map.Entry<String, JsonNode> unit : contracts.properties()) {
            JsonNode compiled = unit.getValue().get(contract);
            if (compiled != null) {
                return compiled;
            }
        }
        throw new IOException("no contract " + contract + " compiled from " + solFile);
    }

    /// Why running this contract would be misleading, or null when it is safe to run.
    ///
    /// [EvmContractRunner] installs the runtime bytecode without executing the creation code,
    /// which is only equivalent while the contract has no constructor and no initialized state
    /// variable — otherwise the run would start from an all-zero storage the real contract never
    /// has, and every verdict from it would be about a state that cannot occur.
    static @Nullable String deploymentLogicOf(Path solFile, String contract)
            throws IOException {
        JsonNode node = SolcAst.contractNode(solFile, contract).orElse(null);
        if (node == null) {
            return null;
        }
        for (JsonNode member : node.get("nodes").values()) {
            if ("FunctionDefinition".equals(text(member, "nodeType"))
                    && "constructor".equals(text(member, "kind"))) {
                return "has a constructor, so a run from all-zero storage would not be the "
                    + "contract you deploy";
            }
            if ("VariableDeclaration".equals(text(member, "nodeType"))
                    && member.has("value") && !member.get("value").isNull()
                    && !(member.has("constant") && member.get("constant").asBoolean())) {
                return "initializes " + text(member, "name") + " at declaration, so a run "
                    + "from all-zero storage would not be the contract you deploy";
            }
        }
        return null;
    }
}
