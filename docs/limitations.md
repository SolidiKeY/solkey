# Why SolKey's Solidity is incomplete or buggy

What the second solc port (`keyext.solidity.examples/semantics/`, `semantics/open/`), the real-world ports
(`contracts/real-world/`, `contracts/real-world/open/`) and the benchmark (`contracts/benchmark/`) could not prove, and why.
Every claim below was reproduced with `./run-key.sh`, and every disputed fact was run on the EVM
with `./run-key.sh FILE --solc` (solc 0.8.34, in-process Besu). Reproducers and root causes for
the defects are in `docs/bugs.md`; the backlog items are in `docs/taclet-ideas.md`, "Raised by
the second solc port and the real-world ports".

Read "true fact" as: true under Solidity 0.8 semantics and confirmed on the EVM (or, where the
runtime check skips the contract, true by the language definition).

## Headline numbers

| Port | New files | Functions that close | Kept open (`open/`) | EVM |
|---|---|---|---|---|
| solc, second round (11 themes, `semanticTests/` + `smtCheckerTests/`) | 11 + 11 open | 482 | 137 | no closing function fails an `assert` |
| solc, full coverage (all 3000 upstream tests, `docs/solc-coverage.md`) | 10 + 3 open | 985 tests | 84 tests | no closing function fails an `assert` |
| real-world (OpenZeppelin, solmate, Solidity docs, Solidity by Example) | 22 + 3 open | 75 | 6 | no failing `assert` |
| benchmark (published as published) | 6 added | 37/39 obligations | — | compiles, no asserts |

The full-coverage round accounts for every upstream test: 985 ported, 84 open, and 1931 not
ported (unsupported 1176, no-claim 415, compiler-only 246, test-harness 53, duplicate 30,
solc-warning 11), each with its reason in `docs/solc-coverage.md`; before it, 553 tests were
ported, 55 open and 2392 unaccounted for. Its counts are tests, the rows above functions.

Defects found (all in `docs/bugs.md` until fixed): **5 that prove something false** (three
since fixed), 10 crash families
(one of them in the `--solc` harness; all since fixed), 1 stuck-on-program-text gap and 10 true
facts that cannot be proved (five since fixed). Of the 14 porting agents, 6 independently hit the `ClassCastException` on indexing a
parameter, and 10 hit a `NullPointerException` at the same line, `SolJSONParser.java:1079`.

## (c) Genuine bugs

### Proves something false

These close in KeY and fail with `Panic(0x01)` on the EVM. Each is a soundness bug.

| Bug | Minimal reproducer | Where found |
|---|---|---|
| *(fixed)* **Named arguments bind by position.** `parseFunctionCall` ignores the call's `names` | `digits({q: 2, s: 3, p: 1})` with `r = p*100 + q*10 + s` proves `r == 231` (true value 123) | `functionCall/named_args.sol`, `disordered_named_args.sol` |
| *(fixed)* **Nested applications of one modifier share its body locals.** `ModifierInlining` renames only parameters | `modifier m(uint y) { uint c = y; _; x = c; }` on `h() m(2) m(5)` proves `x == 5` (true: 2) | `modifiers/function_modifier_multiple_times_local_vars.sol` |
| *(fixed)* **A virtual call made inside a base-contract function is bound to the base implementation** | base `callsG() { return g(); }`, derived override `g()` returns 2; KeY proves `callsG() == 1` | `virtualFunctions/internal_virtual_function_calls.sol`, `virtual_function_calls.sol` |
| **Elementary type conversions are the identity** (`uint16(x)`, `int8(x)`, `uint(int(-1))`). `SolJSONParser` returns the argument unchanged | `uint32 p = 0x12345678; uint16 q = uint16(p); assert(q == 0x12345678);` closes | 7 `typecast/` and `types/` tests (downcast, same_size, upcast, packing_signed_types, …) |
| **`try` and `call{value}` assume the callee leaves the caller's storage alone** (default `transferSemantics:noCallback`), even when the callee is the contract itself; the gas-stipend argument holds for `transfer` only | `try C(p).setIx() { assert(ix == 0); }` with `p` the contract itself, `setIx` writing 42 | `try_catch/try_2.sol`, `receive/empty_calldata_calls_receive.sol` |

Two more proofs of false facts come from the documented design choice of unbounded integers
(below), not from a defect: an `unchecked` overflow (`a = 2**256-1; unchecked { c = a + 1; }
assert(c > a);`) and a checked overflow at a literal's `uint8` type
(`uint16 r = (t ? 63 : 255) + (f ? 63 : 255);`, which reverts with `Panic(0x11)`).

### Crashes

The ten crash families the ports found are fixed (`docs/taclets-implementation.md`,
"Declarations outside the contract"). A construct the parser still does not support (`this`,
`super`, `block.*`, `tx.*`, events) is refused at load with a `SolidityParseException` naming
it. The third port found one more: a `return` of a conditional with tuple branches
(`return c ? (1, 2) : (3, 4);`) throws in `ReturnLowering` during the proof
(`expressions/conditional_expression_tuples.sol`).

### Proof gets stuck on program text

- *(fixed)* A compound assignment whose right side is a bare storage or memory path
  (`pot += other;`, `m_a *= m_a;`, `x += xs[0];`), a storage read as the mapping key of one
  (`m[r] += 1`), a state variable assigned from a memory element (`x = xs[0];`) and a
  conditional expression statement with assignment branches (`c ? a = v : b = v;`,
  `expressions/conditional_expression_with_return_values.sol`) now have rules.

### True facts that cannot be proved

| Gap | Reproducer (open goal) | Reports |
|---|---|---|
| A variable mentioned only in a loop invariant loses its value (`DropEffectlessElementaries` does not see `LoopSpec` bindings) | `uint i = 7; /// invariant j <= n && i == 7` → `==> i = 7` | 2; `dynamic_arrays_in_storage.sol`, `ArrayRemoveByShifting` |
| *(fixed)* Symbolic `sdiv` bounds were incomplete for negative operands | `require(x < 0 && y > 0); assert(x / y <= 0)` | `div_bounds` gives the quotient's sign and magnitude; `sdiv` reaches it through `sdiv_axiom` |
| *(fixed)* `pow` with a symbolic operand had no rules | `assert(x ** 2 == x * x)`, `1 << n > 0`, `x >> n <= x` | upstream `intPow.key` ported as `intPow.key` |
| *(fixed)* Parameter upper bounds and enum ranges are missing | `function g(uint8 x) { assert(x <= 255); }` | Parameters and spec quantifiers get only lower bounds (`0 <=` for `uintN`/`address`, enum ranges); upper bounds are dropped because overflow is not modelled. Dynamic lengths are bounded; stored values are not (`docs/bugs.md`) |
| `msg.value` carries no range, and `msg.sender` only in specified obligations; the non-payable `msg.value == 0` is assumed only in specified obligations | `function u() payable { assert(msg.value >= 0); }` → `leq(msgValue, -1) ==>` | 3; `msg_value_*`, `range_check.sol`, `payable_1.sol` |
| *(fixed)* Static → dynamic storage array copy loses the length | `uint[9] d1; uint[] d2; d2 = d1; assert(d2.length == 9)` | `array_copy_storage_storage_static_dynamic.sol` |
| *(fixed)* A shorter static array copied into a longer one leaves the tail | `big[30] = 4; big = small; assert(big[30] == 0)` | `array_copy_storage_storage_static_static.sol` |
| *(fixed)* A succedent `\exists` whose body has a nested quantifier is never instantiated (`ex_pull_out*` had no heuristics) | `ensures \exists w; … && (\forall i; … vals[i] <= vals[w])` with witness `k` | voting.rst `Ballot.winnerName` |

## (a) Design limitations of the model

Choices the calculus makes on purpose, each of which makes some Solidity behaviour diverge.

- **Unbounded mathematical integers.** No checked-overflow revert, no `unchecked` wrapping, no
  width. `SolcArithmetic` keeps 7 wrap tests that hold on the EVM and stay open
  (`uint8 0 - 1 == 255`, `int8 127 + 1 == -128`, `int8 100 * 2 == -56`, `++max == 0`, …); the
  reverse direction proves false (above). Ports must `require` both bounds by hand; OZ
  `tryAdd`/`tryMul` and `Nonces`/`Counters` are specified only on their non-wrapping case.
- **Bitwise support is partial.** General integer `&` executes through `binaryAnd`;
  literal operands evaluate exactly, with symbolic zero, identity and parity simplifications.
  Other symbolic masks may remain unresolved. `^` executes as `a + b - 2 * (a & b)` and `|` as
  `a + b - (a & b)`; `&=`, `|=`, `^=` work at every target. `~` stays as program text: for
  `uintN` it needs the operand's width.
  `<<`, `>>`, and local `<<=`/`>>=` now have
  arithmetic taclets. Left shift uses unbounded multiplication, so truncation is
  not modeled; storage/memory compound shifts remain unsupported.

- **No `bytes`, `bytesN`, `string` values.** No `KeYSolidityType` for `bytes32`/`bytes`, string
  literals fail with "Not yet supported literal", `string` parameters get no obligation. With
  them go `keccak256`, `abi.encode*`, `msg.data`, `require(c, "msg")`.
- **Addresses are integers without an environment.** No `this`, no `<address>.balance`, no
  `block.*`/`tx.*`/`gasleft`, and contract-typed parameters get no obligation. Specs use a
  `timeNow` state variable for time.
- **Storage starts arbitrary.** Function obligations start with symbolic storage satisfying the layout invariant,
  including unconstrained data beyond dynamic-array lengths. Empty push changes only the
  length and preserves that data; it does not establish zero values or empty nested arrays.
  A default-value assertion needs an explicit earlier clear/write or a suitable precondition;
  `delete arr.push();` is such a clear: it resets the appended slot (`storagePushDelete`).
  No clean-tail invariant is assumed: the claims that would need one are in
  `keyext.solidity.examples/negative/no-clean-tail/`, true on the EVM and kept open by
  `NoCleanTailExamplesStayOpenTest`. Compiler-specific dangling-reference examples are in
  `semantics/StorageDangling.sol`; Solidity leaves those executions undefined.
  Larger push loops can still exceed the proof budget (`docs/storage.md`).
- **Immutables are storage.** An immutable is read from storage, so outside the constructor
  it is unconstrained. Constants are inlined at their reads.
- **Every internal call is inlined.** Recursion unfolds without end (`functions_recursive.sol`
  with an unpinned counter), large callees are re-executed.
- **A `try` callee is never executed**, only havocked: its return value and its effects on the
  caller (`try_2`, `try_nested_1`, `simple_notuple`) are unknown in the success branch.
- **Inherited public functions get no obligation** of their own; only functions declared in the
  selected contract are proved.
- **Proof cost.** Two true facts close only far beyond the default budget: nested memory arrays
  built in nested loops (`binomial(5,3)` closes in 154 s at `-m 200000`, `binomial(9,5)` did not
  finish in 25 min) and repeated `push` into struct-array members inside a storage struct (13 774
  steps but ~65 s, over the suite's 30 s limit).
- **Runtime cross-check reach.** `SolidityRuntimeCheck` installs runtime bytecode without
  running creation code, so it skips every contract with a constructor or a non-constant
  state-variable initializer; constructor obligations are never EVM-checked. Enum and `bool`
  parameters cannot be pinned, so their functions are skipped.

## (b) Unsupported constructs, ranked

Deduplicated across all reports; counts are the named upstream files and published contracts
each one blocks (lower bounds: whole families are counted once where a report said "all").
The exact per-test counts over the whole upstream suite, from loading each test (`--no-prove`),
are in `docs/solc-coverage.md`: `bytes`/`bytesN`/`string` types 340, inline assembly 185, `this`
94, function types 74, string literals 73, imports and multi-source files 63, events 54,
contract creation 29, `block`/`tx`/`gasleft`/`msg.data` 25, custom errors 23, inline array
literals 21, struct constructors 19, `keccak256`/`abi` 15, `super` 14, user-defined operators 14.

| Rank | Construct | Error | Blocks |
|---|---|---|---|
| 1 | Events, `emit`, custom errors | `Unknown node type EventDefinition` / `ErrorDefinition`, `Statement does not have type EmitStatement` | all of `events/`, `errors/`; 12 published contracts (Coin, ERC20, SimpleAuction, Purchase, SendContract, WithdrawalContract, AccessRestriction, BlindAuction, Ownable, StateMachine, WETH9, modular Token) |
| 2 | `this`, `block.*`, `tx.*`, `<address>.balance` | refused at load ("The built-in this is not supported"); `Unresolved member access` | `blockchain_state/*`, `special/*`, `bmc_coverage/timestamp.sol`; 8 published contracts |
| 3 | String literals (`require`/`revert` messages, string arguments) | `Not yet supported literal` | `revertStrings/*`, `strings/*`; every Solidity by Example and OZ contract (messages dropped); 5 benchmark contracts |
| 4 | Struct constructors `S(..)`, `S({..})` | `Unexpected reference declaration S expected a state variable.` | 17 tests (`simple_struct_allocation`, `struct_named_constructor`, `struct_temporary`, …); Todos, Ballot, BlindAuction |
| 5 | `bytes32`/`bytes`, `keccak256`, `abi.*` | `No KeYSolidityType for bytes32` | `crypto/*`, `abi/*`, `abicoder/*`; Ballot, BlindAuction, Ownable |
| 6 | An assignment or compound assignment used as a value on a complex target (locals, storage roots and simple fields/indices now work): `a[0] = a[1] = 1`, `(m = m2)[2] = 21`, modifier argument `m(r = 2)` | stuck | 10 tests (`functions_storage_var_*`, `compound_add_chain`, `short_circuit_*_touched`, `multiple_initializations`, …) |
| 7 | Function types | `Type FunctionTypeName not covered` | 10 tests (`functionTypes/*`, `*_via_pointer`, `store_function_in_constructor*`, …) |
| 9 | Inline array literals `[uint(1), 2, 3]` | `Not yet supported expression type` | 7 tests; Solidity by Example array contracts (rewritten with `push`) |
| 10 | Contract creation `new D()` | stuck; multi-contract file needs `--contract` | `deployment/*`, `new_operator.sol`, `multi_creation.sol` |
| 11 | Inline assembly | `Statement does not have type InlineAssembly` | `inlineAssembly/*` |
| 12 | Nested or parenthesized tuple targets `(((a, ), )) = …`, `((a, b)) = …` | load error / stuck | 5 tests |
| 13 | Integer → enum conversion `E(x)` | stuck | 4 tests; docs `StateMachine.nextStage` |
| 14 | `super.f()` (`Base.f()` and `C.f()` now bind statically) | refused at load | 9 tests (`super_overload`, `diamond_super_*`, `explicit_base_class`, `inherited_function`, …) |
| 16 | `new T[](e)` with a non-simple length | stuck | 3 tests |
| 17 | External call outside `try` under the diamond (box now works); `try` argument with a side effect; `c.f{value: v}()`; `(bool, bytes memory) = a.call(..)` | stuck / load error | 5 tests; SbE `DenialOfService` attack |
| 18 | Constant (expression) as a fixed array length `uint[LEN]` | `Array length LEN is not supported` | 2 tests |
| 20 | Effect-free expression statements `arr.pop;`, `S[7][];`, tuples (binary, comparison and unary ones now work); a conditional callee `(c ? g : h)(..)` | stuck / load error | 4 tests |
| 21 | Imports; pragma `^0.4` | `Source not found`; compiler version | ERC20 (inlined), Ownable; WETH9 |
| 22 | A constant shift amount above 256 (`a <<= 0x4266`, `x >> (2**256 - 1)`) | `A constant shift amount above 256 is not supported` | upstream `operators/shifts/` tests with such an amount |

## (d) Spec-language gaps

- **Loop invariants cannot use `\old`** (`SpecException: \old is only allowed in ensures`), and
  the loop rule anonymises all of storage, so the full spec of `ArrayRemoveByShifting.remove`
  (length − 1, prefix kept, suffix shifted) stays open.
- **Nested `\old` is rejected** (`\old(m[\old(k)])`); `\old(m[k])` evaluates `k` in the old
  state anyway.
- **Spec `/` and `%` are floor `div`/`mod`; program `/` and `%` are truncating `sdiv`/`smod`.**
  `ensures r == a / b` cannot state Solidity's signed division.
- **No ether/time units and no `block`** in clauses (`1 ether` → parse error); write the
  literal. Named constants work.
- **A function returning an unnamed value or a tuple gets no obligation**, silently; ports add
  a named return (`returns (bool success)`).
- **Library struct members are not visible** in clauses (`struct Counter has no member _value`).

## (e) The port, theme by theme

solc themes (closing file / `open/` file). The counts record the porting snapshot; current
functions and open reasons are listed in `keyext.solidity.examples/semantics/README.md`.
"Not ported" counts the upstream groups each report listed as outside the fragment or duplicated.

| Theme | File | Closed | Open | Not-ported groups | Main reasons for open |
|---|---|---|---|---|---|
| Loops | `SolcLoops` | 49 | 9 | 6 | break flag in invariants, `new T[](n+1)`, cost |
| Array members | `SolcArrayMembers` | 61 | 19 | 10 | push forms, allocation directly into storage |
| Function calls | `SolcFunctionCalls` | 29 | 7 | 11 | named args (proves false), `&`, assignment as value, conditional callee |
| Structs and mappings | `SolcStructsMappings` | 50 | 5 | 9 | storage-to-memory row copy, cost |
| Constructors | `SolcConstructors` | 40 | 6 (1 closes) | 11 | `msg.value`, compound assignment as expression |
| Payments, reverts, try | `SolcPayments` | 35 | 14 (2 close: proves-false witnesses) | 11 | `msg.*` ranges, `try` callee havocked, noCallback unsound |
| Modifiers | `SolcModifiers` | 47 | 0 | 9 | argument calls, modifier returns, multiple placeholders and modifier loops now close; modifier locals are fresh |
| smtChecker control flow | `SolcSmtControlFlow` | 89 | 4 | 11 | `msg.value`, storage assignment expressions |
| Arithmetic | `SolcArithmetic` | 58 | 8 (1 in `negative/no-clean-tail/`) | 10 | wrapping; `unaryAddOnPush` needs known appended contents |
| Inheritance, getters | `SolcHigherLevel` | 19 | 7 | 13 | virtual dispatch (proves false), `Base.f()` |
| Types, enums, tuples, literals | `SolcTypes` | 39 | 17 (1 closes: proves false) | 11 | identity casts (proves false), `E(x)`, enum ranges |
| **Total** | 11 files | **514** | **98** | | |

A third round added ports to the existing files (closed / open; counts in the README table):
loops +10 / +3 (known closers: the loop never terminates, so the EVM run runs out of gas),
array members +12 / +4 (bitwise `|`, the arbitrary storage tail), structs and mappings +12, plus
4 in `SolcMemory` / +2 (a struct parameter gets no obligation), arithmetic +20 / 0, control flow
(`SolcControlFlow`, a first-round file) +14 / +2 (a conditional with tuple or assignment
branches), inheritance +3 (`receive`, `fallback`, `baseStateVariables`) / +3 (base constructors
are not run, `|=`), payments +2 / +1 (the contract's own balance is not tracked). Two upstream
tests stay out because solc warns about them in a kind `SolcWrapperTest` does not tolerate:
`various/swap_in_storage_overwrite.sol` ("two copies to storage", although it closes) and
`operators/ternary_operator_with_tuple.sol` ("Statement has no effect").

A fourth round ported every remaining upstream test that loads (tests, closed / open): arrays
54 / 3, structs and mappings 59 / 13, function calls and the new `SolcLibraries` 57 / 13,
arithmetic 24 / 8, the new `SolcSmtOperators` 35 / 20, types and user-defined value types 50 / 2,
inheritance, constructors and modifiers 38 / 12, control flow and `viaYul/` 55 / 5, payments and
external calls 1 / 4. The open halves are mostly wrapping and checked-overflow reverts (unbounded
integers), `|`/`~`/`&=` without a rule and external calls outside `try`. These counts are from
porting time: afterwards the EVM check learned to link libraries and to treat a box function's
expected revert, panic (`0x12`, `0x31`, `0x32`) or halt as a vacuous run, so the ports that close
but used to sit in `open/` (expected panics, non-terminating loops, external library calls,
recursive-copy failures, the constructor) moved into closing files. Bugs found are in `docs/bugs.md`: four load crashes (library
call order, library types as values, interface conversion, `StackOverflowError` on a large
shift) and a `--solc` harness crash, all since fixed or refused cleanly, shifts by 256 or more
(since fixed), parameters without range facts (a regression), abstract dispatch from a base,
transient storage, and memory allocation limits.

Real-world and benchmark:

| Source | Files | Closed | Open |
|---|---|---|---|
| OpenZeppelin v5.0.0/v4.9.0, solmate v7, docs `voting.rst` | `OZPausable`, `OZReentrancyGuard`, `OZNonces`, `OZOwnable2Step`, `OZMath`, `OZCounters`, `SolmateOwned`, `DocsBallot` | 40 | — |
| Solidity by Example | `ArrayReplaceFromEnd`, `Enum`, `FunctionModifier`, `ArrayRemoveByShifting`, `Counter`, `Mapping`, `NestedMapping`, `KingOfEther`, `EtherGame`, `EtherStore`, `Account`, `IterableMapping`, `SendEther`, `TimeLock` | 39 | `open/ArrayRemoveByShifting.sol` (`remove`, full spec); `EtherStore.withdraw` under `-O transferSemantics:withCallback` (the re-entrancy, as intended) |
| benchmark | 14 files (6 new) | 43/43 | — |

Not ported as real-world contracts: Todos (struct literal, `string` parameters), Vault and
CrowdFund (external IERC20 calls), MultiSigWallet (`bytes` calls), Payable/ReceiveEther
(`address(this).balance`), OZ `Math.mulDiv/sqrt/log*` (assembly, bitwise), solmate `Auth`
(external authority), BlindAuction, Ownable v5, StateMachine, modular Token, the
`DenialOfService` attack (see the benchmark README).
