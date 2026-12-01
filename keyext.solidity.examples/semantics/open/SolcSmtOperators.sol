// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcSmtOperators {
    struct S8 { uint8 x; }

    uint8 overflowX;
    S8 overflowS;
    int256 constant SIGNED42 = 42;

    function shl256(uint256 a, uint256 b) internal pure returns (uint256) {
        return a << b;
    }

    function shl32(uint32 a, uint32 b) internal pure returns (uint256) {
        return a << b;
    }

    function shl8(uint8 a, uint8 b) internal pure returns (uint256) {
        return a << b;
    }

    function sar256(int256 a, uint256 b) internal pure returns (int256) {
        return a >> b;
    }

    // open: no rule executes `~` (nor `|`)
    /// solc: smtCheckerTests/operators/bitwise_combo.sol
    function bitwiseCombo() public pure {
        uint8 x = 0xff;
        uint8 y = ~x;
        assert(x & y == 0);
        assert(x | y == 0xff);
        assert(x ^ y == 0xff);
    }

    // open: no rule executes `~`
    /// solc: smtCheckerTests/operators/bitwise_not_int.sol
    function bitwiseNotInt() public pure {
        int16 x = 1;
        assert(~x == -2);
        x = 0xff;
        assert(~x == -256);
        x = 0x0f;
        assert(~x == -16);
        x = -1;
        assert(~x == 0);
        x = -2;
        assert(~x == 1);
    }

    // open: no rule executes `~`
    /// solc: smtCheckerTests/operators/bitwise_not_uint.sol
    function bitwiseNotUint() public pure {
        uint8 x = 0xff;
        assert(~x == 0x00);
        uint16 y = 0xff00;
        assert(~y == 0xff);
    }

    // open: no rule executes `~` and `|` on a variable
    /// solc: smtCheckerTests/operators/bitwise_rational_2.sol
    function bitwiseRational2() public pure {
        assert(~1 | (~0xff & 0) == -2);
        int x = ~1 | (~0xff ^ 0);
        assert(x == -2);
        int y = ~x | (0xff & 1);
        assert(y > 0);
        assert(y & (0xffffffffffffffffff & 1) == 1);
    }

    // open: no rule executes `~`
    /// solc: smtCheckerTests/operators/constant_evaluation_unary_operations_compound.sol
    function constantEvaluationUnaryCompound() public pure {
        assert(~-SIGNED42 == ~-42);
    }

    function leftU(uint8 x, uint8 y) internal pure returns (uint8) {
        return x << y;
    }

    function leftS(int8 x, uint8 y) internal pure returns (int8) {
        return x << y;
    }

    function shlSigned(int256 a, uint256 b) internal pure returns (int256) {
        return a << b;
    }

    // open: design-limitation: unbounded integers, unchecked uint16 0xffff + 32 does not wrap and << 8 does not truncate
    /// solc: smtCheckerTests/operators/shifts/shift_cleanup.sol
    function shiftCleanup() public pure {
        uint16 x;
        unchecked {
            x = 0xffff;
            x += 32;
            x = x << 8;
            x = x >> 16;
        }
        assert(x == 0);
    }

    // open: design-limitation: unbounded integers, 0x4266 << 0x4266 does not truncate to 0
    /// solc: smtCheckerTests/operators/shifts/shift_left.sol
    function shiftLeftTruncates() public pure {
        assert(shl256(0x4266, 0x4266) == 0);
    }

    // open: design-limitation: unbounded integers, int8 1 << 254 does not truncate to 0
    /// solc: smtCheckerTests/operators/shifts/shift_left_larger_type.sol
    function shiftLeftLargerType() public pure {
        uint8 x = 254;
        int8 y = 1;
        assert(y << x == 0);
    }

    // open: design-limitation: unbounded integers, uint32 0x4266 << 0x20 does not truncate to 0
    /// solc: smtCheckerTests/operators/shifts/shift_left_uint32.sol
    function shiftLeftUint32Truncates() public pure {
        assert(shl32(0x4266, 0x20) == 0);
    }

    // open: design-limitation: unbounded integers, uint8 0x66 << 8 does not truncate to 0
    /// solc: smtCheckerTests/operators/shifts/shift_left_uint8.sol
    function shiftLeftUint8Truncates() public pure {
        assert(shl8(0x66, 0x8) == 0);
    }

    // open: design-limitation: unbounded integers, uint8/int8 left shifts do not truncate
    /// solc: smtCheckerTests/operators/shifts/shift_overflow.sol
    function shiftOverflowTruncates() public pure {
        assert(leftU(255, 8) == 0);
        assert(leftU(255, 1) == 254);
        assert(leftS(1, 7) == -128);
    }

    // open: step limit: 1 >> (2**256 - 1) unfolds pow(2, 2**256 - 1)
    /// solc: smtCheckerTests/operators/shifts/shift_underflow_negative_rvalue.sol
    function shiftByMaxRight() public pure {
        assert(sar256(1, 2**256 - 1) == 0);
    }

    // open: design-limitation: unbounded integers, 1 << (2**256 - 1) does not truncate to 0
    /// solc: smtCheckerTests/operators/shifts/shift_underflow_negative_rvalue.sol
    function shiftByMaxLeft() public pure {
        assert(shlSigned(1, 2**256 - 1) == 0);
    }

    // open: design-limitation: unbounded integers, a uint8 storage read is not bounded by 2**8
    /// solc: smtCheckerTests/operators/unary_add_overflows_correctly.sol
    function uint8StateBelow256() public view {
        uint y = overflowX;
        assert(y < 256);
    }

    // open: design-limitation: unbounded integers, a uint8 struct field read from storage is not bounded by 2**8
    /// solc: smtCheckerTests/operators/unary_add_overflows_correctly_struct.sol
    function uint8StructFieldBelow256() public view {
        uint y = overflowS.x;
        assert(y < 256);
    }
}
