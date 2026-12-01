// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of the control-flow tests of the solc compiler test suite:
/// `semanticTests/statements/`, `semanticTests/various/swap_in_storage_overwrite.sol` and
/// `semanticTests/expressions/conditional_expression_storage_memory_*.sol`; tuple assignment
/// and short-circuit tests of `semanticTests/viaYul/`, and the tuple and conditional tests of
/// `smtCheckerTests/types/` and `smtCheckerTests/operators/`.
///
/// A parameter must be integer-typed for an obligation to be generated, so upstream's
/// `f(bool cond)` becomes `f(uint cond)` with the flag derived in the body.
contract SolcControlFlow {
    struct Pair { uint a; uint b; }

    Pair sx;
    Pair sy;
    Pair target;
    uint[] values;
    uint ex;
    uint ey;
    uint lx;
    uint[] ta;
    uint ca;
    bool cb;

    struct TypedS { uint x; }
    struct MemberS { uint a; uint[] b; uint c; }
    enum KeyE { A, B, C }

    uint constant CONST_EXPR = 0x123 + 0x456;

    uint imA;
    uint imB;
    uint imC;
    uint mmX;
    int8 psX;
    int8 psY;
    int16 psQ;
    uint scData;
    uint svX;
    uint svY;
    uint svStateVar;
    TypedS tmS;
    mapping(KeyE => uint8) enumTable;
    mapping(uint256 => uint256) gm1;
    mapping(uint256 => mapping(uint256 => uint256)) gm2;
    uint[] rpArr1;
    uint[][] rpArr2;
    uint ssX;
    uint ssY;
    MemberS maS;
    uint scX;

    /// solc: statements/do_while_loop_continue.sol — `do { … } while (false)` runs its body
    /// exactly once: the guard `i > 0` is false on the only iteration, so the body increments
    /// `i`, and the `continue` it skips would have jumped to the false condition.
    function doWhileFalseRunsBodyOnce() public pure {
        uint i = 0;
        uint r = 0;
        do {
            if (i > 0) continue;
            i = i + 1;
        } while (false);
        r = 42;
        assert(i == 1);
        assert(r == 42);
    }

    /// solc: array/array_storage_index_zeroed_test.sol — the upstream
    /// `for (uint i = 0; i < len; i++) storageArray[i] = i + 1;` at length 3.
    /// @custom:key box
    function forLoopOverArray() public {
        require(values.length == 3);
        uint i;
        for (i = 0; i < values.length; i++) values[i] = i + 1;
        assert(i == 3);
        assert(values[0] == 1);
        assert(values[1] == 2);
        assert(values[2] == 3);
    }

    /// solc: various/swap_in_storage_overwrite.sol — `(x, y) = (y, x)` does not swap. solc
    /// assigns the tuple components with no temporary, so the pair runs as `y = x; x = y;`
    /// and both structs end up holding x's original value. The tuple itself draws solc's
    /// "two copies to storage" warning, which `SolcWrapperTest` does not tolerate, so the port
    /// is that desugaring.
    function sequentialAssignmentDoesNotSwap() public {
        sx.a = 1;
        sx.b = 2;
        sy.a = 3;
        sy.b = 4;
        sy = sx;
        sx = sy;
        assert(sx.a == 1);
        assert(sx.b == 2);
        assert(sy.a == 1);
        assert(sy.b == 2);
    }

    /// solc: various/swap_in_storage_overwrite.sol — the corrected version, with the temporary
    /// the upstream test shows is necessary.
    function swapViaTemporary() public {
        sx.a = 1;
        sx.b = 2;
        sy.a = 3;
        sy.b = 4;
        Pair memory tmp = sx;
        sx = sy;
        sy = tmp;
        assert(sx.a == 3);
        assert(sx.b == 4);
        assert(sy.a == 1);
        assert(sy.b == 2);
    }

    /// solc: expressions/conditional_expression_storage_memory_1.sol — `data1 = cond ? x : y;`
    /// with two memory sources, `cond` true.
    /// @custom:key box
    function ternarySelectsFirstMemorySource(uint cond) public {
        require(cond == 1);
        bool c = cond == 1;
        Pair memory mx;
        mx.a = 11;
        Pair memory my;
        my.a = 22;
        target = c ? mx : my;
        assert(target.a == 11);
    }

    /// solc: expressions/conditional_expression_storage_memory_2.sol — the upstream
    /// `x = cond ? y : data1;`: the selection goes into a *memory* target, which closes.
    /// @custom:key box
    function ternaryIntoMemoryTarget(uint cond) public pure {
        require(cond == 1);
        bool c = cond == 1;
        Pair memory mx;
        mx.a = 11;
        Pair memory my;
        my.a = 22;
        Pair memory r = c ? mx : my;
        assert(r.a == 11);
    }

    /// solc: expressions/conditional_expression_storage_memory_1.sol — the same selection into
    /// a storage target, written as `if`/`else` instead of `?:`.
    /// @custom:key box
    function ifElseSelectsMemorySource(uint cond) public {
        require(cond == 0);
        bool c = cond == 1;
        Pair memory mx;
        mx.a = 11;
        Pair memory my;
        my.a = 22;
        if (c) {
            target = mx;
        } else {
            target = my;
        }
        assert(target.a == 22);
    }

    /// solc: expressions/conditional_expression_storage_memory_1.sol — the branch selection on
    /// its own, over plain values rather than references.
    /// @custom:key box
    function ternarySelectsValueByFlag(uint cond) public pure {
        require(cond == 0);
        bool c = cond == 1;
        uint r = c ? 11 : 22;
        assert(r == 22);
    }

    /// solc: expressions/conditional_expression_storage_memory_1.sol — the upstream result is
    /// read back through a chain of independent `if`s, the last matching one winning.
    function chainedIfsSelectLastMatch() public {
        target.a = 2;
        uint t = target.a;
        uint r = 0;
        if (t == 1) {
            r = 1;
        }
        if (t == 2) {
            r = 2;
        }
        assert(r == 2);
    }

    /// solc: expressions/conditional_expression_multiple.sol — the same branch structure as a
    /// nested `if`/`else` rather than a nested `?:`.
    /// @custom:key box
    function nestedIfElseSelectsBranch(uint x) public pure {
        require(x == 500);
        uint d = 0;
        if (x > 100) {
            if (x > 1000) {
                d = 1000;
            } else {
                d = 100;
            }
        } else {
            if (x > 50) {
                d = 50;
            } else {
                d = 10;
            }
        }
        assert(d == 100);
    }

    function setEx(uint v) internal returns (uint) {
        ex = v;
        return v;
    }

    /// solc: semanticTests/viaYul/tuple_evaluation_order.sol — `(y, y, y) = (set(1), set(2),
    /// set(3))`: the right-hand side runs left to right, so `x` ends at 3, and the components
    /// are stored right to left, so the last store into `y` is the first component, 1.
    function tupleEvaluationOrder() public {
        (ey, ey, ey) = (setEx(1), setEx(2), setEx(3));
        assert(ey == 1 && ex == 3);
    }

    /// solc: semanticTests/viaYul/local_tuple_assignment.sol — upstream `f(23, 42) -> 23, 42`
    /// and then `x() -> 42`: a tuple declaration, then a tuple assignment mixing locals and a
    /// state variable.
    /// @custom:key box
    function localTupleAssignmentMixed(uint a1, uint a2) public {
        require(a1 >= 0 && a1 < 100);
        require(a2 >= 0 && a2 < 100);
        uint r1;
        uint r2;
        (uint b1, uint b2) = (a1, a2);
        (r1, lx, r2) = (b1, b2, b2);
        assert(r1 == a1);
        assert(lx == a2);
        assert(r2 == a2);
    }

    /// solc: semanticTests/viaYul/local_tuple_assignment.sol — upstream `g() -> 3, 42, 1`, run
    /// after `f` left `x == 42`: memory array elements as tuple targets.
    function localTupleAssignmentMemoryTargets() public {
        lx = 42;
        uint256[3] memory m;
        (m[0], m[1], m[2]) = (1, lx, 3);
        assert(m[2] == 3);
        assert(m[1] == 42);
        assert(m[0] == 1);
    }

    /// solc: semanticTests/viaYul/local_tuple_assignment.sol — upstream `h() -> 4, 42, 1`: a
    /// skipped component, and `m[0]` assigned twice; the components are stored right to left,
    /// so the leftmost value, 1, is the one `m[0]` keeps.
    function localTupleAssignmentRepeatedTarget() public {
        lx = 42;
        uint256[3] memory m;
        (m[0], m[1], , m[2], m[0]) = (1, lx, 3, 4, 42);
        assert(m[2] == 4);
        assert(m[1] == 42);
        assert(m[0] == 1);
    }

    /// solc: semanticTests/viaYul/local_tuple_assignment.sol — upstream `i() -> 42, 23, 17, 13`:
    /// parenthesized single targets and values.
    function localTupleAssignmentParens() public pure {
        uint a;
        uint b;
        uint c;
        uint d;
        (a) = 42;
        (((((b))))) = 23;
        c = (((17)));
        (((d))) = (13);
        assert(a == 42);
        assert(b == 23);
        assert(c == 17);
        assert(d == 13);
    }

    /// solc: smtCheckerTests/types/tuple_assignment_array.sol — two distinct indices of a
    /// storage array as tuple targets; the array was grown by upstream's `p()`.
    /// @custom:key box
    function tupleAssignmentArray(uint x, uint y) public {
        require(x >= 0 && x < 2);
        require(y >= 0 && y < 2);
        require(ta.length == 2);
        require(x < ta.length);
        require(y < ta.length);
        require(x != y);
        (ta[x], ta[y]) = (2, 4);
        assert(ta[x] == 2);
        assert(ta[y] == 4);
    }

    /// solc: smtCheckerTests/types/tuple_assignment_array.sol — the same assignment with the
    /// two indices equal: the components are stored right to left, so `a[x] = 2` runs last and
    /// wins.
    /// @custom:key box
    function tupleAssignmentArrayAliased(uint x, uint y) public {
        require(x >= 0 && x < 2);
        require(y >= 0 && y < 2);
        require(ta.length == 2);
        require(x < ta.length);
        require(y == x);
        (ta[x], ta[y]) = (2, 4);
        assert(ta[x] == 2);
        assert(ta[y] == 2);
    }

    /// solc: semanticTests/viaYul/short_circuit.sol — upstream `or(0) -> true, 0` and
    /// `or(1) -> true, 8`: the assignment on the right of `||` runs only when the left is false.
    /// @custom:key box
    function shortCircuitOr(uint x) public pure {
        require(x >= 0 && x < 2);
        uint x0 = x;
        bool t = (x == 0 || ((x = 8) > 0));
        uint y = x;
        assert(t);
        if (x0 == 0) {
            assert(y == 0);
        } else {
            assert(y == 8);
        }
    }

    /// solc: semanticTests/viaYul/short_circuit.sol — upstream `and(0) -> true, 8` and
    /// `and(1) -> false, 1`: the assignment on the right of `&&` runs only when the left is true.
    /// @custom:key box
    function shortCircuitAnd(uint x) public pure {
        require(x >= 0 && x < 2);
        uint x0 = x;
        bool t = (x == 0 && ((x = 8) > 0));
        uint y = x;
        if (x0 == 0) {
            assert(t);
            assert(y == 8);
        } else {
            assert(!t);
            assert(y == 1);
        }
    }

    function decrementOne(uint x) internal pure returns (uint) {
        return x - 1;
    }

    function decrementTwo(uint x) internal pure returns (uint) {
        return x - 1;
    }

    function incrementOne(uint x) internal pure returns (uint) {
        return x + 1;
    }

    function incrementTwo(uint x) internal pure returns (uint) {
        return x + 1;
    }

    /// solc: smtCheckerTests/operators/ternary_operator_nested_2.sol — the nested `?:` reaches
    /// each decrement only with `x > 0`, so neither underflows (the checker's three safe
    /// targets); the overflow it reports in `increment2` needs `x == 2**256 - 1`, outside the pin.
    /// @custom:key box
    function ternaryNestedCalls(uint x) public pure {
        require(x >= 0 && x < 1000);
        uint r = x < 10 ? (x > 0 ? decrementOne(x) : incrementOne(x))
            : (x > 100 ? incrementTwo(x) : decrementTwo(x));
        if (x == 0) {
            assert(r == 1);
        } else if (x > 100) {
            assert(r == x + 1);
        } else {
            assert(r == x - 1);
        }
    }

    /// solc: smtCheckerTests/operators/conditional_assignment_statevar_1.sol — the constructor
    /// `b = _b` becomes an assignment at the top; `c = b ? a + 10 : ++a` is never below the
    /// updated `a`. The overflow the checker reports reverts, which the box obligation allows.
    /// @custom:key box
    function conditionalAssignmentStateVar(uint bf) public {
        require(bf >= 0 && bf <= 1);
        cb = bf == 1;
        uint c = cb ? ca + 10 : ++ca;
        assert(c >= ca);
    }

    function unreachableBranch() internal pure returns (uint) {
        assert(false);
        return 0;
    }

    /// solc: smtCheckerTests/operators/ternary_operator_nested_1.sol — `x <= 1 ? 0 : x < 2 ?
    /// unreachable() : 0`: the middle branch needs `x > 1 && x < 2`, so the `assert(false)` in
    /// it never runs.
    /// @custom:key box
    function ternaryNestedUnreachable(uint x) public pure {
        require(x >= 0 && x < 10);
        uint r = x <= 1 ? 0 : x < 2 ? unreachableBranch() : 0;
        assert(r == 0);
    }

    /// solc: smtCheckerTests/operators/conditional_assignment_nested_always_true.sol
    /// @custom:key box
    function conditionalNestedAlwaysTrue(uint p1, uint p2) public pure {
        require(p1 <= 1);
        require(p2 <= 1);
        bool b1 = p1 == 1;
        bool b2 = p2 == 1;
        require(b1 || b2);
        uint c = b1 ? 3 : (b2 ? 2 : 1);
        assert(c > 1);
    }

    /// solc: smtCheckerTests/operators/conditional_assignment_always_true.sol — the upstream
    /// `assert(c < 5)` is a reported violation (counterexample `c = 5`), so it becomes
    /// `c == 5`.
    /// @custom:key box
    function conditionalAlwaysTrue(uint p) public pure {
        require(p <= 1);
        bool b = p == 1;
        require(b);
        uint c = b ? 5 : 1;
        assert(c == 5);
    }

    function conditionalAssigns(bool cond, uint v) internal pure returns (uint a, uint b) {
        cond ? a = v : b = v;
    }

    /// solc: semanticTests/expressions/conditional_expression_with_return_values.sol — upstream
    /// `f(true, 20) -> 20, 0` and `f(false, 20) -> 0, 20`: `cond ? a = v : b = v;` assigns
    /// only in the chosen branch.
    /// @custom:key box
    function conditionalExpressionAssigns(uint p) public pure {
        require(p <= 1);
        (uint a, uint b) = conditionalAssigns(p == 1, 20);
        if (p == 1) {
            assert(a == 20 && b == 0);
        } else {
            assert(a == 0 && b == 20);
        }
    }

    function sumFive(uint a, uint b, uint c, uint d, uint e) internal pure returns (uint) {
        return a + b + c + d + e;
    }

    /// solc: semanticTests/smoke/multiline.sol
    function smokeMultilineSum() public pure {
        uint r = sumFive(1, 1, 1, 1, 1);
        assert(r == 5);
    }

    /// solc: semanticTests/various/assignment_to_const_var_involving_expression.sol
    function constantExpressionPlusOne() public pure {
        uint r = CONST_EXPR + 1;
        assert(r == 0x57a);
    }

    /// solc: semanticTests/various/decayed_tuple.sol
    function decayedTupleAssigns() public pure {
        uint256 x = 1;
        (x) = 2;
        assert(x == 2);
    }

    function identity(uint256 k) internal pure returns (uint256) {
        return k;
    }

    /// solc: semanticTests/various/empty_name_return_parameter.sol
    function emptyNameReturn() public pure {
        uint r = identity(9);
        assert(r == 9);
    }

    function gasleft() internal pure returns (uint256) {
        return 0;
    }

    /// solc: semanticTests/various/gasleft_shadow_resolution.sol
    function gasleftShadowResolution() public pure {
        uint r = gasleft();
        assert(r == 0);
    }

    /// solc: semanticTests/various/inline_member_init.sol
    function inlineMemberInit() public {
        imA = 5;
        imC = 7;
        imB = 6;
        imC = 8;
        uint a = imA;
        uint b = imB;
        uint c = imC;
        assert(a == 5 && b == 6 && c == 8);
    }

    modifier countingModifier {
        address a1 = msg.sender;
        mmX++;
        _;
    }

    function mmF1() internal countingModifier {
        mmX += 7;
    }

    function mmF2() internal countingModifier {
        mmX += 3;
    }

    /// solc: semanticTests/various/multi_modifiers.sol
    /// @custom:key box
    function multiModifiers() public {
        require(mmX == 0);
        mmF1();
        assert(mmX == 8);
        mmF2();
        assert(mmX == 12);
    }

    function mvG() internal pure returns (uint256 a, uint256 b, uint256 c) {
        a = 1;
        b = 2;
        c = 3;
    }

    function mvH() internal pure returns (uint256 a, uint256 b, uint256 c, uint256 d) {
        a = 1;
        b = 2;
        c = 3;
        d = 4;
    }

    function mvF1() internal pure returns (bool) {
        (uint256 x, uint256 y, uint256 z) = mvG();
        if (x != 1 || y != 2 || z != 3) return false;
        (, uint256 a, ) = mvG();
        if (a != 2) return false;
        (uint256 b, , ) = mvG();
        if (b != 1) return false;
        (, , uint256 c) = mvG();
        if (c != 3) return false;
        return true;
    }

    function mvF2() internal pure returns (bool) {
        (uint256 a1, , uint256 a3, ) = mvH();
        if (a1 != 1 || a3 != 3) return false;
        (uint256 b1, uint256 b2, , ) = mvH();
        if (b1 != 1 || b2 != 2) return false;
        (, uint256 c2, uint256 c3, ) = mvH();
        if (c2 != 2 || c3 != 3) return false;
        (, , uint256 d3, uint256 d4) = mvH();
        if (d3 != 3 || d4 != 4) return false;
        (uint256 e1, , uint256 e3, uint256 e4) = mvH();
        if (e1 != 1 || e3 != 3 || e4 != 4) return false;
        return true;
    }

    /// solc: semanticTests/various/multi_variable_declaration.sol
    function multiVariableDeclaration() public pure {
        bool r = mvF1() && mvF2();
        assert(r);
    }

    /// solc: semanticTests/various/positive_integers_to_signed.sol
    function positiveIntegersToSigned() public {
        psX = 2;
        psY = 127;
        psQ = 250;
        assert(psX == 2);
        assert(psY == 127);
        assert(psQ == 250);
    }

    function scSetData(uint256 i) internal {
        scData = i;
    }

    function scGetViaBase() internal view returns (uint256 i) {
        return scData;
    }

    function scSetViaA(uint256 i) internal {
        scSetData(i);
    }

    function scGetViaB() internal view returns (uint256 i) {
        return scGetViaBase();
    }

    /// solc: semanticTests/various/single_copy_with_multiple_inheritance.sol
    /// @custom:key box
    function singleCopyMultipleInheritance() public {
        require(scData == 0);
        uint r0 = scGetViaB();
        assert(r0 == 0);
        scSetViaA(23);
        uint r1 = scGetViaB();
        assert(r1 == 23);
    }

    function svA() internal view returns (uint256 svX) {
        svX = SolcControlFlow.svY;
    }

    /// solc: semanticTests/various/state_variable_local_variable_mixture.sol
    function stateVariableLocalMixture() public {
        svX = 1;
        svY = 2;
        uint r = svA();
        assert(r == 2);
    }

    function svGetStateVar() internal view returns (uint256 svStateVar) {
        svStateVar = SolcControlFlow.svStateVar;
    }

    /// solc: semanticTests/various/state_variable_under_contract_name.sol
    function stateVariableUnderContractName() public {
        svStateVar = 42;
        uint r = svGetStateVar();
        assert(r == 42);
    }

    function hexUnderscore(bool cond) internal pure returns (uint256) {
        uint32 x = 0x1234_ab;
        uint256 y = 0x1234_abcd_1234;
        return cond ? x : y;
    }

    /// solc: semanticTests/various/test_underscore_in_hex.sol
    function underscoreInHex() public pure {
        uint t = hexUnderscore(true);
        uint f = hexUnderscore(false);
        assert(t == 0x1234ab);
        assert(f == 0x1234abcd1234);
    }

    function tmG() internal returns (uint256, TypedS storage, uint256) {
        tmS.x = 7;
        return (1, tmS, 2);
    }

    function tmF() internal returns (bool) {
        (uint256 x1, TypedS storage y1, uint256 z1) = tmG();
        if (x1 != 1 || y1.x != 7 || z1 != 2) return false;
        (, TypedS storage y2, ) = tmG();
        if (y2.x != 7) return false;
        (uint256 x2, , ) = tmG();
        if (x2 != 1) return false;
        (, , uint256 z2) = tmG();
        if (z2 != 2) return false;
        return true;
    }

    /// solc: semanticTests/various/typed_multi_variable_declaration.sol
    function typedMultiVariableDeclaration() public {
        bool r = tmF();
        assert(r);
    }

    function yulAssert(bool a) internal pure returns (bool x) {
        bool b = a;
        x = b;
        assert(b);
    }

    function yulSucceed() internal pure returns (bool x) {
        x = true;
        assert(true);
    }

    /// solc: semanticTests/viaYul/assert.sol
    function viaYulAssertHolds() public pure {
        bool r = yulAssert(true);
        bool s = yulSucceed();
        assert(r);
        assert(s);
    }

    function yulRequire(bool a) internal pure returns (bool x) {
        bool b = a;
        x = b;
        require(b);
    }

    /// solc: semanticTests/viaYul/assert_and_require.sol
    function viaYulRequireHolds() public pure {
        bool r = yulAssert(true);
        bool s = yulRequire(true);
        assert(r && s);
    }

    /// solc: semanticTests/viaYul/assert_and_require.sol
    /// @custom:key box
    function viaYulRequireFalseReverts() public pure {
        bool r = yulRequire(false);
        assert(false);
    }

    function tupleOneTwoThree() internal pure returns (uint, uint, uint) {
        return (1, 2, 3);
    }

    function assignTupleReversed() internal pure returns (uint a, uint b, uint c) {
        (c, b, a) = tupleOneTwoThree();
    }

    function assignTupleLast() internal pure returns (uint a) {
        (,,a) = tupleOneTwoThree();
    }

    /// solc: semanticTests/viaYul/assign_tuple_from_function_call.sol
    function assignTupleFromCall() public pure {
        (uint a, uint b, uint c) = assignTupleReversed();
        uint h = assignTupleLast();
        assert(a == 3 && b == 2 && c == 1);
        assert(h == 3);
    }

    function defineTupleReversed() internal pure returns (uint x, uint y, uint z) {
        (uint c, uint b, uint a) = tupleOneTwoThree();
        (x, y, z) = (a, b, c);
    }

    function defineTupleLast() internal pure returns (uint) {
        (,,uint a) = tupleOneTwoThree();
        return a;
    }

    /// solc: semanticTests/viaYul/define_tuple_from_function_call.sol
    function defineTupleFromCall() public pure {
        (uint x, uint y, uint z) = defineTupleReversed();
        uint h = defineTupleLast();
        assert(x == 3 && y == 2 && z == 1);
        assert(h == 3);
    }

    /// solc: semanticTests/viaYul/conditional/conditional_multiple.sol
    function conditionalMultiple() public pure {
        uint x = 3 < 0 ? 2 > 1 ? 2 : 1 : 7 > 2 ? 7 : 6;
        assert(x == 7);
    }

    /// solc: semanticTests/viaYul/conditional/conditional_true_false_literal.sol
    function conditionalTrueFalseLiteral() public pure {
        uint x = true ? 1 : 0;
        uint y = false ? 0 : 1;
        assert(x + y == 2);
    }

    /// solc: semanticTests/viaYul/conditional/conditional_with_assignment.sol
    function conditionalWithAssignment() public pure {
        uint y1 = 1;
        uint y2 = 1;
        uint x = 3 < 0 ? y1 = 3 : 6;
        uint z = 3 < 10 ? y2 = 5 : 6;
        assert(x == 6 && y1 == 1 && y2 == 5 && z == 5);
    }

    /// solc: semanticTests/viaYul/conditional/conditional_with_variables.sol
    function conditionalWithVariables() public pure {
        uint x = 3;
        uint y = 1;
        uint z = (x > y) ? x : y;
        uint w = x < y ? x : y;
        assert(x == 3 && y == 1 && z == 3 && w == 1);
    }

    /// solc: semanticTests/viaYul/conversion/explicit_cast_assignment.sol
    function explicitCastAssignment() public pure {
        uint16 x;
        uint8 y = uint8(0x78);
        x = y;
        assert(x == 0x78);
    }

    function localAddress(address a) internal pure returns (address x) {
        address b = a;
        x = b;
    }

    /// solc: semanticTests/viaYul/local_address_assignment.sol
    function localAddressAssignment() public pure {
        address r = localAddress(address(0x1234));
        assert(r == address(0x1234));
    }

    function localUint(uint a) internal pure returns (uint x) {
        uint b = a;
        x = b;
    }

    /// solc: semanticTests/viaYul/local_assignment.sol
    function localAssignment() public pure {
        uint r = localUint(6);
        assert(r == 6);
    }

    function localBool(bool a) internal pure returns (bool x) {
        bool b = a;
        x = b;
    }

    /// solc: semanticTests/viaYul/local_bool_assignment.sol
    function localBoolAssignment() public pure {
        bool r = localBool(true);
        assert(r);
    }

    function uninitialisedLocal() internal pure returns (uint) {
        uint x;
        return x;
    }

    /// solc: semanticTests/viaYul/local_variable_without_init.sol
    function localVariableWithoutInit() public pure {
        uint r = uninitialisedLocal();
        assert(r == 0);
    }

    function enumTableSet(KeyE k, uint8 v) internal {
        enumTable[k] = v;
    }

    /// solc: semanticTests/viaYul/mapping_enum_key_getter.sol
    /// @custom:key box
    function mappingEnumKey() public {
        require(enumTable[KeyE.A] == 0 && enumTable[KeyE.B] == 0);
        enumTableSet(KeyE.B, 0xa1);
        assert(enumTable[KeyE.A] == 0 && enumTable[KeyE.B] == 0xa1);
        enumTableSet(KeyE.A, 0xef);
        assert(enumTable[KeyE.A] == 0xef && enumTable[KeyE.B] == 0xa1);
        enumTableSet(KeyE.B, 0x05);
        assert(enumTable[KeyE.A] == 0xef && enumTable[KeyE.B] == 0x05);
    }

    function gmSet(uint256 k, uint256 v) internal {
        gm1[k] = v;
    }

    function gmSet(uint256 k1, uint256 k2, uint256 v) internal {
        gm2[k1][k2] = v;
    }

    /// solc: semanticTests/viaYul/mapping_getters.sol
    /// @custom:key box
    function mappingGetters() public {
        require(gm1[0] == 0 && gm1[1] == 0 && gm1[0xa7] == 0);
        require(gm2[0][1] == 0 && gm2[0xa7][0] == 0 && gm2[0xa7][1] == 0);
        gmSet(1, 0xa1);
        assert(gm1[0] == 0 && gm1[1] == 0xa1 && gm1[0xa7] == 0);
        gmSet(0, 0xef);
        assert(gm1[0] == 0xef && gm1[1] == 0xa1 && gm1[0xa7] == 0);
        gmSet(1, 0x05);
        assert(gm1[0] == 0xef && gm1[1] == 0x05 && gm1[0xa7] == 0);
        gmSet(0xa7, 1, 0x23);
        assert(gm2[0][1] == 0 && gm2[0xa7][0] == 0 && gm2[0xa7][1] == 0x23);
        gmSet(0, 1, 0xef);
        assert(gm2[0][1] == 0xef && gm2[0xa7][0] == 0 && gm2[0xa7][1] == 0x23);
    }

    function returnBeforeAssignment() internal pure returns (uint x) {
        return 7;
        x = 3;
    }

    /// solc: semanticTests/viaYul/return.sol
    function returnSkipsLaterAssignment() public pure {
        uint r = returnBeforeAssignment();
        assert(r == 7);
    }

    function rpPointers() internal view returns (uint[] storage ptr1, uint[][] storage ptr2) {
        ptr1 = rpArr1;
        ptr2 = rpArr2;
    }

    /// solc: semanticTests/viaYul/return_storage_pointers.sol
    /// @custom:key box
    function returnStoragePointers() public {
        require(rpArr1.length == 0 && rpArr2.length == 0);
        (uint[] storage p1, uint[][] storage p2) = rpPointers();
        assert(p1.length == 0 && p2.length == 0);
    }

    function simpleAssign(uint a, uint b) internal pure returns (uint x, uint y) {
        x = a;
        y = b;
    }

    /// solc: semanticTests/viaYul/simple_assignment.sol
    function simpleAssignment() public pure {
        (uint x, uint y) = simpleAssign(5, 6);
        assert(x == 5 && y == 6);
    }

    function ssSetX(uint a) internal returns (uint _x) {
        ssX = a;
        _x = ssX;
    }

    function ssSetY(uint a) internal returns (uint _y) {
        ssY = a;
        _y = ssY;
    }

    /// solc: semanticTests/viaYul/storage/simple_storage.sol
    function simpleStorage() public {
        uint rx = ssSetX(6);
        uint ry = ssSetY(2);
        assert(rx == 6 && ry == 2);
    }

    /// solc: semanticTests/viaYul/struct_member_access.sol — `h()` after the constructor; the
    /// `f`, `g`, `g2` cases decode memory and calldata struct arguments.
    /// @custom:key box
    function structMemberAccessStorage() public {
        require(maS.b.length == 0);
        maS.a = 42;
        maS.b.push(1);
        maS.b.push(2);
        maS.b.push(3);
        maS.c = 21;
        assert(maS.a == 42 && maS.b.length == 3 && maS.c == 21);
        assert(maS.b[0] == 1 && maS.b[1] == 2 && maS.b[2] == 3);
    }

    modifier addressReset(address a) {
        if (true) {
            a = zeroAddress();
            _;
            assert(a == address(0));
        }
    }

    function modifierBranchBody(address a) internal pure addressReset(a) {
    }

    function zeroAddress() internal pure returns (address) {
        address a;
        a = address(0);
        return a;
    }

    /// solc: smtCheckerTests/control_flow/function_call_inside_modifier_branch.sol
    /// @custom:key box
    function functionCallInsideModifierBranch(uint p) public pure {
        require(p == 0x1234);
        modifierBranchBody(address(uint160(p)));
    }

    function scIncrement() internal returns (uint) {
        scX = scX + 1;
        return scX;
    }

    /// solc: smtCheckerTests/control_flow/short_circuit_and_fail.sol — the violated `assert(b)`
    /// becomes `!b`.
    function shortCircuitAndStopsAtFalse() public {
        scX = 0;
        bool b = (scIncrement() == 0) && (scIncrement() == 0);
        assert(scX == 1);
        assert(!b);
    }

    /// solc: smtCheckerTests/control_flow/short_circuit_and_need_both_fail.sol — the violated
    /// `assert(!b)` becomes `b`.
    function shortCircuitAndEvaluatesBoth() public {
        scX = 0;
        bool b = (scIncrement() > 0) && (scIncrement() > 0);
        assert(scX == 2);
        assert(b);
    }

    /// solc: smtCheckerTests/control_flow/short_circuit_or_fail.sol — the violated `assert(!b)`
    /// becomes `b`.
    function shortCircuitOrStopsAtTrue() public {
        scX = 0;
        bool b = (scIncrement() > 0) || (scIncrement() > 0);
        assert(scX == 1);
        assert(b);
    }

    /// solc: smtCheckerTests/control_flow/short_circuit_or_need_both_fail.sol — the violated
    /// `assert(!b)` becomes `b`.
    function shortCircuitOrEvaluatesBoth() public {
        scX = 0;
        bool b = (scIncrement() > 1) || (scIncrement() > 1);
        assert(scX == 2);
        assert(b);
    }

    function addU(uint a, uint b) internal pure returns (uint x) {
        x = a + b;
    }

    function addU8(uint8 a, uint8 b) internal pure returns (uint8 x) {
        x = a + b;
    }

    /// solc: semanticTests/viaYul/detect_add_overflow.sol — the in-range cases.
    function checkedAddInRange() public pure {
        uint r1 = addU(5, 6);
        uint r2 = addU(2**256 - 2, 1);
        uint8 r3 = addU8(128, 64);
        uint8 r4 = addU8(128, 127);
        assert(r1 == 11);
        assert(r2 == 2**256 - 1);
        assert(r3 == 192);
        assert(r4 == 255);
    }

    function addI(int a, int b) internal pure returns (int x) {
        x = a + b;
    }

    function addI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a + b;
    }

    /// solc: semanticTests/viaYul/detect_add_overflow_signed.sol — the in-range cases.
    function checkedSignedAddInRange() public pure {
        int r1 = addI(5, 6);
        int r2 = addI(-2, 1);
        int r3 = addI(-2, 2);
        int r4 = addI(-5, -6);
        int r5 = addI(0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0, 0x0F);
        int r6 = addI(-0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, -1);
        int8 r7 = addI8(126, 1);
        int8 r8 = addI8(-127, -1);
        int8 r9 = addI8(-128, 0);
        assert(r1 == 11 && r2 == -1 && r3 == 0 && r4 == -11);
        assert(r5 == 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
        assert(r6 == -2**255);
        assert(r7 == 127 && r8 == -128 && r9 == -128);
    }

    function divU(uint a, uint b) internal pure returns (uint x) {
        x = a / b;
    }

    function divI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a / b;
    }

    /// solc: semanticTests/viaYul/detect_div_overflow.sol — the non-reverting cases.
    function checkedDivisionInRange() public pure {
        uint r1 = divU(10, 3);
        uint r2 = divU(0, 1);
        int8 r3 = divI8(-10, 3);
        int8 r4 = divI8(-10, -3);
        int8 r5 = divI8(-128, 1);
        int8 r6 = divI8(-128, -2);
        int8 r7 = divI8(-128, 2);
        int8 r8 = divI8(-127, -1);
        uint r9 = divU(0x8000000000000000000000000000000000000000000000000000000000000000, 2**256 - 1);
        assert(r1 == 3 && r2 == 0);
        assert(r3 == -3 && r4 == 3 && r5 == -128 && r6 == 64 && r7 == -64 && r8 == 127);
        assert(r9 == 0);
    }

    /// solc: semanticTests/viaYul/detect_div_overflow.sol — `f(1, 0)` reverts.
    /// @custom:key box
    function checkedDivisionByZeroReverts() public pure {
        uint r = divU(1, 0);
        assert(false);
    }

    function modU(uint a, uint b) internal pure returns (uint x) {
        x = a % b;
    }

    function modU8(uint8 a, uint8 b) internal pure returns (uint8 x) {
        x = a % b;
    }

    /// solc: semanticTests/viaYul/detect_mod_zero.sol — the non-reverting cases.
    function checkedModulo() public pure {
        uint r1 = modU(10, 3);
        uint r2 = modU(10, 2);
        uint r3 = modU(11, 2);
        uint r4 = modU(0, 1);
        uint8 r5 = modU8(10, 3);
        uint8 r6 = modU8(2, 2);
        uint8 r7 = modU8(0, 1);
        assert(r1 == 1 && r2 == 0 && r3 == 1 && r4 == 0);
        assert(r5 == 1 && r6 == 0 && r7 == 0);
    }

    /// solc: semanticTests/viaYul/detect_mod_zero.sol — `g(1, 0)` reverts.
    /// @custom:key box
    function checkedModuloByZeroReverts() public pure {
        uint8 r = modU8(1, 0);
        assert(false);
    }

    function modI(int a, int b) internal pure returns (int x) {
        x = a % b;
    }

    function modI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a % b;
    }

    /// solc: semanticTests/viaYul/detect_mod_zero_signed.sol — the non-reverting cases.
    function checkedSignedModulo() public pure {
        int r1 = modI(10, 3);
        int r2 = modI(-10, 3);
        int r3 = modI(10, -3);
        int r4 = modI(-10, -3);
        int r5 = modI(0, -1);
        int8 r6 = modI8(-10, 3);
        int8 r7 = modI8(-128, -128);
        int8 r8 = modI8(-128, 127);
        assert(r1 == 1 && r2 == -1 && r3 == 1 && r4 == -1 && r5 == 0);
        assert(r6 == -1 && r7 == 0 && r8 == -1);
    }

    /// solc: semanticTests/viaYul/detect_mod_zero_signed.sol — `f(-1, 0)` reverts.
    /// @custom:key box
    function checkedSignedModuloByZeroReverts() public pure {
        int r = modI(-1, 0);
        assert(false);
    }

    function mulU(uint a, uint b) internal pure returns (uint x) {
        x = a * b;
    }

    function mulU8(uint8 a, uint8 b) internal pure returns (uint8 x) {
        x = a * b;
    }

    /// solc: semanticTests/viaYul/detect_mul_overflow.sol — the in-range cases.
    function checkedMulInRange() public pure {
        uint r1 = mulU(5, 6);
        uint r2 = mulU(2**256 - 1, 1);
        uint r3 = mulU(0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 2);
        uint r4 = mulU(0x0100000000000000000000000000000000, 0x00FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
        uint r5 = mulU(0x0100000000000000000000000000000001, 0x00FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
        uint r6 = mulU(2**256 - 1, 0);
        uint8 r7 = mulU8(0x7F, 2);
        uint8 r8 = mulU8(0x0F, 0x11);
        uint8 r9 = mulU8(0xFF, 0);
        assert(r1 == 30 && r2 == 2**256 - 1 && r3 == 2**256 - 2);
        assert(r4 == 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00000000000000000000000000000000);
        assert(r5 == 2**256 - 1 && r6 == 0);
        assert(r7 == 254 && r8 == 0xFF && r9 == 0);
    }

    function mulI(int a, int b) internal pure returns (int x) {
        x = a * b;
    }

    function mulI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a * b;
    }

    function mulI160(int160 a, int160 b) internal pure returns (int160 x) {
        x = a * b;
    }

    /// solc: semanticTests/viaYul/detect_mul_overflow_signed.sol — the in-range cases.
    function checkedSignedMulInRange() public pure {
        int r1 = mulI(5, 6);
        int r2 = mulI(-1, 2);
        int r3 = mulI(0x3FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 2);
        int r4 = mulI(0x4000000000000000000000000000000000000000000000000000000000000000, -2);
        int8 r5 = mulI8(63, 2);
        int8 r6 = mulI8(64, -2);
        int8 r7 = mulI8(-63, -2);
        int160 r8 = mulI160(2**158, -2);
        int160 r9 = mulI160(2**158 - 1, 2);
        assert(r1 == 30 && r2 == -2);
        assert(r3 == 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFE);
        assert(r4 == -2**255);
        assert(r5 == 126 && r6 == -128 && r7 == 126);
        assert(r8 == -2**159 && r9 == 2**159 - 2);
    }

    function subU(uint a, uint b) internal pure returns (uint x) {
        x = a - b;
    }

    function subU8(uint8 a, uint8 b) internal pure returns (uint8 x) {
        x = a - b;
    }

    /// solc: semanticTests/viaYul/detect_sub_overflow.sol — the in-range cases.
    function checkedSubInRange() public pure {
        uint r1 = subU(6, 5);
        uint r2 = subU(6, 6);
        uint8 r3 = subU8(6, 5);
        uint8 r4 = subU8(6, 6);
        assert(r1 == 1 && r2 == 0 && r3 == 1 && r4 == 0);
    }

    function subI(int a, int b) internal pure returns (int x) {
        x = a - b;
    }

    function subI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a - b;
    }

    /// solc: semanticTests/viaYul/detect_sub_overflow_signed.sol — the in-range cases.
    function checkedSignedSubInRange() public pure {
        int r1 = subI(5, 6);
        int r2 = subI(2, -2);
        int r3 = subI(-5, -6);
        int r4 = subI(0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0, -15);
        int r5 = subI(-1, 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
        int8 r6 = subI8(126, -1);
        int8 r7 = subI8(-1, 127);
        assert(r1 == -1 && r2 == 4 && r3 == 1);
        assert(r4 == 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
        assert(r5 == -2**255);
        assert(r6 == 127 && r7 == -128);
    }

    function expU(uint x, uint y) internal pure returns (uint) {
        return x**y;
    }

    /// solc: semanticTests/viaYul/exp.sol
    function expUnsigned() public pure {
        uint r1 = expU(0, 0);
        uint r2 = expU(0, 2);
        uint r3 = expU(1, 2);
        uint r4 = expU(2, 0);
        uint r5 = expU(2, 2);
        uint r6 = expU(7, 63);
        uint r7 = expU(128, 2);
        assert(r1 == 1 && r2 == 0 && r3 == 1 && r4 == 1 && r5 == 4);
        assert(r6 == 174251498233690814305510551794710260107945042018748343);
        assert(r7 == 0x4000);
    }

    function exp2(uint y) internal pure returns (uint) {
        return 2**y;
    }

    function expMinus2(uint y) internal pure returns (int) {
        return (-2)**y;
    }

    function expUintMax(uint y) internal pure returns (uint) {
        return (2**256 - 1)**y;
    }

    function expIntMax(uint y) internal pure returns (int) {
        return ((-2)**255)**y;
    }

    function exp5(uint y) internal pure returns (uint) {
        return 5**y;
    }

    function expMinus5(uint y) internal pure returns (int) {
        return (-5)**y;
    }

    function exp256(uint y) internal pure returns (uint) {
        return 256**y;
    }

    function expMinus256(uint y) internal pure returns (int) {
        return (-256)**y;
    }

    /// solc: semanticTests/viaYul/exp_literals.sol — the in-range cases (all of
    /// `exp_literals_success.sol`).
    function expLiteralBases() public pure {
        uint r1 = exp2(255);
        int r2 = expMinus2(255);
        uint r3 = exp5(110);
        int r4 = expMinus5(109);
        uint r5 = exp256(31);
        int r6 = expMinus256(31);
        uint r7 = expUintMax(1);
        int r8 = expIntMax(1);
        assert(r1 == 57896044618658097711785492504343953926634992332820282019728792003956564819968);
        assert(r2 == -57896044618658097711785492504343953926634992332820282019728792003956564819968);
        assert(r3 == 77037197775489434122239117703397092741524065928615527809597551822662353515625);
        assert(r4 == -15407439555097886824447823540679418548304813185723105561919510364532470703125);
        assert(r5 == 452312848583266388373324160190187140051835877600158453279131187530910662656);
        assert(r6 == -452312848583266388373324160190187140051835877600158453279131187530910662656);
        assert(r7 == 2**256 - 1 && r8 == -2**255);
    }

    function expI(int x, uint y) internal pure returns (int) {
        return x**y;
    }

    /// solc: semanticTests/viaYul/exp_neg.sol
    function expSigned() public pure {
        int r1 = expI(0, 0);
        int r2 = expI(2, 2);
        int r3 = expI(-1, 1);
        int r4 = expI(-1, 2);
        int r5 = expI(-2, 1);
        int r6 = expI(-7, 63);
        int r7 = expI(-128, 2);
        int r8 = expI(-2, 255);
        int r9 = expI(-8, 85);
        assert(r1 == 1 && r2 == 4 && r3 == -1 && r4 == 1 && r5 == -2);
        assert(r6 == -174251498233690814305510551794710260107945042018748343);
        assert(r7 == 0x4000);
        assert(r8 == -2**255 && r9 == -2**255);
    }

    function expI8(int8 x, uint8 y) internal pure returns (int) {
        return x**y;
    }

    /// solc: semanticTests/viaYul/exp_neg_overflow.sol — the in-range cases; the exponent of
    /// `f` is `uint8`, not `uint256`, as an `int8 ** uint256` draws solc's result-type warning.
    function expSignedSmallInRange() public pure {
        int r1 = expI8(2, 6);
        int r2 = expI8(-2, 7);
        int r3 = expI8(-7, 2);
        int r4 = expI8(-128, 0);
        int r5 = expI8(-128, 1);
        int r6 = expI8(-5, 3);
        int r7 = expI(-7, 90);
        assert(r1 == 64 && r2 == -128 && r3 == 0x31 && r4 == 1 && r5 == -128 && r6 == -125);
        assert(r7 == 11450477594321044359340126713545146077054004823284978858214566372120240027249);
    }

    function expU8(uint8 x, uint8 y) internal pure returns (uint) {
        return x**y;
    }

    /// solc: semanticTests/viaYul/exp_overflow.sol — the in-range cases.
    function expUnsignedSmallInRange() public pure {
        uint r1 = expU8(2, 7);
        uint r2 = expU8(15, 2);
        uint r3 = expU8(6, 3);
        uint r4 = expU(255, 32);
        uint r5 = expU(0x200000000000000000000000000000000, 1);
        assert(r1 == 0x80 && r2 == 225 && r3 == 0xd8);
        assert(r4 == 2**256 - 13630939032658036097408813250890608687528184442832962921928608997994916749311);
        assert(r5 == 0x200000000000000000000000000000000);
    }

    /// solc: semanticTests/viaYul/exp_various.sol
    function expVarious() public pure {
        uint r1 = expU8(0, 0);
        uint r2 = expU8(0, 3);
        uint r3 = expU8(3, 3);
        uint r4 = expU8(10, 2);
        uint r5 = expU(10, 10);
        uint r6 = expU(256, 31);
        assert(r1 == 1 && r2 == 0 && r3 == 0x1b && r4 == 100);
        assert(r5 == 10000000000);
        assert(r6 == 0x0100000000000000000000000000000000000000000000000000000000000000);
    }
}
