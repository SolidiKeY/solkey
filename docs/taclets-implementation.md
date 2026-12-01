# Taclet Implementation Status

What is runnable today vs. pending. Rules live in
`keyext.solidity.core/src/main/resources/org/key_project/solidity/proof/rules/solidityProgramRules.key`
(loaded via `standardSolidityRules.key`). Runnable examples are the functions of the
contracts in `keyext.solidity.examples/taclets/`, one file per theme — the focused, one-rule-each ones run in
`TacletStarterExamplesTest`, the end-to-end `test*` ones in `PaperTestExamplesTest`. There are
no `.key` problem files: the loader synthesizes one obligation per function,

```
\programSource "<abs path>/taclets/Storage.sol";
\problem { \<{ storageFieldWriteRead()@Storage; }\>(true) }
```

(a function with parameters additionally gets a `\programVariables` block declaring one
unconstrained variable per parameter, passed as the call's arguments — such a function is
box-tagged and assumes its argument values with `require`)

so the specification lives in the body as `assert`, and every test program is real Solidity
that `solc` parses and type-checks. `TacletCoverageTest` checks that every taclet of the Solidity
rule files is applied by one of these functions or by a saved proof in
`keyext.solidity.examples/coverage/`. Authoring conventions and the `/// @custom:key` directives
are described in `keyext.solidity.examples/taclets/README.md`, the saved proofs in
`coverage/README.md`. See "Function-body inlining" below for the shape
constraints this imposes.

- Authoring syntax → `key-taclets.md`
- Calculus spec → `storage.md`, `memory.md`
- Open backlog (next constructs to implement) → `taclet-ideas.md`
- `require`/`assert` branch behavior → `require-assert.md`
- The `net` ledger, `msg`, `transfer` → `net.md`
- Rule names and section banners → `scripts/taclet.sh --list` / `--index`
- Commands to run any of this → `AGENTS.md`

Sort hierarchy (declared across the `*Header.key` files; `StValue`/`MemValue`/
`Prim` in `solidityDLHeader.key`): values storable in storage have sort
`StValue` (`Struct` + `Prim`), values storable in memory have sort `MemValue`
(`Identity` + `Prim`); `Prim` (`int`, `bool`, contract sorts) extends both.
Accordingly `store`/`save` take `StValue`, `write` takes `MemValue`, and
`copy` takes `Struct` as last argument. The array and mapping sorts
`SolJSONParser` creates per declared type (`uint256[]`, `uint256[3]`,
`mapping(bool => int256)`) extend **`Struct`**, not `StValue` directly: the value
at such a path *is* a struct node at run time — `mtSt` extended with `at(i)`
fields, which is why `memoryStorageCopy` reads it `find<[Struct]>` — so every
`select`/`find`/`save`/`copy` rule, all stated on `Struct`, applies to it.
Siblings of `Struct` under `StValue` would be incomparable with it, and a
generic bound at such a sort would produce terms no rule could consume.
`SolJsonParserTest#arrayAndMappingSortsExtendStruct` pins this down. Taclets
whose generic sort flows into a value position use the bounded generics
`alphaSt`/`alphaMem` (`solidityProgramRules.key`).

Field selectors are partitioned by what the member holds (`structHeader.key`),
stamped at parse time by `SolJSONParser#fieldSortFor`:

```
Field                 `size`, `at(i)`                    delete resets them to their default
├── MapField          `atMap(i)`                         delete preserves their entries
└── MemberField       value members                      delete resets them to their default
    ├── MapMemberField  mapping members (also a MapField)
    ├── RefField        struct/dynamic-array references  delete recurses into them
    └── FixedField      fixed-size array members         delete resets their elements, keeps `size`
```

`atMap(i)` is the index of an array element whose type is a mapping. Only the rules that
reach such an element emit it: `storageIndexReadArrayBindLocalRootMappingElement`,
`storageLocalRootPushBindMappingElement` and `storagePopSaveMappingElement`, which take the
Path flag `mappingElement`. Solidity cannot read, write or copy a mapping, and mappings never
live in memory, so no other rule builds a path to one.

`at` takes a `Prim`, so a mapping key may be `int`, `address` (an `int`) or `bool`; the
array rules that bound an index by `size` still take `\term int`. A struct may reach itself
through a mapping (`struct T { mapping(uint => T) kids; }`): `SolJSONParser` registers every
struct of a contract before it parses any member.

Only the two kinds `delete` must positively recognise get a sub-sort; value
members stay plain `Field` alongside `size` and `at(i)` (an index's element
sort comes from the container rather than from the index).
`selectStDelNodeDefault` therefore stays Field-generic on the *field* —
restricting it to a value-member sub-sort would leave `(delete w).arr.length`
stuck, which `SolcStructs.deleteStructResetsArrayLength` pins down. It is kept
off the struct-sorted reads by its *sort* generic instead: the read cast is
bound `alphaPrim \extends Prim`, so a `<[Struct]>` read is a failed
instantiation rather than a ranked race (the `simplify_enlarging` ranking is
performance-only). Struct-sorted element reads
`select<[Struct]>(delNode(st), at(i))` — plain-`Field` index, so neither the
`MapField` nor the `RefField` rule matches — get their own
`selectStDelNodeIndexStruct`, which re-wraps the element exactly like the `RefField`
rule (`delNode(select(st, at(i)))`), so `delete arr` keeps the mapping members of
struct elements.
Array reset selectors compare each index with the original length: valid elements are reset,
while out-of-range data is preserved. Reference-element selection produces `delNodeIndex(st, i)`;
its field selectors resolve the range test only when the child is read. The marker retains
array-kind and shape invariant information from the original child. This avoids expanding
conditional struct values that later writes overwrite; `NestedArrays.cubeStorageCopyIsDeep`
exercises it.
The term comparator short-circuits identical term objects, avoiding recursive self-comparisons
of the shared symbolic storage prefixes without changing the ordering result.
Its comparison cache evicts individual old entries at the existing 100,000-entry limit,
preventing repeated cache-wide recomputation of those symbolic terms.
`StorageDangling.testDeleteArrayLeavesDataPastLength` exercises the preserved tail.

`MapField` is the sub-sort that earns its place: it is the only case that reads
*through* the delete marker (`select(st, mf)`) instead of re-wrapping it
(`delNode(select(st, rf))`) or resetting. Classifying a mapping member as a
reference would leave its entries under the marker and they would read as
defaults — losing exactly the "delete preserves mappings" rule.

The path-shape split: root rules use
`SimpleStoragePath`; field/index paths use `Path[...]` schema variables placed
directly in the resulting terms (the engine lowers the matched AST to logic);
complex member/index receivers stay as structural `.key` source patterns and are
captured into fresh storage aliases by `_unfold_leftFst` / `_unfold_rightFst`
rules before a terminal rule fires.

## Implemented

Operator families that differ only by operator token (`op(a,b) = c` instances —
compound assignment, inc/dec, tier-1 arithmetic) are listed under `// generalization:`
comments in `solidityProgramRules.key`, verified mechanically by
`RuleGeneralizationTest` — see `docs/rule-generalizations.md`.

### Storage read / write / copy
Root, field (member access, any depth) and index rules, each with a terminal
and a `_unfold_leftFst` / `_unfold_rightFst` receiver capture for complex paths
(`scripts/taclet.sh --list` for the names, `--index` for the section banners).
Notes that are not derivable from the rule names:

- Field constants are namespaced `Contract$Struct$field` and `\unique`;
  `Services.memberFieldTerm` reconstructs them by walking the member chain.
- Array index rules branch on `0 <= i < find(storage, sp·size)` with an
  `outOfBounds` goal that executes `revert();` (reads and writes alike); mapping
  rules do not. All index terminals take a simple receiver, so every target and
  source shape is reached through one alias step.
- A bare contract root on the right-hand side is a `FieldReference`, which
  `SimpleExpression` excludes but `Expression[primitive]` admits, so
  `nsp.a = gsp` / `nsp[i] = gsp` are ordinary receiver-capture members, after
  which the `…CopySource` terminals fire.
- The location keyword in a schematic declaration pattern is matched against the
  concrete variable's `DataLocation`, so there is one `…LocalDeclInitDrop` per
  location; `storageLocalDeclSkip` / `valueDeclSkip` consume bare declarations.
- Mapping-carrying copies are rejected at the front end, not by the rules: solc
  ≥ 0.7 refuses assignments whose target type transitively contains a mapping,
  so `ParserUtils.parseAssignmentMaybe` throws for them (storage-pointer rebinds
  `lsv = sp` stay legal), and both parsers reject `memory` declarations of
  mapping-carrying types (`StorageReferenceTypes.containsMapping`). The copy
  taclets themselves stay unconditional — the illegal shapes never reach them.
- A whole-array copy keeps lengths and clears the tail. `selectOnSaveNilIndex` reads an
  element of a copy in three cases, for primitive and struct elements alike: below
  the source size the source element, below the target size the default, else the old element
  (`uint[40] big = uint[20] small` zeroes `big[30]`); it is in `concrete` so it fires before the
  selector-split defaults. The sizes are static for a fixed-size target (its type), a dynamic one takes the
  source's (`d2 = d1` with `uint[9] d1` gives `d2.length == 9`, the source read at its sort
  `int[9]`), see `docs/storage.md` 8c.
  `taclets/NestedArrays.sol` checks nested copies: both dimensions of a shorter fixed-array
  copy, fixed dimensions becoming dynamic, and cubes across memory and storage.
  `docs/array-copy-shapes.md` proposes a structural-induction proof against
  solc 0.8.34's generated copy/reset helpers and states the aliasing and clean-tail premises.
  `docs/array-shape-coverage.md` maps every nested-array shape and edge to its examples.

#### Shortcut rules for reads over writes

`selectOnSave` and `selectOnDelAtCons` compare the two path heads with `\if(a1 = a2)`, which
costs two more steps (`equalUnique`/`eqClose`, then `ifthenelse_*`) even when the answer is
visible in the term. Shortcut rules in `structRules.key` cover those cases in one step; each is
an instance of the general rule, provable from it, and has no variable condition:

| Rule | Heads | Result |
|---|---|---|
| `selectOnSaveSame` | the same term twice | the `\then` branch |
| `selectOnSaveSizeAt`, `selectOnSaveAtSize`, `selectOnSaveSizeAtMap`, `selectOnSaveAtMapSize` | `size` against `at(k)` / `atMap(i)` | the write is skipped |
| `selectOnSaveAtAt` | `at(k)` against `at(k')` | `\if(k = k')` on the indices |
| `selectOnDelAtSameNil`, `selectOnDelAtSameCons` | the same term twice, rest of the path `nil` / `cons` | `delField` / `delAt` one level down, no `isEmpty` test |

The shortcuts are in `simplify`; the two general rules are in `simplify_enlarging`, so a
shortcut always fires first and the general rule only handles heads that need a proof (symbolic
storage pointers, two different member fields). Do not move the general rules back to
`simplify`: the shortcuts then lose ties and the gain disappears. Do not move the shortcuts to
`concrete`: they then rewrite inside `\if` branches that are about to be discarded.

`consR1`, `consR2`, `consR3` (`listRules.key`) append to a concrete path of length 1 to 3 in one
step instead of the `consRcons` chain. Splitting `findDefinitionElement` by `nil`/`cons` the same
way was tried and dropped: it changed the order of arithmetic normalisation and made small
proofs (`ERC20.mint`, `Counter.inc`) longer.

### Increment / decrement (`++`/`--`, pre/post, plain and `result = …`)
Direct storage updates (no program-level desugaring), e.g. `++age;` ⇝
`{storage := save(storage, path, find<[int]>(storage, path) + 1)}`. Full
root / field / index matrix, pre and post, plain and `…Assignment`, plus
`…_unfold_leftFst` for complex receivers (`…Assignment_unfold_leftFst` for the
`result = …` forms, so `r = m2[a][b]--` and `r = ++t.inner.v` alias the receiver
first). A post-fix `…Assignment` writes the location and the result in one
parallel update with the result last, `{storage := save(…) || v := find(…)}`
(`{lv := lv + 1 || v := lv}` on a local): both read the pre-state, so
`i = m[i]++` increments `m[old i]` and `y = y++` leaves `y` unchanged, as in
Solidity, where the right-hand side is evaluated before the target is
assigned. The indexed forms are split by the
receiver's sort like the plain index rules: the array form carries the
`inBounds` / `outOfBounds` (`revert();`) goal pair, the mapping form does not.
Operator matching checks the operator enum (not just the AST node class) so
`+=` does not match `=`. Annotated as the `storageIncDec` / `localIncDec` /
`memoryIncDec` families (`docs/rule-generalizations.md`).

The memory twins are the same rules with `find`/`save` replaced by
`read`/`write` — see "Memory arithmetic" for why that matrix has no root and no
mapping member.

### Compound assignment
`+=`, `-=`, `*=`, `/=`, `%=` at root / field / index, each with a terminal and a
`_unfold_leftFst` for complex receivers (the array form carrying the bounds goal
pair of `storageIndexWriteArraySave`). A non-simple index (`m[richest] += e`,
`xs[i++] -= e`) is evaluated by `{storage,memory}Index⟨op⟩Assign_unfold_leftSndIndex`:
the right side into a fresh variable, then the index, so the order is right side,
receiver, index, as in solc. `/=` and `%=` guard with
`\if(se != 0)\then(…)\else(revert)`; integers are unbounded mathematical
integers, so there is no overflow guard. Bitwise `&= |= ^=` share the unfold and capture
families above; on a simple target (`local`, `storageRoot`, `simpleField` `p.f`,
`simpleIndex` `p[i]` with a simple index and right side) `⟨shape⟩Bit⟨op⟩Assign` rewrites
`x op= se` to `x = x op se`, which reads the target twice, sound because every part is free
of side effects. Storage/memory `<<= >>=` parse but are deferred. Listed under
`// generalization:` comments.

Local assignment values (`v = (lv = e)`, and `+= -= *= /= %=`) execute
through `local*AssignmentValue`: first perform the inner assignment, then
copy its written value into the outer result. Existing RHS capture rules
handle nested chains and preserve the outer target read after RHS evaluation.
Division/modulo retain their existing zero-divisor reverts.
`storageCopyAssignmentValue` handles primitive storage assignment values, including
roots, members and indexed locations. It evaluates the RHS into a fresh temporary
of the target's type, writes that temporary through the existing storage rules,
then returns the temporary. Receivers and indices are evaluated only by the write,
after the RHS, so side effects are not repeated. The existing `&&`/`||` rules
execute this sequence only on the branch that reaches the operand. Compound
assignment values on a simple target (`{storageRoot,simpleField,simpleIndex}⟨op⟩AssignmentValue`,
`+ - * / % & | ^`) perform the compound assignment, then read the target into the result;
on a complex target, and memory assignment values, they remain deferred.

### Shifts and unsigned parameters

`shiftLeftAssignment` and `shiftRightAssignment` execute `<<` and `>>` into a
local value. Both require a non-negative shift count. Left shift uses
`mul(x, pow(2, n))`; right shift uses floor division `div(x, pow(2, n))`,
including negative signed operands. Operand capture preserves the original
operand types and evaluates the right operand before the left, matching the
existing arithmetic calculus; like the other binary operators, an operand that is
a storage path (`sx << sy`, `m[1] >> 2`) is captured too. `localShiftLeftAssign` and
`localShiftRightAssign` handle `<<=` and `>>=` on local values through those
expression taclets. Left-shift truncation is not modeled under the existing
unbounded integer semantics. Storage/memory compound shifts and `~` remain unsupported.
`|` executes like `&` and `^`: `bitOrAssignment` writes `binaryOr(se1, se2)`, which the
lemma `binaryOrAsAnd` rewrites to `se1 + se2 - binaryAnd(se1, se2)`.

Generated function obligations assume non-negativity for `uint`/`uintN` inputs
in both box and diamond modes. This does not add upper bounds or change the
unbounded arithmetic operators, internal-call rules, or storage value ranges.

### Memory arithmetic
Each memory arithmetic rule is its storage counterpart with
`find<[int]>(storage, path)` / `save(storage, path, v)` replaced by
`read<[int]>(memory, mv, sel)` / `write(memory, mv, sel, v)` — a single update,
no program-level desugaring, and no varcond, since an arithmetic context is
always `int`-carried (see "Stores can defer their sort; reads cannot").

Two axes of the storage matrix are absent by construction, not by omission:
there is **no root form**, because a memory root variable holds an `Identity`
and never an int cell, and **no mapping form**, because memory has no mappings
(`docs/memory.md`). The matrix is therefore `{field, indexArray}`.

The indexed terminals state their bounds the way `memoryIndexWriteArray` does —
`\sameUpdateLevel` plus `\add(0 <= i & i < read<[int]>(memory, mv, size) ==>)`
on the `inBounds` goal and the negation on `outOfBounds` — where the storage
twins use an implication inside `\replacewith`. That difference is real, so the
memory indexed rules have their own `// generalization:` comments rather than
rows in the storage ones.

No new capture rules were needed: `addAssignValueRhsCapture` and its siblings
take a plain `Expression` target and so already cover a memory left-hand side.
A non-simple index under a compound assignment has no capture rule on either
side and stays unsupported.

`bitAndAssignment` translates general integer `x & y` to `binaryAnd(x, y)`, following
Java KeY's separation of program execution and logical simplification. Operand captures
preserve their types and evaluate the right operand before the left, including storage
reads and calls. `binaryLemmas.key` evaluates literal operands through the existing
`#BinaryAnd` / `BigInteger.and` evaluator and simplifies zero, identical operands and
`x & 1` (on either side) to a zero/one test of mathematical remainder modulo two.
The current unbounded integer model is unchanged: no Java-width wrappers or Solidity-width truncation are added.
General symbolic masks may remain as `binaryAnd` terms. Examples: `bitAndOneValues`,
`bitAndGeneralValues`, `bitAndSymbolic`, and `bitAndOperandEvaluation`.

`bitXor_unfold_left`, `bitXor_unfold_right` and `bitXorAssignment` mirror the `&` rules and
produce `binaryXor(x, y)`. `binaryXorAsAnd` rewrites it to `x + y - 2 * binaryAnd(x, y)`, exact
for all integers in two's complement, so `^` reuses the `&` simplifications. `binaryAndBounds`
adds `0 <= binaryAnd(i, j) <= min(i, j)` for non-negative operands (`solidity_remainder_bounds`).
Examples: `bitXorGeneralValues`, `bitXorSymbolic`, `bitXorAverage`, `bitXorOperandEvaluation`.

### Tier-1 expression operators
Mirror the `+`/`==` families: terminal assigns the logic-level result, non-simple
operands are captured by `_unfold_left/right` (arith) or `…CaptureLhs/Rhs`
(relational/logical), in the order given under §Operand evaluation order below.
The former `<op>_unfold_result` rules (`nlhs = se1 OP se2`)
are gone — a non-simple write target is now served by the per-statement RHS
captures (§Capture partition below), which also cover nested RHS like
`total = x + y*z;`. Uses plain LDT ops (`sub`, `mul`, `div`, `mod`, `pow`,
`neg`) over unbounded mathematical integers — overflow is not modeled
(`keyext.solidity.examples/negative/unprovable/Unprovable.sol` documents the divergence
from the EVM's checked arithmetic); `/` and `%` revert on a zero denominator.
- Arithmetic: `-`, `*`, `**` (`pow`), `/`, `%` — listed under `// generalization:`
  comments (`docs/rule-generalizations.md`).
- Relational: `!=`, `<`, `>`, `<=`, `>=` (predicate map `lt/leq/gt/geq`).
- Logical / unary: `&&`, `||`, `!`, unary `-x`. A non-simple left operand is
  captured eagerly (Solidity always evaluates it); a non-simple *right* operand
  must NOT be captured — that would evaluate it unconditionally, breaking
  short-circuit semantics (e.g. `x != 0 && 10 / x > 1` would grow a spurious
  revert branch). Java KeY (`compound_assignment_3/5_nonsimple`) rewrites to an
  `if`-`else` statement instead; lacking `if` rules, `logicalAnd/OrShortCircuitRhs`
  perform that split directly at the sequent level (`\add(se = TRUE/FALSE ==>)`),
  continuing with `v = nse;` on the branch that reaches the right operand and
  `v = false;` / `v = true;` on the short-circuit branch
  (examples `logicalAndShortCircuitRhs` / `logicalOrShortCircuitRhs`).
- Operand evaluation order: solc compiles the **right** operand of a binary
  operation before the left (`libsolidity/codegen/ExpressionCompiler.cpp`,
  `visit(BinaryOperation)` — the left-first branch fires only when the right
  operand is a literal, so it never changes semantics). The capture partition
  reproduces that order: `_unfold_right` / `…CaptureRhs` take an arbitrary left
  operand and capture the non-simple right one first, so the both-non-simple
  case lands there too; `_unfold_left` / `…CaptureLhs` fire only once the right
  operand is simple, and snapshot it into a temporary *before* the left
  operand's side effects run, using two fresh variables (`pv1`, `pv2`). Without
  that snapshot the calculus proves `x == 3` for `uint i = 1; x = i++ + i;`
  where the EVM computes `2`. Examples `additionLeftImpureRightReadFirst`,
  `additionRightImpure`, `additionBothOperandsImpure`,
  `subtractionLeftImpureRightReadFirst`, `lessThanLeftImpureRightReadFirst`.
  `&&`, `||` and `?:` are excluded — they are left-/condition-first by language
  semantics, not by codegen. Note that via-IR evaluates left-to-right, so these
  examples pin the legacy pipeline the runtime cross-check compiles with.
- Conditional operator `?:`: `ternaryCaptureCond` hoists a non-simple
  condition (always evaluated); `ternaryToIf` (and `ternaryToIfStorage`, its
  twin for a storage-path target, which is not a `Variable`) rewrites the
  remaining `v = se ? e1 : e2;` to `if (se) v = e1; else v = e2;`, handing the
  split to the `if` rules below. A conditional used as a statement
  (`c ? a = v : b = v;`) is executed by `ternaryStatementCaptureCond` and
  `ternaryStatementToIf`: `se ? e1 : e2;` becomes `if (se) e1; else e2;`, so only the
  chosen branch runs.
- `if` / `if`-`else` statements: `ifUnfold` / `ifElseUnfold` hoist a non-simple
  guard into a fresh variable; `ifSplit` / `ifElseSplit` are the Java KeY
  `ifElseSplit`-style sequent-level two-goal split (`\find( ==> \modality...)`
  with `\add(se = TRUE/FALSE ==>)`, the update context applied to the added
  guard). The sequent-level shape is deliberate: Java KeY's formula-level
  `if`/`ifElse` taclets have their heuristics commented out — automation there
  also runs on the sequent-level `ifElseSplit`, and a formula-level `\if`
  variant tried here made `additionStorageWrite` diverge past 10k nodes.
- Guard simplifiers, in `concrete_solidity` so they outrank the split and the
  unfold: `ifTrue` / `ifFalse` / `ifElseTrue` / `ifElseFalse` drop the dead
  branch of a literal guard outright, where `ifSplit` would leave a second,
  trivially closed goal; `ifElseNegated` rewrites
  `if (!se) thenStm else elseStm` to `if (se) elseStm else thenStm`, so the
  negation never has to be captured into a fresh
  variable by `ifElseUnfold`. `concrete_solidity` was a declared but unused
  rule set (`ruleSetDeclarations.key`, costed in `SymExStrategy`); these five
  are its first members. Matching a literal guard needs `BoolLiteral` to have
  value equality — `Literal#match` compares with `equals`, and the two parsers
  disagree on identity (the `.key` path builds a fresh instance, the `.sol`
  path returns the `TRUE`/`FALSE` singletons) — so `BoolLiteral` overrides
  `equals`/`hashCode` like `Uint256Literal` does.
- Discarded binary arithmetic and bitwise operators (`+ - * / % ** & | ^ << >>`) evaluate
  into a fresh local through `discard*Expression`, comparisons and `&&`/`||` into a fresh
  `bool` through `discard*Comparison`, and unary `-`/`!` through
  `discardUnaryMinusExpression`/`discardLogicalNotExpression`; then the existing execution
  rules run. Operand side effects and zero-divisor reverts are preserved; results are
  discarded only after evaluation. Tuples, `uint256;` and `new T[](n);` remain deferred.
- Remainder sign and bound lemmas use `solidity_remainder_bounds` with duplicate
  protection, after normal simplification. `smod_lessPositiveDenom` applies
  for either dividend sign; `smodMultiple` reduces a multiple of its nonzero
  divisor to zero. These facts use mathematical integers and no type ranges.
  The default arithmetic mode is DefOps, so `div_axiom` / `sdiv_axiom` (`intDiv.key`) expand
  each quotient once: `q * d <= n < q * d + |d|` in every sign case. As in KeY's Java
  rules, `sdiv` has no lemma of its own: `sdiv_axiom` rewrites it to `div` of a non-negative
  dividend, and `div_bounds` (same rule set) adds `0 <= ±q <= n` for `n >= 0` and a nonzero
  divisor, signed by the divisor like `div_axiom`. That magnitude bound is the nonlinear step
  the linear arithmetic cannot take from the product bounds.
- `intPow.key` is the upstream `intPow.key` without `powDef`, the `log` rules and the Java
  `int`-range lemmas: `powConcrete0`/`powConcrete1` (`pow(b, 0) = 1`, `pow(b, 1) = b`),
  `powSplitFactor`, `powAdd`, `powMono*`, `powPositive*` and `powGeq1Concrete`, with
  `undefinedPow` for a negative exponent. Two additions: `powSplitFactorLiteral` unfolds a
  literal exponent automatically (`pow(x, 2)` becomes `x * x`; a literal base is evaluated by
  the cheaper `pow_literals` first), and `powNonNegative` adds `pow(b, e) >= 0` for
  `b, e >= 0`; `powPositive` and `powNonNegative` are in `solidity_remainder_bounds`. So
  `1 << n > 0` and `x >> n <= x` (`div(x, pow(2, n))`) close.
- Deferred: `| ~`, and unary `+` (removed in Solidity ≥0.5).
  General `&` and `^` execution and arithmetic shifts are supported as described above.
  Overflow is not modeled: integers are unbounded, and examples that depend on
  the EVM's checked-arithmetic revert live in
  `keyext.solidity.examples/negative/unprovable/`.

### Storage aliases
`storageLocalDeclInitDrop` (decl-with-init decomposition) followed by
`storageLocalRootRebind` (standalone `lsv = sp;`). The alias binds to the **path**,
not the value: `{lsv := cons1(rhsField)}` or `{lsv := pathFields}`. Two enablers:
`SolidityToKeyConverter#asStorageAliasType` re-sorts any storage-held reference
collection (`Struct`, array, mapping) to `List`; value-reads and path-rebinds
stay disjoint through the read side, not the target variable — the value-read
rules require a primitive source (`Path[storage,simple,primitive]` root,
a member whose `\hasFieldSort(a, \sort(alphaPrim))` varcond binds — the
`alphaPrim \extends Prim` bound rejects reference-typed members — or a
`Path[...,primitiveElement]` indexed receiver),
while rebinds keep their `Variable[storage]` target.

### Mapping indices (nesting, aliases, memory keys)
Nothing beyond the index families above was needed for the weirder mapping shapes. A sweep over
nested mappings, arrays of mappings, mappings of structs that themselves carry a mapping,
mappings of arrays, storage pointers into a mapping or into one nested row, keys read out of
another mapping, and keys or values crossing the memory border found no rule missing: every one
closes. `taclets/Storage.sol`, section "Mapping indices: nesting, aliases and memory keys", keeps one
example per shape that the older sections do not already cover —
`mapping(k => mapping(k => v))`, `mapping(uint => uint)[]`, `mapping(uint => Ledger)`, a
nested row bound as a storage pointer, a ternary choosing between two mappings,
`balances[balances[1]]`, a memory field as the key, and a mapping entry copied to another
through memory. The shapes Solidity refuses outright are recorded in
`keyext.solidity.examples/negative/illegal/`, and of the two gaps the sweep did find, the
non-integer key crash is in `bugs.md` and the other is in `taclet-ideas.md` ("Raised by the
mapping-index probe").

### Push / pop
Bare `sp.pop;` discards an unused built-in method reference without changing storage
(`storagePopReferenceDiscard`). Complex field/index receivers and internal-call
receivers are evaluated into a fresh storage alias first
(`storagePopReference_unfold_leftFstReceiver`,
`storagePopReference_unfold_leftCallReceiver`), preserving side effects and bounds checks.
Paths may also start at a storage-returning internal call, as in `matrixRef()[i++].pop;`
or `basketRef().items.pop;`. Their source reads capture the call before the index or field
(`storageIndexRead_unfold_rightCallReceiver`,
`storageFieldRead_unfold_rightCallReceiver`).
The returned slot of `matrixRef().push().pop;` uses
`storageLocalRootPush_unfold_leftCallReceiver` to evaluate the call before the push.

Push-lvalue `sp.push() = se` is desugared to `sp.push(se)` at **parse time**
(`ParserUtils.parseAssignmentMaybe`), so it never reaches the prover. A compound target
`sp.push() op= se` is `storagePush{Add,Sub,Mul,Div,Mod}Assign`, and `++sp.push()`,
`sp.push()--`, … are `storagePush{Pre,Post}{in,de}crement`: the push's update, then the
operator's on the appended slot, as `storageIndexArray*Assign` write it with the bounds
branch dropped (the slot is in bounds). A non-simple right side is captured first by
`⟨name⟩AssignValueRhsCapture`, so it is evaluated before the push, as solc does. The receiver
is simple (a root or an alias): `s.b.push() += 1` is stuck. A no-arg
`arr.push()` is classified as a **complex storage path**, so the ordinary
complex-receiver unfold rules capture its return slot — no dedicated push-field
rules needed. Terminals: `storagePushValueSave`, `storagePushValueCopySource`
(sort-free `find<[StValue]>`), `storagePushLengthSave`, `storagePopSave` (nonempty + empty/
revert branch), `storagePushValue_unfold_rightSndArgument` (non-simple *primitive*
argument capture on a simple receiver — a path-shaped argument stays for
`storagePushValueCopySource`, which consumes `tokens.push(tok)` without an
intervening alias). Indexed/member storage sources are captured by
`storagePushValue_unfold_rightFstReferenceArgument` (a storage alias) or
`storagePushValue_unfold_rightFstPrimitiveArgument` (a primitive local), so a source index
with a side effect is evaluated once before the length update.
`storage{Push,…}_unfold_leftFstReceiver` aliases a complex receiver first, whatever the
argument; `storagePushValue_unfold_leftFstReceiver` takes any `Expression`.
`storage{Push,PushValue,Pop}_unfold_leftCallReceiver` alias a receiver that is a call of a
function of this contract returning a storage reference (`f().push()`, the
`InternalCallExpression` sort), and `localValuePush_unfold_leftFstReceiver` a complex receiver
of `v = nsp.push()`. `storagePushMemoryCopySource` takes a memory local `sp.push(mv)`,
writing `copyMem(mtSt, memory, mv)` as `memoryToStorage*` do; any other memory-valued argument
(`m.inner`, `a[i]`, `new T[](k)`, `f()`) is first bound to a memory local by
`storagePushValue_unfold_rightFstMemory{Path,Value}Argument`. `delete sp.push();` is
`storagePushDelete`: the push's length update, then `delAt` on the appended slot, so the new
element reads as its default even though an empty `push()` alone leaves the slot's old
contents (`docs/limitations.md`); `storagePushDelete_unfold_leftFstReceiver` aliases a complex
or call receiver first (`delete s.b.push()`, `delete m.push().push()`, `delete f().push()`).

The write-side unfold rules whose receiver is `Path[storage,complex,orCall]` (field and index
writes, `delete`, compound assignment and `++`/`--` on `nsp.fld` / `nsp[ie]`) also accept a
storage-returning internal call as the receiver: `f()[0] = 8;`, `f().x += 1;` and
`delete f()[0];` bind `f()` to a storage alias first, like the `_CallReceiver` read and push
rules. Array bounds/length are read
from **post-update** storage (bound emitted inside `\replacewith`, not via `\add`).
`storagePopSave`'s nonempty branch clears the popped slot with the mapping-preserving
`delAt(storage, sp · at(ℓ-1))` (not eager `defaultValue`), reusing the `delNode`
machinery of §Delete — so a mapping nested in the popped element survives `pop()` and a
later `push()`, exactly like `storageRootDelete` / `storageFieldDelete`.
`storagePushLengthSave`, `storagePushLengthSaveReferenceElement`, and
`storageLocalRootPushBind` update only the array length. A returned storage reference binds
to the old-length index; `storageLocalPrimitivePushBind` reads that slot's existing value.
Compound push assignments and increments also preserve the slot before applying their
operator. Mapping-element pushes retain the same length-only behavior.
No clean-tail invariant is assumed: unknown appended values stay symbolic, and explicit
writes through popped aliases remain visible after a push. The four `StorageDangling`
examples close under these compiler-style rules, although Solidity leaves dangling-reference
executions undefined. Default-value examples without a justified clear or precondition stay
open; pop/delete and shorter-copy clears still establish defaults in their valid ranges.
A newly exposed inner array also keeps its symbolic length: `push(v)` appends after that
length, so assuming the first inner append uses index zero needs an empty-inner precondition.
`delAt(st, p)` names `st` once where the equivalent `save`-of-deleted-value form
named it twice; reads commute through it with `selectOnDelAtCons`, and the reset still
resolves on read through `delField<[alpha]>`.

### Array length non-negativity (length invariant)
A dynamic length lies in the `uint256` range because the node conforms to its type: `conformsDynSize`
adds `0 <= |st| <= 2^256-1` under `conforms(⟦T[]⟧, st) ==>`; a fixed length is static (see the table below and
`docs/storage.md` §8b). This is what
closes `storagePopUnknownLength`, `storagePushLengthPositive` and `storagePushReadBack` without a
`require` on the length. The former axiom `sizeNotNegative` (`0 <= select<[int]>(st, size)`
for every `st`) was removed: `save(st, cons(size, nil), -1)` has length `-1`, so it proved
`!(select<[int]>(st, size) = -1)` (`unsound/sizeNotNegativeAnyStruct.key`); no closed proof of
`taclets/`, `contracts/` or the benchmark depended on it. The `cnf_andComm`/`cnf_orComm`
order guards in `FOLStrategy` (`termSmallerThan`, mirroring `key.core`'s `JFOLStrategy`) that
landed with it stay: unguarded, `commute_and` ping-pongs on a succedent conjunction and starves
every positive-cost rule.

### Memory
Source-level memory family covers heap field/index read & write, root aliasing,
fresh allocation (`memoryReferenceDeclFreshAlloc`, with a `new(memory, r)` skolem
branch), fixed-length array allocation (`memoryArrayFreshAlloc`, assignment form
`mv = new T(len);`; `newArrayCapture` first binds a `new` written to a field or index path,
memory or storage, to a fresh memory local, and `newArrayCaptureStorageRoot` one written to a
state variable), primitive-default vs. reference-slot
delete (`memoryRootDeleteFreshRebind` and field/index delete), and lazy
storage↔memory copies via `copy` / `copyMem`. `memoryIndexWriteStorageRefRhsCapture`
captures a storage reference into a fresh memory local before evaluating an indexed
memory destination; the existing write rules retain bounds checks and receiver/index
capture. `newFromCopy` propagates freshness through the copy view, whose allocation
is already recorded by `addM`. Tests check independent array/struct snapshots, allocation
after copies, an impure destination index, and source/destination bounds.
`memoryStorageCopy` handles
`m = <simple storage path>;`, `memoryStorageCopyUnfold` captures a complex
storage RHS in a local storage pointer first; in the other direction
`memoryToStorage{StoreRoot,FieldCopyRoot,FieldCopyField}` and the indexed
terminals `memoryToStorageIndex{Mapping,Array}CopyRoot` — the array form
with the `inBounds`/`outOfBounds` goal pair — save
`copyMem(mtSt, memory, ·)` at the target path. Declarations with initializer
never reach these rules: `memoryLocalDeclInitDrop` (memory-only, the `memory`
keyword in the pattern is matched) rewrites `T memory m = x;`
to `m = x;` (registering `m` as a program variable), so all memory terminals
match plain assignments; only the bare `T memory m;` keeps its one-shot
fresh-allocation semantics. `memoryAssignForms` covers the assignment
forms directly. Memory references are
`Identity`-sorted, not copied `Struct` values; no `push`/`pop`/mapping.
Complex memory receivers are captured first by `memoryIndexRead_unfold_rightFst`
/ `memoryIndexWriteCaptureAllComplexRecv` / `memoryIndexDelete_unfold_leftFst`. These
take a plain `Path[memory,complex]` (no `array` flag): a receiver capture uses no
array structure, and in memory an indexable path is an array anyway — mappings
cannot be memory-located and `bytes`/`string` are not memory reference types. The
`array` flag stays on the rules that do consume it (`memoryIndexWriteArray`,
`memoryIndexReadArray*`, `memoryIndex*Delete`), which emit the `size` bound.
`memoryStructArrayIndex` covers the complex-receiver path.

### Delete
`storageRootDelete`, `storageFieldDelete`, `storageIndexDelete` (mappings) and
`storageIndexArrayDelete` (arrays, with an `outOfBounds` goal that executes `revert();`) save
the sort-free `delAt(storage, path)` marker, resolved on read (see "Sort-free clearing and
copying" below). A deleted collection entry/element therefore keeps its mapping members, like
any other deleted struct (`testDeleteArrayDoesNotResetElementMappingMember`).
The last field of the path decides what is reset: `delField<[alpha]>(st, f)` is field `f` of
`st` after the delete. A primitive sort (`alphaPrim \extends Prim`) collapses to
`defaultValue<[alphaPrim]>` (`int→0`, `bool→FALSE`). A `RefField` or an `at(i)` element becomes
a lazy `delNode` marker, a `FixedField` too (its length is static,
`testFixedArrayDeleteKeepsLength`), and a `MapField` stays as it is (structRules.key). A read
at `StValue` itself is routed by `delFieldStValueCast` (below). `pop()` on an array of mappings
only shortens it (`storagePopSaveMappingElement`, `testPopKeepsMappingElementEntries`).

Every field constant is a `TypedField` carrying its declared Solidity type. Storage types are
sorts: `T[n]`, `T[]`, `mapping<[K, V]>` and one `C$S` per struct, below the markers `FixedArray`,
`DynamicArray`, `Mapping` and `StructType` (`TypeSorts`). Fixed lengths are static
(`docs/storage.md` section 8c, the paper's chapter 13): index bounds come from `\staticLength`,
`sp.length` on a `T[n]` from `storageFixedLengthRead`, and a copy whose source type contains a
`T[n]` reads the source at its sort, `find<[T]>(storage, sp)` (`\hasStaticSort`), whose `size`
`selectOnFixedSortLength` answers and whose children `selectOnFind{Fixed,Dynamic,Mapping,Struct}`
read at their own sort (`#typedSelect`). The constructor starts from `mtSt`; a function assumes
the generated `lenInv(storage)`, whose `conforms(⟦T⟧, node)` atoms (`⟦T⟧` the type tag
`emptyOf<[T]>`, `mtSt` for a type without a dynamic array) state that every reachable dynamic
length is non-negative (`StorageLayout`; `contracts/solidikey/FixedLengths.sol`, `testFixedArrayLength`,
`testFixedElementOfDynamicArrayLength`, `storageShorterStaticCopyClearsTail`). With `|st|` for
`select<[int]>(st, size)`, `st[a]` for `select<[Struct]>(st, a)` and `⟦e⟧` for the element's
tag (`#elemOf`):

| Rule | Where | Effect |
|---|---|---|
| `conformsEmpty`, `conformsOnEmptyStorage` | anywhere | `conforms(mtSt, st)` and `conforms(t, mtSt)` are `true` |
| `conformsStruct` | anywhere | `conforms(⟦C$S⟧, st)` ⇝ one atom per non-trivial member (`#structConforms`) |
| `conformsDynSize` | `conforms(⟦T[]⟧, st) ==>` | adds `0 <= \|st\| <= 2^256-1` |
| `conformsFixedElem`, `conformsDynElem` | array atom `==>`, `st[at(i)]` with `i : int` | adds `conforms(⟦e⟧, st[at(i)])` |
| `conformsFixedElemMap`, `conformsDynElemMap` | array atom `==>`, `st[atMap(i)]` (`atMap : int`) | adds `conforms(⟦e⟧, st[atMap(i)])` |
| `conformsMapElem` | `conforms(⟦mapping<[K, V]>⟧, st) ==>`, `st[at(k)]` with `k : Prim` | adds `conforms(⟦V⟧, st[at(k)])` |

Copies and resets need no node kind: `|save(st, nil, src)| ⇝ #len(src)`
(`selectOnSaveNilLength`), `|delNode(st)| ⇝ 0` (`selectStDelNodeLength`), and the element
rules compare against `#len`, which is `n` for a node whose inferred sort is `T[n]` and the
length cell otherwise; `#typedChild` keeps that sort on the targets the rules create
(`docs/storage.md` section 8c).

`lenInv` is assumed, never proved (`docs/storage.md` section 8c), so these are the only
`conforms` rules. Array atoms hand out conformance at `int` indices only; the `unsound/`
problems of `RulesTest#unsoundWfProblemStaysOpen` are the counterexamples at a `bool` key.
`FixedLengths` also checks constructor default reads, copy independence, shorter-copy tail
clearing before an empty push, and fixed-element storage-to-memory-to-storage copies.
`defVal` is declared `Prim`, so it is both an `StValue` and a `MemValue` and serves storage
and memory alike — the same arrangement `defaultValue<[alpha]>` already has (declared once in
`memoryRules.key`, resolved by `defaultValueInt`/`defaultValueBool` there and
`defaultValueStruct` in `structRules.key`). A separate memory twin is not needed.

`selectOnDelAtCons` defers to `delField<[alpha]>(st, f)` for the reset value, so it inherits
the `delField` split: the concrete `Struct` cases choose by the kind of `f` (`RefField` and
`at(i)` and `FixedField` recurse via `delNode`, `MapField` stays), the default
case is `alphaPrim`-bounded, and the two are disjoint by sort — their
`simplify`/`simplify_enlarging` ranking is performance-only. `defVal` is deliberately distinct
from `delAt`: it resets a location outright, mapping members included, and no delete rule
writes it.

Disjoint, but not exhaustive: `selectOnDelAtCons` instantiates its generic at the *reader's*
sort, and a sort-free copy reads at `StValue`, which is neither `Struct` nor `\extends Prim`.
`delete sp; gsp = sp;` therefore stops at `delField<[StValue]>(…)` until
`delFieldStValueCast` — the twin of `findStValueCast` for that shape — pushes the read's cast
inward: `cast<[alphaSt]>(delField<[StValue]>(st, f))` ⇝ `delField<[alphaSt]>(st, f)`.
The `alphaSt` it binds is the sort the read supplies, so one of the `delField` rules then
matches. Widening `delFieldDefault` to `StValue` would close the same gap by reintroducing the
overlap the paragraph above records; pushing the cast keeps the split. The three
`*DeleteThenCopy` examples all fail without it.

A copy whose source contains a fixed-size array reads the deleted value at its typed sort, so
`selectOnDelAtCons` leaves `delField<[T]>` with `T` a typed node sort such as `int[3]`, which
no `delField` rule matches. `#typedSelect` re-sorts it to `delField<[Struct]>` like `find`,
`select` and `save` (`TypeSortTransformer.untyped`), where `delFieldIndexStruct` and its
siblings resolve it; before, it wrapped the term in `cast<[Struct]>`, which `castDel` removed
again, and `selectOnFind{Fixed,Struct}` and `castDel` alternated until the step limit.
`delFieldIndexStruct` takes any `Prim` key (`at(pk)`), so a `bool`-keyed mapping entry resets
too. The `storageDeleted*Copy` and `storageDeleteBoolKey*` examples pin both.

`save<[T]>(t, p, v)` is `t` with `v` assigned at `p`, and it has the sort `T` of `t`: a write
is `save<[Struct]>(storage, p, v)`, and the leaf at the end of a path has the sort of what it
replaces. That sort is what lets one symbol serve both the write and the copy. Before,
`save(st, nil, v)` was `Struct`-sorted whatever `v` was, so a primitive leaf could not be the
written value, and copies read through a second symbol, `assignSt(old, src)`. Every
storage-to-storage copy (`storageRootWriteCopySource`, `storageFieldWriteCopySource`,
`storageIndexWrite{Array,Mapping}CopySource`, `storagePushValueCopySource` and the three
`…StoreRoot` reads) writes `save<[Struct]>(storage, target, find<[T]>(storage, source))`.
`selectOnSave` walks the target path like `selectOnDelAtCons` and, at the location itself,
leaves `save<[alpha]>(<old value>, nil, <written value>)` at the reader's sort. A primitive
leaf is the written value (`saveNilPrim`); a struct leaf is resolved by what is read from it:
a `MapField` member comes from the old value (`selectOnSaveNilMap`), any other member is again
a leaf one level down (`selectOnSaveNilMember`), and an element `at(i)` takes solc's three
cases (`selectOnSaveNilIndex`). `#typedSelect` re-sorts a `save` to `Struct` like `find` and
`select`, so a leaf of a fixed-array sort does not loop with `castDel`. `saveStValueCast`
pushes a cast from `StValue` into the leaf, as `selectStValueCast` does for a select. The same
leaf sits under a memory-to-storage copy, `save<[Struct]>(storage, p, copyMem(mtSt, memory,
mv))`, so `structMemoryRules.key` reads `copyMem` one
selector at a time (`selectOnCopyMemPrim`, `selectOnCopyMemRef`) beside the whole-path
`findOnCopy`. No `.sol` example can exercise the mapping half — both front ends reject a copy
whose type carries a mapping — so `keyext.solidity.examples/storage/copyKeepsMapping.key` pins it
and the `testCopy*` group of `taclets/` pins the mapping-free half of every leaf rule.

The `…StoreRoot` reads `gsp = sp[i]` take the copied sort from the source element
(`\hasStaticElementSort(sp, …)`), not from the target `gsp`: a static-to-dynamic copy
`uint[] d = m[k]` with `m` mapping to `uint[3]` must keep the source's fixed length, and a
target sort of `Struct` lost it, so from zero storage the copy read as length 0.

Storage copies use the source value from pre-assignment storage, including when a recursive
struct or array is copied onto an ancestor. This models the snapshot behavior introduced in
Solidity 0.8.39. The reverse direction is undefined in Solidity. SolKey uses `inside` to
recognize it and models it as abrupt termination (see [Overlapping copies](storage.md#overlapping-copies)).

`delAt` names its storage argument once, where the `save(st, p, <deleted value at p>)` form it
replaced named it twice. That doubled the storage term at every `push`/`pop`, so a sequence of
them grew exponentially: `SolcArrays.pushThenPopRestoresLength` peaked at a 6183-node sequent,
93% of it under the deleted-value marker. It now peaks at 589 and proves in 1.1s instead of 4.1s.

**Stores can defer their sort; reads cannot.** A stored value is read later, and the read
supplies the sort through its cast. A read rule has to *produce* a value of the target
variable's sort, and nothing in the taclet language names that sort — so every primitive
read rule recovers it with a matching-time varcond: `\hasSort(sp, \sort(alphaPrim))` on
`storageRootReadSelect`, `\hasFieldSort` on `storageFieldReadFind`, `\hasElementSort` on
the `storageIndexRead{Array,Mapping}Find` variants, and the memory twins
(`\hasMemoryFieldSort` / `\hasMemoryElementSort`) on `memoryFieldRead` /
`memoryIndexReadArrayValue`. `alphaPrim \extends Prim` keeps a struct-typed match
inapplicable rather than mistyped. The store-position copies (`storageRootWriteCopySource`
and the `…StoreRoot` rules) carry the value as sort-free `find<[StValue]>` inside `save` instead; `size` reads and
all arithmetic contexts keep `find<[int]>`, since every numeric Solidity type shares the
`int` carrier sort (only `bool` has a distinct primitive sort).

### Capture partition (non-simple RHS / index, storage.md Steps 1–2)
Non-simple constituents are hoisted into fresh locals by a disjoint rule family,
partitioned by the RHS's *static type* so each capture picks the right variable
kind:
- **Value RHS** (`NonSimpleExpression[primitive]`: operator-shaped,
  primitive-typed, not path-shaped) → fresh plain `Variable`. The
  `…ValueRhsCapture` rules; the field and index ones are location-neutral.
- **Reference-path RHS** (`Path[…,complex,reference]`) → fresh storage/memory
  alias. The `…RefRhsCapture` / `…CaptureSrc` rules. Primitive-typed complex
  paths are excluded (they go through the value-read captures below).
- **Value path RHS into a non-simple target** (paper `unfold_rightSndResult`):
  `storage{Field,Index}Read_unfold_rightSndResult`,
  `memory{Field,Index}Read_unfold_rightSndResult` — `nlhs = sp.a;` /
  `nlhs = sp[se];` with `nlhs : Path[complex,primitive]` capture the read into a
  value temp, then the plain write rules fire. `memoryToStorageFieldCopyField`
  is restricted to reference-typed members by its
  `\hasMemoryFieldSort(b, \sort(alphaId))` varcond so primitive members take
  this route instead.
- **Non-simple index and non-simple receiver** (paper `unfold_leftSnd` /
  `unfold_leftFst` / `rightSndIndex`). A write `op(recv, i) = rhs` is decomposed
  by three rules partitioned on which constituent is not yet simple, each
  capturing in the EVM's order — **right-hand side, then receiver, then index**:
  - **Rule 1, field write with a complex receiver** (`Path[…,complex]`):
    captures the RHS and aliases the receiver. `nsp.a = e;` ⟹
    `rvType rv = e; aliasType storage sp = nsp; sp.a = rv;`. Five members, the
    `…Field…_unfold_leftFst` rules, one per location × primitive/reference RHS.
  - **Rule 2, index write with a non-simple receiver or index**: ten
    `…CaptureAll{ComplexRecv,NonSimpleIndex}` rules, two per RHS kind, which capture RHS, receiver and index
    in a single application. `p[ie] = e;` ⟹ `rvType rv = e;
    aliasType storage sp = p; pvType pv = ie; sp[pv] = rv;`. The receiver is
    snapshotted even when it is simple: a local storage pointer can be
    reassigned by the index expression, and the write must land where the
    receiver pointed before the index ran. `…ComplexRecv` takes a
    `Path[…,complex]` receiver and any index, `…NonSimpleIndex` a
    `Path[…,simple]` receiver and a `NonSimpleExpression` index; the split
    keeps them off the fully simple `sp[se] = e` (which they would re-match
    forever) with sorts alone, no varcond. On
    `nsp[se] = rhs` the index temporary is redundant, a few extra nodes.
  - **Rule 3, receiver and index simple, RHS non-simple**: the RHS capture
    rules of the two bullets above, plus the root-target
    `storageRootWriteValueRhsCapture`.

  Examples: `indexWriteBothImpure{StorageRef,MemToStorage,MemoryValue,MemRef}`
  cover the both-impure shape for every RHS kind.

  What differs between the members of a rule is only the *declaration* the
  capture emits, which follows the right-hand side's kind: `T rv = e;` for
  `Expression[primitive]`, `T storage rv = src;` for `Path[storage,reference]`,
  `T memory rv = src;` for `Path[memory,reference]`. `Expression[primitive]` is
  primitive-typed and not a *complex* path; a complex path such as `p.age` has
  its own receiver resolved by the read unfolds first, which also evaluates it
  ahead of the target.

  The value snapshot is what keeps the order: without it the calculus proves
  `a[0] == 1` for `a[i++] = i;` where the EVM writes `0`, and relaxing the
  receiver sort without it reproduces the Lean model's `fieldWrite_not_sound`
  evaluation-order bug (`lean/solidity/…/Counterexamples/EvaluationOrder.lean`).
  A reference source needs no snapshot for order — a reference is bound, not
  read — but is captured anyway, so one rule covers a source of any shape.

  Reads and deletes have no right-hand side and capture receiver then index
  (the `…_unfold_rightFst` / `…_unfold_rightSndIndex` rules).
  A non-simple index under a compound assignment (`a[i++] += x`) still has no
  capture rule; a compound assignment with an impure *receiver*
  (`persons[i++].age += i`) is handled, its RHS snapshotted like Rule 1's.

  **Nesting recurses; it is not enumerated.** `PathSVSort.classify` places no
  purity requirement on an index, so `matrix[i++]` is an ordinary
  `Path[storage,complex]` and the same rules apply at every level. The alias
  declaration a capture emits is stripped to a plain assignment by
  `*DeclInitDrop`, which re-enters the unfolds — so each step peels one level
  and the decomposition reaches any depth (`matrix[i++][i++] = k`,
  `testNestedIndexWriteImpureReceiverAndIndex`).
  **No depth-keyed rule belongs in this file**; `grep '\]\['` over
  `solidityProgramRules.key` must stay empty.

  Soundness rests on the capture order, not on the sort: no rule evaluates a
  receiver before its right-hand side, and no `Path` SV lacking the `simple`
  flag is ever lowered into a term or an update. The binary operand rules follow
  the same principle one level down — the right operand is captured before the
  left, matching solc (§Tier-1 expression operators, "Operand evaluation
  order"). The one rule that emits such a
  path twice is `ternaryToIfStorage`, whose two occurrences are in mutually
  exclusive `if`/`else` branches, so the path is resolved exactly once per trace.

  Their `// generalization:` comments are checked by `RuleGeneralizationTest`, so
  the storage and memory halves cannot drift apart again.
Also `storageIndexReadMappingStoreRoot` closes the paper's §11 table
(`gsp = sp[i]` for mappings, no bounds branch).

### Paths and lowering
Path SV sorts: `StoragePath`, `SimpleStoragePath`, `ComplexStoragePath`,
`MemoryPath`, `SimpleMemoryPath`, `ComplexMemoryPath`, plus precise
`Path[...]` with comma-separated flags (`storage`/`memory`, `simple`/`complex`,
`root`/`field`/`index`, `array`/`mapping`, `primitive`/`reference`,
`local`/`global`). Roots are simple; member/indexed paths and no-arg `arr.push()`
are complex. The sort places no purity requirement on an index, so
`matrix[i++]` is an ordinary complex path; what keeps "lowerable by
`convertToLogicElement`" intact is that only `simple`-flagged Path SVs ever
occur in a term or update position, and a simple path is a root. The
`primitive`/`reference` flags filter by the path's
static type; for index expressions rebuilt during taclet instantiation the type
is re-derived from the base's element type (`PathSVSort.typeOf`).
`NonSimpleExpression[primitive]` filters non-simple expressions to
operator-shaped, primitive-typed, non-path ones (`NonSimpleExpressionSVSort`), and
`NonSimpleExpression[reference]` to the non-path ones of struct or array type
(`new T[](n)`, a call returning memory or storage);
`SimpleExpression[primitive]` analogously restricts literals/variables to
primitive static type (`SimpleExpressionSVSort`); `Expression[primitive]`
(`ExpressionSVSort`) is the union a capture rule needs — primitive-typed and not
a *complex* path, so literals, primitive variables, operator expressions and
bare contract roots, but not `p.age`. Path schema
variables used directly in `\replacewith`/`\add` term
positions lower to logic `List` terms automatically; indexed segments lower to
`at(index)` (sort `Field`); `arr.length` lowers to the `size` field. A `push()`
path is only ever captured via `\newTypeOf`, never lowered directly.

### `try` / `catch` (external calls)

The callee of an external call is never executed: its effect is havocked, so a reverting call
changes nothing and its rollback needs no rule. `tryCallNoCallbackBox` and
`tryCallWithCallbackBox` (under the `transferSemantics` choice) therefore split a `try` into one
goal per outcome:

| Goal | `noCallback` | `withCallback` |
|---|---|---|
| `invariant on exit` | — | `CInv(storage, net)` |
| `call succeeded` | the success block | `{storage, net := fresh}(CInv → …)`, then the success block |
| `Error caught` / `Panic caught` / `other failure caught` | that clause's block, state unchanged | same |

A `revert` inside any of these blocks is not caught: after the split it is an ordinary
statement and `revertBox` closes its goal.

An external call outside `try`, `c.f(..);` or `v = c.f(..);`, takes the `call succeeded` goal
of the same split under the box: `externalCall[Value]NoCallbackBox` continues with the state
unchanged, `externalCall[Value]WithCallbackBox` with fresh `storage`/`net` under `CInv` and an
`invariant on exit` goal; a returned value is a fresh constant of the target's type. A
reverting callee reverts the whole transaction, which the box discharges. A storage target is
captured first (`externalCallValueCapture`). Under the diamond the call stays unsupported,
since an unknown callee may revert.

The rule needs a fixed shape, so both parsers build every `TryStatement` through
`TryStatement.of`:

- the `returns (T v)` variables and each clause's parameter become declarations without an
  initializer at the head of their block, so `valueDeclSkip` leaves them unconstrained;
- the clauses are ordered `Error`, `Panic`, other (`catch (bytes memory d)` and bare `catch`);
- a missing `Error`/`Panic` clause gets the other clause's block, and a missing other clause
  gets `{ revert(); }`, which is the revert passing on to the caller.

A taclet then matches `try s#call s#body catch Error s#eb catch Panic s#pb catch s#ob`, the
form the pretty printer prints. `s#call` has the `ExternalCall` sort: `e.f(a1, …)` of a
non-builtin function, whose receiver and arguments are literals, variables, state-variable or
member reads, or contract conversions `C(e)` of those, so evaluating them cannot revert or
have side effects.

Only the **box** is covered. A call to an address without code, and return data that does
not decode, revert in the caller, and no catch clause catches that; such a revert is vacuous
in a box but would be an extra failing goal in a diamond. A diamond `try` therefore matches
no rule. Examples: `tryCall*` in `taclets/Payments.sol`, which call `Payments(owner).tryCallee*`.

### `send` and `call{value: v}("")`

`ok = a.send(v)` books the same ledger debit as `transfer`, but a failure binds `false` instead of
reverting. Each rule adds a `send failed` goal, `{ok := FALSE}`, where nothing else changes:

| Goal | `noCallback` | `withCallback` |
|---|---|---|
| `non-negative amount` (diamond only) | `0 <= v` | same |
| `invariant on exit` | — | `{net := debit} CInv(storage, net)` |
| `send succeeded` | `{net := debit \|\| ok := TRUE}` | `{storage, net := fresh \|\| ok := TRUE}(CInv → …)` |
| `send failed` | `{ok := FALSE}` | same |

The rules are `sendNoCallbackBox`/`sendNoCallbackDiamond`, `sendWithCallbackBox`/`sendWithCallbackDiamond`,
and the capture rules `send_unfold_leftFstReceiver`/`send_unfold_rightSndArgument`. They match the
assignment `s#pv = s#sadr.send(s#se)` that `localValueDeclInitDrop` leaves behind `bool ok = …;`.

`call` gets no rules of its own. Gas is not modeled, so `call{value}` follows the
`transferSemantics` choice just like `transfer` and `try`. `SolJSONParser.parseValueCall` lowers
the one supported shape, `(bool ok, ) = a.call{value: v}("")`, to `bool ok = a.send(v);`. Every
other `call` (a second option such as `gas`, non-empty data, a used `bytes` result, or no
`{value: …}`) is a `SolidityParseException`: tuples are assigned only from tuples and internal
calls (see "Function-body inlining"). Examples:
`send*` and `callToSender` in `taclets/Payments.sol`, and `contracts/solidikey-plain/obligations/net-send-simple.key` and
`contracts/solidikey-plain/obligations/net-call-withcallback-simple.key`.

### Loops (`while`, `for`, `do … while`, `break`, `continue`)

`whileUnwind` executes normalized loops. Normalization is performed by the function-body
expansion metaconstruct or by the `loopNormalize` execution taclet.

`LoopLowering` runs in `ExpandFunctionBody` right after `ReturnLowering`, so it sees only bare
`return;`. It leaves a `while` whose body has no `break`, `continue` or `return`, recording the
abrupt completion in fresh `bool` flags as solidity-lean's `docs/loops.md` does.

`loopNormalize` also invokes `s#normalize_loop` during proof execution. Its precondition is
an active `for`, `do … while`, or `while` containing an unhandled `break`, `continue`, or
`return` outside nested function frames (`NormalizableLoop`, a program schema-variable sort).
It replaces that loop by the same flag-based normalization below, preserving its loop spec.
This executes loops introduced by modifier expansion without parser lowering. A normalized
`while` no longer matches, so normalization terminates. Nested function/modifier frames are
return boundaries: a body return inside a modifier loop completes the body invocation and
then resumes the modifier's loop iteration. A modifier return instead exits its own frame.

| Source | Lowered |
|---|---|
| `break;` / `continue;` / `return;` in a loop body | `brk = true;` / `cnt = true;` / `ret = true;`, the rest of the block dropped |
| a statement that may set a flag, then `rest` | `s; if (!flag…) { rest }`, testing only the flags `s` may set |
| `while (c) body` with `break`/`return` | `bool brk = false; while (!brk && !ret && c) { bool cnt = false; body }` |
| `for (init; c; upd) body` | `{ init; while (c) { body if (!brk && !ret) upd; } }`, so `continue` still runs `upd` |
| `do body while (c)` | `{ bool first = true; while (first \|\| c) { first = false; body } }` |
| `do body while (c)` with a loop spec | `{ body if (!brk && !ret) while (!brk && !ret && c) body }`: the first iteration is peeled |
| a loop with a `return` | `ret` is shared by nested loops; the outermost is followed by `if (ret) return;` |

A flag is created only when used, so a loop without `break`/`continue`/`return` keeps its
condition. A missing `for` condition is `true`. A `break`, `continue` or `return` inside a `try`
inside a loop is rejected. `ForInit` holds a statement, so `for (uint i = 0; …)` parses on both
the solc-JSON and the ANTLR path.

`whileUnwind` (rule set `loop_expand`) unwinds one iteration:
`while (c) body` → `if (c) { body while (c) body }`. The condition is evaluated again in every
copy (`ifUnfold` captures a non-simple one), and a local declared in `body` is declared again,
as solc re-initialises it. The strategy unwinds under `LOOP_EXPAND` and `LOOP_INVARIANT` (the
default) and never under `LOOP_NONE`, so a loop with a statically known trip count runs to its
end. Examples: `taclets/Loops.sol`, and `doWhileFalseRunsBodyOnce` /
`forLoopOverArray` in `semantics/SolcControlFlow.sol`.

**Loop invariants.** A loop with a symbolic bound needs `///` clauses directly above it:

```solidity
/// @custom:key invariant 0 <= i && i <= values.length && c == i
/// @custom:key decreases values.length - i
for (uint i = 0; i < values.length; i++) { c = c + 1; }
```

The expression language is that of the function specifications (`keyext.solidity.examples/
README.md`, "Specification expressions"), with the `uint`/`int`/`bool`/`address` locals and
parameters in scope at the loop as variables; several `invariant` lines are conjoined. The
parser scopes names by block (`SolJSONParser.scoped`) and reads the spec before the loop body,
so a local declared in the body or in a closed block does not capture a name. A loop in an
internal or private function or in a modifier takes a spec too: the spec names its function by
its own `FunctionDefinition` or `ModifierDefinition` node (`SolidityOutline.functionOf`). solc
drops comments inside a function body, so `SolcParser` hands the source to `SolJSONParser`,
which reads the `///` lines above the loop's `src` offset into a `LoopSpec` on the
`LoopStatement`. The spec binds each source name to the program variable it denotes;
`CreatingASTVisitor` carries it through rebuilds, `ProgVarReplaceVisitor` renames its bindings
(inlining, clashing declarations), and `LoopLowering` moves it to the `while` it produces, so
the invariant of a `for` holds at the head of that `while`. A `do … while` with a spec has
its first iteration peeled, so its invariant holds after each run of the body that goes on to
the condition, not before the first one: an unpeeled `first` flag would be anonymised at the
head and unnameable, and no invariant over the program could then rule out a second run of the
body from a state where `c` is false. A `break` or `return` exit proves the continuation
directly, under the box and the diamond alike. `LoopSpecCompiler` compiles the clauses
when the rule fires, against the variables' current names.

| Rule | Goals |
|---|---|
| `whileInvariantBox` | `inv`; `#loopAnon(while (c) body, (inv & !broke) -> [bool b = c;]((b = TRUE -> [body]((!broke -> inv) & (broke -> [c# #c] post))) & (b = FALSE -> [c# #c] post)))` |
| `whileInvariantDiamond` | `inv`; `#loopAnon(while (c) body, (inv & !broke) -> <bool b = c;>((b = TRUE & dec = v -> <body>((!broke -> inv & <b = c;>(b = TRUE -> 0 <= dec & dec < v)) & (broke -> <c# #c> post))) & (b = FALSE -> <c# #c> post)))` |

- `\getInvariant(cond, body, inv)` / `\getVariant(cond, body, dec)` find the matched loop in
  the context program by its condition and body, and fail when it has no clause, so a loop
  without `invariant` (or, under the diamond, without `decreases`) is unwound instead.
- `\getLoopBreak(cond, body, broke)` binds `broke` to this loop's generated break or
  return flag being `TRUE`, or `false` when it has neither. `LoopSpec` carries the flags
  through AST rebuilding and variable renaming. Both rules assume `!broke` only at an arbitrary normal loop head
  (the lowering declares the flag `false` just before the loop and re-enters only after an
  iteration without a break); after executing the body they require the invariant (and, under
  the diamond, the decrease) for normal/continue completion and the original continuation for
  a break. Break paths need not preserve the invariant nor decrease the variant. Nested loops
  keep separate flags, and the existing lowering runs a `for` update after `continue` but
  skips it after `break`. This follows Java KeY's traditional invariant rule's completion
  split. A `return` exits like a `break`: the shared `ret` flag is part of `broke`, so the
  returning iteration proves the continuation (`if (ret) return;`, or the guarded rest of an
  outer iteration) with the returned value it assigned, instead of re-establishing the
  invariant from an anonymised `ret`.
- `#loopAnon` (`LoopAnonTransformer`) gives a fresh constant to what `LoopFrame` says the
  condition and the body may change: the locals they assign or declare (the lowering's flags
  included), `storage` when they write a non-local, and `net` and `storage` when they call
  anything but `require`/`assert`/`revert` or an internal `pure`/`view` function. A called
  internal function is walked with its modifiers (their arguments and bodies), transitively,
  so a write through a memory parameter in a callee's modifier counts as a memory write. A loop that only reads
  storage keeps every storage fact. The condition runs in every iteration, so it is framed
  too: framing the body alone proved `assert(i == 0)` after `while (i++ < 3) {}` with
  `invariant true` (`unprovableInvariantConditionSideEffect` in `taclets/`).
- A loop whose condition or body allocates or writes memory gets no invariant rule
  (`LoopFrame.memory`, checked on the whole loop): the memory heap is not anonymised.
- The lowered body has no `break`/`continue`/`return`, so it runs without its context; a
  `revert` in it closes the goal through `revertBox`/`revertDiamond`.
- The variant is measured at one point of every iteration: just after the condition has run
  and held. `v` fixes it there, inside the `b = TRUE` branch, and it is compared at the same
  point of the next iteration, after the body and the next run of the condition. So it must
  decrease only when the loop goes on: the iteration a `break` ends need not decrease it, and
  the last iteration may leave it negative. `0 <= dec` is checked because an arbitrary
  arithmetic result is not known to be non-negative. Fixing `v` at the head, before the
  condition, compared two different points: a condition that lowers the measure and a body
  that restores it passed every check, and `assert(false)` after a loop that never ends
  closed (`unprovableVariantConditionLowersBodyRestores` in `taclets/`, which runs out of
  gas on the EVM). Measuring at the head on both ends instead would make the `break`
  iteration decrease the variant (`invariantVariantSkipsBreakIteration` stays open then).
- Integers are unbounded, so anonymised locals need no range facts. Generated obligations
  assume every integer, address and enum input parameter lies in its type's range; array
  lengths are bounded below by
  `lenInv(storage)`, assumed for the anonymised state (`#loopAnon`) and not part of the
  invariant to prove.

Examples: the `Loop invariants` section of `taclets/Loops.sol`, including break exits outside the
invariant, `for` updates after continue, false postconditions, and a `\forall` over the
written prefix of a storage array. That one needed `cnf_orComm` to get KeY-Java's guards back
(`FOLStrategy`): bound only by `termSmallerThan`, it cycled with `shift_paren_or` on a
three-literal clause under a quantifier.

## End-to-end examples (the `test*` functions)

`taclets/` holds 64 end-to-end `test*` functions driven by `PaperTestExamplesTest.java`;
each is called with postcondition `true`, the obligations being carried by in-body `assert`s.
The other 223 functions are the focused starters run by `TacletStarterExamplesTest`.

**Passing (most close automatically):** storage write/read, nested + deep copy,
aliases, mapping read/write/delete, struct-`delete` preserving mapping members
(`testStorageStructDeleteSkipsMappingMember`), mapping-element struct deep copy
(`testStorageMapStructCopy`); the full push/pop family
(`testStoragePush*`, `testStorageComplexReceiverPush*`, `testStorageArrayReadWrite`,
`testStorageEvaluationOrder`, `testMemoryEvaluationOrder` — RHS-before-LHS index
order, and `test{Storage,Memory,Nested}IndexWriteImpureIndex*` for the value
snapshot an impure index forces); memory aliasing,
delete, and inc/dec in array indices (`testMemoryUintArray*`); cross-location
storage↔memory copies. Push examples assume a fresh-slot precondition
(`require(tokens.length == 0);` under `/// @custom:key box`) since execution starts from
unconstrained symbolic storage.

**Dropped — missing taclet support:**
- `testStorageArrayPushPop` — `tokens.push(Token(42));`, struct-literal `Token(42)`
  not parsed (no push-struct-value taclet). It had no `taclets/` function and was
  removed with the `.key` files.

## solc semantic-test ports (`keyext.solidity.examples/semantics/`)

Six contracts porting the Solidity compiler's own semantic tests
(`ethereum/solidity`, `test/libsolidity/semanticTests/`) into the `require`/`assert` style, run
by `SolcSemanticsExamplesTest` — an external cross-check of the calculus against a description
of the language SolKey did not write. Provenance table, adaptation rules and the not-ported
families are in `keyext.solidity.examples/semantics/README.md`.

The initial port found seven gaps no `taclets/` example reached. Its examples remain
regression tests, including expected-open default-value assertions under symbolic tail storage.
See "Rules added or corrected by the solc port" below:

- `++`/`--` and `+=` **as a statement on a local variable**; and a **non-simple RHS in a
  compound assignment** at any location (`total += a * 16;` was open for storage too).
- **Indexing a storage alias of a primitive-element array** (`uint[] storage ref = arr;
  ref[1]`).
- **Whole-value copy into an array or mapping element** (`pairs2[0] = src;`,
  `arrayMap[0] = row;`), which raised a `TermCreationException`.
- **`?:` over memory references assigned into a storage target**, a `SolJSONParser` typing bug.
- **A freshly pushed slot stays symbolic** — length-only `push` intentionally leaves its
  previous contents unchanged; zero assertions need a justified clear or precondition.

Two more are worked around in the examples rather than fixed: `SolJSONParser` throws on a
**self-recursive struct type** (`struct s2 { mapping(k => s2) recursive; }`), and a **mapping
that is a struct member has to be bound to an alias before it can be indexed** (`map[4].z`
closes where `nested.recursive[4].z` does not).

### Rules added or corrected by the solc port

- `local{Pre,Post}{in,de}crement` — `++`/`--` on a local as a statement of its own, the twins
  of `storageRoot{Pre,Post}{in,de}crement`. The pre-existing `localDecl…`/`localAssign…` rules
  only cover the result forms (`uint p = a++;`).
- `local{Add,Sub,Mul,Div,Mod}Assign` — compound assignment on a local; `/=` and `%=` carry the
  same zero-denominator revert branch as their storage twins.
- `{add,sub,mul,div,mod}AssignValueRhsCapture` — hoist a non-simple RHS out of a compound
  assignment. Location-neutral (an `Expression` target, like `fieldWriteValueRhsCapture`), so
  one rule per operator covers local and storage root/field/index targets.
- `{add,sub,mul,div,mod}Assign{Storage,Memory}PathRhsCapture` — the same for a primitive path
  RHS, which `NonSimpleExpression` excludes: `pot += other;`, `m_a *= m_a;`, `x += xs[0];`
  read the path into a fresh local first. The storage form takes `Path[storage,primitive]`, the
  memory form `Path[memory,complex,primitive]`; a value local is neither, so the captured
  `lhs op= pv` does not match again.
- `memory{Field,Index}Read_unfold_rightSndRootResult` — a state variable assigned from a memory
  field or element (`x = xs[0];`): the `_rightSndResult` twins take only a complex target, and
  `memory{Field,Index}Read` only a `Variable`, so the read goes into a local first.
- `ternaryToIfStorage` — the `ternaryToIf` twin for a storage-path target, which is not a
  `Variable`.
- `storageIndex{Read,Write}{Array,Mapping}*` no longer require the `global` flag. They
  were the only members of the index family that did, which left a `simple`+`local` alias root
  matching no rule. (Their former `_decompose` twins for a complex receiver are gone: the
  receiver is now aliased by `storageIndex{Read,Write}_unfold_{rightFst,leftFst}`.)
- The index-write *save* rules now take `SimpleExpression[primitive]` for the value, as
  `storageRootWriteStore` already did. With an unrestricted `SimpleExpression` a storage-alias
  variable matched and `save(…, path)` was built ill-sorted.
- `storageIndexWrite{Array,Mapping}CopySource` carry the copied value sort-free, as
  `find<[StValue]>`, instead of hard-coding `int` / `Struct` — the sort arrives with the
  read (see "Sort-free clearing and copying").
- Empty-push rules change only `size` and preserve the appended slot. `storagePopSave`
  still clears the removed slot with `delAt`, so pop-then-push defaults and nested mapping
  preservation remain provable. Array deletion clears only the original valid range.
- `SolJSONParser.parseConditional` types a `?:` from its branches instead of always `bool`,
  matching `SolidityToKeyConverter`. The wrong type made a reference-valued ternary look
  primitive, so it was captured into a `bool` temp and symbolic execution stalled.

## Function-body inlining

Two rules (in `solidityProgramRules.key`, so examples need not declare them) inline a call,
anywhere in the program (`c# … #c`), via the `ExpandFunctionBody` transformer:

- `functionBodyExpand` matches a `FunctionBodyStatement` (`FunctionBody` sort): the `.key` form
  `r = f(a)@C;` / `(q, , r) = f(a)@C;`, and a `.sol` tuple assignment or declaration whose value
  is a call, `(q, r) = f(a);`, which `SolJSONParser` builds directly.
- `internalCallExpand` matches an expression statement `f(a);` or `lhs = f(a);` calling a
  function of the contract (`InternalCall` sort: the callee is a `FunctionReference` to a
  declaration with a body whose modifiers can all be inlined, so `require`/`assert` do not
  match). A declaration `uint y = f(a);` reaches it through `localValueDeclInitDrop`, and a
  call nested in an expression (`f() + 1`, `a[f()] = g()`) through the operator unfolds, which
  capture it into a temporary first. The receiver of a push or pop, `f(a).push()`, is the
  `InternalCallExpression` sort: the same callee, returning one storage reference;
  `storage{Push,PushValue,Pop}_unfold_leftCallReceiver` bind it to a storage alias, which
  `internalCallExpand` then fills.

For a conditional callee `(condition ? f : g)(args)`, `internalCallExpand` first emits
an `if` selecting `f(args)` or `g(args)`, preserving the assignment target when present.
Only the selected call executes; ordinary body expansion then handles it. The parser
preserves the conditional-call AST. Examples: `conditionalCallee` and `conditionalCalleeEffects`.

The transformer emits

```
T0 p0 = arg0; ... Tn pn = argn; R0 r0 = d0; ... Rm rm = dm; function-frame { <body> } t0 = r0; ... tm = rm;
```

where `ti` are the call's targets: none for a bare call, one per return value otherwise, and no
assignment for a discarded component. An unnamed return value gets the fresh name `reti`. A
return variable starts at `di`, its type's default, as in Solidity: the
`ParserUtils.defaultValue` an uninitialised local gets (`0` for an integer, enum or `address`,
`false` for a `bool`). One of any other type is declared without a value, so a memory one is
freshly allocated and empty (`memoryReferenceDeclFreshAlloc`). A path that never assigns a return
variable therefore returns the default (`returnInThenBranchElseIsDefault` and its neighbours).

**Modifiers are wrapped around the frame** (`ModifierInlining`), the first listed outermost, so
`f() m1(a) m2` becomes

```
{
    T q = a;
    function-frame {
        <m1 prefix>
        function-frame {
            <m2 prefix>
            function-frame { <body> }
            <m2 suffix>
        }
        <m1 suffix>
    }
}
```

Each application declares the modifier's parameters fresh at its entry, so its arguments are
evaluated when it is entered, after the code of the modifiers outside it. Modifier argument
expressions are AST children of `ModifierReference`, so reference completion resolves calls
inside them and visitors can rename their variable references.

Each modifier body runs inside its own `function-frame`, nested outside the frames of the
remaining modifiers and the function body. The existing `functionFrameReturn` and
`functionFrameEmpty` taclets therefore handle modifier completion too: a body return resumes
its modifier suffix, and a modifier return resumes the enclosing modifier suffix.

Every `_;` receives a separate copy of the remaining continuation. Its declared locals are
freshened per copy; the enclosing function's parameters and return variables remain shared.
Consequently, a return from the first body invocation does not suppress a later placeholder,
and accumulated named returns survive subsequent invocations. An inner modifier's arguments
are evaluated again whenever an outer placeholder enters it. A conditional placeholder may
be skipped entirely, leaving the function's return defaults intact.

A modifier is inlinable when its declaration resolves, argument arity matches, and its body
contains at least one placeholder. Multiple placeholders and bare modifier returns are
supported. A bodiless modifier remains unsupported. Top-level obligations use the same
transformer as internal calls. No modifier expansion occurs in the parser.

Modifier loops remain in the expanded AST until the `loopNormalize` taclet executes them;
see "Loops". Examples include `modifierRepeatedReturnAndLocals`, `modifierReentersArguments`,
`modifierSkippedPlaceholder`, `modifierTakenPlaceholder`, `modifierReturnResumesOuterSuffix`,
`modifierLoopBodyReturnStaysInFrame`, `modifierWhileJumps`, and `modifierDoWhileJumps` in
`taclets/`. The eleven obligations of the former `open/SolcModifiersOpen.sol` now live in
`semantics/SolcModifiers.sol`, including argument evaluation order and stacked modifier returns.
The two modifier-return branch examples of `open/SolcSmtControlFlow.sol` now live in
`semantics/SolcSmtControlFlow.sol`.

**Tuples are never terms.** A tuple of `n` values is `n` program variables, each of its own
sort, so no tuple sort exists and every component is handled by the ordinary rules.

**`return` completes the innermost function frame.** `FunctionFrame` (printed and parsed as
`function-frame { … }`) is a `ProgramPrefix` like `Block`, so every `c# … #c` rule executes the
statements inside it; it is not a `Block`, so no block rule matches it. `ProgramContextAdder`
rebuilds a frame as a frame and `TacletIndex` counts it as a prefix class. When the body is
inlined, `ReturnLowering` turns every `return e;` into `{ r0 = e; return; }`, so the rules only
ever see a bare `return;` (one inside a loop is then turned into a flag, see "Loops"):

- `return (e1, …, en);` becomes `{ r1 = e1; …; rn = en; return; }`. When a value reads a return
  variable (`return (y, x);` with `returns (uint x, uint y)`), all values go through temporaries
  first, `T1 x_ret = e1; …; r1 = x_ret; …`. `return;` keeps the named returns as assigned. A
  `return` is found in any statement (`if`, nested block, `try` branch); expressions are not
  searched, so a callee's `return` reached through a `FunctionReference` is left alone.
- `blockReturn`: `{ return; rest }` → `return;`, dropping `rest` and moving the `return` out one
  block at a time.
- `functionFrameReturn`: `function-frame { return; rest }` → nothing; execution continues after
  the frame, with the target assignments `ti = ri`.
- `functionFrameEmpty`: a frame whose body ran to its end without `return` is dropped.

Since `blockReturn` never matches a frame, a callee's `return` cannot complete its caller: each
inlined call has its own frame. `revert` needs no frame rule, because `revertBox` /
`revertDiamond` close the goal for the whole transaction. A `.key` program that writes `return;`
outside any frame is stuck.

**Tuple assignments are desugared by the parsers** (`TupleAssignment`), in solc's order:

1. The values, left to right, each into a temporary, so `(a, b, c) = (b, c, a);` permutes. A
   value that is a storage struct or array gets a `storage` temporary, a reference, so it is
   copied when it is stored, not when it is evaluated: `(x, y) = (y, x)` on storage structs is
   `y = x; x = y;`, not a swap (solc warns about it). A call or conditional counts as storage
   when solc types it `storage pointer`/`storage ref` (the parser records these). A discarded
   component is still evaluated (`(a, ) = (1, i++)` increments `i`); only literals and
   variable reads are dropped.
2. A storage reference stored into a `memory` target is copied to a `memory` temporary once all
   values are evaluated, as solc converts the value tuple to the target types.
3. The locations the targets denote, left to right: a non-literal index or mapping key (unless
   it is a variable no target writes), a `memory` base that is not a plain local, and a base
   variable that is itself a target, or a call or conditional, are put in temporaries.
   `(i, xs[i]) = (1, 5)` writes `xs[old i]`. A storage target that indexes an array, in a tuple
   that also copies a struct or array into storage, is read into a temporary too, so its bounds
   check sees the old length: `(a[0], a) = (5, b)` with `a` empty reverts.
4. The stores, right to left, so with a repeated target the leftmost value is the one left:
   `(y, y) = (1, 2)` leaves `y == 1`.

A declaration `(uint a, , bool b) = (4, 5, true);` declares the variables and assigns them
directly, since a new variable cannot occur in its own initializer or repeat; a storage
struct or array value for a `memory` variable takes the temporary path above. A tuple is
assigned from a tuple or from a call of a function of the contract; anything else (an external
call returning a tuple) is a `SolidityParseException`. From a call, `ExpandFunctionBody` runs
steps 2 to 4 on the callee's return variables after its frame, and `return g();` with a
tuple-returning `g` becomes `(r1, …, rn) = g(); return;` (`return c ? g() : h();` becomes an
`if` over the two).

Remaining constraints:

- **Overloading.** A `.sol` call names its callee by solc's declaration id, so overloads
  resolve as solc resolves them. A `.key` call `f(a)@C` picks among the functions named `f` by
  arity, then by argument kind (integer/address, `bool`); two overloads with the same arity and
  kinds (`uint8` vs `uint256`) are an ambiguity error. Each public overload gets its own
  obligation, named by its signature (`f(uint256,uint256)`) wherever the bare name is
  ambiguous; `--function f` is refused then and lists the signatures.
- **Returns of other types start unconstrained**: `R ri;` is skipped by `valueDeclSkip`.

Examples: the `internalCall*`, `return*`, `tuple*`, `overload*` and `modifier*` functions in
`taclets/`.

**Declarations outside the contract.** `SolJSONParser` reads the file-level declarations and
every library before the contracts:

- A `constant` (of a contract, inherited, written `C.K` or `L.K`, or at file level) is replaced
  at each read by its initializer expression; it is never read from storage. Initializers are
  parsed on first use, so a constant or state-variable initializer may name a constant, a state
  variable or a function declared after it; state variables still initialize in declaration
  order.
- A literal-only `BinaryOperation` or `UnaryOperation` (solc types it `int_const N`) is the
  literal `N`: solc evaluates it exactly as a rational, so `7 / 2 * 2` is `7`, not `6`. The
  value is read from the type identifier `t_rational_N_by_1`, which solc never abbreviates.
- In a specification a constant is its compile-time value (`SolidityConstants.valueOf`): a
  literal, a conversion, `type(T).min`/`max`, another constant, or arithmetic over these whose
  result fits its type, of type integer, address or bool.
- A user-defined operator (`using {f as +} for T global`) is refused at load.
- A file-level or library function is inlined like an internal function. `L.f(a)` calls it, and
  `x.f(a)` under `using L for T` calls it as `f(x, a)`.
- A file-level or library enum or struct is declared like a contract's; the field constants of
  such a struct are named `S$field`.
- A user-defined value type is its underlying type, and `T.wrap`/`T.unwrap` the identity.
- `type(T).min`/`type(T).max` of an integer or enum type is a literal; `addmod(a, b, n)` and
  `mulmod(a, b, n)` are `(a + b) % n` and `(a * b) % n`, exact under the unbounded integers.
- A `storage` parameter of an internal function is a storage alias (`List` sort), like a
  `storage` local, so a struct, array or mapping passed by reference is written through.
- A bodiless function is never inlined; a bodiless modifier has an empty body, without `_;`, so
  it is not inlined either.

**Binding, locals and dispatch.**

- Named arguments `f({q: 2, p: 1})` are put in the callee's parameter order by both parsers
  (`ParserUtils.inParameterOrder`), from the parameter names `SolJSONParser` records per
  function.
- Every inlining declares fresh copies of the locals of the inlined body
  (`FreshVariables.addLocalsOf`), for a function body and for each modifier application, so
  `h() m(2) m(5)` keeps two copies of `m`'s locals.
- A local of value type declared without an initializer gets its default (`0`, `false`,
  `address(0)`, the first enum member) as initializer in `SolJSONParser`
  (`ParserUtils.defaultValue`).
- Internal calls dispatch virtually. `SolJSONParser` gives each contract an override table
  from solc's `linearizedBaseContracts` and `baseFunctions` (`ContractDeclaration.dispatch`);
  `ExpandFunctionBody` inlines the obligation contract's override and tags the calls in the
  inlined body with that contract (`FunctionReference.getDispatchContract`), so a call from a
  base function reaches the derived override at any depth, also when the base declares the
  function abstract (`ExpandFunctionBody.asFunctionBody` checks the dispatched implementation).
  A call qualified by a contract name, `C.f()` or `Base.f()`, parses to a non-virtual
  `FunctionReference`: that call binds to the named implementation, while the calls in its body
  still dispatch in the obligation's contract. A library's modifiers are parsed with its
  functions, so a library function with a modifier inlines.

Examples: the "Constants, file-level declarations and libraries" section of `taclets/Calls.sol`,
its parameter examples, and `taclets/Modifiers.sol`.

Note that a `.sol` body is parsed by `SolJSONParser` (the solc-JSON path), not by
`SolidityToKeyConverter` (the ANTLR path used for programs written inline in a modality). Both
paths now handle `msg.sender`, `msg.value`, `.transfer` and `.send` (`call{value}` only on the
solc-JSON path, lowered to `.send`), which is why the `net-*`
examples load their programs from the `.sol` beside them via `\programSource`.

## Synthesized obligations from `@custom:key` specifications

A `.sol` function whose contract carries `@custom:key invariant` clauses, or which carries
`@custom:key requires`/`ensures` clauses itself, is proved against them: `SolidityProblemSynthesizer`
compiles the clauses (`speclang/natspec/`: `KeyNatspec` splits the natspec text, `SpecParser`
parses an expression with the ANTLR grammar `SolSpec.g4`, `SpecCompiler` — a visitor over
that parse tree — emits the `.key` term text) into the same generated `.key`
problem the `contracts/solidikey-plain/obligations/*.key` files spell out by hand — an `insertCInv` rewrite taclet defining
`CInv(cinv$s, cinv$n)` as the conjoined invariants (schema variables no spec identifier can name;
the invariant may not mention `msg.sender`/`msg.value`), and the ISoLA 2020 eq.-4 problem: `msg.value` bound,
requires, `CInv(storage, net)` in the antecedent; the ledger booking
`net := store(net, at(msgSender), …)` as update; the call in the **box** modality; `CInv`
and the ensures as postcondition. `\old(e)` declares `Struct old, oldNet` and snapshots them in
the update; a single named return declares `int result` and calls `result = f()@C;`, and
several named returns `lo, hi` declare `int result_lo, result_hi` and call
`(result_lo, result_hi) = f()@C;`. An `ensures` clause refers to a return value by its name
(`SpecCompiler` maps it to the variable), or as `\result` when it is the only one. Every return
value must be named and have a `.key` sort. A function
without any clause keeps the plain `(true)` obligation byte for byte, so `taclets/` and
the `semantics/` ports are unaffected. `./run-key.sh F.sol -f fn --print-problem` prints the text.

A parameter of type `uint`/`int`, `address`/`address payable` or an enum is declared `int`, a
`bool` one `bool`; `public` and `external` functions both get an obligation.

A quantified invariant keeps its bound variables as plain logic variables in the taclet's
`\replacewith` (`\forall int a; …`), guarded by `\varcond(\noFreeVarIn(s), \noFreeVarIn(n))`.
They used to be declared as `\schemaVar \variables`, but then the binder and its occurrences
were instantiated apart, `all_unused` dropped the quantifier, and every quantified invariant
was unprovable. Two calculus repairs from that attempt remain: `TacletPrefixBuilder` now gives
a `\noFreeVarIn` schema variable an empty prefix (its instantiation is closed, so it may sit
under any binder), and `TacletApp` instantiates a `\variables` schema variable that occurs only
in `\replacewith` with a fresh `BoundVariable` (it used to throw). `GenericSortCondition` also accepts a plain `InstantiationEntry` holding a
term, which is what `createSkolemConstant` records — before, every `exLeft`/`allRight` skolem
failed the generic-sort check, so no quantified problem could be proved. The surface grammar
and the emission table are in `keyext.solidity.examples/README.md`.

Bound variables are de Bruijn indices (`LogicVariable`, `@1` is the nearest binder), so every
operation that moves a term across a binder adjusts them. `Shift` (`#logicShift`, used by
`all_pull_out*`/`ex_pull_out*`) raises every free index, not only the first. `Subst`
(`{\subst u; t}`, `elim_forall*`/`elim_exists*`, `allLeft`) lowers the indices bound outside the
eliminated binder and shifts `t` below the binders it is moved under; `WarySubstOp` and the
quantifier-instantiation `Substitution` (outermost variable first) go through it.
`applyOnRigidFormula`/`applyOnRigidTerm` shift the update past the binder they push it under.
`distr_*`, `elim_forall_leq`/`elim_exists_leq` and `ex_pull_out0..3` carry Java KeY's
heuristics. Regression problems: `quantifier*.key` and `unsound/updateUnderBinderCapture.key` in
the core test resources, run by `RulesTest`.

### Constructors

A constructor is listed by `SolidityOutline` and `SolJSONParser` under the name `constructor` (solc
names it `""`), so `constructor(args)@C;` is an ordinary function-body call. Its obligation starts
from the empty state: the update is `storage := mtSt || net := store(mtSt, at(msgSender), …)` (a function without clauses gets `{storage := mtSt || net := mtSt}`), and
`CInv(storage, net)` is *not* assumed — the constructor has to establish it. `ExpandFunctionBody`
prepends `field = initializer;` for every state variable of the contract that has an initializer,
in declaration order, before the constructor's `function-frame`. `contracts/solidikey/Counter.sol` is the
minimal example (`uint limit = 5;` establishes the invariant `limit == 5`).

A contract with an invariant and no constructor gets the implicit one: `SolidityOutline` lists a
`constructor` without parameters and `SolJSONParser` declares it with an empty body, so its
obligation runs only the initializers and proves the invariant from the empty state.
`receive()` and `fallback()` are listed under those names and proved like any public function
(`CInv` assumed and re-established, `msg.value >= 0` when payable). A parameter is declared
under its own name unless the obligation already uses that name (`msgValue`, `msgSender`,
`self`, `selfBalance`, `net`, `storage`, `old`, `oldNet`, a `result` variable, …); then it
becomes `p$0` (`SpecCompiler.parameterVariables`), and the clauses that name `p` read that
variable. `contracts/solidikey/EntryPoints.sol` covers all three, `builtinNamedParameters` and
`overloaded` in `taclets/Calls.sol` the plain obligations.

`trueNotFalse` / `falseNotTrue` (`formulaNormalizationRules.key`) rewrite `TRUE = FALSE` and
`FALSE = TRUE` to `false`. The bool literals had no distinctness axiom, so an infeasible branch
of `if (p != 0)` could end with `TRUE = FALSE` in the antecedent and stay open
(`contracts/real-world/SimpleAuction.sol`'s `bid`).

`boolNotTrue` / `boolNotFalse` (same file) move a succedent `b = TRUE` to the antecedent as
`b = FALSE`, and vice versa, since `bool` has exactly the two values. `applyEq` then rewrites `b`,
so a symbolic `bool` splits into its two cases (`boolIsTrueOrFalse`) and a `bool` mapping key
resolves against both written entries (`boolKeyMappingSymbolicKey`).
