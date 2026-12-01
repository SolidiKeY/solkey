# solc test ports

Ports of the Solidity compiler's own tests ([`ethereum/solidity`](https://github.com/ethereum/solidity),
`test/libsolidity/semanticTests/` and `test/libsolidity/smtCheckerTests/`) into SolKey's
proof-obligation style. Upstream a semantic test is a small contract with expected return values,
and an SMTChecker test a contract whose `assert`s the checker proves or refutes; both were written
by the language implementers to pin down a corner case. Here each becomes a function whose
specification lives in the body as `assert`.

The point is a cross-check against a description of Solidity semantics that SolKey did not
write. A `taclets/` example exercises one taclet; these exercise what the language says. What the
ports could not prove, and why, is summarised in `docs/limitations.md`.

`SolcSemanticsExamplesTest` proves every function here (not `open/`) in the CI-only
`testSolidityExamples` group, so a new port joins by being written; each one closes and runs on
the EVM without a failing `assert`. The ports keep upstream code that solc warns about (code
after `break`, `virtual` modifiers, shadowing, a return left unassigned), so `SolcWrapperTest`
tolerates those warning kinds here and in `contracts/real-world/`. `open/` keeps what does not
close yet (see "The `open/` directory").

Contracts are grouped by upstream theme. Runtime assertions are cross-checked on the EVM.
Ports that need a default value in an unconstrained storage tail are true on the EVM but do not
close; they live in `negative/no-clean-tail/`, where `NoCleanTailExamplesStayOpenTest` checks
that they stay open (`negative/README.md`):

| File | Upstream | Functions |
|---|---|---|
| `SolcExpressions.sol` | `expressions/`, `exponentiation/` | 20 |
| `SolcStructs.sol` | `structs/` | 11 |
| `SolcArrays.sol` | `array/`, `array/push`, `array/pop`, `array/delete` | 11 |
| `SolcMemory.sol` | `structs/memory_*`, `array/copying`, `array/delete`, `memoryManagement/` | 15 |
| `SolcMappings.sol` | `structs/*mapping*`, `array/copying/array_elements_to_mapping.sol` | 9 |
| `SolcControlFlow.sol` | `statements/`, `various/`, `smoke/`, `viaYul/` (arithmetic, `exp*`, conditionals, locals), `expressions/conditional_expression_storage_memory_*`, `viaYul/` tuples and short-circuit; smt `operators/` conditionals, `types/tuple_assignment_array.sol` | 83 |
| `SolcLoops.sol` | `statements/`, `viaYul/loops/`, loop-heavy `array/`; smt `loops/` | 69 |
| `SolcArrayMembers.sol` | `array/` push, pop, delete, copying, allocation; `storage/`; smt `array_members/` | 143 |
| `SolcFunctionCalls.sol` | `functionCall/`, `freeFunctions/`, `functionTypes/`; smt `functions/`, `file_level/` | 56 |
| `SolcStructsMappings.sol` | remaining `structs/`, mapping tests of `functionCall/`, `variables/`, `types/`, `storage/`, `viaYul/storage/`; smt `types/struct*`, `mapping*` | 63 |
| `SolcStructArrays.sol` | smt `types/struct/` nested storage arrays | 2 |
| `SolcConstructors.sol` | `constructor/`, `immutable/`, `constants/`, `scoping/`, `inheritance/` initialization order; smt constructor, `inheritance/constructor_*`, `file_level/` | 71 |
| `SolcPayments.sol` | `payable/`, `receive/`, `fallback/`, `reverts/`, `errors/`, `tryCatch/`; smt `special/`, `blockchain_state/`, `try_catch/` | 40 |
| `SolcModifiers.sol` | `modifiers/`; smt `modifiers/` | 48 |
| `SolcSmtControlFlow.sol` | smt `control_flow/`, `bmc_coverage/`, `verification_target/`, `invariants/`, `complex/slither/` | 91 |
| `SolcArithmetic.sol` | `arithmetics/`, `exponentiation/`, `integer/`, `operators/`; smt `operators/`, `overflow/` | 125 |
| `SolcHigherLevel.sol` | `inheritance/`, `virtualFunctions/`, `getters/`; smt `inheritance/` | 36 |
| `SolcTypes.sol` | `enums/`, `literals/`, `types/`, `userDefinedValueType/`; smt `types/`, `typecast/`, `userTypes/` | 91 |
| `SolcLibraries.sol` | `libraries/`, `using/`, `freeFunctions/` | 37 |
| `SolcSmtOperators.sol` | smt `operators/` (shifts, bitwise, conditionals, compound assignment, `delete`) | 39 |
| `SolcStructsStorage.sol` | the rest of `structs/`, `storage/`, `variables/`, `types/` mappings (a separate contract, so `SolcStructsMappings` obligations keep their size) | 59 |
| `SolcConstructorsDeploy.sol` | the faithful constructor port: `constructor/`, `immutable/`, `constants/`, `inheritance/constructor_with_params.sol`; smt `deployment/` | 1 |
| `SolcLibrariesExternal.sol` | `libraries/` external and public library calls (the EVM check links the libraries) | 11 |
| `SolcStructsRecursiveCopy.sol` | `structs/copy_recursive_struct_overlap_*`: a copy into its own source fails | 11 |
| `SolcSmtAliasing.sol` | smt `types/array_aliasing_storage_{1,4,5}` with the disabled call restored | 3 |
| `SolcSmtNatspec.sol` | smt `natspec/safe_assert_false_positive_pure.sol` | 1 |

The function counts are obligations (helpers included). `semantics/open/` holds what did not close
(see "The `open/` directory").

## Running

```bash
./run-key.sh keyext.solidity.examples/semantics/SolcArrays.sol                    # every function
./run-key.sh keyext.solidity.examples/semantics/SolcArrays.sol pushWithArgument   # one function
./run-key.sh keyext.solidity.examples/semantics/SolcModifiers.sol -c SolcModifiers  # file with base contracts
./run-key.sh keyext.solidity.examples/semantics/SolcArrays.sol --solc             # the EVM cross-check
./gradlew :keyext.solidity.core:testSolidityExamples --tests "*SolcSemanticsExamplesTest"
```

`SolcSemanticsExamplesTest` and the `semantics/*.sol` half of `SolidityRuntimeExecutionTest` enumerate
the directory (not `open/`) and derive the contract name from the file name, so a new example
joins both by being written. `SolcModifiers.sol` and `SolcHigherLevel.sol` also declare base
contracts and an interface, so the CLI needs `-c`; the tests pass the name. Load a file first —
that compiles and type-checks the contract without proving, catching a Solidity error before a
multi-minute run:

```bash
./run-key.sh keyext.solidity.examples/semantics/SolcArrays.sol --no-prove
```

`--no-prove` still prints `PASS … N/N closed`; that line then only means "loaded".

## Adaptation rules

Applied uniformly; every function names its upstream file in a `/// solc:` line.

- The upstream `// f() -> 42` expectation, or the SMTChecker's proved `assert`, becomes an
  in-body `assert`. An SMTChecker `assert` carrying an "Assertion violation" warning is dropped,
  or replaced by its negation or by the counterexample value when that holds on every run.
  Upstream asserts marked as aliasing false positives are kept: they are true.
- `return e;`, tuples, internal calls, loops, modifiers and constructor obligations are
  supported now. Ports written before that (the first six files) turn `return e;` into an
  `assert` over a bound local, tuple assignments into sequential assignments, and unroll loops.
- No constructor or non-constant state-variable initializer in a closing file:
  `SolidityRuntimeExecutionTest` runs from all-zero storage and rejects a contract that has one
  (`--solc` runs its creation code first, with pinned or zero constructor arguments). Constructor bodies become internal
  helpers or assignments at the top of the body. A `constant` is allowed: the prover inlines
  its initializer and the runtime check does not skip it (older ports inline constants by
  hand). The faithful constructor port closes and sits alone in `SolcConstructorsDeploy.sol`,
  so the skip hides nothing else.
- Symbolic execution starts from unconstrained storage, so wherever upstream relies on storage
  being zero-initialized (fresh deployment, a constructor-built state, a freshly pushed inner
  array) the premise is stated with `require` and the function is tagged `/// @custom:key box`.
  A box proof claims nothing about a run that does not end normally, so the runtime check
  (`--solc` and `SolidityRuntimeExecutionTest`) skips a box function whose `require` reverts on
  the EVM's fresh storage, that panics with `0x12`, `0x31` or `0x32`, or that halts (out of gas,
  stack overflow): an expected failure is ported as a box function ending in `assert(false)`.
- Parameters: a `bool` becomes a `uint` with `require(p <= 1)` and the flag derived in the body;
  a symbolic parameter gets a range pin (`require(x >= 0 && x < N)`), which keeps the proof
  universal and gives `PinnedArguments` a witness for the EVM run. Only number literals pin (a
  `!=` conjunct pins nothing); enum and `bool` parameters cannot be pinned. A
  `/// @custom:evm-args v1 v2 ...` line gives EVM-run arguments without a `require`.
- Widths: older ports widen `uint8`/`uint16`/`bytesN` to `uint`. `SolcTypes` and
  `SolcArithmetic` keep widths where the width is the subject, and port only the
  value-preserving cases; wrapping and truncating ones are in `open/`. `address` stays
  `address` (equality and `address(n)` literals now discharge).
- Workarounds for the defects in `docs/bugs.md`, each named at the function: an indexed
  parameter is aliased to a local first; a storage read on the right of a compound assignment is bound to a local; free and library functions,
  file-level declarations and abstract members move into the contract (with a `{ _; }` body);
  `this` as a call target becomes an `address p` pinned to the harness address
  `0x00000000000000000000000000000000DeaDBeef`; `type(T).max` becomes its literal; custom errors
  and string messages are dropped; inheritance chains are flattened into internal helpers,
  except in `SolcModifiers` and `SolcHigherLevel`, whose hierarchies are the subject.
- Fixed-size arrays (`S[5] data`) in the first ports become dynamic arrays with their length
  assumed.

## Deviations forced by the loader or calculus (first port)

- **Mapping members must be aliased before being indexed.** `nested.recursive[4].z` leaves an
  open goal; binding `mapping(uint => s2) storage map = nested.recursive;` first and using
  `map[4].z` closes. At depth two each member mapping needs its own alias. Upstream
  `struct_reference.sol` happens to be written that way already.
- **A `push` argument that reads storage must be bound first**, per the general convention in
  `../README.md`.

## The `open/` directory

`open/` holds, for fifteen themes, the upstream claims that do **not** close:
the faithful form of a port whose closing twin needed a workaround, and tests stopped by a
missing construct or a defect. Every file loads (`--no-prove`) and states something true on the
EVM. `OpenExamplesStayOpenTest` (CI-only)
enumerates the directory and fails when a function changes status; each function has a
`// open:` line with the reason, and moving a function into the closing file is how a fix is
recorded. `scripts/open-check.sh` lists the functions to move.

No function here closes; a known closer (its `// open:` line starting with `closes in KeY`)
would be checked to stay closed. The soundness witnesses of `docs/bugs.md` are written here as
the true claim, which stays open, with the false one in the bug entry. Where the EVM run can
execute a function, none fails an `assert`; the expected reverts it reports (`Panic(0x11)` of a
checked overflow the unbounded integers do not model, `Panic(0x41)`, a call to an address
without code) are the upstream expectation: such a port is a box function ending in
`assert(false)`, and `--solc` reports it OK when the run stops before that `assert`. Contracts with a constructor or an initialized state variable are deployed through their
creation code first. Where a pinning `require` would hand the proof the very range fact a port
is missing, a `/// @custom:evm-args v1 v2 ...` line gives the arguments for the EVM run only; the
prover does not read it.
`open/SolcStructsMappings.sol` functions that take a struct parameter have no obligation: they
load but are neither proved nor run.

```bash
./run-key.sh keyext.solidity.examples/semantics/open/SolcLoops.sol -f binomialFaithfulRowsSmall --open-goals
```

## Provenance

Generated from the `/// solc:` lines. The first six files name their upstream file in place.

### `SolcLoops.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/statements/empty_for_loop.sol` | `emptyForLoopBreaksAtTen` |
| `semanticTests/viaYul/loops/simple.sol` | `forLoopDoubles`, `whileLoopDoubles`, `doWhileRunsUntilConditionFails` |
| `semanticTests/viaYul/loops/break.sol` | `forBreakAfterFirstIteration`, `whileBreakSkipsRestOfBody`, `doWhileBreakSkipsCondition` |
| `semanticTests/viaYul/loops/continue.sol` | `forContinueRunsUpdate`, `whileContinueSkipsRestOfBody`, `doWhileContinueEvaluatesCondition` |
| `semanticTests/viaYul/loops/return.sol` | `returnLeavesLoop` |
| `semanticTests/viaYul/if.sol` | `breakOutOfDoWhileFalseSmallSums`, `breakOutOfDoWhileFalseLargeSums` |
| `semanticTests/functionCall/calling_other_functions.sol` | `collatzReachesOne` |
| `semanticTests/array/dynamic_array_cleanup.sol` | `fillThenHalfClear` |
| `semanticTests/array/array_memory_index_access.sol` | `memoryArrayLoopWriteRead` |
| `semanticTests/array/array_2d_new.sol` | `newInnerArraysInLoop` |
| `smtCheckerTests/loops/do_while_1.sol` | `doWhileLeavesPositive` |
| `smtCheckerTests/loops/do_while_break_2.sol` | `innerDoWhileBreakLeavesOuterBody` |
| `smtCheckerTests/loops/for_1_continue.sol` | `forContinueRunsIncrement` |
| `smtCheckerTests/loops/for_break_direct.sol` | `forBreakDirectKeepsInit` |
| `smtCheckerTests/loops/for_loop_2.sol` | `forConditionHoldsInBody` |
| `smtCheckerTests/loops/while_loop_simple_2.sol` | `whileConditionHoldsInBody` |
| `smtCheckerTests/loops/while_loop_simple_4.sol` | `whileExitNegatesCondition` |
| `smtCheckerTests/loops/while_1.sol` | `whileResetOrIncrement` |
| `smtCheckerTests/loops/while_1_continue.sol` | `whileContinueOrIncrement` |
| `smtCheckerTests/loops/while_2.sol` | `whileCountsDownToOne` |
| `smtCheckerTests/loops/while_2_break.sol` | `whileBreakAfterIncrement` |
| `smtCheckerTests/loops/while_break_direct.sol` | `whileBreakDirect` |
| `smtCheckerTests/loops/do_while_bmc_iterations_nested_break.sol (deleted upstream)` | `nestedDoWhileBreak` |
| `smtCheckerTests/loops/do_while_bmc_iterations_nested_continue.sol (deleted upstream)` | `nestedDoWhileContinue` |
| `smtCheckerTests/loops/for_loop_bmc_iterations_8.sol (deleted upstream)` | `forCallsInConditionAndUpdate` |
| `smtCheckerTests/loops/while_bmc_iterations_6.sol (deleted upstream)` | `whileToggleConditionRunsOnce` |
| `smtCheckerTests/loops/do_while_bmc_iterations_6.sol (deleted upstream)` | `doWhileToggleConditionRunsTwice` |
| `smtCheckerTests/loops/for_loop_bmc_iterations_break_continue_3.sol (deleted upstream)` | `forContinueThenBreak` |
| `semanticTests/array/array_3d_new.sol` | `nestedLoopsAllocate3d` |
| `semanticTests/array/array_3d_assignment.sol` | `nestedLoopsAllocate3dThenAlias` |
| `semanticTests/array/array_memory_as_parameter.sol` | `loopFillsMemoryParameter` |
| `smtCheckerTests/loops/do_while_break.sol` | `doWhileBreakSkipsAssignment` |
| `smtCheckerTests/loops/while_bmc_iterations_nested_continue.sol (deleted upstream)` | `nestedWhileContinueSkipsCount` |
| `semanticTests/array/memory_arrays_of_various_sizes.sol` | `binomialRowsSmall` |
| `semanticTests/array/dynamic_arrays_in_storage.sol` | `setLengthsByPushLoops` |
| `smtCheckerTests/loops/for_loop_bmc_iterations_7.sol (deleted upstream)` | `forConditionCallRunsThrice` |
| `smtCheckerTests/loops/do_while_bmc_iterations_5.sol (deleted upstream)` | `doWhileConditionCallRunsThrice` |
| `smtCheckerTests/loops/do_while_bmc_iterations_break_continue_2.sol (deleted upstream)` | `doWhileContinueThenBreak` |
| `smtCheckerTests/loops/for_loop_bmc_iterations_break_5.sol (deleted upstream)` | `forSecondBreakUnreachable` |
| `smtCheckerTests/loops/for_loop_bmc_iterations_continue_4.sol (deleted upstream)` | `forContinueRunsUpdateAfterReassign` |
| `smtCheckerTests/loops/for_loop_bmc_iterations_shallow_unroll.sol (deleted upstream)` | `forShallowUnrollAssertIsFalse` |
| `smtCheckerTests/loops/for_1_break.sol` | `forBreakOrIncrement` |
| `smtCheckerTests/loops/while_1_break.sol` | `whileBreakOrIncrement` |
| `smtCheckerTests/loops/while_nested_break.sol` | `nestedWhileBreak` |
| `smtCheckerTests/loops/while_nested_continue.sol` | `nestedWhileContinue` |
| `smtCheckerTests/loops/while_loop_simple_5.sol` | `whileConditionAssignmentExitsAtZero` |
| `smtCheckerTests/loops/for_loop_4.sol` | `forUpdateRunsFromSecondIteration` |
| `smtCheckerTests/loops/for_loop_5.sol` | `forAssignmentInitKeptOnExit` |
| `smtCheckerTests/loops/for_loop_6.sol` | `forAssignmentInitBoundedOnExit` |
| `smtCheckerTests/loops/for_loop_condition_constant_true_in_first_iteration_and_constant_false_in_second.sol (deleted upstream)` | `forTernaryConditionRunsOnce` |
| `smtCheckerTests/loops/do_while_bmc_iterations_semantics_3.sol (deleted upstream)` | `doWhileLeavesAfterThreeIterations` |
| `smtCheckerTests/loops/while_loop_simple_1.sol` | `whileOverwritesAssignedParameter` |
| `smtCheckerTests/loops/while_loop_simple_3.sol` | `whileEmptyBodyExitNegatesCondition` |
| `smtCheckerTests/loops/for_loop_3.sol` | `forInitNeverUpdated` |
| `smtCheckerTests/loops/while_loop_condition_constant_true_in_first_iteration_and_constant_false_in_second.sol (deleted upstream)` | `whileTernaryConditionRunsOnce` |
| `smtCheckerTests/loops/while_loop_array_assignment_memory_storage.sol` | `memoryArrayAssignedToStorage` |
| `smtCheckerTests/loops/do_while_continue.sol` | `doWhileContinueNeverLeaves` |
| `smtCheckerTests/loops/for_loop_trivial_condition_3.sol` | `forTrivialConditionResetInBody` |
| `smtCheckerTests/loops/for_loop_trivial_condition_2.sol` | `forTrivialConditionUntouched` |
| `smtCheckerTests/loops/for_loop_1.sol` | `forEverLoopNeverLeaves` |
| `smtCheckerTests/loops/for_loop_trivial_condition_1.sol` | `forTrivialConditionEmptyBody` |
| `smtCheckerTests/loops/while_2_fail.sol` | `whileAlternatesTwoAndTen` |

### `SolcArrayMembers.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/array/arrayMemoryAllocation/array_zeroed_memory_index_access.sol` | `memoryArrayZeroed` |
| `semanticTests/array/arrayMemoryAllocation/array_2d_zeroed_memory_index_access.sol` | `memory2dZeroed` |
| `semanticTests/array/arrayMemoryAllocation/array_static_zeroed_memory_index_access.sol` | `memoryStaticZeroed` |
| `semanticTests/array/arrayMemoryAllocation/array_array_static.sol` | `memoryArrayOfStaticZeroed` |
| `semanticTests/array/array_memory_create.sol` | `memoryCreateLength` |
| `semanticTests/array/create_dynamic_array_with_zero_length.sol` | `memoryZeroLength2d` |
| `semanticTests/array/create_multiple_dynamic_arrays.sol` | `memoryMultipleDynamic` |
| `semanticTests/array/create_memory_array.sol` | `memoryArrayOfFixed` |
| `semanticTests/array/delete/delete_memory_array.sol` | `deleteMemoryArray` |
| `semanticTests/array/pop/array_pop_isolated.sol` | `popIsolated` |
| `semanticTests/array/pop/array_pop.sol` | `popTracksLength` |
| `semanticTests/array/push/array_push.sol` | `pushReadsBack` |
| `semanticTests/array/pop/array_pop_storage_empty.sol` | `pushPopLeavesEmpty` |
| `semanticTests/array/pop/parenthesized.sol` | `parenthesizedPop` |
| `semanticTests/array/push/push_no_args_struct.sol` | `pushNoArgsStructLvalue`, `pushNoArgsStruct` |
| `semanticTests/array/delete/delete_storage_array.sol` | `deleteStorageArray` |
| `semanticTests/array/copying/array_copy_clear_storage.sol` | `copyShrinksStorage` |
| `semanticTests/array/copying/array_copy_memory_to_storage.sol` | `copyMemoryToStorage`, `copyMemoryFixedToStorage` |
| `semanticTests/array/copying/nested_array_memory_to_storage.sol` | `copyNestedMemoryToStorage` |
| `semanticTests/array/copying/array_copy_storage_storage_dyn_dyn.sol` | `copyStorageStorageDynDyn` |
| `semanticTests/array/copying/storage_memory_nested.sol` | `storageMemoryNestedFixed` |
| `semanticTests/array/copying/array_to_mapping.sol` | `arrayToMappingFromStorage` |
| `semanticTests/array/copying/nested_array_element_storage_to_storage.sol` | `nestedElementStorageToStorage` |
| `semanticTests/array/copying/nested_array_element_memory_to_memory.sol` | `nestedMemoryElementToMemory` |
| `semanticTests/array/fixed_arrays_in_storage.sol` | `fixedArraysInStorage` |
| `semanticTests/array/array_storage_push_empty_length_address.sol` | `setGetLength` |
| `semanticTests/storage/array_accessor.sol` | `arrayAccessor` |
| `semanticTests/storage/mappings_array2d_pop_delete.sol` | `mappingArray2dDelete`, `mappingArray2dPopRepush` |
| `smtCheckerTests/array_members/push_arg_1.sol` | `pushArgReadsBackAtEnd` |
| `smtCheckerTests/array_members/push_push_no_args_1.sol` | `pushPushNoArgs2d` |
| `smtCheckerTests/array_members/push_push_no_args_2.sol` | `pushPushNoArgs3d` |
| `smtCheckerTests/array_members/push_as_lhs_1d.sol` | `pushLhs1dEmpty`, `pushLhs1dLast` |
| `smtCheckerTests/array_members/push_struct_member_2.sol` | `pushStructMember2` |
| `smtCheckerTests/array_members/push_storage_ref_safe_aliasing.sol` | `pushRefAliasing` |
| `smtCheckerTests/array_members/push_storage_ref_unsafe_aliasing.sol` | `pushRefAliasingWrite` |
| `smtCheckerTests/array_members/storage_pointer_push_1_safe.sol` | `storagePointerPushSafe` |
| `smtCheckerTests/array_members/pop_2d_safe.sol` | `pop2dSafe` |
| `smtCheckerTests/array_members/pop_loop_safe.sol` | `popLoopSafe` |
| `smtCheckerTests/array_members/push_overflow_1_safe_no_overflow_assumption.sol` | `pushKeepsFirst` |
| `smtCheckerTests/array_members/push_overflow_2_safe_no_overflow_assumption.sol` | `pushLoopKeepsFirst` |
| `smtCheckerTests/array_members/length_basic.sol` | `lengthBasic` |
| `smtCheckerTests/array_members/length_assignment_storage_to_storage.sol` | `lengthStorageToStorage` |
| `smtCheckerTests/array_members/length_copy_storage_to_memory.sol` | `lengthStorageToMemory` |
| `smtCheckerTests/array_members/length_copy_memory_to_storage.sol` | `lengthMemoryToStorage` |
| `smtCheckerTests/array_members/length_1d_assignment_2d_memory_to_memory.sol` | `length2dMemoryToMemory` |
| `smtCheckerTests/array_members/length_1d_copy_2d_storage_to_memory.sol` | `length2dStorageToMemory` |
| `smtCheckerTests/array_members/length_1d_mapping_array_2.sol` | `lengthMappingArray` |
| `smtCheckerTests/array_members/length_1d_mapping_array_2d_1.sol` | `lengthMappingArray2d` |
| `smtCheckerTests/array_members/length_1d_struct_array_2d_1.sol` | `lengthStructArray2d` |
| `smtCheckerTests/array_members/length_function_call.sol` | `lengthFunctionCall` |
| `smtCheckerTests/array_members/length_same_after_assignment.sol` | `lengthSameAfterMemoryCopy` |
| `smtCheckerTests/array_members/length_same_after_assignment_2.sol` | `lengthSameAfterElementWrite` |
| `smtCheckerTests/array_members/length_same_after_assignment_3.sol` | `lengthSameAfterRowCopy` |
| `semanticTests/array/copying/array_copy_storage_storage_static_dynamic.sol` | `copyStaticToDynamic` |
| `semanticTests/array/copying/array_copy_storage_storage_static_static.sol` | `copyStaticToLargerStatic` |
| `semanticTests/array/push/array_push_nested_from_memory.sol` | `pushNestedFromMemory` |
| `smtCheckerTests/array_members/push_as_lhs_struct.sol` | `pushLhsStruct` |
| `smtCheckerTests/array_members/push_2d_arg_1_safe.sol` | `pushMemoryRowThenValue` |
| `smtCheckerTests/array_members/storage_pointer_push_1.sol` | `storagePointerPush` |
| `semanticTests/array/push/array_push_struct.sol` | `pushStructFromMemory` |
| `smtCheckerTests/operators/delete_array.sol` | `deleteArrayBranch` |
| `smtCheckerTests/operators/delete_array_index.sol` | `deleteArrayIndexBranch` |
| `smtCheckerTests/operators/delete_array_2d.sol` | `deleteArray2d` |
| `smtCheckerTests/operators/delete_multid_array.sol` | `deleteMultidF`, `deleteMultidG`, `deleteMultidH`, `deleteMultidI` |
| `smtCheckerTests/operators/delete_array_push.sol` | `deletePushResult` |
| `semanticTests/array/copying/array_copy_including_array.sol` | `copyIncludingArrayCleared`, `copyIncludingArrayClear` |
| `semanticTests/array/copying/array_copy_storage_storage_different_base_nested.sol` | `copyDifferentBaseNested` |
| `smtCheckerTests/array_members/length_assignment_memory_to_memory.sol` | `lengthMemoryToMemory` |
| `semanticTests/array/arrays_complex_from_and_to_storage.sol` | `complexFromAndToStorage` |
| `semanticTests/array/constant_var_as_array_length.sol` | `constantVarAsArrayLength` |
| `semanticTests/array/copying/array_copy_calldata_storage.sol` | `copyCalldataStorage` |
| `semanticTests/array/copying/array_copy_storage_storage_different_base.sol` | `copyDifferentBase` |
| `semanticTests/array/copying/array_copy_storage_storage_dynamic_dynamic.sol` | `copyDynamicDynamic` |
| `semanticTests/array/copying/array_copy_storage_abi_signed.sol` | `copyStorageSigned` |
| `semanticTests/array/copying/array_of_struct_calldata_to_memory.sol` | `structArrayCalldataToMemory` |
| `semanticTests/array/copying/array_storage_multi_items_per_slot.sol` | `multiItemsPerSlot` |
| `semanticTests/array/copying/arrays_from_and_to_storage.sol` | `arraysFromAndToStorage` |
| `semanticTests/array/copying/calldata_array_dynamic_to_storage.sol` | `calldataDynamicToStorage` |
| `semanticTests/array/copying/calldata_array_to_mapping.sol` | `calldataArrayToMapping` |
| `semanticTests/array/copying/array_copy_nested_array.sol` | `copyNestedArray` |
| `semanticTests/array/copying/array_of_structs_containing_arrays_calldata_to_memory.sol` | `structsWithArraysCalldataToMemory` |
| `semanticTests/array/copying/calldata_1d_array_into_2d_memory_array_element.sol` | `calldata1dInto2dMemoryElement` |
| `semanticTests/array/copying/calldata_array_of_struct_to_memory.sol` | `calldataStructArrayToMemory` |
| `semanticTests/array/copying/calldata_array_static_to_memory.sol` | `calldataStaticToMemory` |
| `semanticTests/array/copying/calldata_dynamic_array_to_memory.sol` | `calldataDynamicToMemory` |
| `semanticTests/array/copying/nested_array_calldata_to_memory.sol` | `nestedCalldataToMemory1`, `nestedCalldataToMemory2`, `nestedCalldataToMemory3`, `nestedCalldataToMemory4` |
| `semanticTests/array/copying/nested_array_calldata_to_storage.sol` | `nestedCalldataToStorage1`, `nestedCalldataToStorage2`, `nestedCalldataToStorage3`, `nestedCalldataToStorage4` |
| `semanticTests/array/copying/nested_array_dynamic_dynamic_calldata_to_storage.sol` | `nestedDynDynCalldataToStorage` |
| `semanticTests/array/copying/nested_array_dynamic_static_calldata_to_storage.sol` | `nestedDynStaticCalldataToStorage` |
| `semanticTests/array/copying/nested_array_element_calldata_to_storage.sol` | `nestedElementCalldataToStorage2`, `nestedElementCalldataToStorage` |
| `semanticTests/array/copying/nested_array_element_memory_to_storage.sol` | `nestedElementMemoryToStorage2`, `nestedElementMemoryToStorage` |
| `semanticTests/array/copying/nested_dynamic_array_element_calldata_to_storage.sol` | `nestedDynElementCalldataToStorage2`, `nestedDynElementCalldataToStorage` |
| `semanticTests/array/copying/storage_memory_nested_from_pointer.sol` | `storageMemoryNestedFromPointer` |
| `semanticTests/array/copying/storage_memory_nested_struct.sol` | `storageMemoryNestedStruct` |
| `semanticTests/array/copying/storage_memory_packed.sol` | `storageMemoryPacked` |
| `semanticTests/array/copying/storage_memory_packed_dyn.sol` | `storageMemoryPackedDyn` |
| `semanticTests/array/push/array_push_nested_from_calldata.sol` | `pushNestedFromCalldata` |
| `semanticTests/array/push/array_push_packed_array.sol` | `pushPackedArray` |
| `semanticTests/array/push/array_push_struct_from_calldata.sol` | `pushStructFromCalldata` |
| `semanticTests/array/dynamic_out_of_bounds_array_access.sol` | `dynamicOutOfBounds`, `dynamicOutOfBoundsSetReverts` |
| `semanticTests/array/fixed_out_of_bounds_array_access.sol` | `fixedOutOfBounds`, `fixedOutOfBoundsSetReverts` |
| `semanticTests/array/external_array_args.sol` | `externalArrayArgs` |
| `semanticTests/array/fixed_array_cleanup.sol` | `fixedArrayCleanup` |
| `semanticTests/array/short_fixed_array_cleanup.sol` | `shortFixedArrayCleanup` |
| `semanticTests/array/fixed_arrays_as_return_type.sol` | `fixedArraysAsReturnType` |
| `semanticTests/array/fixed_arrays_in_constructors.sol` | `fixedArraysInConstructors` |
| `semanticTests/array/indexAccess/arrays_complex_memory_index_access.sol` | `complexMemoryIndexAccess` |
| `semanticTests/array/indexAccess/memory_arrays_dynamic_index_access_write.sol` | `memoryDynamicIndexWrite` |
| `semanticTests/array/indexAccess/memory_arrays_index_access_write.sol` | `memoryIndexWrite` |
| `semanticTests/array/memory.sol` | `memoryArrayArgument` |
| `smtCheckerTests/array_members/length_1d_copy_2d_memory_to_storage.sol` | `length1dCopy2dMemoryToStorage` |
| `smtCheckerTests/array_members/length_1d_mapping_array_1.sol` | `length1dMappingArray` |
| `smtCheckerTests/array_members/length_assignment_2d_memory_to_memory.sol` | `length2dAssignMemoryToMemory` |
| `smtCheckerTests/array_members/push_as_lhs_2d_2.sol` | `pushLhs2d2` |
| `semanticTests/array/copying/calldata_nested_array_copy_to_memory.sol` | `nestedArrayCopyToStructMember` |
| `semanticTests/array/copying/nested_array_element_calldata_to_memory.sol` | `nestedElementCalldataToMemory` |
| `semanticTests/array/copying/nested_array_of_structs_calldata_to_memory.sol` | `nestedStructsCalldataToMemory` |
| `semanticTests/array/copying/nested_array_of_structs_memory_to_memory.sol` | `nestedStructsMemoryToMemory` |
| `semanticTests/array/copying/nested_array_of_structs_memory_to_storage.sol` | `nestedStructsMemoryToStorage` |
| `semanticTests/array/slices/array_calldata_assignment.sol` | `calldataAssignment` |
| `smtCheckerTests/array_members/length_1d_struct_array_1.sol` | `length1dStructArray` |
| `semanticTests/array/copying/elements_of_nested_array_of_structs_memory_to_storage.sol` | `elementsNestedStructsMemoryToStorage` |
| `semanticTests/array/array_storage_pop_zero_length.sol` | `popZeroLengthReverts` |
| `semanticTests/array/pop/array_pop_empty_exception.sol` | `popEmptyException` |

### `SolcFunctionCalls.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/functionCall/named_args.sol` | `namedArgsOrdered`, `namedArgsUnordered` |
| `semanticTests/functionCall/named_args_overload.sol` | `namedArgsOverload` |
| `semanticTests/functionCall/multiple_return_values.sol` | `multipleReturnValues` |
| `semanticTests/functionCall/multiple_functions.sol` | `multipleFunctions` |
| `semanticTests/functionCall/array_multiple_local_vars.sol` | `arrayMultipleLocalVars`, `arrayMultipleLocalVarsBreak` |
| `semanticTests/freeFunctions/recursion.sol` | `freeFunctionRecursion`, `freeFunctionRecursionBitAnd` |
| `semanticTests/freeFunctions/easy.sol` | `freeFunctionEasy` |
| `smtCheckerTests/functions/free_function_multiple_contracts.sol` | `freeFunctionMultipleContracts` |
| `semanticTests/freeFunctions/storage_calldata_refs.sol` | `storageCalldataRefs` |
| `semanticTests/functionCall/calldata_argument_internal_dynamic_array_v2.sol` | `calldataArgumentInternalDynamicArray` |
| `semanticTests/functionCall/calldata_argument_internal_struct_v2.sol` | `calldataArgumentInternalStruct` |
| `semanticTests/functionCall/calldata_argument_internal_multi_array_v2.sol` | `calldataArgumentInternalMultiArray` |
| `semanticTests/functionCall/call_internal_function_via_expression.sol` | `callInternalFunctionViaExpression` |
| `smtCheckerTests/functions/function_inline_chain.sol` | `chainF` |
| `smtCheckerTests/functions/function_inside_branch_modify_state_var_2.sol` | `branchModifyStateVarBothBranches` |
| `smtCheckerTests/functions/function_inside_branch_modify_state_var.sol` | `branchModifyStateVarOneBranch` |
| `smtCheckerTests/functions/functions_identifier_nested_tuple_1.sol` | `identifierNestedTuple` |
| `smtCheckerTests/functions/functions_identity_1.sol` | `functionsIdentity1` |
| `smtCheckerTests/functions/functions_identity_2.sol` | `functionsIdentity2` |
| `smtCheckerTests/functions/functions_identity_as_tuple.sol` | `functionsIdentityAsTuple` |
| `smtCheckerTests/functions/functions_recursive.sol` | `functionsRecursive` |
| `smtCheckerTests/functions/functions_recursive_indirect.sol` | `functionsRecursiveIndirect` |
| `smtCheckerTests/functions/functions_trivial_condition_require_only_call.sol` | `trivialConditionRequireOnlyCall` |
| `smtCheckerTests/functions/internal_call_state_var_init.sol` | `internalCallStateVarInit` |
| `smtCheckerTests/functions/internal_call_state_var_init_2.sol` | `internalCallStateVarInit2` |
| `smtCheckerTests/functions/internal_call_with_assertion_1.sol` | `internalCallWithAssertion` |
| `smtCheckerTests/functions/internal_multiple_calls_with_assertion_1.sol` | `internalMultipleCallsWithAssertion` |
| `smtCheckerTests/functions/functions_library_1.sol` | `functionsLibrary1` |
| `semanticTests/functionCall/disordered_named_args.sol` | `disorderedNamedArgs` |
| `smtCheckerTests/functions/functions_storage_var_1.sol` | `functionsStorageVar1` |
| `smtCheckerTests/functions/functions_storage_var_2.sol` | `functionsStorageVar2` |
| `semanticTests/functionCall/conditional_with_arguments.sol` | `conditionalWithArguments` |
| `semanticTests/functionCall/external_function.sol` | `externalFunction` |
| `semanticTests/functionTypes/same_function_in_construction_and_runtime.sol` | `sameFunctionConstructionRuntime` |
| `semanticTests/functionTypes/ternary_contract_internal_function.sol` | `ternaryContractInternal` |
| `semanticTests/functionTypes/ternary_contract_public_function.sol` | `ternaryContractPublic` |
| `semanticTests/functionCall/transaction_status.sol` | `transactionStatusRevert` |
| `smtCheckerTests/functions/constructor_hierarchy.sol` | `constructorHierarchy` |
| `smtCheckerTests/functions/constructor_hierarchy_2.sol` | `constructorHierarchy2` |
| `smtCheckerTests/functions/constructor_hierarchy_3.sol` | `constructorHierarchy3` |
| `smtCheckerTests/functions/constructor_hierarchy_4.sol` | `constructorHierarchy4` |
| `smtCheckerTests/functions/constructor_hierarchy_diamond.sol` | `constructorHierarchyDiamond` |
| `smtCheckerTests/functions/constructor_hierarchy_diamond_3.sol` | `constructorHierarchyDiamond3` |
| `smtCheckerTests/functions/constructor_hierarchy_empty_chain.sol` | `constructorHierarchyEmptyChain` |
| `smtCheckerTests/functions/constructor_hierarchy_mixed_chain.sol` | `constructorHierarchyMixedChain` |
| `smtCheckerTests/functions/constructor_hierarchy_mixed_chain_empty_base.sol` | `constructorHierarchyMixedChainEmptyBase` |
| `smtCheckerTests/functions/constructor_hierarchy_mixed_chain_with_params.sol` | `constructorHierarchyMixedChainWithParams` |
| `smtCheckerTests/functions/constructor_hierarchy_mixed_chain_with_params_2.sol` | `constructorHierarchyMixedChainWithParams2` |
| `smtCheckerTests/functions/constructor_state_value_inherited.sol` | `constructorStateValueInherited` |
| `smtCheckerTests/functions/internal_call_with_assertion_inheritance_1.sol` | `internalCallWithAssertionInheritance` |
| `smtCheckerTests/functions/virtual_function_assert.sol` | `virtualFunctionAssertBase` |
| `semanticTests/functionCall/calldata_argument_internal_struct_as_memory_v2.sol` | `calldataArgumentInternalStructAsMemory` |

| `smtCheckerTests/functions/functions_storage_var_1.sol` | `functionsStorageVar1` |

| `smtCheckerTests/functions/functions_storage_var_2.sol` | `functionsStorageVar2` |

### `SolcStructsMappings.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/structs/delete_struct.sol` | `deleteStructKeepsNestedMappings` |
| `semanticTests/structs/struct_assign_reference_to_struct.sol` | `assignReferenceToStruct` |
| `semanticTests/structs/struct_copy.sol` | `structCopyBetweenMappingEntries`, `structCopyFromZeroEntry` |
| `semanticTests/structs/struct_delete_storage_small.sol` | `deleteSmallStruct` |
| `semanticTests/structs/struct_delete_storage_nested_small.sol` | `deleteRecursiveStruct` |
| `semanticTests/structs/struct_delete_storage_with_arrays_small.sol` | `deleteStructWithFixedAndDynamicArrays` |
| `semanticTests/structs/recursive_structs.sol` | `deleteRecursiveMemoryAndStorage` |
| `semanticTests/structs/memory_structs_nested_load.sol` | `loadNestedStructToMemory`, `storeNestedStructFromMemory` |
| `semanticTests/structs/copy_struct_with_nested_array_from_storage_to_storage.sol` | `copyStructWithNestedArrays` |
| `smtCheckerTests/types/struct/struct_return.sol` | `structReturnedFromInternal` |
| `smtCheckerTests/types/struct/struct_unary_add.sol` | `memoryStructIncrementAfterDelete` |
| `smtCheckerTests/types/struct/struct_unary_sub.sol` | `memoryStructDecrementAfterDelete` |
| `smtCheckerTests/types/struct/struct_delete_memory.sol` | `memoryStructDeleteResetsArray` |
| `smtCheckerTests/types/struct/struct_delete_storage.sol` | `storageStructDeleteResetsArray` |
| `smtCheckerTests/types/struct/struct_aliasing_storage.sol` | `storageTernaryStructAlias` |
| `smtCheckerTests/types/struct/struct_aliasing_memory.sol` | `memoryTernaryStructAlias` |
| `smtCheckerTests/types/struct/struct_recursive_4.sol` | `recursiveStructTernaryAliases` |
| `semanticTests/structs/conversion/recursive_storage_memory.sol` | `recursiveStorageToMemory` |
| `smtCheckerTests/types/struct/struct_aliasing_parameter_memory_1.sol` | `memoryStructParameterAliases` |
| `smtCheckerTests/types/struct/struct_aliasing_parameter_memory_2.sol` | `memoryInnerStructParameterAliases` |
| `smtCheckerTests/types/struct/struct_aliasing_parameter_memory_3.sol` | `memoryOuterStructParameterAliases` |
| `semanticTests/structs/memory_structs_as_function_args.sol` | `memoryStructsAsFunctionArgs` |
| `smtCheckerTests/types/struct_array_branches_1d.sol` | `memoryStructArrayBranch1d` |
| `smtCheckerTests/types/struct_array_branches_2d.sol` | `memoryStructArrayBranch2d` |
| `smtCheckerTests/types/struct_array_branches_3d.sol` | `memoryStructArrayLengths3d` |
| `smtCheckerTests/types/struct/struct_array_struct_array_memory_safe.sol` | `memoryNestedStructArrays` |
| `smtCheckerTests/types/struct/array_struct_array_struct_memory_safe.sol` | `memoryArrayOfNestedStructArrays` |
| `smtCheckerTests/types/mapping_1.sol` | `mappingWriteRead` |
| `smtCheckerTests/types/mapping_2d_1.sol` | `nestedMappingWriteRead` |
| `smtCheckerTests/types/mapping_3d_1.sol` | `tripleNestedMappingWriteRead` |
| `smtCheckerTests/types/mapping_3.sol` | `mappingOtherKeyUnchanged` |
| `smtCheckerTests/types/mapping_4.sol` | `boolMappingDefault` |
| `smtCheckerTests/types/mapping_equal_keys_1.sol` | `mappingEqualKeys` |
| `smtCheckerTests/types/mapping_aliasing_1.sol` | `mappingAliasReadsThrough` |
| `smtCheckerTests/types/mapping_as_local_var_1.sol` | `mappingTernaryLocalAlias` |
| `smtCheckerTests/types/mapping_as_parameter_1.sol` | `mappingAsParameter` |
| `semanticTests/functionCall/mapping_internal_argument.sol` | `mappingAsInternalArgument` |
| `semanticTests/functionCall/mapping_array_internal_argument.sol` | `fixedArrayOfMappingsAsInternalArgument` |
| `semanticTests/functionCall/mapping_internal_return.sol` | `mappingReturnedFromInternal` |
| `semanticTests/variables/mapping_local_assignment.sol` | `mappingLocalReassignment` |
| `semanticTests/variables/mapping_local_tuple_assignment.sol` | `mappingLocalTupleReassignment` |
| `semanticTests/types/mapping_simple.sol` | `mappingSetGetSequence` |
| `semanticTests/storage/mappings_array_pop_delete.sol` | `mappingsSurvivePopAndDelete` |
| `semanticTests/viaYul/storage/mappings.sol` | `mappingComputedKeys`, `twoDimMappingTransposedKey` |
| `semanticTests/storage/accessors_mapping_for_array.sol` | `mappingOfArrays` |
| `smtCheckerTests/types/mapping_aliasing_2.sol` | `mappingParametersMayAlias` |
| `smtCheckerTests/types/array_mapping_aliasing_1.sol` | `arrayOfMappingsElementAlias` |
| `semanticTests/structs/copy_struct_array_from_storage.sol` | `copyStructArraysIntoMemoryRows` |
| `semanticTests/structs/packed_storage_structs_delete.sol` | `packedStructsDelete` |
| `semanticTests/types/mapping/copy_struct_to_array_stored_in_mapping.sol` | `structFromStorageToStaticArrayInMapping`, `structFromStorageToDynamicArrayInMapping`, `structFromMemoryToStaticArrayInMapping`, `structFromMemoryToDynamicArrayInMapping` |
| `smtCheckerTests/types/struct/struct_aliasing_parameter_storage_1.sol` | `storageStructParameterAliases` |
| `smtCheckerTests/types/struct/struct_aliasing_parameter_storage_2.sol` | `storageStructMappingParameterAliases` |
| `smtCheckerTests/types/struct/struct_aliasing_parameter_storage_3.sol` | `storageOuterStructParameterAliases` |
| `smtCheckerTests/types/struct/struct_aliasing_parameter_storage_4.sol` | `storageInnerStructParameterAliases` |
| `semanticTests/types/mapping/copy_from_mapping_to_mapping.sol` | `copyStructFromMappingToMapping` |
| `semanticTests/storage/static_array_copy_cleanup.sol` | `staticStructArrayCopyCleansTail`, `staticStructArrayDeletesKeepCanary` |

### `SolcStructArrays.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `smtCheckerTests/types/struct/struct_array_struct_array_storage_safe.sol` | `storageNestedStructArrays` |
| `smtCheckerTests/types/struct/array_struct_array_struct_storage_safe.sol` | `storageArrayOfNestedStructArrays` |

These formerly exceeded the proof budget. Length-only push and bounded comparison caching
let them close under the normal source-size budgets, without a clean-tail invariant.

### `SolcConstructors.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/constructor/state_variable_initialization.sol` | `stateVariableInitialization` |
| `semanticTests/constructor/base_constructor_arguments.sol` | `baseConstructorArguments`, `baseConstructorArgumentsSelfMul` |
| `semanticTests/constructor/inline_member_init_inheritence_without_constructor.sol` | `inlineMemberInit` |
| `semanticTests/constructor/functions_called_by_constructor.sol` | `functionsCalledByConstructor` |
| `semanticTests/constructor/constructor_arguments_internal.sol` | `constructorArgumentsInternal` |
| `semanticTests/constructor/order_of_evaluation.sol` | `orderOfEvaluation` |
| `semanticTests/constructor/arrays_in_constructors.sol` | `arraysInConstructors` |
| `semanticTests/immutable/assign_from_immutables.sol` | `assignFromImmutables` |
| `semanticTests/immutable/delete.sol` | `deleteImmutable` |
| `semanticTests/immutable/fun_read_in_ctor.sol` | `funReadInCtor` |
| `semanticTests/immutable/read_in_ctor.sol` | `readInCtor` |
| `semanticTests/immutable/multiple_initializations.sol` | `multipleInitializations` |
| `semanticTests/immutable/increment_decrement.sol` | `incrementDecrement` |
| `semanticTests/immutable/stub.sol` | `immutableStub` |
| `semanticTests/scoping/c99_scoping_activation.sol` | `c99ScopingAssignOuter`, `c99ScopingReadOuter`, `c99ScopingSelfInit`, `c99ScopingShadowDefault` |
| `semanticTests/immutable/uninitialized.sol` | `localDefaults` |
| `semanticTests/constants/constant_variables.sol` | `enumDefault` |
| `smtCheckerTests/functions/constructor_simple.sol` | `constructorSimple` |
| `smtCheckerTests/functions/constructor_state_value.sol` | `constructorStateValue` |
| `smtCheckerTests/functions/constructor_state_value_parameter.sol` | `constructorStateValueParameter` |
| `smtCheckerTests/array_members/pop_constructor_safe.sol` | `popConstructorSafe` |
| `smtCheckerTests/inheritance/constructor_state_variable_init.sol` | `constructorStateVariableInit` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_chain.sol` | `constructorStateVariableInitChain` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_asserts.sol` | `constructorStateVariableInitAsserts` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_1.sol` | `constructorBaseCallsWithSideEffects` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_function_call.sol` | `constructorInitFunctionCall` |
| `smtCheckerTests/inheritance/constructor_uses_function_base.sol` | `constructorUsesFunctionBase` |
| `smtCheckerTests/functions/constructor_hierarchy_same_var.sol` | `constructorHierarchySameVar` |
| `smtCheckerTests/functions/constructor_hierarchy_mixed_chain_local_vars.sol` | `constructorMixedChainLocalVars` |
| `smtCheckerTests/functions/constructor_hierarchy_modifier.sol` | `constructorHierarchyModifier` |
| `smtCheckerTests/file_level/easy.sol` | `fileLevelEasy` |
| `smtCheckerTests/file_level/enum.sol` | `fileLevelEnum` |
| `smtCheckerTests/file_level/struct.sol` | `fileLevelStruct` |
| `semanticTests/variables/public_state_overridding.sol` | `publicStateOverridding` |
| `semanticTests/constants/simple_constant_variables_test.sol` | `simpleConstantVariables` |
| `semanticTests/variables/delete_local.sol` | `deleteLocal` |
| `semanticTests/variables/delete_locals.sol` | `deleteLocals` |
| `semanticTests/constructor/constructor_static_array_argument.sol` | `staticArrayArgument` |
| `semanticTests/constructor/function_usage_in_constructor_arguments.sol` | `functionUsageInCtorArgs` |
| `semanticTests/immutable/inheritance.sol` | `immutableInheritance` |
| `semanticTests/inheritance/pass_dynamic_arguments_to_the_base.sol` | `passDynamicArgumentsToBase` |
| `semanticTests/inheritance/pass_dynamic_arguments_to_the_base_base.sol` | `passDynamicArgumentsToBaseBase` |
| `semanticTests/inheritance/pass_dynamic_arguments_to_the_base_base_with_gap.sol` | `passDynamicArgumentsWithGap` |
| `semanticTests/inheritance/state_variables_init_order.sol` | `stateVariablesInitOrder` |
| `semanticTests/inheritance/state_variables_init_order_2.sol` | `stateVariablesInitOrder2` |
| `semanticTests/inheritance/state_variables_init_order_3.sol` | `stateVariablesInitOrder3` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_inheritance_specifier_1.sol` | `ctorSpecifier1` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_inheritance_specifier_2.sol` | `ctorSpecifier2` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_2.sol` | `ctorSideEffects2` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_3.sol` | `ctorSideEffects3` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_4.sol` | `ctorSideEffects4` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_5.sol` | `ctorSideEffects5` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_6.sol` | `ctorSideEffects6` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_7.sol` | `ctorSideEffects7` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_8.sol` | `ctorSideEffects8` |
| `smtCheckerTests/inheritance/constructor_hierarchy_base_calls_with_side_effects_9.sol` | `ctorSideEffects9` |
| `smtCheckerTests/inheritance/constructor_hierarchy_mixed_chain_with_params.sol` | `ctorMixedChainWithParams` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_base.sol` | `ctorStateVariableInitBase` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_chain_alternate.sol` | `ctorStateVariableInitChainAlternate` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_chain_run_all.sol` | `ctorInitChainRunAll` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_chain_run_all_2.sol` | `ctorInitChainRunAll2` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_chain_tree.sol` | `ctorInitChainTreeC`, `ctorInitChainTreeF` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_diamond.sol` | `ctorStateVariableInitDiamond` |
| `smtCheckerTests/inheritance/constructor_state_variable_init_diamond_middle.sol` | `ctorStateVariableInitDiamondMiddle` |
| `smtCheckerTests/inheritance/implicit_constructor_hierarchy.sol` | `ctorImplicitHierarchy` |
| `semanticTests/constructor/transient_state_variable_initialization.sol` | `transientStateVariableInitialization` |

### `SolcPayments.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `smtCheckerTests/special/msg_sender_1.sol` | `msgSenderTwice` |
| `smtCheckerTests/special/msg_sender_2.sol` | `msgSenderNonZero` |
| `smtCheckerTests/special/msg_vars_chc_internal.sol` | `msgVarsInternal` |
| `smtCheckerTests/special/ether_units.sol` | `etherUnits` |
| `smtCheckerTests/special/time_units.sol` | `timeUnits` |
| `smtCheckerTests/special/shadowing_1.sol` | `shadowBuiltins` |
| `smtCheckerTests/functions/payable_2.sol` | `payableRequireThenAssert` |
| `semanticTests/payable/no_nonpayable_circumvention_by_modifier.sol` | `noCircumventionByModifier` |
| `smtCheckerTests/blockchain_state/transfer_4.sol` | `transferAfterPayment` |
| `semanticTests/reverts/assert_require.sol` | `assertValTrue`, `requireValTrue` |
| `semanticTests/reverts/simple_throw.sol` | `simpleThrowTaken`, `simpleThrowReverts` |
| `semanticTests/reverts/revert.sol` | `revertAfterWrite` |
| `semanticTests/reverts/error_struct.sol` | `errorStruct` |
| `semanticTests/errors/require_error_condition_evaluated_only_once.sol` | `conditionEvaluatedOnce` |
| `semanticTests/errors/require_error_evaluation_order_2.sol` | `evaluationOrder` |
| `semanticTests/errors/require_error_function_join_control_flow.sol` | `joinControlFlow`, `joinControlFlowSecondCallReverts` |
| `semanticTests/tryCatch/simple.sol` | `tryCatchSimple` |
| `semanticTests/tryCatch/simple_notuple.sol` | `tryCatchNotuple` |
| `semanticTests/tryCatch/require.sol` | `tryCatchRequire` |
| `semanticTests/tryCatch/assert.sol` | `tryCatchAssert` |
| `semanticTests/tryCatch/structured.sol` | `tryCatchStructured` |
| `semanticTests/tryCatch/nested.sol` | `tryCatchNested` |
| `semanticTests/tryCatch/panic.sol` | `tryCatchPanic` |
| `smtCheckerTests/try_catch/try_1.sol` | `tryCatchKeepsState` |
| `smtCheckerTests/try_catch/try_4.sol` | `tryCatchRevertsChanges` |
| `smtCheckerTests/try_catch/try_5.sol` | `tryCatchBoundKept` |
| `smtCheckerTests/try_catch/try_multiple_catch_clauses.sol` | `tryMultipleCatchClausesCatch` |
| `smtCheckerTests/try_catch/try_multiple_catch_clauses_2.sol` | `tryMultipleCatchClauses2` |
| `smtCheckerTests/try_catch/try_nested_2.sol` | `tryNested2` |
| `smtCheckerTests/try_catch/try_multiple_returned_values.sol` | `tryReturnsShadowState` |
| `semanticTests/fallback/falback_return.sol` | `fallbackReturn` |
| `semanticTests/fallback/fallback_or_receive.sol` | `fallbackOrReceive` |
| `semanticTests/receive/inherited.sol` | `receiveInherited` |
| `semanticTests/fallback/inherited.sol` | `fallbackInherited` |
| `smtCheckerTests/external_calls/external_inc1_inc2.sol` | `externalIncOldX` |

### `SolcModifiers.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/modifiers/return_does_not_skip_modifier.sol` | `returnDoesNotSkipModifier` |
| `semanticTests/modifiers/function_modifier_multiple_times.sol` | `modifierMultipleTimes` |
| `semanticTests/modifiers/function_modifier_local_variables.sol` | `modifierLocalVariablesTrue`, `modifierLocalVariablesFalse` |
| `semanticTests/modifiers/function_modifier.sol` | `modifierOnMsgValue` |
| `semanticTests/modifiers/function_modifier_overriding.sol (deleted upstream)` | `modifierSkipsBody` |
| `semanticTests/modifiers/access_through_contract_name.sol` | `modifierAccessThroughContractName` |
| `semanticTests/modifiers/function_return_parameter.sol` | `returnParameterIntoModifier` |
| `semanticTests/modifiers/modifer_recursive.sol` | `modifierRecursive` |
| `semanticTests/modifiers/function_return_parameter_complex.sol` | `returnParameterForwarded`, `returnParameterForwardedFourTimes` |
| `semanticTests/modifiers/access_through_module_name.sol` | `modifierRunsBeforeTupleBody` |
| `semanticTests/modifiers/transient_state_variable_value_type.sol` | `modifierArgumentReadsStateFirst` |
| `semanticTests/modifiers/modifier_init_return.sol` | `modifierConditionBelow`, `modifierConditionAbove` |
| `smtCheckerTests/modifiers/modifier_simple.sol` | `smtModifierSimple` |
| `smtCheckerTests/modifiers/modifier_overflow.sol` | `smtModifierOverflow` |
| `smtCheckerTests/modifiers/modifier_two_invocations.sol` | `smtTwoInvocations` |
| `smtCheckerTests/modifiers/modifier_multi.sol` | `smtMulti` |
| `smtCheckerTests/modifiers/modifier_control_flow.sol` | `smtControlFlow` |
| `smtCheckerTests/modifiers/modifier_multi_parameters.sol` | `smtMultiParameters` |
| `smtCheckerTests/modifiers/modifier_parameters.sol` | `smtParameters` |
| `smtCheckerTests/modifiers/modifier_same_local_variables.sol` | `smtSameLocalVariables` |
| `smtCheckerTests/modifiers/modifier_inside_branch_assignment_branch.sol` | `smtInsideBranchAssignmentBranch` |
| `smtCheckerTests/modifiers/modifier_inside_branch_assignment_multi_branches.sol` | `smtInsideBranchMultiBranches` |
| `smtCheckerTests/modifiers/modifier_inside_branch.sol` | `smtInsideBranch` |
| `smtCheckerTests/modifiers/modifier_overriding_1.sol (deleted upstream)` | `smtOverriding1` |
| `smtCheckerTests/modifiers/modifier_overriding_2.sol (deleted upstream)` | `smtOverriding2` |
| `smtCheckerTests/modifiers/modifier_overriding_3.sol (deleted upstream)` | `smtOverriding3` |
| `smtCheckerTests/modifiers/modifier_overriding_4.sol (deleted upstream)` | `smtOverriding4` |
| `smtCheckerTests/modifiers/modifier_static_call.sol` | `smtVirtualStaticCall2` |
| `smtCheckerTests/modifiers/modifier_assignment_outside_branch.sol` | `smtAssignmentOutsideBranch` |
| `smtCheckerTests/modifiers/modifier_code_after_placeholder.sol` | `smtCodeAfterPlaceholder` |
| `semanticTests/modifiers/function_modifier_library.sol` | `storageModifierParameter` |
| `semanticTests/modifiers/function_modifier_multiple_times_local_vars.sol` | `modifierMultipleTimesLocalVars` |
| `semanticTests/modifiers/function_modifier_return_reference.sol` | `modifierArgumentAssignsReturn` |
| `semanticTests/modifiers/evaluation_order.sol` | `modifierArgumentEvaluationOrder` |
| `semanticTests/modifiers/break_in_modifier.sol` | `breakInModifier` |
| `semanticTests/modifiers/continue_in_modifier.sol` | `continueInModifier` |
| `semanticTests/modifiers/function_modifier_loop.sol` | `modifierLoop` |
| `semanticTests/modifiers/return_in_modifier.sol` | `returnInModifier` |
| `semanticTests/modifiers/stacked_return_with_modifiers.sol` | `stackedReturnWithModifiers` |
| `semanticTests/modifiers/function_modifier_multi_invocation.sol` | `multiInvocationOnce`, `multiInvocationTwice` |
| `semanticTests/modifiers/function_modifier_multi_with_return.sol` | `multiWithReturnTwice` |
| `smtCheckerTests/modifiers/modifier_return.sol` | `smtModifierReturn` |
| `smtCheckerTests/modifiers/modifier_two_placeholders.sol` | `smtTwoPlaceholders` |
| `smtCheckerTests/modifiers/modifier_multi_functions.sol` | `smtMultiFunctions` |

### `SolcSmtControlFlow.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `smtCheckerTests/control_flow/assignment_in_declaration.sol` | `assignmentInDeclaration` |
| `smtCheckerTests/control_flow/branches_assert_condition_1.sol` | `branchesAssertCondition1` |
| `smtCheckerTests/control_flow/branches_assert_condition_2.sol` | `branchesAssertCondition2` |
| `smtCheckerTests/control_flow/branches_inside_modifiers_1.sol` | `branchesInsideModifiers1` |
| `smtCheckerTests/control_flow/branches_inside_modifiers_2.sol` | `branchesInsideModifiers2` |
| `smtCheckerTests/control_flow/branches_inside_modifiers_3.sol` | `branchesInsideModifiers3` |
| `smtCheckerTests/control_flow/branches_inside_modifiers_4.sol` | `branchesInsideModifiers4` |
| `smtCheckerTests/control_flow/branches_merge_variables_1.sol` | `branchesMergeVariables1` |
| `smtCheckerTests/control_flow/branches_merge_variables_2.sol` | `branchesMergeVariables2` |
| `smtCheckerTests/control_flow/branches_merge_variables_3.sol` | `branchesMergeVariables3` |
| `smtCheckerTests/control_flow/branches_merge_variables_4.sol` | `branchesMergeVariables4` |
| `smtCheckerTests/control_flow/branches_merge_variables_5.sol` | `branchesMergeVariables5` |
| `smtCheckerTests/control_flow/branches_merge_variables_6.sol` | `branchesMergeVariables6` |
| `smtCheckerTests/control_flow/function_call_inside_branch.sol` | `functionCallInsideBranch` |
| `smtCheckerTests/control_flow/function_call_inside_branch_2.sol` | `functionCallInsideBranch2` |
| `smtCheckerTests/control_flow/function_call_inside_else_branch.sol` | `functionCallInsideElseBranch` |
| `smtCheckerTests/control_flow/function_call_inside_placeholder_inside_modifier_branch.sol` | `functionCallInsidePlaceholderInsideModifierBranch` |
| `smtCheckerTests/control_flow/require.sol` | `requireFalseUnreachable`, `requireFalseInBranch` |
| `smtCheckerTests/control_flow/return_1.sol` | `return1` |
| `smtCheckerTests/control_flow/return_2.sol` | `return2` |
| `smtCheckerTests/control_flow/revert.sol` | `revertUnreachable`, `revertInBranch` |
| `smtCheckerTests/control_flow/revert_complex_flow.sol` | `revertComplexFlow` |
| `smtCheckerTests/control_flow/short_circuit_and.sol` | `shortCircuitAnd` |
| `smtCheckerTests/control_flow/short_circuit_and_need_both.sol` | `shortCircuitAndNeedBoth` |
| `smtCheckerTests/control_flow/short_circuit_or.sol` | `shortCircuitOr` |
| `smtCheckerTests/control_flow/short_circuit_or_need_both.sol` | `shortCircuitOrNeedBoth` |
| `smtCheckerTests/control_flow/short_circuit_or_inside_branch.sol` | `shortCircuitOrInsideBranch` |
| `smtCheckerTests/control_flow/short_circuit_and_inside_branch.sol` | `shortCircuitAndInsideBranch` |
| `smtCheckerTests/control_flow/short_circuit_and_touched.sol` | `shortCircuitAndTouched` |
| `smtCheckerTests/control_flow/short_circuit_or_touched.sol` | `shortCircuitOrTouched` |
| `smtCheckerTests/control_flow/short_circuit_and_touched_function.sol` | `shortCircuitAndTouchedFunction` |
| `smtCheckerTests/control_flow/short_circuit_or_touched_function.sol` | `shortCircuitOrTouchedFunction` |
| `smtCheckerTests/control_flow/side_effects_inside_if_1.sol (deleted upstream)` | `sideEffectsInsideIf1` |
| `smtCheckerTests/control_flow/side_effects_inside_if_2.sol (deleted upstream)` | `sideEffectsInsideIf2` |
| `smtCheckerTests/control_flow/side_effects_inside_if_3.sol (deleted upstream)` | `sideEffectsInsideIf3` |
| `smtCheckerTests/control_flow/side_effects_inside_if_4.sol (deleted upstream)` | `sideEffectsInsideIf4` |
| `smtCheckerTests/control_flow/side_effects_inside_ternary_1.sol (deleted upstream)` | `sideEffectsInsideTernary1` |
| `smtCheckerTests/control_flow/side_effects_inside_ternary_2.sol (deleted upstream)` | `sideEffectsInsideTernary2` |
| `smtCheckerTests/control_flow/side_effects_inside_ternary_3.sol (deleted upstream)` | `sideEffectsInsideTernary3` |
| `smtCheckerTests/control_flow/side_effects_inside_ternary_4.sol (deleted upstream)` | `sideEffectsInsideTernary4` |
| `smtCheckerTests/control_flow/branches_with_return/nested_if.sol` | `nestedIfNever42` |
| `smtCheckerTests/control_flow/branches_with_return/return_in_both_branches.sol` | `returnInBothBranches` |
| `smtCheckerTests/control_flow/branches_with_return/simple_if.sol` | `simpleIfGuardsDivision` |
| `smtCheckerTests/control_flow/branches_with_return/simple_if_state_var.sol` | `simpleIfStateVar` |
| `smtCheckerTests/control_flow/branches_with_return/simple_if_struct.sol` | `simpleIfStruct` |
| `smtCheckerTests/control_flow/branches_with_return/simple_if_struct_2.sol` | `simpleIfStruct2` |
| `smtCheckerTests/control_flow/branches_with_return/simple_if_array.sol` | `simpleIfArray` |
| `smtCheckerTests/control_flow/branches_with_return/simple_if_tuple.sol` | `simpleIfTuple` |
| `smtCheckerTests/control_flow/branches_with_return/triple_nested_if.sol` | `tripleNestedIf` |
| `smtCheckerTests/control_flow/branches_with_return/constructors.sol` | `constructorsReturnInBothBranches` |
| `smtCheckerTests/control_flow/branches_with_return/constructor_state_variable_init_diamond.sol` | `constructorDiamondD1`, `constructorDiamondD2`, `constructorDiamondD3`, `constructorDiamondD4` |
| `smtCheckerTests/verification_target/simple_assert_with_require.sol` | `simpleAssertWithRequire` |
| `smtCheckerTests/verification_target/constant_condition_2.sol` | `constantCondition2NeverReverts` |
| `smtCheckerTests/bmc_coverage/assert.sol (deleted upstream)` | `bmcConditionUnreachable`, `bmcContradictoryRequires`, `bmcRequireAlwaysTrue` |
| `smtCheckerTests/bmc_coverage/assert_in_constructor.sol (deleted upstream)` | `assertInConstructor` |
| `smtCheckerTests/invariants/loop_basic_for.sol` | `loopBasicFor` |
| `smtCheckerTests/invariants/loop_basic.sol` | `loopBasic` |
| `smtCheckerTests/invariants/loop_nested.sol` | `loopNested` |
| `smtCheckerTests/invariants/loop_nested_for.sol` | `loopNestedFor` |
| `smtCheckerTests/invariants/array_access.sol` | `arrayAccess` |
| `smtCheckerTests/invariants/struct_access.sol` | `structAccess` |
| `smtCheckerTests/invariants/unary_minus_formatting.sol` | `unaryMinusFormatting` |
| `smtCheckerTests/invariants/state_machine_1.sol` | `stateMachineStep` |
| `smtCheckerTests/invariants/aon_blog_post.sol` | `aonBlogPostSolvable` |
| `smtCheckerTests/complex/slither/data_dependency.sol` | `dataDependencyReferenceSet3`, `dataDependencyPropagateThroughArguments`, `dataDependencyPropagateThroughReturnValue` |
| `smtCheckerTests/control_flow/function_call_inside_branch_3.sol` | `functionCallInsideBranch3` |
| `smtCheckerTests/control_flow/function_call_inside_branch_4.sol` | `functionCallInsideBranch4` |
| `smtCheckerTests/control_flow/ways_to_merge_variables_1.sol` | `waysToMergeVariables1` |
| `smtCheckerTests/control_flow/ways_to_merge_variables_2.sol` | `waysToMergeVariables2` |
| `smtCheckerTests/control_flow/ways_to_merge_variables_3.sol` | `waysToMergeVariables3` |
| `smtCheckerTests/control_flow/branches_with_return/simple_if2.sol` | `simpleIf2Counterexample` |
| `smtCheckerTests/control_flow/branches_with_return/constructor_state_variable_init.sol` | `constructorStateVariableInit` |
| `smtCheckerTests/control_flow/branches_with_return/constructor_state_variable_init_chain_alternate.sol` | `constructorStateVariableInitChainAlternate` |
| `smtCheckerTests/complex/slither/const_state_variables.sol` | `constStateVariable` |
| `smtCheckerTests/control_flow/branches_with_return/branches_in_modifiers.sol` | `branchesInModifiers` |
| `smtCheckerTests/control_flow/branches_with_return/branches_in_modifiers_2.sol` | `branchesInModifiers2` |

### `SolcArithmetic.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/arithmetics/divisiod_by_zero.sol` | `divisionTruncates`, `moduloRemainder` |
| `semanticTests/arithmetics/unchecked_div_by_zero.sol` | `uncheckedDivision`, `uncheckedModulo` |
| `semanticTests/arithmetics/signed_mod.sol` | `signedModPositive`, `signedModNegativeDivisor`, `signedModNegativeDividend`, `signedModBothNegative` |
| `semanticTests/arithmetics/exp_associativity.sol` | `expRightAssociativeThree`, `expRightAssociativeFour`, `expInvariant`, `expLiteralMix`, `expOtherOperators` |
| `semanticTests/exponentiation/literal_base.sol` | `literalBaseThirteen`, `literalBaseEvenExponent` |
| `semanticTests/integer/small_signed_types.sol` | `smallSignedTypesProduct` |
| `semanticTests/integer/many_local_variables.sol` | `manyLocalVariables` |
| `semanticTests/operators/compound_assign.sol` | `compoundAssignSequence` |
| `smtCheckerTests/operators/division_truncates_correctly_1.sol` | `divisionTruncatesUnsigned` |
| `smtCheckerTests/operators/division_truncates_correctly_2.sol` | `divisionTruncatesSignedPositive` |
| `smtCheckerTests/operators/division_truncates_correctly_3.sol` | `divisionTruncatesNegativeDividend` |
| `smtCheckerTests/operators/division_truncates_correctly_4.sol` | `divisionTruncatesNegativeDivisor` |
| `smtCheckerTests/operators/division_truncates_correctly_5.sol` | `divisionTruncatesBothNegative` |
| `smtCheckerTests/operators/mod.sol` | `modSignIgnoresDivisor` |
| `smtCheckerTests/operators/compound_add.sol` | `compoundAddSelfReference` |
| `smtCheckerTests/operators/compound_mul.sol` | `compoundMulSelfReference` |
| `smtCheckerTests/operators/compound_assignment_division_1.sol` | `compoundDivSelfReference` |
| `smtCheckerTests/operators/compound_add_mapping.sol` | `compoundAddMapping` |
| `smtCheckerTests/operators/compound_mul_mapping.sol` | `compoundMulMapping` |
| `smtCheckerTests/operators/compound_assignment_division_3.sol` | `compoundDivMapping` |
| `smtCheckerTests/operators/compound_add_array_index.sol` | `compoundAddArrayIndex` |
| `smtCheckerTests/operators/compound_mul_array_index.sol` | `compoundMulArrayIndex` |
| `smtCheckerTests/operators/compound_assignment_division_2.sol` | `compoundDivArrayIndex` |
| `smtCheckerTests/operators/unary_add.sol` | `unaryAddLocal` |
| `smtCheckerTests/operators/unary_sub.sol` | `unarySubLocal` |
| `smtCheckerTests/operators/unary_add_mapping.sol` | `unaryAddMapping` |
| `smtCheckerTests/operators/unary_sub_mapping.sol` | `unarySubMapping` |
| `smtCheckerTests/operators/unary_add_array.sol` | `unaryAddArray` |
| `smtCheckerTests/operators/unary_sub_array.sol` | `unarySubArray` |
| `smtCheckerTests/overflow/overflow_and_underflow_chc.sol` | `signedSumOfZeros` |
| `smtCheckerTests/overflow/unsigned_guard_sub_overflow.sol` | `guardedSubtractionNonNegative` |
| `semanticTests/arithmetics/unchecked_called_by_checked.sol` | `uncheckedCalledByChecked` |
| `smtCheckerTests/operators/constant_propagation_1.sol` | `constantPropagationPower` |
| `smtCheckerTests/operators/constant_propagation_2.sol` | `constantPropagationDivision` |
| `smtCheckerTests/operators/const_exp_1.sol` | `constantExponent` |
| `smtCheckerTests/operators/constant_evaluation_unary_minus_chc.sol` | `constantUnaryMinus` |
| `smtCheckerTests/operators/mod_signed.sol` | `modSignFollowsDividend` |
| `smtCheckerTests/operators/mod_n.sol` | `modBelowDivisor` |
| `smtCheckerTests/operators/mod_even.sol` | `modOfDoubleIsZero` |
| `smtCheckerTests/operators/compound_add_chain.sol` | `compoundAddChain` |
| `semanticTests/arithmetics/checked_modifier_called_by_unchecked.sol` | `checkedModifierCalledByUnchecked` |
| `smtCheckerTests/operators/compound_sub.sol` | `compoundSubSelfReference` |
| `smtCheckerTests/operators/compound_sub_mapping.sol` | `compoundSubMapping` |
| `smtCheckerTests/operators/compound_sub_array_index.sol` | `compoundSubArrayIndex` |
| `semanticTests/operators/shifts/shift_left.sol` | `shiftLeftParam` |
| `semanticTests/operators/shifts/shift_right.sol` | `shiftRightParam` |
| `semanticTests/operators/shifts/shift_constant_right_assignment.sol` | `shiftRightAssign` |
| `semanticTests/operators/shifts/shift_right_negative_literal.sol` | `shiftRightNegativeLiteral` |
| `smtCheckerTests/operators/unary_operators_tuple_1.sol` | `unaryOperatorsParenthesized` |
| `smtCheckerTests/operators/unary_operators_tuple_2.sol` | `unaryOperatorsNestedParentheses` |
| `smtCheckerTests/operators/unary_operators_tuple_3.sol` | `unaryOperatorsParenthesizedElse` |
| `semanticTests/operators/shifts/shift_right_negative_lvalue.sol` | `shiftRightNegativeLvalue`, `shiftRightNegativeLvalueParam` |
| `semanticTests/operators/shifts/shift_right_negative_lvalue_assignment.sol` | `shiftRightNegativeLvalueAssign` |
| `semanticTests/operators/shifts/shift_negative_constant_right.sol` | `shiftNegativeConstantRight` |
| `semanticTests/operators/shifts/shift_negative_constant_left.sol` | `shiftNegativeConstantLeft` |
| `semanticTests/operators/shifts/shift_constant_right.sol` | `shiftConstantRight` |
| `semanticTests/operators/shifts/shift_constant_left.sol` | `shiftConstantLeft` |
| `semanticTests/arithmetics/addmod_mulmod.sol` | `addmodLiteralsUnbounded` |
| `semanticTests/arithmetics/addmod_mulmod_zero.sol` | `addmodZeroModulusReverts`, `mulmodZeroModulusReverts`, `addmodMulmodZeroOperands` |
| `semanticTests/constantEvaluator/negative_fractional_mod.sol` | `negativeFractionalMod` |
| `semanticTests/constantEvaluator/rounding.sol` | `constantRounding` |
| `semanticTests/expressions/exp_operator_const.sol` | `expOperatorConst` |
| `semanticTests/expressions/exp_operator_const_signed.sol` | `expOperatorConstSigned` |
| `semanticTests/expressions/exp_zero_literal.sol` | `expZeroLiteral` |
| `semanticTests/expressions/unary_too_long_literal.sol` | `unaryTooLongLiteral` |
| `semanticTests/arithmetics/checked_add_v2.sol` | `checkedAdd16BelowMax`, `checkedAdd16AtMax` |
| `semanticTests/expressions/conditional_expression_different_types.sol` | `conditionalDifferentWidths` |
| `semanticTests/integer/basic.sol` | `integerBasicLimits` |
| `semanticTests/integer/int.sol` | `intLimitsMinA`, `intLimitsMinB`, `intLimitsMinC`, `intLimitsMinD`, `intLimitsMaxA`, `intLimitsMaxB`, `intLimitsMaxC`, `intLimitsMaxD` |
| `semanticTests/integer/uint.sol` | `uintLimitsMinA`, `uintLimitsMinB`, `uintLimitsMinC`, `uintLimitsMinD`, `uintLimitsMaxA`, `uintLimitsMaxB`, `uintLimitsMaxC`, `uintLimitsMaxD` |
| `semanticTests/operators/compound_assign_transient_storage.sol` | `transientCompoundFirstCall`, `transientCompoundSecondCall` |
| `semanticTests/operators/transient_storage_variable_increment_decrement.sol` | `transientIncrementDecrement` |
| `semanticTests/operators/shifts/shift_constant_left_assignment.sol` | `shiftConstantLeftAssign` |
| `semanticTests/operators/shifts/shift_left_assignment.sol` | `shiftLeftAssignParam`, `shiftLeftAssignTopBits` |
| `semanticTests/operators/shifts/shift_left_assignment_different_type.sol` | `shiftLeftAssignUint8Amount` |
| `semanticTests/operators/shifts/shift_left_uint32.sol` | `shiftLeftUint32` |
| `semanticTests/operators/shifts/shift_left_uint8.sol` | `shiftLeftUint8ByZero` |
| `semanticTests/operators/shifts/shift_overflow.sol` | `shiftLeftUint8NoOverflow`, `shiftLeftInt8NoOverflow` |
| `semanticTests/operators/shifts/shift_right_assignment.sol` | `shiftRightAssignParam`, `shiftRightAssignToZero` |
| `semanticTests/operators/shifts/shift_right_negative_lvalue_int16.sol` | `shiftRightNegativeInt16`, `shiftRightNegativeInt16Saturates` |
| `semanticTests/operators/shifts/shift_right_negative_lvalue_int32.sol` | `shiftRightNegativeInt32`, `shiftRightNegativeInt32Eight` |
| `semanticTests/operators/shifts/shift_right_negative_lvalue_int8.sol` | `shiftRightNegativeInt8`, `shiftRightNegativeInt8Saturates` |
| `semanticTests/operators/shifts/shift_right_uint32.sol` | `shiftRightUint32` |
| `semanticTests/operators/shifts/shift_right_uint8.sol` | `shiftRightUint8ToZero` |
| `smtCheckerTests/math/addmod_1.sol` | `addmodUnboundedSum` |
| `smtCheckerTests/math/addmod_mulmod.sol` | `addmodMatchesLiteralMod` |
| `smtCheckerTests/math/addmod_mulmod_zero.sol` | `addmodMulmodZeroOperandsAgree` |
| `smtCheckerTests/math/addmulmod.sol` | `addmodMultiplesOfThirteen`, `mulmodMultiplesOfThirteen` |
| `smtCheckerTests/math/mulmod_1.sol` | `mulmodUnboundedProduct` |

### `SolcHigherLevel.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/inheritance/access_base_storage.sol` | `accessBaseStorage` |
| `semanticTests/inheritance/derived_overload_base_function_direct.sol` | `derivedOverloadBaseDirect` |
| `semanticTests/inheritance/derived_overload_base_function_indirect.sol` | `derivedOverloadBaseIndirect` |
| `semanticTests/inheritance/overloaded_function_call_resolve_to_first.sol` | `overloadResolveToFirst` |
| `semanticTests/inheritance/overloaded_function_call_resolve_to_second.sol` | `overloadResolveToSecond` |
| `semanticTests/inheritance/overloaded_function_call_with_if_else.sol` | `overloadWithIfElse` |
| `semanticTests/inheritance/inherited_function_named_parameters.sol` | `overrideNamedOrdered`, `inheritedNamedOverrideUnordered` |
| `semanticTests/virtualFunctions/virtual_function_calls.sol` | `virtualFunctionCallDirect`, `virtualFunctionCallViaBase` |
| `semanticTests/virtualFunctions/virtual_override_changing_mutability_internal.sol` | `overrideChangingMutability` |
| `smtCheckerTests/inheritance/state_variables.sol` | `baseStateVariables` |
| `smtCheckerTests/inheritance/state_variables_2.sol` | `baseStateVariablesChain` |
| `smtCheckerTests/inheritance/state_variables_3.sol` | `baseStateVariablesPrivate` |
| `semanticTests/getters/value_types.sol` | `getterValueTypes` |
| `semanticTests/getters/mapping.sol` | `getterNestedMapping` |
| `semanticTests/getters/mapping_with_names.sol` | `getterMappingWithNames` |
| `semanticTests/getters/mapping_to_struct.sol` | `getterMappingToStruct` |
| `semanticTests/getters/mapping_array_struct.sol` | `getterMappingArrayStruct` |
| `semanticTests/getters/array_mapping_struct.sol` | `getterArrayMappingStruct` |
| `semanticTests/getters/arrays.sol` | `getterArrays` |
| `semanticTests/inheritance/inherited_constant_state_var.sol` | `inheritedConstantStateVar` |
| `semanticTests/virtualFunctions/internal_virtual_function_calls.sol` | `internalVirtualFunctionCalls` |
| `smtCheckerTests/inheritance/receive.sol` | `receive` |
| `smtCheckerTests/inheritance/fallback_receive.sol` | `receive` |
| `smtCheckerTests/inheritance/fallback.sol` | `fallback` |
| `smtCheckerTests/inheritance/receive_fallback.sol` | `fallback` |
| `smtCheckerTests/inheritance/base_contract_assertion_fail_7.sol` | `baseAssertionFail7` |
| `smtCheckerTests/inheritance/implicit_only_constructor_hierarchy.sol` | `implicitOnlyHierarchy` |
| `semanticTests/virtualFunctions/virtual_function_usage_in_constructor_arguments.sol` | `virtualFunctionInCtorArgs` |
| `semanticTests/virtualFunctions/virtual_override_changing_mutability_public.sol` | `overrideChangingMutabilityPublic` |
| `semanticTests/inheritance/inherited_function_from_a_library.sol` | `inheritedFunctionFromLibrary` |
| `semanticTests/inheritance/dataLocation/external_public_calldata.sol` | `externalPublicCalldata` |
| `semanticTests/inheritance/transient_storage_state_variable.sol` | `transientStorageStateVariable` |
| `semanticTests/inheritance/transient_storage_state_variable_abstract_contract.sol` | `transientAbstractContract` |

### `SolcTypes.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/enums/using_enums.sol` | `usingEnums` |
| `semanticTests/enums/enum_referencing.sol` | `enumReferencing` |
| `semanticTests/enums/enum_with_256_members.sol` | `enumWith256Members` |
| `semanticTests/types/mapping_enum_key_v2.sol` | `mappingEnumKey` |
| `semanticTests/types/nested_tuples.sol` | `nestedTuplesTrailingWildcard` |
| `semanticTests/literals/denominations.sol` | `denominations`, `denominationsConstant` |
| `semanticTests/literals/ether.sol` | `etherDenomination` |
| `semanticTests/literals/gwei.sol` | `gweiDenomination` |
| `semanticTests/literals/wei.sol` | `weiDenomination` |
| `semanticTests/literals/fractional_denominations.sol` | `fractionalDenominations` |
| `semanticTests/literals/scientific_notation.sol` | `scientificNotation` |
| `smtCheckerTests/types/bool_int_mixed_1.sol` | `boolIntMixed1` |
| `smtCheckerTests/types/bool_int_mixed_2.sol` | `boolIntMixed2` |
| `smtCheckerTests/types/bool_int_mixed_3.sol` | `boolIntMixed3` |
| `smtCheckerTests/types/bool_simple_3.sol` | `boolSimple3` |
| `smtCheckerTests/types/bool_simple_4.sol` | `boolSimple4` |
| `smtCheckerTests/types/bool_simple_5.sol` | `boolSimple5` |
| `smtCheckerTests/types/bool_simple_6.sol` | `boolSimple6` |
| `smtCheckerTests/types/enum_explicit_values.sol` | `enumExplicitValues` |
| `smtCheckerTests/types/enum_in_struct.sol` | `enumInStruct` |
| `smtCheckerTests/types/enum_transitivity.sol` | `enumTransitivity` |
| `smtCheckerTests/types/enum_in_library.sol` | `enumParamReassigned` |
| `smtCheckerTests/types/storage_value_vars_3.sol` | `storageValueVars3` |
| `smtCheckerTests/types/rational_large_1.sol` | `rationalLarge` |
| `smtCheckerTests/types/tuple_assignment.sol` | `tupleAssignment` |
| `smtCheckerTests/types/tuple_assignment_compound.sol` | `tupleAssignmentCompound` |
| `smtCheckerTests/types/tuple_declarations.sol` | `tupleDeclarations` |
| `smtCheckerTests/types/tuple_declarations_function.sol` | `tupleDeclarationsFunction` |
| `smtCheckerTests/types/tuple_function_2.sol` | `tupleFunctionWildcard` |
| `smtCheckerTests/types/tuple_1_chain_1.sol` | `tupleSingleElementChain` |
| `smtCheckerTests/typecast/address_literal.sol` | `addressLiteral` |
| `smtCheckerTests/typecast/cast_address_1.sol` | `castAddress` |
| `smtCheckerTests/typecast/cast_larger_2.sol` | `castLarger` |
| `smtCheckerTests/typecast/downcast.sol` | `downcastSignedPreserving` |
| `smtCheckerTests/typecast/number_literal.sol` | `numberLiteral` |
| `smtCheckerTests/typecast/same_size.sol` | `sameSizePreserving` |
| `smtCheckerTests/typecast/upcast.sol` | `upcastPreserving` |
| `semanticTests/enums/using_contract_enums_with_explicit_contract_name.sol` | `enumExplicitContractName` |
| `smtCheckerTests/types/enum_range.sol` | `enumRange` |
| `smtCheckerTests/typecast/enum_to_uint_max_value.sol` | `enumToUintMaxValue` |
| `semanticTests/enums/minmax.sol` | `enumMinMax` |
| `semanticTests/enums/using_inherited_enum.sol` | `inheritedEnumAnswer` |
| `semanticTests/enums/using_inherited_enum_excplicitly.sol` | `inheritedEnumQualified` |
| `smtCheckerTests/userTypes/constant.sol` | `udvtConstant` |
| `semanticTests/userDefinedValueType/constant.sol` | `udvtConstant` |
| `semanticTests/userDefinedValueType/conversion.sol` | `udvtConversionPreserving` |
| `smtCheckerTests/userTypes/in_parenthesis.sol` | `udvtNamedReturn` |
| `semanticTests/userDefinedValueType/mapping_key.sol` | `udvtMappingKey` |
| `smtCheckerTests/userTypes/mapping_1.sol` | `udvtMappingUnwritten` |
| `smtCheckerTests/userTypes/simple.sol` | `udvtSimple` |
| `semanticTests/userDefinedValueType/simple.sol` | `udvtSimple` |
| `smtCheckerTests/userTypes/wrap_unwrap_via_contract_name.sol` | `udvtViaContractName` |
| `semanticTests/userDefinedValueType/wrap_unwrap_via_contract_name.sol` | `udvtViaContractName` |
| `semanticTests/userDefinedValueType/zero_cost_abstraction_comparison_userdefined.sol` | `zeroCostUserDefined` |
| `semanticTests/userDefinedValueType/zero_cost_abstraction_comparison_elementary.sol` | `zeroCostElementary` |
| `smtCheckerTests/types/array_aliasing_memory_3.sol` | `aliasingMemoryKeepsStorage` |
| `smtCheckerTests/types/array_aliasing_storage_2.sol` | `aliasingStorage2` |
| `smtCheckerTests/types/array_aliasing_storage_3.sol` | `aliasingStorage3` |
| `smtCheckerTests/types/array_branches_1d.sol` | `arrayBranches1d` |
| `smtCheckerTests/types/array_branches_2d.sol` | `arrayBranches2d` |
| `smtCheckerTests/types/array_branches_3d.sol` | `arrayBranches3d` |
| `smtCheckerTests/types/array_dynamic_1.sol` | `arrayDynamic1` |
| `smtCheckerTests/types/array_dynamic_2.sol` | `arrayDynamic2` |
| `smtCheckerTests/types/array_dynamic_3.sol` | `arrayDynamic3` |
| `smtCheckerTests/types/array_dynamic_parameter_1.sol` | `arrayDynamicParameter` |
| `smtCheckerTests/types/array_mapping_aliasing_2.sol` | `arrayMappingAliasing2` |
| `smtCheckerTests/types/array_of_addresses.sol` | `arrayOfAddresses` |
| `smtCheckerTests/types/array_static_1.sol` | `arrayStatic1` |
| `smtCheckerTests/types/array_static_2.sol` | `arrayStatic2` |
| `smtCheckerTests/types/array_static_3.sol` | `arrayStatic3` |
| `smtCheckerTests/types/array_static_aliasing_storage_5.sol` | `arrayStaticAliasingStorage5` |
| `smtCheckerTests/types/array_static_mapping_aliasing_1.sol` | `arrayStaticMappingAliasing1` |
| `smtCheckerTests/types/array_static_mapping_aliasing_2.sol` | `arrayStaticMappingAliasing2` |
| `smtCheckerTests/types/static_array_length_2.sol` | `staticArrayLengthReturned` |
| `smtCheckerTests/types/static_array_length_3.sol` | `staticArrayLengthLocal` |
| `smtCheckerTests/types/static_array_length_4.sol` | `staticArrayLengthInitializer` |
| `smtCheckerTests/types/static_array_length_5.sol` | `staticArrayLengthState` |
| `smtCheckerTests/types/tuple_1_chain_2.sol` | `tupleDoubleParenChain` |
| `smtCheckerTests/types/tuple_1_chain_n.sol` | `tupleManyParenChain` |
| `smtCheckerTests/types/tuple_assignment_array_empty.sol` | `tupleAssignmentArrayWildcard` |
| `smtCheckerTests/types/tuple_assignment_empty.sol` | `tupleAssignmentWildcard` |
| `smtCheckerTests/types/tuple_assignment_multiple_calls.sol` | `tupleAssignmentMultipleCalls` |
| `smtCheckerTests/types/tuple_declarations_empty.sol` | `tupleDeclarationWildcard` |
| `smtCheckerTests/types/tuple_declarations_function_2.sol` | `tupleDeclarationsFunctionArg` |
| `smtCheckerTests/types/tuple_function_3.sol` | `tupleFunctionMiddle` |
| `smtCheckerTests/types/type_minmax.sol` | `typeMinSigned`, `typeMaxSigned`, `typeMinUnsigned`, `typeMaxUnsigned` |
| `smtCheckerTests/userTypes/modifier_1.sol` | `udvtModifierArgs` |
| `smtCheckerTests/userTypes/user_type_as_library_constant_1.sol` | `udvtBoolConstants` |
| `smtCheckerTests/userTypes/user_type_as_mapping_index_1.sol` | `udvtBoolMappingIndex` |
| `smtCheckerTests/userTypes/user_type_as_mapping_index_2.sol` | `udvtAddressMappingIndex` |

### `SolcControlFlow.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/statements/do_while_loop_continue.sol` | `doWhileFalseRunsBodyOnce` |
| `semanticTests/array/array_storage_index_zeroed_test.sol` | `forLoopOverArray` |
| `semanticTests/various/swap_in_storage_overwrite.sol` | `sequentialAssignmentDoesNotSwap`, `swapViaTemporary` |
| `semanticTests/expressions/conditional_expression_storage_memory_1.sol` | `ternarySelectsFirstMemorySource`, `ifElseSelectsMemorySource`, `ternarySelectsValueByFlag`, `chainedIfsSelectLastMatch` |
| `semanticTests/expressions/conditional_expression_storage_memory_2.sol` | `ternaryIntoMemoryTarget` |
| `semanticTests/expressions/conditional_expression_multiple.sol` | `nestedIfElseSelectsBranch` |
| `semanticTests/viaYul/tuple_evaluation_order.sol` | `tupleEvaluationOrder` |
| `semanticTests/viaYul/local_tuple_assignment.sol` | `localTupleAssignmentMixed`, `localTupleAssignmentMemoryTargets`, `localTupleAssignmentRepeatedTarget`, `localTupleAssignmentParens` |
| `smtCheckerTests/types/tuple_assignment_array.sol` | `tupleAssignmentArray`, `tupleAssignmentArrayAliased` |
| `semanticTests/viaYul/short_circuit.sol` | `shortCircuitOr`, `shortCircuitAnd` |
| `smtCheckerTests/operators/ternary_operator_nested_2.sol` | `ternaryNestedCalls` |
| `smtCheckerTests/operators/conditional_assignment_statevar_1.sol` | `conditionalAssignmentStateVar` |
| `smtCheckerTests/operators/ternary_operator_nested_1.sol` | `ternaryNestedUnreachable` |
| `smtCheckerTests/operators/conditional_assignment_nested_always_true.sol` | `conditionalNestedAlwaysTrue` |
| `smtCheckerTests/operators/conditional_assignment_always_true.sol` | `conditionalAlwaysTrue` |
| `semanticTests/expressions/conditional_expression_with_return_values.sol` | `conditionalExpressionAssigns` |
| `semanticTests/smoke/multiline.sol` | `smokeMultilineSum` |
| `semanticTests/various/assignment_to_const_var_involving_expression.sol` | `constantExpressionPlusOne` |
| `semanticTests/various/decayed_tuple.sol` | `decayedTupleAssigns` |
| `semanticTests/various/empty_name_return_parameter.sol` | `emptyNameReturn` |
| `semanticTests/various/gasleft_shadow_resolution.sol` | `gasleftShadowResolution` |
| `semanticTests/various/inline_member_init.sol` | `inlineMemberInit` |
| `semanticTests/various/multi_modifiers.sol` | `multiModifiers` |
| `semanticTests/various/multi_variable_declaration.sol` | `multiVariableDeclaration` |
| `semanticTests/various/positive_integers_to_signed.sol` | `positiveIntegersToSigned` |
| `semanticTests/various/single_copy_with_multiple_inheritance.sol` | `singleCopyMultipleInheritance` |
| `semanticTests/various/state_variable_local_variable_mixture.sol` | `stateVariableLocalMixture` |
| `semanticTests/various/state_variable_under_contract_name.sol` | `stateVariableUnderContractName` |
| `semanticTests/various/test_underscore_in_hex.sol` | `underscoreInHex` |
| `semanticTests/various/typed_multi_variable_declaration.sol` | `typedMultiVariableDeclaration` |
| `semanticTests/viaYul/assert.sol` | `viaYulAssertHolds` |
| `semanticTests/viaYul/assert_and_require.sol` | `viaYulRequireHolds`, `viaYulRequireFalseReverts` |
| `semanticTests/viaYul/assign_tuple_from_function_call.sol` | `assignTupleFromCall` |
| `semanticTests/viaYul/define_tuple_from_function_call.sol` | `defineTupleFromCall` |
| `semanticTests/viaYul/conditional/conditional_multiple.sol` | `conditionalMultiple` |
| `semanticTests/viaYul/conditional/conditional_true_false_literal.sol` | `conditionalTrueFalseLiteral` |
| `semanticTests/viaYul/conditional/conditional_with_assignment.sol` | `conditionalWithAssignment` |
| `semanticTests/viaYul/conditional/conditional_with_variables.sol` | `conditionalWithVariables` |
| `semanticTests/viaYul/conversion/explicit_cast_assignment.sol` | `explicitCastAssignment` |
| `semanticTests/viaYul/local_address_assignment.sol` | `localAddressAssignment` |
| `semanticTests/viaYul/local_assignment.sol` | `localAssignment` |
| `semanticTests/viaYul/local_bool_assignment.sol` | `localBoolAssignment` |
| `semanticTests/viaYul/local_variable_without_init.sol` | `localVariableWithoutInit` |
| `semanticTests/viaYul/mapping_enum_key_getter.sol` | `mappingEnumKey` |
| `semanticTests/viaYul/mapping_getters.sol` | `mappingGetters` |
| `semanticTests/viaYul/return.sol` | `returnSkipsLaterAssignment` |
| `semanticTests/viaYul/return_storage_pointers.sol` | `returnStoragePointers` |
| `semanticTests/viaYul/simple_assignment.sol` | `simpleAssignment` |
| `semanticTests/viaYul/storage/simple_storage.sol` | `simpleStorage` |
| `semanticTests/viaYul/struct_member_access.sol` | `structMemberAccessStorage` |
| `smtCheckerTests/control_flow/function_call_inside_modifier_branch.sol` | `functionCallInsideModifierBranch` |
| `smtCheckerTests/control_flow/short_circuit_and_fail.sol` | `shortCircuitAndStopsAtFalse` |
| `smtCheckerTests/control_flow/short_circuit_and_need_both_fail.sol` | `shortCircuitAndEvaluatesBoth` |
| `smtCheckerTests/control_flow/short_circuit_or_fail.sol` | `shortCircuitOrStopsAtTrue` |
| `smtCheckerTests/control_flow/short_circuit_or_need_both_fail.sol` | `shortCircuitOrEvaluatesBoth` |
| `semanticTests/viaYul/detect_add_overflow.sol` | `checkedAddInRange` |
| `semanticTests/viaYul/detect_add_overflow_signed.sol` | `checkedSignedAddInRange` |
| `semanticTests/viaYul/detect_div_overflow.sol` | `checkedDivisionInRange`, `checkedDivisionByZeroReverts` |
| `semanticTests/viaYul/detect_mod_zero.sol` | `checkedModulo`, `checkedModuloByZeroReverts` |
| `semanticTests/viaYul/detect_mod_zero_signed.sol` | `checkedSignedModulo`, `checkedSignedModuloByZeroReverts` |
| `semanticTests/viaYul/detect_mul_overflow.sol` | `checkedMulInRange` |
| `semanticTests/viaYul/detect_mul_overflow_signed.sol` | `checkedSignedMulInRange` |
| `semanticTests/viaYul/detect_sub_overflow.sol` | `checkedSubInRange` |
| `semanticTests/viaYul/detect_sub_overflow_signed.sol` | `checkedSignedSubInRange` |
| `semanticTests/viaYul/exp.sol` | `expUnsigned` |
| `semanticTests/viaYul/exp_literals.sol` | `expLiteralBases` |
| `semanticTests/viaYul/exp_neg.sol` | `expSigned` |
| `semanticTests/viaYul/exp_neg_overflow.sol` | `expSignedSmallInRange` |
| `semanticTests/viaYul/exp_overflow.sol` | `expUnsignedSmallInRange` |
| `semanticTests/viaYul/exp_various.sol` | `expVarious` |

### `SolcLibraries.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/libraries/internal_library_function_attached_to_integer.sol` | `attachedToInteger` |
| `semanticTests/libraries/internal_library_function_attached_to_bool.sol` | `attachedToBool` |
| `semanticTests/libraries/internal_library_function_attached_to_address.sol` | `attachedToAddress` |
| `semanticTests/libraries/internal_library_function_attached_to_address_named_send_transfer.sol` | `attachedNamedSendTransfer` |
| `semanticTests/libraries/internal_library_function_attached_to_array_named_pop_push.sol` | `attachedNamedPopPush` |
| `semanticTests/libraries/internal_library_function_attached_to_dynamic_array.sol` | `attachedToDynamicArray` |
| `semanticTests/libraries/internal_library_function_attached_to_fixed_array.sol` | `attachedToFixedArray` |
| `semanticTests/libraries/internal_library_function_attached_to_mapping.sol` | `attachedToMapping` |
| `semanticTests/libraries/internal_library_function_attached_to_enum.sol` | `attachedToEnum` |
| `semanticTests/libraries/internal_library_function_attached_to_struct.sol` | `attachedToStruct` |
| `semanticTests/libraries/internal_call_unattached_with_parentheses.sol` | `unattachedWithParentheses` |
| `semanticTests/libraries/internal_library_function.sol` | `internalLibraryFunction` |
| `semanticTests/libraries/internal_library_function_calling_private.sol` | `internalLibraryCallingPrivate` |
| `semanticTests/libraries/internal_library_function_return_var_size.sol` | `internalLibraryReturnVarSize` |
| `semanticTests/libraries/attached_internal_library_function_accepting_calldata_dynamic_array_or_slice_v2.sol` | `attachedAcceptingDynamicArray` |
| `semanticTests/libraries/attached_internal_library_function_accepting_calldata_static_array_v2.sol` | `attachedAcceptingStaticArray` |
| `semanticTests/libraries/attached_internal_library_function_accepting_calldata_struct_v2.sol` | `attachedAcceptingStruct` |
| `semanticTests/functionCall/calldata_argument_internal_library_static_struct_v2.sol` | `libraryStaticStructArgument` |
| `semanticTests/libraries/stub_internal.sol` | `stubInternal` |
| `semanticTests/libraries/library_function_named_parameters.sol` | `libraryNamedParameters` |
| `semanticTests/libraries/mapping_arguments_in_library.sol` | `mappingArgumentsInLibrary` |
| `semanticTests/libraries/mapping_returns_in_library.sol` | `mappingReturnsInLibrary` |
| `semanticTests/libraries/mapping_returns_in_library_named.sol` | `mappingReturnsInLibraryNamed` |
| `semanticTests/libraries/using_for_storage_structs.sol` | `usingForStorageStructs` |
| `semanticTests/using/free_function_braces.sol` | `freeFunctionBraces` |
| `semanticTests/using/free_function_multi.sol` | `freeFunctionMulti` |
| `semanticTests/using/free_functions_individual.sol` | `freeFunctionsIndividual` |
| `semanticTests/using/calldata_memory_copy.sol` | `usingSumMemoryCopy` |
| `semanticTests/using/library_functions_inside_contract.sol` | `libraryFunctionInsideContract` |
| `smtCheckerTests/file_level/free_namesake_contract_function.sol` | `freeNamesakeContractFunction` |
| `semanticTests/functionTypes/ternary_contract_library_internal_function.sol` | `ternaryLibraryInternal` |
| `smtCheckerTests/functions/functions_attached_1.sol` | `functionsAttached` |
| `smtCheckerTests/functions/library_after_contract.sol` | `libraryAfterContract` |
| `smtCheckerTests/functions/library_constant.sol` | `libraryConstant` |
| `semanticTests/functionCall/inheritance/call_base_base.sol` | `callBaseBase` |
| `semanticTests/functionCall/external_public_override.sol` | `externalPublicOverride` |
| `smtCheckerTests/functions/virtual_function_called_by_constructor.sol` | `virtualFunctionCalledByConstructor` |

### `SolcSmtOperators.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `smtCheckerTests/operators/assignment_chain_tuple_contract_2.sol` | `assignmentChainContractMember` |
| `smtCheckerTests/operators/assignment_contract_member_variable.sol` | `assignmentContractMemberVariable` |
| `smtCheckerTests/operators/assignment_contract_member_variable_array.sol` | `assignmentContractMemberArray` |
| `smtCheckerTests/operators/assignment_contract_member_variable_array_3.sol` | `assignmentContractMemberArrayAlias` |
| `smtCheckerTests/operators/bitwise_and_int.sol` | `bitwiseAndInt` |
| `smtCheckerTests/operators/bitwise_and_rational.sol` | `bitwiseAndRational` |
| `smtCheckerTests/operators/bitwise_and_uint.sol` | `bitwiseAndUint` |
| `smtCheckerTests/operators/bitwise_rational_1.sol` | `bitwiseRational1` |
| `smtCheckerTests/operators/bitwise_xor_int.sol` | `bitwiseXorInt` |
| `smtCheckerTests/operators/bitwise_xor_uint.sol` | `bitwiseXorUint` |
| `smtCheckerTests/operators/compound_shl_1.sol` | `compoundShiftLeftPositive` |
| `smtCheckerTests/operators/conditional_assignment_4.sol` | `conditionalAssignmentCallInBranch` |
| `smtCheckerTests/operators/conditional_assignment_function_2.sol` | `conditionalAssignmentFunctions` |
| `smtCheckerTests/operators/delete_function.sol` | `deleteInFunction` |
| `smtCheckerTests/operators/delete_struct.sol` | `deleteMemoryStruct` |
| `smtCheckerTests/operators/index_access_side_effect.sol` | `indexAccessSideEffect` |
| `smtCheckerTests/operators/integer_new.sol` | `newEmptyArray`, `newArrayZeroed`, `newArrayOutOfBoundsWriteReverts`, `newArraySymbolicSize` |
| `smtCheckerTests/operators/mod_n_uint16.sol` | `modUint16Bounded` |
| `smtCheckerTests/operators/shifts/compound_shift_left.sol` | `compoundShiftLeft` |
| `smtCheckerTests/operators/shifts/compound_shift_right.sol` | `compoundShiftRight` |
| `smtCheckerTests/operators/shifts/shift_cex.sol` | `shiftByZeroLeft`, `shiftByZeroRight` |
| `smtCheckerTests/operators/shifts/shift_left.sol` | `shiftLeft` |
| `smtCheckerTests/operators/shifts/shift_left_uint32.sol` | `shiftLeftUint32` |
| `smtCheckerTests/operators/shifts/shift_left_uint8.sol` | `shiftLeftUint8` |
| `smtCheckerTests/operators/shifts/shift_overflow.sol` | `shiftOverflowInRange` |
| `smtCheckerTests/operators/shifts/shift_right.sol` | `shiftRight` |
| `smtCheckerTests/operators/shifts/shift_right_negative_literal.sol` | `shiftRightNegativeLiteral` |
| `smtCheckerTests/operators/shifts/shift_right_negative_lvalue.sol` | `shiftRightNegativeLvalue` |
| `smtCheckerTests/operators/shifts/shift_right_negative_lvalue_int16.sol` | `shiftRightNegativeLvalueInt16` |
| `smtCheckerTests/operators/shifts/shift_right_negative_lvalue_int32.sol` | `shiftRightNegativeLvalueInt32` |
| `smtCheckerTests/operators/shifts/shift_right_negative_lvalue_int8.sol` | `shiftRightNegativeLvalueInt8` |
| `smtCheckerTests/operators/shifts/shift_right_uint32.sol` | `shiftRightUint32` |
| `smtCheckerTests/operators/shifts/shift_right_uint8.sol` | `shiftRightUint8` |
| `smtCheckerTests/operators/ternary_operator_nested_4.sol` | `ternaryNestedSideEffects` |
| `smtCheckerTests/operators/ternary_operator_with_functions.sol` | `ternaryWithVoidFunctions` |

### `SolcStructsStorage.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/accessor/accessor_for_const_state_variable.sol` | `constantTicketPrice` |
| `semanticTests/accessor/accessor_for_state_variable.sol` | `initializedTicketPrice` |
| `semanticTests/storage/delete_overlapping_transient_after_inherited_storage_same_value_type.sol` | `transientDeleteAfterInheritedDelete` |
| `semanticTests/storage/delete_overlapping_transient_before_inherited_storage_same_value_type.sol` | `transientDeleteBeforeInheritedDelete` |
| `semanticTests/storage/delete_overlapping_transient_after_storage_delete_same_value_type.sol` | `transientDeleteAfterStorageDelete` |
| `semanticTests/storage/delete_overlapping_transient_before_storage_delete_same_value_type.sol` | `transientDeleteBeforeStorageDelete` |
| `semanticTests/storage/delete_overlapping_transient_after_storage_mapping_delete_same_value_type.sol` | `transientDeleteAfterMappingDelete` |
| `semanticTests/storage/delete_overlapping_transient_before_storage_mapping_delete_same_value_type.sol` | `transientDeleteBeforeMappingDelete` |
| `semanticTests/storage/mapping_state.sol` | `ballotVoting` |
| `semanticTests/storage/packed_storage_structs_enum.sol` | `packedEnumStructFields` |
| `semanticTests/storage/packed_storage_structs_uint.sol` | `packedUintStructFields` |
| `semanticTests/storage/simple_accessor.sol` | `constructorSetAccessor` |
| `semanticTests/storage/state_smoke_test.sol` | `stateSmokeSequence` |
| `semanticTests/storage/struct_accessor.sol` | `structInMappingAccessor` |
| `semanticTests/structs/using_for_function_on_struct.sol` | `libraryFunctionOnStruct` |
| `semanticTests/types/array_mapping_abstract_constructor_param.sol` | `mappingArrayConstructorParam` |
| `semanticTests/types/assign_calldata_value_type.sol` | `assignValueParameter` |
| `semanticTests/types/mapping/user_defined_types_mapping_storage.sol` | `userDefinedTypesMappingStorage` |
| `semanticTests/types/mapping_abstract_constructor_param.sol` | `mappingConstructorParam` |
| `semanticTests/types/mapping_enum_key_library_v2.sol` | `enumKeyMappingThroughLibrary` |
| `semanticTests/types/struct_mapping_abstract_constructor_param.sol` | `structMappingConstructorParam` |
| `semanticTests/variables/delete_transient_state_variable.sol` | `deleteTransientVariable` |
| `semanticTests/variables/transient_state_variable_slots_and_offsets.sol` | `transientSlotsAndOffsets` |
| `semanticTests/variables/transient_state_variable_tuple_assignment.sol` | `transientTupleAssignment` |
| `semanticTests/structs/copy_recursive_struct_between_disjoint_roots.sol` | `recursiveCopyBetweenDisjointRoots` |
| `semanticTests/structs/copy_recursive_struct_in_non_recursive_wrapper.sol` | `recursiveCopyInNonRecursiveWrapper` |
| `semanticTests/structs/copy_recursive_struct_memory_source_contains_target.sol` | `recursiveMemorySourceContainsTarget` |
| `semanticTests/structs/copy_recursive_struct_memory_to_memory.sol` | `recursiveMemoryToMemory` |
| `semanticTests/structs/copy_recursive_struct_overlap_mutual_recursion_static_pair.sol` | `recursiveCopyStaticPairToArray` |
| `semanticTests/structs/copy_recursive_struct_overlap_partial_assignment.sol` | `recursiveCopyPairIntoTriple` |
| `semanticTests/structs/copy_recursive_struct_overlap_push_self_element.sol` | `recursiveCopyPushSelfElement` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_initializer.sol` | `recursiveCopyFromInitializer` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_element.sol` | `recursiveCopyChildIntoArrayElement` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_first.sol` | `recursiveCopyChildIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_last_deep.sol` | `recursiveCopyGrandchildIntoRootMemberLast` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_last_wide.sol` | `recursiveCopyWideChildIntoRootMemberLast` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_middle.sol` | `recursiveCopyChildIntoRootMemberMiddle` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_to_array.sol` | `recursiveCopyChildArrayIntoRootArray` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_to_array_deep.sol` | `recursiveCopyGrandchildArrayIntoRootArray` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_cycle_through_fixed_array.sol` | `recursiveCopyThroughFixedArrayIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_deep.sol` | `recursiveCopyGrandchildIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_in_non_recursive_wrapper.sol` | `recursiveCopyChildIntoWrapperNode` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_in_tuple.sol` | `recursiveCopyChildIntoRootInTuple` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_multi_array.sol` | `recursiveCopyChildWithTwoArraysIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_mutual_recursion.sol` | `recursiveCopyMutualChildIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_nested.sol` | `recursiveCopyGrandchildIntoChild` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_nonempty_source_array.sol` | `recursiveCopyChildWithChildrenIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_scalar_between_arrays.sol` | `recursiveCopyChildScalarBetweenArrays` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_third_child.sol` | `recursiveCopyThirdChildIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_via_storage_pointer.sol` | `recursiveCopyChildViaPointerIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_with_dynamic_array_member.sol` | `recursiveCopyChildWithValuesIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_with_fixed_array_member.sol` | `recursiveCopyChildWithFixedArrayIntoRoot` |
| `semanticTests/structs/copy_recursive_struct_self_copy.sol` | `recursiveSelfCopy` |
| `semanticTests/structs/copy_recursive_struct_static_to_dynamic_array.sol` | `recursiveStaticToDynamicArray` |
| `semanticTests/structs/copy_recursive_struct_static_to_static_array.sol` | `recursiveStaticToStaticArray` |
| `semanticTests/structs/copy_recursive_struct_through_noncyclic_member.sol` | `recursiveCopyThroughNoncyclicMember` |
| `semanticTests/structs/copy_recursive_struct_with_unrelated_recursive_member.sol` | `recursiveCopyWithUnrelatedRecursiveMember` |
| `semanticTests/storage/packed_storage_overflow.sol` | `packedStorageOverflow` |
| `semanticTests/structs/conversion/recursive_storage_memory_complex.sol` | `recursiveStorageToMemoryComplex` |

### `SolcConstructorsDeploy.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/constructor/state_variable_initialization.sol` | `constructor` |
| `semanticTests/immutable/assign_at_declaration.sol` | `constructor` |
| `semanticTests/immutable/increment_decrement.sol` | `constructor` |
| `semanticTests/immutable/delete.sol` | `constructor` |
| `semanticTests/constants/simple_constant_variables_test.sol` | `constructor` |
| `semanticTests/constants/constant_variables.sol` | `constructor` |
| `smtCheckerTests/deployment/deploy_trusted_keep_storage_constraints.sol` | `constructor` |
| `semanticTests/inheritance/constructor_with_params.sol` | `constructor` |

### `SolcLibrariesExternal.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/libraries/stub.sol` | `stubExternal` |
| `semanticTests/libraries/library_call.sol` | `libraryCallKeepsSender` |
| `semanticTests/libraries/payable_function_calls_library.sol` | `payableCallsLibrary` |
| `semanticTests/libraries/using_for_function_on_int.sol` | `usingForPublicOnInt` |
| `semanticTests/libraries/library_function_named_parameters.sol` | `libraryNamedParametersExternal` |
| `semanticTests/using/library_functions_inside_contract.sol` | `libraryFunctionsInsideContractExternal` |
| `semanticTests/libraries/external_call_with_storage_array_parameter.sol` | `externalCallStorageArray` |
| `semanticTests/libraries/external_call_with_storage_mapping_parameter.sol` | `externalCallStorageMapping` |
| `semanticTests/libraries/using_library_mappings_public.sol` | `usingLibraryMappingsPublic` |
| `semanticTests/libraries/using_library_mappings_return.sol` | `usingLibraryMappingsReturn` |
| `semanticTests/functionCall/calldata_argument_internal_library_dynamic_struct_v2.sol` | `libraryDynamicStructArgument` |

### `SolcStructsRecursiveCopy.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `semanticTests/structs/copy_recursive_struct_overlap_push_self_parent.sol` | `recursiveCopyPushSelfParentReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_array_to_array_via_storage_pointer.sol` | `recursiveCopyArrayIntoOwnElementReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_cycle_through_fixed_array.sol` | `recursiveCopyCycleThroughFixedArrayReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_deep.sol` | `recursiveCopyIntoGrandchildReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_in_tuple.sol` | `recursiveCopyIntoChildInTupleReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_mutual_recursion.sol` | `recursiveCopyMutualIntoOwnChildReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_arithmetic_index.sol` | `recursiveCopyArithmeticIndexReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_conditional_index.sol` | `recursiveCopyConditionalIndexReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_function_call_index.sol` | `recursiveCopyFunctionCallIndexReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_literal_index_mismatch.sol` | `recursiveCopyLiteralIndexReverts` |
| `semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_storage_pointer.sol` | `recursiveCopyIntoChildViaPointerReverts` |

### `SolcSmtAliasing.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `smtCheckerTests/types/array_aliasing_storage_1.sol` | `aliasingStorage1` |
| `smtCheckerTests/types/array_aliasing_storage_4.sol` | `aliasingStorage4` |
| `smtCheckerTests/types/array_aliasing_storage_5.sol` | `aliasingStorage5` |

### `SolcSmtNatspec.sol`

| Upstream (`test/libsolidity/`) | Functions |
|---|---|
| `smtCheckerTests/natspec/safe_assert_false_positive_pure.sol` | `safeAssertFalsePositivePure` |

## Compiler-specific storage-tail examples

`StorageDangling.sol` contains four local probes that write through aliases after their
array elements have been popped. Solidity defines these executions as undefined. They close
under the compiler-style model: empty push changes only length, deletion clears the old valid
range, and copying preserves destination data beyond both lengths. This does not establish a
portable Solidity guarantee. No clean-tail invariant is assumed.

## Provenance of `open/`

### `open/SolcLoops.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `binomialFaithfulRowsSmall` | `semanticTests/array/memory_arrays_of_various_sizes.sol` | new uint256[][](n + 1) with a non-simple length is stuck on the program text |
| `binomialRowsNine` | `semanticTests/array/memory_arrays_of_various_sizes.sol` | nested memory rows: does not close within the default budget, nor with -m 1000000 |
| `multiArrayFillByPushLoops` | `semanticTests/array/dynamic_multi_array_cleanup.sol` | nested push loops exceed the suite budget of 50000 steps / 30 s |
| `pushNoArgs2dLoop` | `semanticTests/array/push/push_no_args_2d.sol` | unrolling 43 pushes exceeds the suite budget of 50000 steps / 30 s |

### `open/SolcFunctionCalls.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `functionsRecursiveUnbounded` | `smtCheckerTests/functions/functions_recursive.sol` | a uint state variable is not known to be non-negative, and the recursion unfolds without end |
| `ternaryContractInternalQualified` | `semanticTests/functionTypes/ternary_contract_internal_function.sol` | an internal call qualified by the contract name, `C.f()`, is not executed by any rule |
| `ternaryContractPublicQualified` | `semanticTests/functionTypes/ternary_contract_public_function.sol` | an internal call qualified by the contract name, `C.f()`, is not executed by any rule |

### `open/SolcConstructors.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `immutableUninitialized` | `semanticTests/immutable/uninitialized.sol` | an immutable is plain storage, so outside the constructor a never-assigned one is unconstrained instead of zero |
| `msgValueZero` | `semanticTests/state/msg_value.sol` | a non-payable function does not assume msg.value == 0 |
| `multipleInitializationsAssignExpr` | `semanticTests/immutable/multiple_initializations.sol` | no rule for a compound assignment used as an expression |
| `mappingLocalCompoundAssignment` | `semanticTests/variables/mapping_local_compound_assignment.sol` | a parenthesized assignment as index base, (m = m2)[2] = 21, gets stuck |
| `constantExpChecked` | `semanticTests/constants/constant_exponentiation_checked_unchecked.sol` | design-limitation: unbounded integers, the checked uint8 constant 16 ** 2 = 256 does not revert |
| `constantExpUnchecked` | `semanticTests/constants/constant_exponentiation_checked_unchecked.sol` | design-limitation: unbounded integers, the uint8 constant 16 ** 2 read in unchecked does not wrap to 0 |
| `constantPublicUnchecked` | `semanticTests/constants/constant_public_getter_checked_unchecked.sol` | design-limitation: unbounded integers, the uint8 constant 200 + 200 read in unchecked does not wrap to 0x90 |
| `constantReadChecked` | `semanticTests/constants/constant_read_checked_then_unchecked.sol` | design-limitation: unbounded integers, the checked uint8 constant 200 + 200 does not revert |
| `constantReadUnchecked` | `semanticTests/constants/constant_read_checked_then_unchecked.sol` | design-limitation: unbounded integers, the uint8 constant 200 + 200 read in unchecked does not wrap to 0x90 |
| `constantReferencingUnchecked` | `semanticTests/constants/constant_referencing_constant_checked_unchecked.sol` | design-limitation: unbounded integers, the uint8 constant 200 + 200 read through another constant in unchecked does not wrap to 0x90 |
| `constantReferencingChecked` | `semanticTests/constants/constant_referencing_constant_checked_unchecked.sol` | design-limitation: unbounded integers, the checked uint8 constant 200 + 200 does not revert |
| `constantUnaryMinusChecked` | `semanticTests/constants/constant_unary_minus_checked_unchecked.sol` | design-limitation: unbounded integers, the checked int8 constant -(-128) does not revert |
| `constantUnaryMinusUnchecked` | `semanticTests/constants/constant_unary_minus_checked_unchecked.sol` | design-limitation: unbounded integers, the int8 constant -(-128) read in unchecked does not wrap to -128 |

### `open/SolcPayments.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `msgSenderRange` | `smtCheckerTests/special/msg_sender_range.sol` | msgSender is an unbounded int with no range assumption, so msg.sender >= 0 is not provable |
| `msgValueArith` | `smtCheckerTests/special/msg_value_1.sol` | msgValue >= 0 is not assumed by a .sol obligation, so (5 + v + v) - (4 + v) > 0 is not provable |
| `msgValueRange` | `smtCheckerTests/special/range_check.sol` | msgValue >= 0 is not assumed by a .sol obligation |
| `msgValueNonPayable` | `smtCheckerTests/special/msg_value_3.sol` | a non-payable function's obligation does not assume msg.value == 0 |
| `nonPayableRequireHolds` | `smtCheckerTests/functions/payable_1.sol` | a non-payable function's obligation does not assume msg.value == 0, so the require may revert |
| `tryCatchExactReturn` | `semanticTests/tryCatch/simple_notuple.sol` | the callee of a try is never executed, so its return value 13 is unconstrained |
| `trySuccessRunsCallee` | `smtCheckerTests/try_catch/try_2.sol` | the callee of a try is never executed, so its write x = 42 is not seen on success |
| `trySuccessSeesCalleeWrite` | `smtCheckerTests/try_catch/try_2.sol` | under noCallback a successful try keeps the caller's storage, so the callee's write ix = 42 is not seen (with assert(r == 0) instead, the proof closes: docs/bugs.md) |
| `tryMultipleCatchClausesSuccess` | `smtCheckerTests/try_catch/try_multiple_catch_clauses.sol` | the callee of a try is never executed, so its write x = 42 is not seen on success |
| `tryNestedGetter` | `smtCheckerTests/try_catch/try_nested_1.sol` | the callee of a try is never executed, so the getter's result is not linked to ix |
| `tryArgumentSideEffect` | `smtCheckerTests/try_catch/try_3.sol` | no rule captures a try call argument with a side effect, so symbolic execution stops at the try |
| `callWithoutCodeReverts` | `semanticTests/revertStrings/called_contract_has_code.sol` | an external call outside try has no rule, so symbolic execution stops at it |
| `callRunsReceive` | `semanticTests/receive/empty_calldata_calls_receive.sol` | under noCallback a call keeps the caller's storage, so the receive increment is not seen |
| `callSeesReceiveWrite` | `semanticTests/receive/empty_calldata_calls_receive.sol` | under noCallback a call keeps the caller's storage, so the write of receive, run by the empty-calldata call to the contract itself, is not seen (with assert(r == 0) instead, the proof closes: docs/bugs.md) |
| `transferUnfundedReverts` | `smtCheckerTests/blockchain_state/transfer_3.sol` | design-limitation: the contract's own balance is not tracked, so a transfer from a contract holding nothing is not known to revert |
| `externalMutexKeepsX` | `smtCheckerTests/external_calls/mutex.sol` | an external call outside try has no rule, so symbolic execution stops at it |
| `externalSafeBound` | `smtCheckerTests/external_calls/external_safe.sol` | an external call outside try has no rule, so symbolic execution stops at it |
| `externalKnownCodeOwner` | `smtCheckerTests/external_calls/external_hash_known_code_state.sol` | an external call outside try has no rule, so symbolic execution stops at it |
| `externalReentrancyKeepsX` | `smtCheckerTests/external_calls/external_reentrancy_3.sol` | an external call outside try has no rule, so symbolic execution stops at it |

### `open/SolcSmtControlFlow.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `msgValueZeroWhenNonPayable` | `smtCheckerTests/special/msg_value_4.sol` | a non-payable function does not fix msg.value to 0 |
| `msgValueNonNegative` | `smtCheckerTests/special/range_check.sol` | msg.value is not known to be non-negative |

### `open/SolcArithmetic.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `uncheckedCalledByCheckedWraps` | `semanticTests/arithmetics/unchecked_called_by_checked.sol` | design-limitation: unbounded integers, uint16 0xffff + 0x100 does not wrap to 0xff |
| `checkedCalledByUncheckedWraps` | `semanticTests/arithmetics/checked_called_by_unchecked.sol` | design-limitation: unbounded integers, the unchecked uint16 sum 0x10000 does not wrap to 0 |
| `blockInsideUnchecked` | `semanticTests/arithmetics/block_inside_unchecked.sol` | design-limitation: unbounded integers, 2**256 - 1 + 1 does not wrap to 0 |
| `uncheckedIncrementWraps` | `smtCheckerTests/unchecked/inc_dec.sol` | design-limitation: unbounded integers, ++x on 2**256 - 1 does not wrap to 0 |
| `uncheckedUint8SubWraps` | `smtCheckerTests/overflow/underflow_sub.sol` | design-limitation: unbounded integers, uint8 0 - 1 does not wrap to 255 |
| `uncheckedInt8SumWraps` | `smtCheckerTests/overflow/overflow_sum_signed.sol` | design-limitation: unbounded integers, int8 127 + 1 does not wrap to -128 |
| `uncheckedInt8MulWraps` | `smtCheckerTests/overflow/overflow_mul_signed.sol` | design-limitation: unbounded integers, int8 100 * 2 does not wrap to -56 |
| `checkedAdd16OverflowReverts` | `semanticTests/arithmetics/checked_add_v2.sol` | design-limitation: unbounded integers, the checked uint16 sum 65535 + 1 does not revert |
| `uint8MulOverflowReverts` | `smtCheckerTests/overflow/overflow_mul.sol` | design-limitation: unbounded integers, the checked uint8 product 100 * 3 does not revert |
| `uint8SumWrapsThenReverts` | `smtCheckerTests/overflow/overflow_sum.sol` | design-limitation: unbounded integers, the unchecked uint8 sum 255 + 1 does not wrap to 0 |
| `uncheckedInt8SubWraps` | `smtCheckerTests/overflow/underflow_sub_signed.sol` | design-limitation: unbounded integers, the unchecked int8 difference -2 - 127 does not wrap to 127 |
| `uncheckedNegationOfMinimum` | `smtCheckerTests/unchecked/flipping_sign_tests.sol` | design-limitation: unbounded integers, the unchecked negation of -2**255 does not wrap to itself |
| `shiftCleanupTruncates` | `semanticTests/operators/shifts/shift_cleanup.sol` | design-limitation: unbounded integers, the unchecked uint16 0xffff + 32 does not wrap and the shifts do not truncate |
| `shiftLeftAssignPastWidth` | `semanticTests/operators/shifts/shift_left_assignment.sol` | design-limitation: unbounded integers, 0x4266 << 0x100 is not truncated to 0 |
| `shiftLeftInt8ByUint8` | `semanticTests/operators/shifts/shift_left_larger_type.sol` | design-limitation: unbounded integers, int8 1 << 254 is not truncated to 0 |
| `shiftLeftUint32PastWidth` | `semanticTests/operators/shifts/shift_left_uint32.sol` | design-limitation: unbounded integers, uint32 0x4266 << 0x20 is not truncated to 0 |
| `shiftLeftUint8PastWidth` | `semanticTests/operators/shifts/shift_left_uint8.sol` | design-limitation: unbounded integers, uint8 0x66 << 8 is not truncated to 0 |
| `shiftLeftUint8Truncates` | `semanticTests/operators/shifts/shift_overflow.sol` | design-limitation: unbounded integers, uint8 255 << 1 is not truncated to 254 |
| `shiftLeftInt8Wraps` | `semanticTests/operators/shifts/shift_overflow.sol` | design-limitation: unbounded integers, int8 1 << 7 does not wrap to -128 |
| `shiftLeftByMaxAmount` | `semanticTests/operators/shifts/shift_underflow_negative_rvalue.sol` | step limit: the shift amount 2**256 - 1 is expanded as a power of two |
| `shiftRightByMaxAmount` | `semanticTests/operators/shifts/shift_underflow_negative_rvalue.sol` | step limit: the shift amount 2**256 - 1 is expanded as a power of two |
| `tupleFromTernaryStatement` | `semanticTests/expressions/tuple_from_ternary_expression.sol` | no rule executes a tuple expression statement, ((flag = true) ? (1, 2, 3) : (3, 2, 1)) is stuck at [1, 2, 3] |

### `open/SolcArrayMembers.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `copyIncludingArray` | `semanticTests/array/copying/array_copy_including_array.sol` | no rule executes bitwise |; the empty pushes also leave small[2][2][0] unconstrained (closing twin: copyIncludingArrayCleared) |
| `memoryArrayTooLarge` | `semanticTests/array/create_memory_array_too_large.sol` | memory allocation has no size limit in the calculus, so the Panic(0x41) of an oversized new uint256[](2**251) is not derived |
| `nestedElementCalldataToStorageFaithful` | `semanticTests/array/copying/nested_array_element_calldata_to_storage.sol` | no rule executes a storage array assigned from a memory array element (elemA = x[0]) (closing twin: nestedElementCalldataToStorage) |
| `nestedElementMemoryToStorageFaithful` | `semanticTests/array/copying/nested_array_element_memory_to_storage.sol` | no rule executes a storage array assigned from a memory array element (elemMemA1 = x[0]) (closing twin: nestedElementMemoryToStorage) |
| `nestedDynElementCalldataToStorageFaithful` | `semanticTests/array/copying/nested_dynamic_array_element_calldata_to_storage.sol` | no rule executes a storage array assigned from a memory array element (dynElemA = x[1]) (closing twin: nestedDynElementCalldataToStorage) |
| `elementsNestedStructsMemoryToStorageFaithful` | `semanticTests/array/copying/elements_of_nested_array_of_structs_memory_to_storage.sol` | no rule executes a storage array assigned from a memory array element (elemS3[0] = a[1]) (closing twin: elementsNestedStructsMemoryToStorage) |
| `memoryDynamicIndexWriteFaithful` | `semanticTests/array/indexAccess/memory_arrays_dynamic_index_access_write.sol` | no rule executes an index on a call result (setDyn(idxData)[1]) (closing twin: memoryDynamicIndexWrite) |

### `open/SolcControlFlow.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `conditionalExpressionTuples` | `semanticTests/expressions/conditional_expression_tuples.sol` | missing-rule: a `return` of a conditional whose branches are tuples is refused as a |
| `negatingMinIntWraps` | `semanticTests/various/flipping_sign_tests.sol` | design-limitation: unbounded integers, unchecked -(-2**255) does not wrap to -2**255 |
| `explicitCastLocalAssignment` | `semanticTests/viaYul/conversion/explicit_cast_local_assignment.sol` | design-limitation: unbounded integers, uint8(0x12345678) does not truncate to 0x78 |
| `checkedAddOverflowReverts` | `semanticTests/viaYul/detect_add_overflow.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `checkedSignedAddOverflowReverts` | `semanticTests/viaYul/detect_add_overflow_signed.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `checkedSignedDivisionOverflowReverts` | `semanticTests/viaYul/detect_div_overflow.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `checkedMulOverflowReverts` | `semanticTests/viaYul/detect_mul_overflow.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `checkedSignedMulOverflowReverts` | `semanticTests/viaYul/detect_mul_overflow_signed.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `checkedSubUnderflowReverts` | `semanticTests/viaYul/detect_sub_overflow.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `checkedSignedSubOverflowReverts` | `semanticTests/viaYul/detect_sub_overflow_signed.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `expLiteralBaseOverflowReverts` | `semanticTests/viaYul/exp_literals.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `expSignedSmallOverflowReverts` | `semanticTests/viaYul/exp_neg_overflow.sol` | design-limitation: unbounded integers, checked overflow does not revert |
| `expUnsignedSmallOverflowReverts` | `semanticTests/viaYul/exp_overflow.sol` | design-limitation: unbounded integers, checked overflow does not revert |

### `open/SolcHigherLevel.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `constructor` | `semanticTests/various/inline_member_init_inheritence.sol`, `semanticTests/inheritance/constructor_with_params_diamond_inheritance.sol`, `semanticTests/inheritance/constructor_with_params_inheritance.sol`, `semanticTests/inheritance/constructor_with_params_inheritance_2.sol`, `semanticTests/modifiers/function_modifier_for_constructor.sol`, `semanticTests/modifiers/function_modifier_calling_functions_in_creation_context.sol` | inheritance: a derived constructor runs neither base initializers nor base constructors, and the base-constructor calls in its header are stuck |
| `creationF3` | `semanticTests/modifiers/function_modifier_calling_functions_in_creation_context.sol` | no rule for the compound assignment |= |
| `creationF4` | `semanticTests/modifiers/function_modifier_calling_functions_in_creation_context.sol` | no rule for the compound assignment |= |
| `explicitBaseClass` | `semanticTests/inheritance/explicit_base_class.sol` | a base-qualified call BaseBase.g() is lowered to address.g() and has no rule |
| `inheritedFunction` | `semanticTests/inheritance/inherited_function.sol` | a base-qualified call A.f() is lowered to address.f() and has no rule |
| `inheritedNamedBaseOrdered` | `semanticTests/inheritance/inherited_function_named_parameters.sol` | a base-qualified call A.f(...) is lowered to address.f(...) and has no rule |
| `overriddenFunctionStaticCallParent` | `smtCheckerTests/inheritance/overridden_function_static_call_parent.sol` | a base-qualified call BaseBase.init(c, d) is lowered to address.init(c, d) and has no rule |

### `open/SolcStructsMappings.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `structFromCalldataToStaticArrayInMapping` | `semanticTests/types/mapping/copy_struct_to_array_stored_in_mapping.sol` | unsupported: a public function's struct parameter (S8 calldata) has no .key sort, so no obligation is generated |
| `structFromCalldataToDynamicArrayInMapping` | `semanticTests/types/mapping/copy_struct_to_array_stored_in_mapping.sol` | unsupported: a public function's struct parameter (S8 calldata) has no .key sort, so no obligation is generated |
| `sneakyPush` | — | unsupported: a public function's struct parameter (S8 calldata) has no .key sort, so no obligation is generated |
| `libraryFunctionOnStructFaithful` | `semanticTests/structs/using_for_function_on_struct.sol` | a compound assignment used as an expression (`return self.a *= factor;`) has no rule; the closing twin `libraryFunctionOnStruct` splits it |
| `packedStorageSigned` | `semanticTests/storage/packed_storage_signed.sol` | a compound assignment used as an expression (`return self.a *= factor;`) has no rule; the closing twin `libraryFunctionOnStruct` splits it |
| `packingUnpackingTypes` | `semanticTests/types/packing_unpacking_types.sol` | sign-changing conversions are the identity (`uint8(int8(-2))` stays -2, docs/limitations.md) and the unchecked `int8` product does not wrap |

### `open/SolcTypes.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `constructingEnumsFromInts` | `semanticTests/enums/constructing_enums_from_ints.sol` | no rule executes an integer-to-enum conversion E(x); the proof stops on it |
| `enumExplicitConversionInRange` | `semanticTests/enums/enum_explicit_overflow.sol` | no rule executes an integer-to-enum conversion E(x); the proof stops on it |
| `enumFromUint` | `smtCheckerTests/typecast/enum_from_uint.sol` | no rule executes an integer-to-enum conversion E(x); the proof stops on it |
| `storageValueVarsNonNegative` | `smtCheckerTests/types/storage_value_vars_3.sol` | no rule executes an integer-to-enum conversion E(x); the proof stops on it |
| `castSmallerBoundsRange` | `smtCheckerTests/typecast/cast_smaller_1.sol` | a uint state variable read from storage is not known to be non-negative |
| `castSmallerTruncates` | `smtCheckerTests/typecast/cast_smaller_2.sol` | the narrowing cast uint8(x) is the identity, so y is not bounded by 255 |
| `downcastTruncates` | `smtCheckerTests/typecast/downcast.sol` | the narrowing cast uint16(a) is the identity instead of truncating |
| `sameSizeReinterprets` | `smtCheckerTests/typecast/same_size.sol` | narrowing and sign-changing casts are the identity instead of wrapping |
| `upcastAfterTruncation` | `smtCheckerTests/typecast/upcast.sol` | a same-width signed/unsigned cast is the identity instead of reinterpreting the bits |
| `numberLiteralWraps` | `smtCheckerTests/typecast/number_literal.sol` | int8(int(255)) is the identity instead of wrapping to -1 |
| `typeConversionCleanup` | `semanticTests/types/type_conversion_cleanup.sol` | uint(int(-1)) is the identity instead of wrapping to 2**256-1 |
| `packingSignedTypes` | `semanticTests/types/packing_signed_types.sol` | uint128(x) is the identity instead of truncating to the low 128 bits |
| `nestedTuplesParenthesized` | `semanticTests/types/nested_tuples.sol` | int8(uint8 0xfa) is the identity instead of reinterpreting to -6 |
| `ternaryLiteralOverflow` | `semanticTests/literals/ternary_operator_with_literal_types_overflow.sol` | design-limitation: unbounded integers, the uint8 addition 63 + 255 does not revert with Panic(0x11), so assert(false) is reached |
| `udvtConversionWraps` | `semanticTests/userDefinedValueType/conversion.sol` | the narrowing casts uint8(x), int8(int(x)) and int8(uint8) are the identity instead of wrapping |
| `typeSimpleRange` | `smtCheckerTests/types/type_simple_range.sol` | the narrowing casts uint8(x), int8(int(x)) and int8(uint8) are the identity instead of wrapping |
| `transientStartsZero` | `smtCheckerTests/unsupported/transient_storage_state_variable.sol` | a uint parameter is not known to be below 2**256, so v <= type(uint).max does not close |
| `castLargerKeepsRange` | `smtCheckerTests/typecast/cast_larger_1.sol` | a transient state variable is read like unconstrained storage, not as zero at the start of the transaction |

### `open/SolcLibraries.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `attachedWithParentheses` | `semanticTests/libraries/internal_call_attached_with_parentheses.sol` | a parenthesized attached call `(x.f)()` is not executed by any rule |
| `internalLibraryReturnVarSizeFaithful` | `semanticTests/libraries/internal_library_function_return_var_size.sol` | indexing the result of a call, `x.f()[3]`, is not executed by any rule |
| `ternaryLibraryInternalQualified` | `semanticTests/functionTypes/ternary_contract_library_internal_function.sol` | an internal call qualified by the contract name, `C.g()`, is not executed by any rule |
| `baseBaseOverload` | `semanticTests/functionCall/inheritance/base_base_overload.sol` | a call qualified by a base contract name, `Base.init(c)`, is not executed by any rule |
| `callBaseBaseExplicit` | `semanticTests/functionCall/inheritance/call_base_base_explicit.sol` | a call qualified by a base contract name, `BaseBase.f(n)`, is not executed by any rule |
| `callUnimplementedBase` | `semanticTests/functionCall/inheritance/call_unimplemented_base.sol` | a base function calling an abstract virtual function binds the call to the bodiless declaration, not to the override |

### `open/SolcModifiers.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `libraryModifierLookup` | `semanticTests/modifiers/function_modifier_library_inheritance.sol` | a library function called through using-for, s.libFun(), has no rule; the proof stops on it |
| `smtMultiFunctionsRecursive` | `smtCheckerTests/modifiers/modifier_multi_functions_recursive.sol` | the modifier and gRec call each other without end, so the unfolding never terminates; both asserts hold only vacuously |

### `open/SolcSmtOperators.sol`

| Function | Upstream (`test/libsolidity/`) | Why it stays open |
|---|---|---|
| `conditionalAssignmentExternalCall` | `smtCheckerTests/operators/conditional_assignment_6.sol` | no rule executes the external call `dd.d()` on a contract-typed state variable |
| `bitwiseCombo` | `smtCheckerTests/operators/bitwise_combo.sol` | no rule executes `~` (nor `|`) |
| `bitwiseNotInt` | `smtCheckerTests/operators/bitwise_not_int.sol` | no rule executes `~` |
| `bitwiseNotUint` | `smtCheckerTests/operators/bitwise_not_uint.sol` | no rule executes `~` |
| `bitwiseOperatorsDoNotThrow` | `smtCheckerTests/operators/bitwise_operators_do_not_throw_exceptions.sol` | no rule executes the expression statement `x | y` |
| `bitwiseOrInt` | `smtCheckerTests/operators/bitwise_or_int.sol` | no rule executes `|` |
| `bitwiseOrUint` | `smtCheckerTests/operators/bitwise_or_uint.sol` | no rule executes `|` |
| `bitwiseRational2` | `smtCheckerTests/operators/bitwise_rational_2.sol` | no rule executes `~` and `|` on a variable |
| `compoundBitwiseAndInt` | `smtCheckerTests/operators/compound_bitwise_and_int.sol` | no rule executes `&=` |
| `compoundBitwiseAndUint` | `smtCheckerTests/operators/compound_bitwise_and_uint.sol` | no rule executes `&=` |
| `compoundBitwiseOrInt` | `smtCheckerTests/operators/compound_bitwise_or_int.sol` | no rule executes `|=` |
| `compoundBitwiseOrUint` | `smtCheckerTests/operators/compound_bitwise_or_uint.sol` | no rule executes `|=` |
| `compoundBitwiseXorInt` | `smtCheckerTests/operators/compound_bitwise_xor_int.sol` | no rule executes `^=` |
| `compoundBitwiseXorUint` | `smtCheckerTests/operators/compound_bitwise_xor_uint.sol` | no rule executes `^=` |
| `constantEvaluationUnaryCompound` | `smtCheckerTests/operators/constant_evaluation_unary_operations_compound.sol` | no rule executes `~` |
| `shiftCleanup` | `smtCheckerTests/operators/shifts/shift_cleanup.sol` | design-limitation: unbounded integers, unchecked uint16 0xffff + 32 does not wrap and << 8 does not truncate |
| `shiftLeftTruncates` | `smtCheckerTests/operators/shifts/shift_left.sol` | design-limitation: unbounded integers, 0x4266 << 0x4266 does not truncate to 0 |
| `shiftLeftLargerType` | `smtCheckerTests/operators/shifts/shift_left_larger_type.sol` | design-limitation: unbounded integers, int8 1 << 254 does not truncate to 0 |
| `shiftLeftUint32Truncates` | `smtCheckerTests/operators/shifts/shift_left_uint32.sol` | design-limitation: unbounded integers, uint32 0x4266 << 0x20 does not truncate to 0 |
| `shiftLeftUint8Truncates` | `smtCheckerTests/operators/shifts/shift_left_uint8.sol` | design-limitation: unbounded integers, uint8 0x66 << 8 does not truncate to 0 |
| `shiftOverflowTruncates` | `smtCheckerTests/operators/shifts/shift_overflow.sol` | design-limitation: unbounded integers, uint8/int8 left shifts do not truncate |
| `shiftByMaxRight` | `smtCheckerTests/operators/shifts/shift_underflow_negative_rvalue.sol` | step limit: 1 >> (2**256 - 1) unfolds pow(2, 2**256 - 1) |
| `shiftByMaxLeft` | `smtCheckerTests/operators/shifts/shift_underflow_negative_rvalue.sol` | design-limitation: unbounded integers, 1 << (2**256 - 1) does not truncate to 0 |
| `uint8StateBelow256` | `smtCheckerTests/operators/unary_add_overflows_correctly.sol` | design-limitation: unbounded integers, a uint8 storage read is not bounded by 2**8 |
| `uint8StructFieldBelow256` | `smtCheckerTests/operators/unary_add_overflows_correctly_struct.sol` | design-limitation: unbounded integers, a uint8 struct field read from storage is not bounded by 2**8 |

## Gaps the first port found

Seven examples were red when first written; the port is what found them, and they stay in
the suite as regression tests. Default-value claims that need known tail data stay open under
length-only push.

| Function | Was | Fix |
|---|---|---|
| `SolcArrays.pushedSlotIsZeroed` | A freshly pushed slot stays symbolic | Length-only push intentionally preserves the previous slot; the zero assertion needs a clear-tail precondition and remains open, now in `negative/no-clean-tail/SolcArraysTail.sol` |
| `SolcExpressions.bareIncrementOnLocal` | `i++;` as a statement had rules for storage paths but not for a local | added `local{Pre,Post}{in,de}crement` |
| `SolcExpressions.compoundAssignOnLocal` | `r += e;` existed for storage paths only, and a non-simple RHS had no capture at any location | added `local{Add,Sub,Mul,Div,Mod}Assign` and the location-neutral `*AssignValueRhsCapture` family |
| `SolcArrays.storageArrayAliasWritesThrough` | the array index rules split on `global` vs `complex`, so a `simple`+`local` alias root matched neither | dropped `global` from `storageIndex{Read,Write}Array*_root`, matching their `BindLocalRoot`/`StoreRoot`/`CopySource` siblings |
| `SolcStructs.structArrayElementCopy` | `TermCreationException`: the index-write *save* rules took an unrestricted `SimpleExpression`, so a storage-alias variable matched and `save(…, path)` was ill-sorted | restricted the value to `SimpleExpression[primitive]` so the copy routes to `…CopySource`, and made that rule carry the value sort-free (`find<[StValue]>`) |
| `SolcMappings.arrayElementsToMapping` | same, plus `storageIndexWriteMappingCopySource` hard-coding `find<[Struct]>` | same generic-sort treatment |
| `SolcControlFlow.ternarySelectsFirstMemorySource` | `SolJSONParser.parseConditional` typed every `?:` as `bool`, so a reference-typed ternary was captured into a `bool` temp and got stuck | take the type from the branches, as `SolidityToKeyConverter` already did |

### Cost of `push`/`pop`

`pushThenPopRestoresLength` was what exposed this: writing the cleared slot as a `save` of the
deleted value at that path mentions the storage **twice**, so the term doubled on every `push`
or `pop`. Six operations built a term whose deleted-value markers held 93% of the sequent, and the
proof cost ~89× one operation for only ~9× the rule applications — the extra time was spent
rewriting ever-larger terms, not taking more steps.

`delAt(st, p)` (`structRules.key`) denotes the same storage while mentioning `st` once, so the
term now grows linearly. The reset value is still chosen on read, through the
`delField<[alpha]>` dispatch — struct elements keep their `delNode`, so mapping members survive a
`pop` (`StorageArrays.testDeepPopDoesNotResetMappingMember`).

| Function | ops | Peak term before | after | Time before | after |
|---|---|---|---|---|---|
| `pushEmptyGrowsLength` | 1 | 118 | 88 | 41 ms | 71 ms |
| `lengthTracksPushAndPop` | 2 | 437 | 284 | 277 ms | 239 ms |
| `popThenPushSlotIsZeroed` | 3 | 1031 | 353 | 664 ms | 483 ms |
| `pushThenPopRestoresLength` | 6 | 6183 | **589** | 4081 ms | **1120 ms** |

The one-operation timings are in the noise; the point is the slope. Peak term size at six
operations fell 10×, and the duplicated storage copies are gone entirely.

## Wrong semantics the ports do not catch

The ports cross-check SolKey against upstream, but they are not complete: a wrong rule can
keep every port closed. Found by mutating one rule family, proving every closing `semantics/*.sol`
with `--budget`, and comparing the failures with the functions that are open by design (now in
`negative/no-clean-tail/`).

**Discarded arithmetic expressions as no-ops.** Replacing the six `discard*Expression` rules
(`solidityProgramRules.key`) by `\replacewith(\modality{#mod}{c# #c}\endmodality(post))` drops
an expression statement such as `x / y;` without evaluating it. Solidity evaluates it: operand
side effects happen and a zero divisor panics. Every port still closes, since none has a bare
arithmetic expression statement. Only `taclets/Expressions.sol` catches it:

| Function | Why it opens |
|---|---|
| `arithmeticDiscardKeepsZeroDivisorRevert` | `numerator / denominator;` no longer reverts, so `assert(false)` is reached |
| `arithmeticDiscardKeepsSideEffects` | `ix++ + ix++;` no longer increments `ix` |

**Checked and caught by the ports.** Making `delete` also reset mapping members
(`selectStDelNodeMap` returning `delNode(select<[Struct]>(st, mf))`) opens
`deleteStructKeepsMappingMember`, `deleteStructKeepsNestedMappings`,
`mappingsSurvivePopAndDelete` and `mappingArray2dPopRepush`.

**Not counted.** `taclets/EvaluationOrder.sol` also pins the operand evaluation order (right operand first,
right-hand side before the left-hand index), which no port exercises. Solidity leaves that
order unspecified, so a semantics that differs there is not wrong Solidity, only a different
compiler choice.

**Pop that does not clear a fixed-size element.** Splitting `storagePopSave` so that an
array whose elements are fixed-size arrays only shrinks its length (no `delAt` at the popped
index) keeps every port closed, since no port pops such an array. A bare `push()` of a
reference element is length-only, so the repushed element shows the old data:
`testFixedShapePopPushResetsFixedElement` (`uint[3][] rows`) opens on `rows[n][0] == 0`, which
reads 11. Dropping the clearing for every reference element is caught by
`mappingArray2dPopRepush`. The `fixedArrayElementOnly` path flag this needs was a temporary
two-line change to `PathSVSort`.

**Memory `delete` in place.** Replacing `memoryRootDeleteFreshRebind` by
`{memory := addM(memory, r)}` with `mv = idC(r, nil)`, which resets the object instead of
rebinding `mv`, keeps every port closed: no port reads a second reference after a memory
`delete`. `testMemoryRootDeleteRebindsOnlyLocal` opens on `carolAlias.age == 33`.

Both programs are written up with their wrong rules in the paper
(`Pre-licenciate-paper`, `sections/solc-gaps.tex`). **Not yet mutated:** a storage copy that
shrinks without clearing the old tail (`testShapeCopyDynamicShrinkClearsReusedSlot`,
`testShorterCopyThenEmptyPushClearsTail`). In `taclets/`, a `// import` line marks every
test considered here, the mapping-delete ones included.

## Not ported

Every upstream test that is neither here nor in `open/` is listed in `docs/solc-coverage.md` with
one reason (unsupported construct, compiler-only, test harness, no claim, duplicate, or a solc
warning), and `scripts/solc-coverage.sh` checks that each of the 3000 upstream tests has exactly
one place. The largest groups: `bytes`/`bytesN`/`string` types, inline assembly, `this`, function
types, string literals, imports, events (`unsupported`); SMTChecker files whose only `assert` is
refuted (`no-claim`); `abicoder/`, cleanup and codegen-specific tests (`compiler-only`).

- **Width, cleanup and wrapping**: the calculus uses unbounded integers. The value-preserving
  cases close; the wrapping, truncating and checked-overflow halves are in `open/`.
- **Reverting behaviour as the expectation**: ported as a box function ending in `assert(false)`
  after the reverting statement. A `require` revert, `Panic(0x12)`, `0x31`, `0x32` and an
  exceptional halt close in the closing files and count as a vacuous EVM run; a checked-overflow
  `Panic(0x11)` does not close (unbounded integers), so those ports sit in `open/`.
- **Upstream code with a solc warning or error `SolcWrapperTest` does not tolerate** (for
  example `smtCheckerTests/operators/ternary_operator_with_tuple.sol`, "Statement has no
  effect", and the recursive struct copies from memory to storage that legacy codegen refuses)
  is listed as `solc-warning` or `compiler-only`.

Per-theme counts of closed, open and not-ported tests are in `docs/limitations.md`, section (e).
