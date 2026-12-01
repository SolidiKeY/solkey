// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of semanticTests/{arithmetics,exponentiation,integer,operators} and
/// smtCheckerTests/{operators,overflow}.
contract SolcArithmetic {
    uint value1;
    uint value2;
    mapping(uint => uint) map;
    uint[] array;
    uint constant DEPTH = 32;
    uint constant MAX_COUNT = 2**DEPTH - 1;
    uint constant CX = 7;
    uint constant CY = 3;
    uint constant CZ = CX / CY;
    uint constant EX = 2;
    uint constant EY = EX ** 10;
    int256 constant SIGNED_CONSTANT = 42;
    uint256 shiftedConstant;
    int256 negativeShiftedConstant;
    int constant ROUNDING_A = 7;
    int constant ROUNDING_B = 3;
    int constant ROUNDING_C = ROUNDING_A / ROUNDING_B;
    int constant ROUNDING_D = (-ROUNDING_A) / ROUNDING_B;
    uint transient transientValue;
    int transient transientCounter;

    /// solc: semanticTests/arithmetics/divisiod_by_zero.sol
    /// @custom:key box
    function divisionTruncates(uint a, uint b) public pure {
        require(a == 7 && b == 2);
        uint r = a / b;
        assert(r == 3);
    }

    /// solc: semanticTests/arithmetics/divisiod_by_zero.sol
    /// @custom:key box
    function moduloRemainder(uint a, uint b) public pure {
        require(a == 7 && b == 2);
        uint r = a % b;
        assert(r == 1);
    }

    /// solc: semanticTests/arithmetics/unchecked_div_by_zero.sol
    /// @custom:key box
    function uncheckedDivision(uint a, uint b) public pure {
        require(a == 7 && b == 2);
        uint r;
        unchecked {
            r = a / b;
        }
        assert(r == 3);
    }

    /// solc: semanticTests/arithmetics/unchecked_div_by_zero.sol
    /// @custom:key box
    function uncheckedModulo(uint a, uint b) public pure {
        require(a == 7 && b == 2);
        uint r;
        unchecked {
            r = a % b;
        }
        assert(r == 1);
    }

    /// solc: semanticTests/arithmetics/signed_mod.sol
    /// @custom:key box
    function signedModPositive(int a, int b) public pure {
        require(a == 7 && b == 5);
        int r = a % b;
        assert(r == 2);
    }

    /// solc: semanticTests/arithmetics/signed_mod.sol
    /// @custom:key box
    function signedModNegativeDivisor(int a, int b) public pure {
        int minusFive = -5;
        require(a == 7 && b == minusFive);
        int r = a % b;
        assert(r == 2);
    }

    /// solc: semanticTests/arithmetics/signed_mod.sol
    /// @custom:key box
    function signedModNegativeDividend(int a, int b) public pure {
        int minusSeven = -7;
        require(a == minusSeven && b == 5);
        int r = a % b;
        int expected = -2;
        assert(r == expected);
    }

    /// solc: semanticTests/arithmetics/signed_mod.sol
    /// @custom:key box
    function signedModBothNegative(int a, int b) public pure {
        int minusFive = -5;
        require(a == minusFive && b == minusFive);
        int r = a % b;
        assert(r == 0);
    }

    /// solc: semanticTests/arithmetics/exp_associativity.sol
    /// @custom:key box
    function expRightAssociativeThree(uint a, uint b, uint c) public pure {
        require(a == 2 && b == 3 && c == 4);
        uint r = a ** b ** c;
        assert(r == 2417851639229258349412352);
    }

    /// solc: semanticTests/arithmetics/exp_associativity.sol
    /// @custom:key box
    function expRightAssociativeFour(uint a, uint b, uint c, uint d) public pure {
        require(a == 3 && b == 2 && c == 2 && d == 2);
        uint r = a ** b ** c ** d;
        assert(r == 43046721);
    }

    /// solc: semanticTests/arithmetics/exp_associativity.sol
    /// @custom:key box
    function expInvariant(uint a, uint b, uint c) public pure {
        require(a == 3 && b == 4 && c == 2);
        uint l = a ** b ** c;
        uint r = a ** (b ** c);
        assert(l == r);
    }

    /// solc: semanticTests/arithmetics/exp_associativity.sol
    /// @custom:key box
    function expLiteralMix(uint a, uint b) public pure {
        require(a == 2 && b == 3);
        uint l1 = a ** 2 ** b;
        uint r1 = a ** (2 ** b);
        uint l2 = 2 ** a ** b;
        uint r2 = 2 ** (a ** b);
        uint l3 = a ** b ** 2;
        uint r3 = a ** (b ** 2);
        assert(l1 == r1);
        assert(l2 == r2);
        assert(l3 == r3);
    }

    /// solc: semanticTests/arithmetics/exp_associativity.sol
    /// @custom:key box
    function expOtherOperators(uint a, uint b) public pure {
        require(a == 2 && b == 4);
        uint l1 = a ** b / 25;
        uint r1 = (a ** b) / 25;
        uint l2 = a ** b * 3 ** b;
        uint r2 = (a ** b) * (3 ** b);
        uint l3 = b ** a ** a / b ** a ** b;
        uint r3 = (b ** (a ** a)) / (b ** (a ** b));
        assert(l1 == r1);
        assert(l2 == r2);
        assert(l3 == r3);
    }

    /// solc: semanticTests/exponentiation/literal_base.sol
    /// @custom:key box
    function literalBaseThirteen(uint x) public pure {
        require(x == 13);
        uint a;
        int b;
        unchecked {
            a = 2 ** x;
            b = -2 ** x;
        }
        int expected = -8192;
        assert(a == 8192);
        assert(b == expected);
    }

    /// solc: semanticTests/exponentiation/literal_base.sol
    /// @custom:key box
    function literalBaseEvenExponent(uint x) public pure {
        require(x == 2);
        uint a;
        int b;
        unchecked {
            a = 2 ** x;
            b = -2 ** x;
        }
        assert(a == 4);
        assert(b == 4);
    }

    /// solc: semanticTests/integer/small_signed_types.sol
    function smallSignedTypesProduct() public pure {
        int r = -int32(10) * -int64(20);
        assert(r == 200);
    }

    /// solc: semanticTests/integer/many_local_variables.sol
    /// @custom:key box
    function manyLocalVariables(uint x1, uint x2, uint x3) public pure {
        require(x1 == 4096 && x2 == 65536 && x3 == 1048576);
        uint8 a = 0x1;
        uint8 b = 0x10;
        uint16 c = 0x100;
        uint y = a + b + c + x1 + x2 + x3;
        y += b + x2;
        assert(y == 0x121121);
    }

    function compoundAssignStep(uint x, uint y) internal returns (uint) {
        uint value3 = y;
        value1 += x;
        value3 *= x;
        uint v1 = value1;
        value2 *= value3 + v1;
        value2 += 7;
        uint w = value2;
        return w;
    }

    /// solc: semanticTests/operators/compound_assign.sol
    /// @custom:key box
    function compoundAssignSequence() public {
        require(value1 == 0 && value2 == 0);
        uint w1 = compoundAssignStep(0, 6);
        assert(w1 == 7);
        uint w2 = compoundAssignStep(1, 3);
        assert(w2 == 0x23);
        uint w3 = compoundAssignStep(2, 25);
        assert(w3 == 0x0746);
    }

    /// solc: smtCheckerTests/operators/division_truncates_correctly_1.sol
    /// @custom:key box
    function divisionTruncatesUnsigned(uint x, uint y) public pure {
        require(x == 0 && y == 0);
        x = 7;
        y = 2;
        uint r = x / y;
        assert(r == 3);
    }

    /// solc: smtCheckerTests/operators/division_truncates_correctly_2.sol
    /// @custom:key box
    function divisionTruncatesSignedPositive(int x, int y) public pure {
        require(x == 0 && y == 0);
        x = 7;
        y = 2;
        int r = x / y;
        assert(r == 3);
    }

    /// solc: smtCheckerTests/operators/division_truncates_correctly_3.sol
    /// @custom:key box
    function divisionTruncatesNegativeDividend(int x, int y) public pure {
        require(x == 0 && y == 0);
        x = -7;
        y = 2;
        int r = x / y;
        int expected = -3;
        assert(r == expected);
    }

    /// solc: smtCheckerTests/operators/division_truncates_correctly_4.sol
    /// @custom:key box
    function divisionTruncatesNegativeDivisor(int x, int y) public pure {
        require(x == 0 && y == 0);
        x = 7;
        y = -2;
        int r = x / y;
        int expected = -3;
        assert(r == expected);
    }

    /// solc: smtCheckerTests/operators/division_truncates_correctly_5.sol
    /// @custom:key box
    function divisionTruncatesBothNegative(int x, int y) public pure {
        require(x == 0 && y == 0);
        x = -7;
        y = -2;
        int r = x / y;
        assert(r == 3);
    }

    /// solc: smtCheckerTests/operators/mod.sol
    /// @custom:key box
    function modSignIgnoresDivisor(int x, int y) public pure {
        int minusTen = -10;
        require(y == minusTen && x == 100);
        int z1 = x % y;
        int z2 = x % -y;
        assert(z1 == z2);
    }

    /// solc: smtCheckerTests/operators/compound_add.sol
    /// @custom:key box
    function compoundAddSelfReference(uint x) public pure {
        require(x < 100);
        uint y = 100;
        y += y + x;
        assert(y < 300);
    }

    /// solc: smtCheckerTests/operators/compound_mul.sol
    /// @custom:key box
    function compoundMulSelfReference(uint x) public pure {
        require(x < 10);
        uint y = 10;
        y *= y + x;
        assert(y <= 190);
    }

    /// solc: smtCheckerTests/operators/compound_assignment_division_1.sol
    /// @custom:key box
    function compoundDivSelfReference(uint x) public pure {
        require(x == 2);
        uint y = 10;
        y /= y / x;
        assert(y == x);
    }

    /// solc: smtCheckerTests/operators/compound_add_mapping.sol
    /// @custom:key box
    function compoundAddMapping(uint x, uint p) public {
        require(x < 100);
        map[p] = 100;
        map[p] += map[p] + x;
        uint r = map[p];
        assert(r < 300);
    }

    /// solc: smtCheckerTests/operators/compound_mul_mapping.sol
    /// @custom:key box
    function compoundMulMapping(uint x, uint p) public {
        require(x < 10);
        map[p] = 10;
        map[p] *= map[p] + x;
        uint r = map[p];
        assert(r <= 190);
    }

    /// solc: smtCheckerTests/operators/compound_assignment_division_3.sol
    /// @custom:key box
    function compoundDivMapping(uint x, uint p) public {
        require(x == 2);
        map[p] = 10;
        map[p] /= map[p] / x;
        uint r = map[p];
        assert(r == x);
    }

    /// solc: smtCheckerTests/operators/compound_add_array_index.sol
    /// @custom:key box
    function compoundAddArrayIndex(uint x, uint p) public {
        require(p < array.length);
        require(x < 100);
        array[p] = 100;
        array[p] += array[p] + x;
        uint r = array[p];
        assert(r < 300);
    }

    /// solc: smtCheckerTests/operators/compound_mul_array_index.sol
    /// @custom:key box
    function compoundMulArrayIndex(uint x, uint p) public {
        require(p < array.length);
        require(x < 10);
        array[p] = 10;
        array[p] *= array[p] + x;
        uint r = array[p];
        assert(r <= 190);
    }

    /// solc: smtCheckerTests/operators/compound_assignment_division_2.sol
    /// @custom:key box
    function compoundDivArrayIndex(uint x, uint p) public {
        require(p < array.length);
        require(x == 2);
        array[p] = 10;
        array[p] /= array[p] / x;
        uint r = array[p];
        assert(r == x);
    }

    /// solc: smtCheckerTests/operators/unary_add.sol
    function unaryAddLocal() public pure {
        uint x = 2;
        uint a = ++x;
        assert(x == 3);
        assert(a == 3);
        uint b = x++;
        assert(x == 4);
        assert(b == 3);
    }

    /// solc: smtCheckerTests/operators/unary_sub.sol
    function unarySubLocal() public pure {
        uint x = 5;
        uint a = --x;
        assert(x == 4);
        assert(a == 4);
        uint b = x--;
        assert(x == 3);
        assert(b == 4);
    }

    /// solc: smtCheckerTests/operators/unary_add_mapping.sol
    /// @custom:key box
    function unaryAddMapping(uint x) public {
        require(x == 1);
        map[x] = 2;
        uint a = ++map[x];
        uint m1 = map[x];
        assert(m1 == 3);
        assert(a == 3);
        uint b = map[x]++;
        uint m2 = map[x];
        assert(m2 == 4);
        assert(b == 3);
    }

    /// solc: smtCheckerTests/operators/unary_sub_mapping.sol
    /// @custom:key box
    function unarySubMapping(uint x) public {
        require(x == 1);
        map[x] = 5;
        uint a = --map[x];
        uint m1 = map[x];
        assert(m1 == 4);
        assert(a == 4);
        uint b = map[x]--;
        uint m2 = map[x];
        assert(m2 == 3);
        assert(b == 4);
    }

    /// solc: smtCheckerTests/operators/unary_add_array.sol
    /// @custom:key box
    function unaryAddArray(uint x) public {
        require(x < array.length);
        array[x] = 2;
        uint a = ++array[x];
        uint m1 = array[x];
        assert(m1 == 3);
        assert(a == 3);
        uint b = array[x]++;
        uint m2 = array[x];
        assert(m2 == 4);
        assert(b == 3);
    }

    /// solc: smtCheckerTests/operators/unary_sub_array.sol
    /// @custom:key box
    function unarySubArray(uint x) public {
        require(x < array.length);
        array[x] = 5;
        uint a = --array[x];
        uint m1 = array[x];
        assert(m1 == 4);
        assert(a == 4);
        uint b = array[x]--;
        uint m2 = array[x];
        assert(m2 == 3);
        assert(b == 4);
    }

    /// solc: smtCheckerTests/overflow/overflow_and_underflow_chc.sol
    /// @custom:key box
    function signedSumOfZeros(int x, int y) public pure {
        require(x == 0 && y == 0);
        int r = x + y;
        assert(r == 0);
    }

    /// solc: smtCheckerTests/overflow/unsigned_guard_sub_overflow.sol
    /// @custom:key box
    function guardedSubtractionNonNegative(uint x, uint y) public pure {
        require(x >= y);
        uint r = x - y;
        assert(r >= 0);
    }

    function addUnchecked16(uint16 a, uint16 b) internal pure returns (uint16) {
        unchecked {
            return a + b;
        }
    }

    /// solc: semanticTests/arithmetics/unchecked_called_by_checked.sol
    /// @custom:key box
    function uncheckedCalledByChecked(uint16 a) public pure {
        require(a == 7);
        uint16 r = addUnchecked16(a, 0x100) + 0x100;
        assert(r == 0x0207);
    }

    /// solc: smtCheckerTests/operators/constant_propagation_1.sol
    function constantPropagationPower() public pure {
        uint d = DEPTH;
        uint m = MAX_COUNT;
        assert(d == 32);
        assert(m == 4294967295);
    }

    /// solc: smtCheckerTests/operators/constant_propagation_2.sol
    function constantPropagationDivision() public pure {
        uint z = CZ;
        uint a = CX / 3;
        uint b = 7 / CY;
        uint c = CZ * 3;
        assert(z == 2);
        assert(z == a);
        assert(z == b);
        assert(c != 7);
    }

    /// solc: smtCheckerTests/operators/const_exp_1.sol
    function constantExponent() public pure {
        uint y = EY;
        uint e = 2 ** 10;
        assert(y == e);
        assert(y == 1024);
    }

    /// solc: smtCheckerTests/operators/constant_evaluation_unary_minus_chc.sol
    function constantUnaryMinus() public pure {
        int r = -SIGNED_CONSTANT;
        int expected = -42;
        assert(r == expected);
    }

    modifier addUnchecked(uint a, uint b) {
        unchecked { a + b; }
        _;
    }

    /// solc: smtCheckerTests/operators/mod_signed.sol
    /// @custom:key box
    function modSignFollowsDividend(int x, int y) public pure {
        require(y != 0 && x == 42);
        int z1 = x % y;
        assert((x >= 0 && z1 >= 0) || (x <= 0 && z1 <= 0));
    }

    /// solc: smtCheckerTests/operators/mod_n.sol
    /// @custom:key box
    function modBelowDivisor(uint x, uint y) public pure {
        require(y > 0);
        uint z = x % y;
        assert(z < y);
    }

    /// solc: smtCheckerTests/operators/mod_even.sol
    /// @custom:key box
    function modOfDoubleIsZero(uint x) public pure {
        require(x < 10000);
        uint y = x * 2;
        uint m = y % 2;
        assert(m == 0);
    }

    /// solc: smtCheckerTests/operators/compound_add_chain.sol
    function compoundAddChain() public pure {
        uint a = 1;
        uint b = 3;
        uint c = 7;
        a += b += c;
        assert(b == 10 && a == 11);
        a += (b += c);
        assert(b == 17 && a == 28);
        a += a += a;
        assert(a == 112);
    }

    /// solc: semanticTests/arithmetics/checked_modifier_called_by_unchecked.sol
    /// @custom:key box
    function checkedModifierCalledByUnchecked(uint a, uint b, uint c) public pure addUnchecked(a, b) {
        require(a == 0xe000 && b == 0xe500 && c == 2);
        uint r = b + c;
        assert(r == 58626);
    }

    /// solc: smtCheckerTests/operators/compound_sub.sol
    /// @custom:key box
    function compoundSubSelfReference(uint x) public pure {
        require(x < 100);
        uint y = 200;
        y -= y - x;
        assert(y >= 0);
    }

    /// solc: smtCheckerTests/operators/compound_sub_mapping.sol
    /// @custom:key box
    function compoundSubMapping(uint x, uint p) public {
        require(x < 100);
        map[p] = 200;
        map[p] -= map[p] - x;
        uint r = map[p];
        assert(r >= 0);
    }

    /// solc: smtCheckerTests/operators/compound_sub_array_index.sol
    /// @custom:key box
    function compoundSubArrayIndex(uint x, uint p) public {
        require(p < array.length);
        require(x < 100);
        array[p] = 200;
        array[p] -= array[p] - x;
        uint r = array[p];
        assert(r >= 0);
    }

    /// solc: semanticTests/operators/shifts/shift_left.sol
    /// @custom:key box
    function shiftLeftParam(uint a, uint b) public pure {
        require(a == 0x4266 && b == 8);
        uint r = a << b;
        assert(r == 0x426600);
    }

    /// solc: semanticTests/operators/shifts/shift_right.sol
    /// @custom:key box
    function shiftRightParam(uint a, uint b) public pure {
        require(a == 0x4266 && b == 8);
        uint r = a >> b;
        assert(r == 0x42);
    }

    /// solc: semanticTests/operators/shifts/shift_constant_right_assignment.sol
    function shiftRightAssign() public pure {
        uint a = 0x4200;
        a >>= 8;
        assert(a == 0x42);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_literal.sol
    function shiftRightNegativeLiteral() public pure {
        int r = -4266 >> 1;
        int e = -2133;
        assert(r == e);
    }

    /// solc: smtCheckerTests/operators/unary_operators_tuple_1.sol
    /// @custom:key box
    function unaryOperatorsParenthesized(uint bb) public pure {
        require(bb >= 0 && bb <= 1);
        bool b = bb == 1;
        uint x;
        if (b) ++(x);
        if (b) --(x);
        if (b) delete(b);
        assert(x == 0);
        assert(!b);
    }

    /// solc: smtCheckerTests/operators/unary_operators_tuple_2.sol
    /// @custom:key box
    function unaryOperatorsNestedParentheses(uint bb) public pure {
        require(bb >= 0 && bb <= 1);
        bool b = bb == 1;
        uint x;
        if (b) ++((((((x))))));
        if (b) --((((((x))))));
        if (b) delete((((((b))))));
        assert(x == 0);
        assert(!b);
    }

    /// solc: smtCheckerTests/operators/unary_operators_tuple_3.sol
    /// @custom:key box
    function unaryOperatorsParenthesizedElse(uint bb) public pure {
        require(bb >= 0 && bb <= 1);
        bool b = bb == 1;
        uint x;
        if (b) ++(x);
        else x += 1;
        assert(x == 1);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue.sol
    function shiftRightNegativeLvalue() public pure {
        int256 a = -4266;
        assert(a >> 0 == -4266);
        assert(a >> 1 == -2133);
        assert(a >> 4 == -267);
        assert(a >> 8 == -17);
        assert(a >> 16 == -1);
        assert(a >> 17 == -1);
        a = -4267;
        assert(a >> 0 == -4267);
        assert(a >> 1 == -2134);
        assert(a >> 4 == -267);
        assert(a >> 8 == -17);
        assert(a >> 16 == -1);
        assert(a >> 17 == -1);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue.sol
    /// @custom:key box
    function shiftRightNegativeLvalueParam(int256 a, uint256 b) public pure {
        require(a == -4267 && b == 4);
        int256 r = a >> b;
        assert(r == -267);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue_assignment.sol
    function shiftRightNegativeLvalueAssign() public pure {
        int256 a = -4266;
        a >>= 8;
        assert(a == -17);
        a = -4267;
        a >>= 1;
        assert(a == -2134);
        a = -4267;
        a >>= 17;
        assert(a == -1);
    }

    /// solc: semanticTests/operators/shifts/shift_negative_constant_right.sol
    function shiftNegativeConstantRight() public {
        negativeShiftedConstant = -0x4200 >> 8;
        assert(negativeShiftedConstant == -66);
    }

    /// solc: semanticTests/operators/shifts/shift_negative_constant_left.sol
    function shiftNegativeConstantLeft() public {
        negativeShiftedConstant = -0x42 << 8;
        assert(negativeShiftedConstant == -16896);
    }

    /// solc: semanticTests/operators/shifts/shift_constant_right.sol
    function shiftConstantRight() public {
        shiftedConstant = 0x4200 >> 8;
        assert(shiftedConstant == 0x42);
    }

    /// solc: semanticTests/operators/shifts/shift_constant_left.sol
    function shiftConstantLeft() public {
        shiftedConstant = 0x42 << 8;
        assert(shiftedConstant == 0x4200);
    }

    /// solc: semanticTests/arithmetics/addmod_mulmod.sol
    function addmodLiteralsUnbounded() public pure {
        assert((2**255 + 2**255) % 7 == addmod(2**255, 2**255, 7));
        assert((2**255 + 2**255) % 7 == addmod(2**255, 2**255, 7));
    }

    /// solc: semanticTests/arithmetics/addmod_mulmod_zero.sol
    /// @custom:key box
    function addmodZeroModulusReverts(uint256 d) public pure {
        require(d == 0);
        uint256 r = addmod(1, 2, d);
        assert(false);
    }

    /// solc: semanticTests/arithmetics/addmod_mulmod_zero.sol
    /// @custom:key box
    function mulmodZeroModulusReverts(uint256 d) public pure {
        require(d == 0);
        uint256 r = mulmod(1, 2, d);
        assert(false);
    }

    /// solc: semanticTests/arithmetics/addmod_mulmod_zero.sol
    function addmodMulmodZeroOperands() public pure {
        uint256 r1 = mulmod(0, 1, 2);
        uint256 r2 = mulmod(1, 0, 2);
        uint256 r3 = addmod(0, 1, 2);
        uint256 r4 = addmod(1, 0, 2);
        uint256 r = 2;
        assert(r == 2);
    }

    /// solc: semanticTests/constantEvaluator/negative_fractional_mod.sol
    function negativeFractionalMod() public pure {
        int x = int((-(-5.2 % 3)) * 5);
        int t = 5;
        assert(x == 11);
        assert((-(-t % 3)) * 5 == 10);
    }

    /// solc: semanticTests/constantEvaluator/rounding.sol
    function constantRounding() public pure {
        assert(ROUNDING_C == 2);
        assert(-ROUNDING_D == 2);
    }

    /// solc: semanticTests/expressions/exp_operator_const.sol
    function expOperatorConst() public pure {
        uint d = 2 ** 3;
        assert(d == 8);
    }

    /// solc: semanticTests/expressions/exp_operator_const_signed.sol
    function expOperatorConstSigned() public pure {
        int d = (-2) ** 3;
        assert(d == -8);
    }

    /// solc: semanticTests/expressions/exp_zero_literal.sol
    function expZeroLiteral() public pure {
        uint d = 0 ** 0;
        assert(d == 1);
    }

    /// solc: semanticTests/expressions/unary_too_long_literal.sol
    function unaryTooLongLiteral() public pure {
        assert(0 < ~~84926290883049832306107864558384249403874903260938453235235091622489261765859);
    }

    /// solc: semanticTests/arithmetics/checked_add_v2.sol
    /// @custom:key box
    function checkedAdd16BelowMax(uint16 a, uint16 b) public pure {
        require(a == 65534 && b == 0);
        uint16 r = a + b;
        assert(r == 0xfffe);
    }

    /// solc: semanticTests/arithmetics/checked_add_v2.sol
    /// @custom:key box
    function checkedAdd16AtMax(uint16 a, uint16 b) public pure {
        require(a == 65535 && b == 0);
        uint16 r = a + b;
        assert(r == 0xffff);
    }


    /// solc: semanticTests/expressions/conditional_expression_different_types.sol
    /// @custom:key box
    function conditionalDifferentWidths(uint c) public pure {
        require(c <= 1);
        bool cond = c == 1;
        uint8 x = 0xcd;
        uint16 y = 0xabab;
        uint r = cond ? x : y;
        if (cond) {
            assert(r == 0xcd);
        } else {
            assert(r == 0xabab);
        }
    }

    /// solc: semanticTests/integer/basic.sol
    function integerBasicLimits() public pure {
        uint uint_min = type(uint).min;
        assert(uint_min == 0);
        uint uint_max = type(uint).max;
        assert(uint_max == 2**256 - 1);
        assert(uint_max == 115792089237316195423570985008687907853269984665640564039457584007913129639935);
        int int_min = type(int).min;
        assert(int_min == -2**255);
        assert(int_min == -57896044618658097711785492504343953926634992332820282019728792003956564819968);
        int int_max = type(int).max;
        assert(int_max == 2**255 -1);
        assert(int_max == 57896044618658097711785492504343953926634992332820282019728792003956564819967);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMinA() public pure {
        int8 int8_min = type(int8).min;
        assert(int8_min == -2**7);
        int16 int16_min = type(int16).min;
        assert(int16_min == -2**15);
        int24 int24_min = type(int24).min;
        assert(int24_min == -2**23);
        int32 int32_min = type(int32).min;
        assert(int32_min == -2**31);
        int40 int40_min = type(int40).min;
        assert(int40_min == -2**39);
        int48 int48_min = type(int48).min;
        assert(int48_min == -2**47);
        int56 int56_min = type(int56).min;
        assert(int56_min == -2**55);
        int64 int64_min = type(int64).min;
        assert(int64_min == -2**63);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMinB() public pure {
        int72 int72_min = type(int72).min;
        assert(int72_min == -2**71);
        int80 int80_min = type(int80).min;
        assert(int80_min == -2**79);
        int88 int88_min = type(int88).min;
        assert(int88_min == -2**87);
        int96 int96_min = type(int96).min;
        assert(int96_min == -2**95);
        int104 int104_min = type(int104).min;
        assert(int104_min == -2**103);
        int112 int112_min = type(int112).min;
        assert(int112_min == -2**111);
        int120 int120_min = type(int120).min;
        assert(int120_min == -2**119);
        int128 int128_min = type(int128).min;
        assert(int128_min == -2**127);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMinC() public pure {
        int136 int136_min = type(int136).min;
        assert(int136_min == -2**135);
        int144 int144_min = type(int144).min;
        assert(int144_min == -2**143);
        int152 int152_min = type(int152).min;
        assert(int152_min == -2**151);
        int160 int160_min = type(int160).min;
        assert(int160_min == -2**159);
        int168 int168_min = type(int168).min;
        assert(int168_min == -2**167);
        int176 int176_min = type(int176).min;
        assert(int176_min == -2**175);
        int184 int184_min = type(int184).min;
        assert(int184_min == -2**183);
        int192 int192_min = type(int192).min;
        assert(int192_min == -2**191);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMinD() public pure {
        int200 int200_min = type(int200).min;
        assert(int200_min == -2**199);
        int208 int208_min = type(int208).min;
        assert(int208_min == -2**207);
        int216 int216_min = type(int216).min;
        assert(int216_min == -2**215);
        int224 int224_min = type(int224).min;
        assert(int224_min == -2**223);
        int232 int232_min = type(int232).min;
        assert(int232_min == -2**231);
        int240 int240_min = type(int240).min;
        assert(int240_min == -2**239);
        int248 int248_min = type(int248).min;
        assert(int248_min == -2**247);
        int256 int256_min = type(int256).min;
        assert(int256_min == -2**255);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMaxA() public pure {
        int8 int8_max = type(int8).max;
        assert(int8_max == 2**7-1);
        int16 int16_max = type(int16).max;
        assert(int16_max == 2**15-1);
        int24 int24_max = type(int24).max;
        assert(int24_max == 2**23-1);
        int32 int32_max = type(int32).max;
        assert(int32_max == 2**31-1);
        int40 int40_max = type(int40).max;
        assert(int40_max == 2**39-1);
        int48 int48_max = type(int48).max;
        assert(int48_max == 2**47-1);
        int56 int56_max = type(int56).max;
        assert(int56_max == 2**55-1);
        int64 int64_max = type(int64).max;
        assert(int64_max == 2**63-1);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMaxB() public pure {
        int72 int72_max = type(int72).max;
        assert(int72_max == 2**71-1);
        int80 int80_max = type(int80).max;
        assert(int80_max == 2**79-1);
        int88 int88_max = type(int88).max;
        assert(int88_max == 2**87-1);
        int96 int96_max = type(int96).max;
        assert(int96_max == 2**95-1);
        int104 int104_max = type(int104).max;
        assert(int104_max == 2**103-1);
        int112 int112_max = type(int112).max;
        assert(int112_max == 2**111-1);
        int120 int120_max = type(int120).max;
        assert(int120_max == 2**119-1);
        int128 int128_max = type(int128).max;
        assert(int128_max == 2**127-1);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMaxC() public pure {
        int136 int136_max = type(int136).max;
        assert(int136_max == 2**135-1);
        int144 int144_max = type(int144).max;
        assert(int144_max == 2**143-1);
        int152 int152_max = type(int152).max;
        assert(int152_max == 2**151-1);
        int160 int160_max = type(int160).max;
        assert(int160_max == 2**159-1);
        int168 int168_max = type(int168).max;
        assert(int168_max == 2**167-1);
        int176 int176_max = type(int176).max;
        assert(int176_max == 2**175-1);
        int184 int184_max = type(int184).max;
        assert(int184_max == 2**183-1);
        int192 int192_max = type(int192).max;
        assert(int192_max == 2**191-1);
    }

    /// solc: semanticTests/integer/int.sol
    function intLimitsMaxD() public pure {
        int200 int200_max = type(int200).max;
        assert(int200_max == 2**199-1);
        int208 int208_max = type(int208).max;
        assert(int208_max == 2**207-1);
        int216 int216_max = type(int216).max;
        assert(int216_max == 2**215-1);
        int224 int224_max = type(int224).max;
        assert(int224_max == 2**223-1);
        int232 int232_max = type(int232).max;
        assert(int232_max == 2**231-1);
        int240 int240_max = type(int240).max;
        assert(int240_max == 2**239-1);
        int248 int248_max = type(int248).max;
        assert(int248_max == 2**247-1);
        int256 int256_max = type(int256).max;
        assert(int256_max == 2**255-1);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMinA() public pure {
        uint8 uint8_min = type(uint8).min;
        assert(uint8_min == 0);
        uint16 uint16_min = type(uint16).min;
        assert(uint16_min == 0);
        uint24 uint24_min = type(uint24).min;
        assert(uint24_min == 0);
        uint32 uint32_min = type(uint32).min;
        assert(uint32_min == 0);
        uint40 uint40_min = type(uint40).min;
        assert(uint40_min == 0);
        uint48 uint48_min = type(uint48).min;
        assert(uint48_min == 0);
        uint56 uint56_min = type(uint56).min;
        assert(uint56_min == 0);
        uint64 uint64_min = type(uint64).min;
        assert(uint64_min == 0);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMinB() public pure {
        uint72 uint72_min = type(uint72).min;
        assert(uint72_min == 0);
        uint80 uint80_min = type(uint80).min;
        assert(uint80_min == 0);
        uint88 uint88_min = type(uint88).min;
        assert(uint88_min == 0);
        uint96 uint96_min = type(uint96).min;
        assert(uint96_min == 0);
        uint104 uint104_min = type(uint104).min;
        assert(uint104_min == 0);
        uint112 uint112_min = type(uint112).min;
        assert(uint112_min == 0);
        uint120 uint120_min = type(uint120).min;
        assert(uint120_min == 0);
        uint128 uint128_min = type(uint128).min;
        assert(uint128_min == 0);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMinC() public pure {
        uint136 uint136_min = type(uint136).min;
        assert(uint136_min == 0);
        uint144 uint144_min = type(uint144).min;
        assert(uint144_min == 0);
        uint152 uint152_min = type(uint152).min;
        assert(uint152_min == 0);
        uint160 uint160_min = type(uint160).min;
        assert(uint160_min == 0);
        uint168 uint168_min = type(uint168).min;
        assert(uint168_min == 0);
        uint176 uint176_min = type(uint176).min;
        assert(uint176_min == 0);
        uint184 uint184_min = type(uint184).min;
        assert(uint184_min == 0);
        uint192 uint192_min = type(uint192).min;
        assert(uint192_min == 0);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMinD() public pure {
        uint200 uint200_min = type(uint200).min;
        assert(uint200_min == 0);
        uint208 uint208_min = type(uint208).min;
        assert(uint208_min == 0);
        uint216 uint216_min = type(uint216).min;
        assert(uint216_min == 0);
        uint224 uint224_min = type(uint224).min;
        assert(uint224_min == 0);
        uint232 uint232_min = type(uint232).min;
        assert(uint232_min == 0);
        uint240 uint240_min = type(uint240).min;
        assert(uint240_min == 0);
        uint248 uint248_min = type(uint248).min;
        assert(uint248_min == 0);
        uint256 uint256_min = type(uint256).min;
        assert(uint256_min == 0);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMaxA() public pure {
        uint8 uint8_max = type(uint8).max;
        assert(uint8_max == 2**8-1);
        uint16 uint16_max = type(uint16).max;
        assert(uint16_max == 2**16-1);
        uint24 uint24_max = type(uint24).max;
        assert(uint24_max == 2**24-1);
        uint32 uint32_max = type(uint32).max;
        assert(uint32_max == 2**32-1);
        uint40 uint40_max = type(uint40).max;
        assert(uint40_max == 2**40-1);
        uint48 uint48_max = type(uint48).max;
        assert(uint48_max == 2**48-1);
        uint56 uint56_max = type(uint56).max;
        assert(uint56_max == 2**56-1);
        uint64 uint64_max = type(uint64).max;
        assert(uint64_max == 2**64-1);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMaxB() public pure {
        uint72 uint72_max = type(uint72).max;
        assert(uint72_max == 2**72-1);
        uint80 uint80_max = type(uint80).max;
        assert(uint80_max == 2**80-1);
        uint88 uint88_max = type(uint88).max;
        assert(uint88_max == 2**88-1);
        uint96 uint96_max = type(uint96).max;
        assert(uint96_max == 2**96-1);
        uint104 uint104_max = type(uint104).max;
        assert(uint104_max == 2**104-1);
        uint112 uint112_max = type(uint112).max;
        assert(uint112_max == 2**112-1);
        uint120 uint120_max = type(uint120).max;
        assert(uint120_max == 2**120-1);
        uint128 uint128_max = type(uint128).max;
        assert(uint128_max == 2**128-1);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMaxC() public pure {
        uint136 uint136_max = type(uint136).max;
        assert(uint136_max == 2**136-1);
        uint144 uint144_max = type(uint144).max;
        assert(uint144_max == 2**144-1);
        uint152 uint152_max = type(uint152).max;
        assert(uint152_max == 2**152-1);
        uint160 uint160_max = type(uint160).max;
        assert(uint160_max == 2**160-1);
        uint168 uint168_max = type(uint168).max;
        assert(uint168_max == 2**168-1);
        uint176 uint176_max = type(uint176).max;
        assert(uint176_max == 2**176-1);
        uint184 uint184_max = type(uint184).max;
        assert(uint184_max == 2**184-1);
        uint192 uint192_max = type(uint192).max;
        assert(uint192_max == 2**192-1);
    }

    /// solc: semanticTests/integer/uint.sol
    function uintLimitsMaxD() public pure {
        uint200 uint200_max = type(uint200).max;
        assert(uint200_max == 2**200-1);
        uint208 uint208_max = type(uint208).max;
        assert(uint208_max == 2**208-1);
        uint216 uint216_max = type(uint216).max;
        assert(uint216_max == 2**216-1);
        uint224 uint224_max = type(uint224).max;
        assert(uint224_max == 2**224-1);
        uint232 uint232_max = type(uint232).max;
        assert(uint232_max == 2**232-1);
        uint240 uint240_max = type(uint240).max;
        assert(uint240_max == 2**240-1);
        uint248 uint248_max = type(uint248).max;
        assert(uint248_max == 2**248-1);
        uint256 uint256_max = type(uint256).max;
        assert(uint256_max == 2**256-1);
    }

    function transientCompoundStep(uint x, uint y) internal returns (uint) {
        uint value3 = y;
        value1 += x;
        value3 *= x;
        transientValue += value3 + value1;
        transientValue += 7;
        uint w = transientValue;
        return w;
    }

    /// solc: semanticTests/operators/compound_assign_transient_storage.sol
    /// @custom:key box
    function transientCompoundFirstCall() public {
        require(value1 == 0 && transientValue == 0);
        uint w = transientCompoundStep(0, 6);
        assert(w == 7);
    }

    /// solc: semanticTests/operators/compound_assign_transient_storage.sol
    /// @custom:key box
    function transientCompoundSecondCall() public {
        require(value1 == 0 && transientValue == 0);
        uint w = transientCompoundStep(1, 3);
        assert(w == 11);
        assert(value1 == 1);
    }

    /// solc: semanticTests/operators/transient_storage_variable_increment_decrement.sol
    /// @custom:key box
    function transientIncrementDecrement() public {
        require(transientCounter == 0);
        ++transientCounter;
        ++transientCounter;
        --transientCounter;
        transientCounter++;
        transientCounter--;
        int r = transientCounter;
        assert(r == 1);
    }

    /// solc: semanticTests/operators/shifts/shift_constant_left_assignment.sol
    function shiftConstantLeftAssign() public pure {
        uint256 a = 0x42;
        a <<= 8;
        assert(a == 0x4200);
    }

    /// solc: semanticTests/operators/shifts/shift_left_assignment.sol
    /// @custom:key box
    function shiftLeftAssignParam(uint256 a, uint256 b) public pure {
        require(a == 0x4266 && b == 0x11);
        a <<= b;
        assert(a == 0x84cc0000);
    }

    /// solc: semanticTests/operators/shifts/shift_left_assignment.sol
    /// @custom:key box
    function shiftLeftAssignTopBits(uint256 a, uint256 b) public pure {
        require(a == 0x4266 && b == 0xf0);
        a <<= b;
        assert(a == 0x4266000000000000000000000000000000000000000000000000000000000000);
    }

    /// solc: semanticTests/operators/shifts/shift_left_assignment_different_type.sol
    /// @custom:key box
    function shiftLeftAssignUint8Amount(uint256 a, uint8 b) public pure {
        require(a == 0x4266 && b == 0x10);
        a <<= b;
        assert(a == 0x42660000);
    }

    /// solc: semanticTests/operators/shifts/shift_left_uint32.sol
    /// @custom:key box
    function shiftLeftUint32(uint32 a, uint32 b) public pure {
        require(a == 0x4266 && b == 0x11);
        uint256 r = a << b;
        assert(r == 0x84cc0000);
    }

    /// solc: semanticTests/operators/shifts/shift_left_uint8.sol
    /// @custom:key box
    function shiftLeftUint8ByZero(uint8 a, uint8 b) public pure {
        require(a == 0x66 && b == 0);
        uint256 r = a << b;
        assert(r == 0x66);
    }

    /// solc: semanticTests/operators/shifts/shift_overflow.sol
    /// @custom:key box
    function shiftLeftUint8NoOverflow(uint8 x, uint8 y) public pure {
        require(x == 255 && y == 0);
        uint8 r = x << y;
        assert(r == 255);
    }

    /// solc: semanticTests/operators/shifts/shift_overflow.sol
    /// @custom:key box
    function shiftLeftInt8NoOverflow(int8 x, uint8 y) public pure {
        require(x == 1 && y == 6);
        int8 r = x << y;
        assert(r == 64);
    }

    /// solc: semanticTests/operators/shifts/shift_right_assignment.sol
    /// @custom:key box
    function shiftRightAssignParam(uint256 a, uint256 b) public pure {
        require(a == 0x4266 && b == 8);
        a >>= b;
        assert(a == 0x42);
    }

    /// solc: semanticTests/operators/shifts/shift_right_assignment.sol
    /// @custom:key box
    function shiftRightAssignToZero(uint256 a, uint256 b) public pure {
        require(a == 0x4266 && b == 0x11);
        a >>= b;
        assert(a == 0);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue_int16.sol
    /// @custom:key box
    function shiftRightNegativeInt16(int16 a, uint16 b) public pure {
        require(a == -4267 && b == 4);
        int256 r = a >> b;
        assert(r == -267);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue_int16.sol
    /// @custom:key box
    function shiftRightNegativeInt16Saturates(int16 a, uint16 b) public pure {
        require(a == -4266 && b == 17);
        int256 r = a >> b;
        assert(r == -1);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue_int32.sol
    /// @custom:key box
    function shiftRightNegativeInt32(int32 a, uint32 b) public pure {
        require(a == -4266 && b == 1);
        int256 r = a >> b;
        assert(r == -2133);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue_int32.sol
    /// @custom:key box
    function shiftRightNegativeInt32Eight(int32 a, uint32 b) public pure {
        require(a == -4267 && b == 8);
        int256 r = a >> b;
        assert(r == -17);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue_int8.sol
    /// @custom:key box
    function shiftRightNegativeInt8(int8 a, uint8 b) public pure {
        require(a == -67 && b == 1);
        int256 r = a >> b;
        assert(r == -34);
    }

    /// solc: semanticTests/operators/shifts/shift_right_negative_lvalue_int8.sol
    /// @custom:key box
    function shiftRightNegativeInt8Saturates(int8 a, uint8 b) public pure {
        require(a == -66 && b == 16);
        int256 r = a >> b;
        assert(r == -1);
    }

    /// solc: semanticTests/operators/shifts/shift_right_uint32.sol
    /// @custom:key box
    function shiftRightUint32(uint32 a, uint32 b) public pure {
        require(a == 0x4266 && b == 8);
        uint256 r = a >> b;
        assert(r == 0x42);
    }

    /// solc: semanticTests/operators/shifts/shift_right_uint8.sol
    /// @custom:key box
    function shiftRightUint8ToZero(uint8 a, uint8 b) public pure {
        require(a == 0x66 && b == 8);
        uint256 r = a >> b;
        assert(r == 0);
    }


    /// solc: smtCheckerTests/math/addmod_1.sol
    function addmodUnboundedSum() public pure {
        assert(addmod(2**256 - 1, 10, 9) == 7);
    }

    /// solc: smtCheckerTests/math/addmod_mulmod.sol
    function addmodMatchesLiteralMod() public pure {
        uint x;
        if ((2**255 + 2**255) % 7 != addmod(2**255, 2**255, 7)) x = 1;
        if ((2**255 + 2**255) % 7 != addmod(2**255, 2**255, 7)) x = 2;
        assert(x == 0);
    }

    /// solc: smtCheckerTests/math/addmod_mulmod_zero.sol
    function addmodMulmodZeroOperandsAgree() public pure {
        uint x = mulmod(0, 1, 2);
        uint y = mulmod(1, 0, 2);
        assert(x == y);
        uint z = addmod(0, 1, 2);
        uint t = addmod(1, 0, 2);
        assert(z == t);
    }

    /// solc: smtCheckerTests/math/addmulmod.sol
    /// @custom:key box
    function addmodMultiplesOfThirteen(uint x, uint y) public pure {
        require(x >= 0 && x < 1000 && y >= 0 && y < 1000);
        require(x % 13 == 0);
        require(y % 13 == 0);
        uint z = addmod(x, y, 13);
        assert(z == 0);
    }

    /// solc: smtCheckerTests/math/addmulmod.sol
    /// @custom:key box
    function mulmodMultiplesOfThirteen(uint x, uint y) public pure {
        require(x >= 0 && x < 1000 && y >= 0 && y < 1000);
        require(x % 13 == 0);
        require(y % 13 == 0);
        uint z = mulmod(x, y, 13);
        assert(z == 0);
    }

    /// solc: smtCheckerTests/math/mulmod_1.sol
    function mulmodUnboundedProduct() public pure {
        assert(mulmod(2**256 - 1, 2, 14) == 2);
    }
}
