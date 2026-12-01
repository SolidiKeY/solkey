// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcArithmetic {
    uint[] array;
    mapping(uint => uint) map;

    modifier addUnchecked(uint a, uint b) {
        unchecked {
            a + b;
        }
        _;
    }

    function addUnchecked16(uint16 a, uint16 b) internal pure returns (uint16) {
        unchecked {
            return a + b;
        }
    }

    function add16(uint16 a, uint16 b) internal pure returns (uint16) {
        return a + b;
    }





    // open: design-limitation: unbounded integers, uint16 0xffff + 0x100 does not wrap to 0xff
    /// solc: semanticTests/arithmetics/unchecked_called_by_checked.sol
    /// @custom:key box
    function uncheckedCalledByCheckedWraps(uint16 a) public pure {
        require(a == 0xffff);
        uint16 r = addUnchecked16(a, 0x100) + 0x100;
        assert(r == 511);
    }

    // open: design-limitation: unbounded integers, the unchecked uint16 sum 0x10000 does not wrap to 0
    /// solc: semanticTests/arithmetics/checked_called_by_unchecked.sol
    /// @custom:key box
    function checkedCalledByUncheckedWraps(uint16 a, uint16 b, uint16 c) public pure {
        require(a == 0xe000 && b == 0x1000 && c == 0x1000);
        uint16 r;
        unchecked {
            r = add16(a, b) + c;
        }
        assert(r == 0);
    }

    // open: design-limitation: unbounded integers, 2**256 - 1 + 1 does not wrap to 0
    /// solc: semanticTests/arithmetics/block_inside_unchecked.sol
    function blockInsideUnchecked() public pure {
        uint y;
        unchecked {{
            uint max = 2**256 - 1;
            uint x = max + 1;
            y = x;
        }}
        assert(y == 0);
    }

    // open: design-limitation: unbounded integers, ++x on 2**256 - 1 does not wrap to 0
    /// solc: smtCheckerTests/unchecked/inc_dec.sol
    function uncheckedIncrementWraps() public pure {
        uint x = 2**256 - 1;
        unchecked {
            ++x;
        }
        assert(x == 0);
    }

    // open: design-limitation: unbounded integers, uint8 0 - 1 does not wrap to 255
    /// solc: smtCheckerTests/overflow/underflow_sub.sol
    function uncheckedUint8SubWraps() public pure {
        uint8 x = 0;
        uint8 y;
        unchecked {
            y = x - 1;
        }
        assert(y == 255);
        unchecked {
            y = x - 255;
        }
        assert(y == 1);
    }

    // open: design-limitation: unbounded integers, int8 127 + 1 does not wrap to -128
    /// solc: smtCheckerTests/overflow/overflow_sum_signed.sol
    function uncheckedInt8SumWraps() public pure {
        int8 x = 127;
        int8 y;
        unchecked {
            y = x + 1;
        }
        int8 e1 = -128;
        assert(y == e1);
        unchecked {
            y = x + 127;
        }
        int8 e2 = -2;
        assert(y == e2);
        x = -127;
        unchecked {
            y = x + -127;
        }
        assert(y == 2);
    }

    // open: design-limitation: unbounded integers, int8 100 * 2 does not wrap to -56
    /// solc: smtCheckerTests/overflow/overflow_mul_signed.sol
    function uncheckedInt8MulWraps() public pure {
        int8 x = 100;
        int8 y;
        unchecked {
            y = x * 2;
        }
        int8 e = -56;
        assert(y == e);
    }

    // open: design-limitation: unbounded integers, the checked uint16 sum 65535 + 1 does not revert
    /// solc: semanticTests/arithmetics/checked_add_v2.sol
    /// @custom:key box
    function checkedAdd16OverflowReverts(uint16 a, uint16 b) public pure {
        require(a == 65535 && b == 1);
        uint16 r = a + b;
        assert(false);
    }

    // open: design-limitation: unbounded integers, the checked uint8 product 100 * 3 does not revert
    /// solc: smtCheckerTests/overflow/overflow_mul.sol
    /// @custom:key box
    /// @custom:evm-args 255
    function uint8MulOverflowReverts(uint8 x) public pure {
        x = 100;
        uint8 y = x * 3;
        assert(false);
    }

    // open: design-limitation: unbounded integers, the unchecked uint8 sum 255 + 1 does not wrap to 0
    /// solc: smtCheckerTests/overflow/overflow_sum.sol
    /// @custom:key box
    function uint8SumWrapsThenReverts(uint8 x) public pure {
        require(x == 0);
        uint8 y;
        unchecked { y = x + 255; }
        require(y >= x);
        x = 255;
        unchecked { y = x + 1; }
        assert(y == 0);
        y = x + 255;
        assert(false);
    }

    // open: design-limitation: unbounded integers, the unchecked int8 difference -2 - 127 does not wrap to 127
    /// solc: smtCheckerTests/overflow/underflow_sub_signed.sol
    function uncheckedInt8SubWraps() public pure {
        int8 x = -2;
        int8 y;
        unchecked { y = x - 127; }
        assert(y == 127);
        x = -128;
        unchecked { y = x - 127; }
        assert(y == 1);
        x = 127;
        unchecked { y = x - (-127); }
        assert(y == -2);
    }

    // open: design-limitation: unbounded integers, the unchecked negation of -2**255 does not wrap to itself
    /// solc: smtCheckerTests/unchecked/flipping_sign_tests.sol
    function uncheckedNegationOfMinimum() public pure {
        int256 x = -2**255;
        unchecked { assert(-x == x); }
    }

    // open: design-limitation: unbounded integers, the unchecked uint16 0xffff + 32 does not wrap and the shifts do not truncate
    /// solc: semanticTests/operators/shifts/shift_cleanup.sol
    function shiftCleanupTruncates() public pure {
        uint16 x;
        unchecked {
            x = 0xffff;
            x += 32;
            x <<= 8;
            x >>= 16;
        }
        assert(x == 0);
    }

    // open: design-limitation: unbounded integers, 0x4266 << 0x100 is not truncated to 0
    /// solc: semanticTests/operators/shifts/shift_left_assignment.sol
    /// @custom:key box
    function shiftLeftAssignPastWidth(uint256 a, uint256 b) public pure {
        require(a == 0x4266 && b == 0x100);
        a <<= b;
        assert(a == 0);
    }

    // open: design-limitation: unbounded integers, int8 1 << 254 is not truncated to 0
    /// solc: semanticTests/operators/shifts/shift_left_larger_type.sol
    function shiftLeftInt8ByUint8() public pure {
        uint8 x = 254;
        int8 y = 1;
        int8 r = y << x;
        assert(r == 0);
    }

    // open: design-limitation: unbounded integers, uint32 0x4266 << 0x20 is not truncated to 0
    /// solc: semanticTests/operators/shifts/shift_left_uint32.sol
    /// @custom:key box
    function shiftLeftUint32PastWidth(uint32 a, uint32 b) public pure {
        require(a == 0x4266 && b == 0x20);
        uint256 r = a << b;
        assert(r == 0);
    }

    // open: design-limitation: unbounded integers, uint8 0x66 << 8 is not truncated to 0
    /// solc: semanticTests/operators/shifts/shift_left_uint8.sol
    /// @custom:key box
    function shiftLeftUint8PastWidth(uint8 a, uint8 b) public pure {
        require(a == 0x66 && b == 8);
        uint256 r = a << b;
        assert(r == 0);
    }

    // open: design-limitation: unbounded integers, uint8 255 << 1 is not truncated to 254
    /// solc: semanticTests/operators/shifts/shift_overflow.sol
    /// @custom:key box
    function shiftLeftUint8Truncates(uint8 x, uint8 y) public pure {
        require(x == 255 && y == 1);
        uint8 r = x << y;
        assert(r == 254);
    }

    // open: design-limitation: unbounded integers, int8 1 << 7 does not wrap to -128
    /// solc: semanticTests/operators/shifts/shift_overflow.sol
    /// @custom:key box
    function shiftLeftInt8Wraps(int8 x, uint8 y) public pure {
        require(x == 1 && y == 7);
        int8 r = x << y;
        int8 e = -128;
        assert(r == e);
    }

    // open: step limit: the shift amount 2**256 - 1 is expanded as a power of two
    /// solc: semanticTests/operators/shifts/shift_underflow_negative_rvalue.sol
    /// @custom:key box
    function shiftLeftByMaxAmount() public pure {
        int256 a = 1;
        uint256 b = 115792089237316195423570985008687907853269984665640564039457584007913129639935;
        int256 r = a << b;
        assert(r == 0);
    }

    // open: step limit: the shift amount 2**256 - 1 is expanded as a power of two
    /// solc: semanticTests/operators/shifts/shift_underflow_negative_rvalue.sol
    /// @custom:key box
    function shiftRightByMaxAmount() public pure {
        int256 a = 1;
        uint256 b = 115792089237316195423570985008687907853269984665640564039457584007913129639935;
        int256 r = a >> b;
        assert(r == 0);
    }

    // open: no rule executes a tuple expression statement, ((flag = true) ? (1, 2, 3) : (3, 2, 1)) is stuck at [1, 2, 3]
    /// solc: semanticTests/expressions/tuple_from_ternary_expression.sol
    function tupleFromTernaryStatement() public pure {
        bool flag;
        ((flag = true) ? (1, 2, 3) : (3, 2, 1));
        assert(flag);
    }
}
