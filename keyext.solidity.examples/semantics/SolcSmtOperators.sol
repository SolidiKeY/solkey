// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

abstract contract D {
    function d() public virtual;
}

/// Ports of smtCheckerTests/operators.
contract SolcSmtOperators {
    D dd;

    function condSetXCall() internal returns (uint) {
        condX = 2;
        dd.d();
        return condX;
    }

    struct S8 { uint8 x; }

    uint chainX;
    int ax;
    int ay;
    uint[] memberArr;
    int[] intArr;
    uint[] delArr;
    uint[] sideArr;
    uint condX;
    uint ternS;

    /// solc: smtCheckerTests/operators/assignment_chain_tuple_contract_2.sol
    function assignmentChainContractMember() public {
        SolcSmtOperators.chainX = SolcSmtOperators.chainX = 2;
        assert(chainX == 2);
    }

    /// solc: smtCheckerTests/operators/assignment_contract_member_variable.sol
    /// @custom:key box
    function assignmentContractMemberVariable() public {
        require(SolcSmtOperators.ax < 100);
        SolcSmtOperators.ay = SolcSmtOperators.ax++;
        assert(SolcSmtOperators.ay == SolcSmtOperators.ax - 1);
        SolcSmtOperators.ay = ++SolcSmtOperators.ax;
        assert(SolcSmtOperators.ay == SolcSmtOperators.ax);
        delete SolcSmtOperators.ax;
        assert(SolcSmtOperators.ax == 0);
        SolcSmtOperators.ay = SolcSmtOperators.ax--;
        assert(SolcSmtOperators.ay == SolcSmtOperators.ax + 1);
        assert(SolcSmtOperators.ay == 0);
        SolcSmtOperators.ay = --SolcSmtOperators.ax;
        assert(SolcSmtOperators.ay == SolcSmtOperators.ax);
        SolcSmtOperators.ax += 10;
        assert(SolcSmtOperators.ay + 10 == SolcSmtOperators.ax);
        SolcSmtOperators.ax -= 10;
        assert(SolcSmtOperators.ay == SolcSmtOperators.ax);
    }

    /// solc: smtCheckerTests/operators/assignment_contract_member_variable_array.sol
    /// @custom:key box
    function assignmentContractMemberArray() public {
        require(memberArr.length == 0);
        SolcSmtOperators.memberArr.push(2);
        assert(SolcSmtOperators.memberArr[SolcSmtOperators.memberArr.length - 1] == 2);
        SolcSmtOperators.memberArr.pop();
        assert(SolcSmtOperators.memberArr.length == 0);
    }

    /// solc: smtCheckerTests/operators/assignment_contract_member_variable_array_3.sol
    /// @custom:key box
    function assignmentContractMemberArrayAlias() public {
        require(intArr.length == 0);
        intArr.push(1);
        int[] storage u = intArr;
        assert(u[0] == 1);
        int[] memory b = new int[](2);
        intArr = b;
        assert(u[0] == 0);
        SolcSmtOperators.intArr = b;
        assert(u[0] == 0);
        assert(u.length == 2);
    }

    /// solc: smtCheckerTests/operators/bitwise_and_int.sol
    function bitwiseAndInt() public pure {
        int8 x = 1;
        int8 y = 0;
        assert(x & y == 0);
        x = -1; y = 3;
        assert(x & y == 3);
        y = -1;
        int8 z = x & y;
        assert(z == -1);
        y = 127;
        assert(x & y == 127);
    }

    /// solc: smtCheckerTests/operators/bitwise_and_rational.sol
    function bitwiseAndRational() public pure {
        assert(1 & 0 == 0);
        assert(-1 & 3 == 3);
        assert(-1 & -1 == -1);
        assert(-1 & 127 == 127);
    }

    /// solc: smtCheckerTests/operators/bitwise_and_uint.sol
    function bitwiseAndUint() public pure {
        uint8 x = 1;
        uint16 y = 0;
        assert(x & y == 0);
        x = 0xff;
        y = 0xffff;
        assert(x & y == 0xff);
    }

    /// solc: smtCheckerTests/operators/bitwise_rational_1.sol
    function bitwiseRational1() public pure {
        uint x = 115792089237316195423570985008687907853269984665640564039457584007913129639935 - 1;
        assert(x == 2**256 - 2);
        assert(~1 == -2);
    }

    /// solc: smtCheckerTests/operators/bitwise_xor_int.sol
    function bitwiseXorInt() public pure {
        int8 x = 1;
        int16 y = 0;
        assert(x ^ y == 1);
        int16 z = -1;
        assert(x ^ z == -2);
        assert(y ^ z == -1);
        x = 7; y = 3;
        assert(x ^ y > 3);
        assert(x ^ y == 4);
    }

    /// solc: smtCheckerTests/operators/bitwise_xor_uint.sol
    function bitwiseXorUint() public pure {
        uint8 x = 1;
        uint16 y = 0;
        assert(x ^ y != 0);
        x = 0xff;
        y = 0xff00;
        assert(x ^ y == 0xffff);
    }

    /// solc: smtCheckerTests/operators/compound_shl_1.sol
    /// @custom:key box
    function compoundShiftLeftPositive(uint pb) public pure {
        require(pb >= 0 && pb <= 1);
        bool b = pb == 1;
        uint v = 1000000;
        if (b)
            v <<= 2;
        assert(v > 0);
    }

    function condSetX() internal returns (uint) {
        condX = 2;
        return condX;
    }

    /// solc: smtCheckerTests/operators/conditional_assignment_4.sol
    /// @custom:key box
    function conditionalAssignmentCallInBranch(uint pb) public {
        require(pb >= 0 && pb <= 1);
        bool b = pb == 1;
        condX = 1;
        uint y = b ? condSetX() : 3;
        assert(condX == 2 || condX == 1);
        assert(y == 2 || y == 3);
    }

    function squareBelow1000(uint a) internal pure returns (uint b) {
        require(a < 1000);
        return a * a;
    }

    function plus100Below1000(uint a) internal pure returns (uint b) {
        require(a < 1000);
        return a + 100;
    }

    /// solc: smtCheckerTests/operators/conditional_assignment_function_2.sol
    /// @custom:key box
    function conditionalAssignmentFunctions(uint a) public pure {
        require(a >= 0 && a < 2000);
        uint c = a < 5 ? plus100Below1000(a) : squareBelow1000(a);
        assert(c >= 25);
    }

    function delInit() internal {
        delArr.push();
        delArr.push();
        delArr.push();
    }

    /// solc: smtCheckerTests/operators/delete_function.sol
    /// @custom:key box
    function deleteInFunction(uint pb) public {
        require(pb >= 1 && pb <= 1);
        bool b = pb == 1;
        require(delArr.length == 0);
        delInit();
        delArr[2] = 3;
        require(b);
        if (b)
            delete delArr;
        else
            delete delArr[2];
        delInit();
        assert(delArr[2] == 0);
        assert(delArr[1] == 0);
    }

    /// solc: smtCheckerTests/operators/delete_struct.sol
    /// @custom:key box
    function deleteMemoryStruct(uint pb) public pure {
        require(pb >= 0 && pb <= 1);
        bool b = pb == 1;
        S8 memory s;
        s.x = 2;
        if (b)
            delete s;
        else
            delete s.x;
        assert(s.x == 0);
    }

    function sideEffectRef() internal returns (uint[] storage) {
        if (sideArr[2] == 0)
            sideArr[2] = 3;
        return sideArr;
    }

    /// solc: smtCheckerTests/operators/index_access_side_effect.sol
    /// @custom:key box
    function indexAccessSideEffect() public {
        require(sideArr.length == 0);
        sideArr.push();
        sideArr.push();
        sideArr.push();
        sideArr.push();
        require(sideArr[2] == 0);
        assert(sideEffectRef()[2] == 3);
    }

    /// solc: smtCheckerTests/operators/integer_new.sol
    function newEmptyArray() public pure {
        uint[] memory x = new uint[](0);
        assert(x.length == 0);
    }

    /// solc: smtCheckerTests/operators/integer_new.sol
    function newArrayZeroed() public pure {
        uint[] memory x = new uint[](3);
        assert(x.length == 3);
        assert(x[0] == 0);
        assert(x[1] == 0);
        assert(x[2] == 0);
    }

    /// solc: smtCheckerTests/operators/integer_new.sol
    /// @custom:key box
    function newArrayOutOfBoundsWriteReverts() public pure {
        uint[] memory x = new uint[](3);
        assert(x.length == 3);
        x[0] = 0x12;
        x[1] = 0x34;
        assert(x[0] == 0x12);
        assert(x[1] == 0x34);
        x[5] = 0xff;
        assert(false);
    }

    /// solc: smtCheckerTests/operators/integer_new.sol
    /// @custom:key box
    function newArraySymbolicSize(uint size) public pure {
        require(size >= 2 && size < 10);
        uint[] memory x = new uint[](size);
        assert(x.length == size);
        require(size >= 2);
        x[0] = 0x12;
        x[1] = 0x34;
        assert(x[0] == 0x12);
        assert(x[1] == 0x34);
    }

    /// solc: smtCheckerTests/operators/mod_n_uint16.sol
    /// @custom:key box
    function modUint16Bounded(uint16 x, uint16 y) public pure {
        require(x >= 0 && x < 65536 && y >= 0 && y < 65536);
        require(y > 0);
        uint z = x % y;
        assert(z < 100_000);
    }

    function shlAssign(uint256 a, uint256 b) internal pure returns (uint256) {
        a <<= b;
        return a;
    }

    function shrAssign(uint256 a, uint256 b) internal pure returns (uint256) {
        a >>= b;
        return a;
    }

    function shl256(uint256 a, uint256 b) internal pure returns (uint256) {
        return a << b;
    }

    function shr256(uint256 a, uint256 b) internal pure returns (uint256) {
        return a >> b;
    }

    function shl32(uint32 a, uint32 b) internal pure returns (uint256) {
        return a << b;
    }

    function shr32(uint32 a, uint32 b) internal pure returns (uint256) {
        return a >> b;
    }

    function shl8(uint8 a, uint8 b) internal pure returns (uint256) {
        return a << b;
    }

    function shr8(uint8 a, uint8 b) internal pure returns (uint256) {
        return a >> b;
    }

    function leftU(uint8 x, uint8 y) internal pure returns (uint8) {
        return x << y;
    }

    function leftS(int8 x, uint8 y) internal pure returns (int8) {
        return x << y;
    }

    function sarEq16(int16 x, uint16 y, int16 z) internal pure returns (bool) {
        return x >> y == z;
    }

    function sar256(int256 a, uint256 b) internal pure returns (int256) {
        return a >> b;
    }

    function sar16(int16 a, uint16 b) internal pure returns (int256) {
        return a >> b;
    }

    function sar32(int32 a, uint32 b) internal pure returns (int256) {
        return a >> b;
    }

    function sar8(int8 a, uint8 b) internal pure returns (int256) {
        return a >> b;
    }

    /// solc: smtCheckerTests/operators/shifts/compound_shift_left.sol
    function compoundShiftLeft() public pure {
        assert(shlAssign(0x4266, 0x0) == 0x4266);
        assert(shlAssign(0x4266, 0x8) == 0x426600);
        assert(shlAssign(0x4266, 0xf0) == 0x4266000000000000000000000000000000000000000000000000000000000000);
    }

    /// solc: smtCheckerTests/operators/shifts/compound_shift_right.sol
    function compoundShiftRight() public pure {
        assert(shrAssign(0x4266, 0) == 0x4266);
        assert(shrAssign(0x4266, 0x8) == 0x42);
        assert(shrAssign(0x4266, 0x11) == 0);
        assert(shrAssign(57896044618658097711785492504343953926634992332820282019728792003956564819968, 5) == 1809251394333065553493296640760748560207343510400633813116524750123642650624);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_cex.sol
    function shiftByZeroLeft() public pure {
        uint x = 0x4266;
        assert(x << 0x0 == 0x4266);
        assert(x << 0x0 != 0x4268);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_cex.sol
    function shiftByZeroRight() public pure {
        uint x = 0x4266;
        assert(x >> 0x0 == 0x4266);
        assert(x >> 0x0 != 0x4268);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_left.sol
    function shiftLeft() public pure {
        assert(shl256(0x4266, 0x0) == 0x4266);
        assert(shl256(0x4266, 0x8) == 0x426600);
        assert(shl256(0x4266, 0xf0) == 0x4266000000000000000000000000000000000000000000000000000000000000);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_left_uint32.sol
    function shiftLeftUint32() public pure {
        assert(shl32(0x4266, 0) == 0x4266);
        assert(shl32(0x4266, 0x10) == 0x42660000);
        assert(shl32(0x4266, 0x11) == 0x84cc0000);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_left_uint8.sol
    function shiftLeftUint8() public pure {
        assert(shl8(0x66, 0x0) == 0x66);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_overflow.sol
    function shiftOverflowInRange() public pure {
        assert(leftU(255, 0) == 255);
        assert(leftS(1, 6) == 64);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right.sol
    function shiftRight() public pure {
        assert(shr256(0x4266, 0) == 0x4266);
        assert(shr256(0x4266, 0x8) == 0x42);
        assert(shr256(0x4266, 0x11) == 0);
        assert(shr256(57896044618658097711785492504343953926634992332820282019728792003956564819968, 5) == 1809251394333065553493296640760748560207343510400633813116524750123642650624);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right_negative_literal.sol
    function shiftRightNegativeLiteral() public pure {
        assert(sarEq16(-4266, 0, -4266));
        assert(sarEq16(-4266, 1, -2133));
        assert(sarEq16(-4266, 4, -267));
        assert(sarEq16(-4266, 8, -17));
        assert(sarEq16(-4266, 16, -1));
        assert(sarEq16(-4266, 17, -1));
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right_negative_lvalue.sol
    function shiftRightNegativeLvalue() public pure {
        assert(sar256(-4266, 0) == -4266);
        assert(sar256(-4266, 1) == -2133);
        assert(sar256(-4266, 4) == -267);
        assert(sar256(-4266, 8) == -17);
        assert(sar256(-4266, 16) == -1);
        assert(sar256(-4266, 17) == -1);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right_negative_lvalue_int16.sol
    function shiftRightNegativeLvalueInt16() public pure {
        assert(sar16(-4266, 0) == -4266);
        assert(sar16(-4266, 1) == -2133);
        assert(sar16(-4266, 4) == -267);
        assert(sar16(-4266, 8) == -17);
        assert(sar16(-4266, 16) == -1);
        assert(sar16(-4266, 17) == -1);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right_negative_lvalue_int32.sol
    function shiftRightNegativeLvalueInt32() public pure {
        assert(sar32(-4266, 0) == -4266);
        assert(sar32(-4266, 1) == -2133);
        assert(sar32(-4266, 4) == -267);
        assert(sar32(-4266, 8) == -17);
        assert(sar32(-4266, 16) == -1);
        assert(sar32(-4266, 17) == -1);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right_negative_lvalue_int8.sol
    function shiftRightNegativeLvalueInt8() public pure {
        assert(sar8(-66, 0) == -66);
        assert(sar8(-66, 1) == -33);
        assert(sar8(-66, 4) == -5);
        assert(sar8(-66, 8) == -1);
        assert(sar8(-66, 16) == -1);
        assert(sar8(-66, 17) == -1);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right_uint32.sol
    function shiftRightUint32() public pure {
        assert(shr32(0x4266, 0) == 0x4266);
        assert(shr32(0x4266, 8) == 0x42);
        assert(shr32(0x4266, 0x10) == 0);
        assert(shr32(0x4266, 0x11) == 0);
    }

    /// solc: smtCheckerTests/operators/shifts/shift_right_uint8.sol
    function shiftRightUint8() public pure {
        assert(shr8(0x66, 0) == 0x66);
        assert(shr8(0x66, 8) == 0);
    }

    function ternDecrement() private returns (uint) {
        return --ternS;
    }

    function ternIncrement() private returns (uint) {
        return ++ternS;
    }

    /// solc: smtCheckerTests/operators/ternary_operator_nested_4.sol
    /// @custom:key box
    function ternaryNestedSideEffects(uint x) public {
        require(x >= 0 && x < 3);
        require(ternS > 0 && ternS < 10);
        uint olds = ternS;
        uint ret = x < 1 ? ternIncrement() : ternDecrement();
        assert(ternS != olds);
        assert(ret == ternS);
    }

    function noopF() internal {}

    function noopG() internal {}

    /// solc: smtCheckerTests/operators/ternary_operator_with_functions.sol
    /// @custom:key box
    function ternaryWithVoidFunctions(uint8 x) public {
        require(x >= 0 && x < 256);
        true ? noopF() : noopG();
        assert(uint256(x) + 1 > uint256(x));
    }

    /// solc: smtCheckerTests/operators/bitwise_operators_do_not_throw_exceptions.sol
    /// @custom:key box
    function bitwiseOperatorsDoNotThrow(uint x, uint y) public pure {
        require(x >= 0 && x < 1000 && y >= 0 && y < 1000);
        x | y;
        x & y;
        x ^ y;
        assert(true);
    }

    /// solc: smtCheckerTests/operators/bitwise_or_int.sol
    function bitwiseOrInt() public pure {
        int16 x = 1;
        int16 y = 0;
        assert(x | y == 1);
        x = 0; y = 0;
        assert(x | y == 0);
        y = 240;
        x = 15;
        int16 z = x | y;
        assert(z == 255);
        x = -1; y = 200;
        assert(x | y == x);
        assert(x | z == -1);
    }

    /// solc: smtCheckerTests/operators/bitwise_or_uint.sol
    function bitwiseOrUint() public pure {
        uint8 x = 1;
        uint16 y = 0;
        assert(x | y != 0);
        x = 0xff;
        y = 0xff00;
        assert(x | y == 0xffff);
    }

    /// solc: smtCheckerTests/operators/compound_bitwise_and_int.sol
    function compoundBitwiseAndInt() public pure {
        int8 x = 1;
        int8 y = 0;
        x &= y;
        assert(x == 0);
        x = -1; y = 3;
        y &= x;
        assert(y == 3);
        y = -1;
        y &= x;
        assert(y == -1);
        y = 127;
        x &= y;
        assert(x == 127);
    }

    /// solc: smtCheckerTests/operators/compound_bitwise_and_uint.sol
    function compoundBitwiseAndUint() public pure {
        uint v = 1;
        v &= 1;
        assert(v == 1);
        v = 7;
        v &= 3;
        assert(v == 3);
        uint c = 0;
        c &= v;
        assert(c == 0);
        uint8 x = 0xff;
        uint16 y = 0xffff;
        y &= x;
        assert(y == 0xff);
        y = 0xffff;
        x = 0xff;
        y &= y | x;
        assert(y == 0xffff);
    }

    /// solc: smtCheckerTests/operators/compound_bitwise_or_int.sol
    function compoundBitwiseOrInt() public pure {
        int8 x = 1;
        int8 y = 0;
        x |= y;
        assert(x == 1);
        x = -1; y = 3;
        x |= y;
        assert(x == -1);
        x = 4;
        y |= x;
        assert(y == 7);
        y = 127;
        x |= y;
        assert(x == 127);
    }

    /// solc: smtCheckerTests/operators/compound_bitwise_or_uint.sol
    function compoundBitwiseOrUint() public pure {
        uint v = 7;
        v |= 3;
        assert(v == 7);
        uint c = 0;
        c |= v;
        assert(c == 7);
        uint16 x = 0xff;
        uint16 y = 0xffff;
        y |= x;
        assert(y == 0xffff);
        y = 0xf1ff;
        x = 0xff00;
        x |= y & x;
        assert(y == 0xf1ff);
        assert(x == 0xff00);
    }

    /// solc: smtCheckerTests/operators/compound_bitwise_xor_int.sol
    function compoundBitwiseXorInt() public pure {
        int8 x = 1;
        int8 y = 0;
        x ^= y;
        assert(x == 1);
        x = -1; y = 1;
        x ^= y;
        assert(x == -2);
        x = 4;
        y ^= x;
        assert(y == 5);
    }

    /// solc: smtCheckerTests/operators/compound_bitwise_xor_uint.sol
    function compoundBitwiseXorUint() public pure {
        uint v = 7;
        v ^= 3;
        assert(v == 4);
        uint c = 0;
        c ^= v;
        assert(c == 4);
        uint16 x = 0xff;
        uint16 y = 0xffff;
        y ^= x;
        assert(y == 0xff00);
        y = 0xf1;
        x = 0xff00;
        y ^= x | y;
        assert(y == 0xff00);
        assert(x == 0xff00);
    }

    /// solc: smtCheckerTests/operators/conditional_assignment_6.sol
    /// @custom:key box
    function conditionalAssignmentExternalCall(uint pb) public {
        require(pb >= 0 && pb <= 1);
        bool b = pb == 1;
        condX = 1;
        uint y = b ? condSetXCall() : 3;
        assert(condX == 2 || condX == 1);
        assert(y == 1 || y == 2 || y == 3);
    }
}
