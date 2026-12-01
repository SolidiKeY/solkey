// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcControlFlow {
    function conditionalTuple(bool cond) internal pure returns (uint, uint) {
        return cond ? (1, 2) : (3, 4);
    }

    // open: missing-rule: a `return` of a conditional whose branches are tuples is refused as a
    // return of 1 value from a function with 2 return values
    /// solc: semanticTests/expressions/conditional_expression_tuples.sol — upstream
    /// `f(true) -> 1, 2` and `f(false) -> 3, 4`.
    /// @custom:key box
    function conditionalExpressionTuples(uint p) public pure {
        require(p <= 1);
        (uint u, uint v) = conditionalTuple(p == 1);
        if (p == 1) {
            assert(u == 1 && v == 2);
        } else {
            assert(u == 3 && v == 4);
        }
    }

    // open: design-limitation: unbounded integers, unchecked -(-2**255) does not wrap to -2**255
    /// solc: semanticTests/various/flipping_sign_tests.sol
    function negatingMinIntWraps() public pure {
        int256 x = -2**255;
        unchecked { assert(-x == x); }
    }

    function castToUint8(uint a) internal pure returns (uint8 x) {
        uint8 b = uint8(a);
        x = b;
    }

    // open: design-limitation: unbounded integers, uint8(0x12345678) does not truncate to 0x78
    /// solc: semanticTests/viaYul/conversion/explicit_cast_local_assignment.sol
    function explicitCastLocalAssignment() public pure {
        uint8 r = castToUint8(0x12345678);
        assert(r == 0x78);
    }

    function addU(uint a, uint b) internal pure returns (uint x) {
        x = a + b;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/detect_add_overflow.sol — `f(-2, 2)` and `g(128, 128)` revert.
    /// @custom:key box
    function checkedAddOverflowReverts() public pure {
        uint r = addU(2**256 - 2, 2);
        assert(false);
    }

    function addI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a + b;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/detect_add_overflow_signed.sol — `g(127, 1)` reverts.
    /// @custom:key box
    function checkedSignedAddOverflowReverts() public pure {
        int8 r = addI8(127, 1);
        assert(false);
    }

    function divI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a / b;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/detect_div_overflow.sol — `g(-128, -1)` reverts.
    /// @custom:key box
    function checkedSignedDivisionOverflowReverts() public pure {
        int8 r = divI8(-128, -1);
        assert(false);
    }

    function mulU8(uint8 a, uint8 b) internal pure returns (uint8 x) {
        x = a * b;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/detect_mul_overflow.sol — `g(0x10, 0x10)` reverts.
    /// @custom:key box
    function checkedMulOverflowReverts() public pure {
        uint8 r = mulU8(0x10, 0x10);
        assert(false);
    }

    function mulI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a * b;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/detect_mul_overflow_signed.sol — `g(64, 2)` reverts.
    /// @custom:key box
    function checkedSignedMulOverflowReverts() public pure {
        int8 r = mulI8(64, 2);
        assert(false);
    }

    function subU(uint a, uint b) internal pure returns (uint x) {
        x = a - b;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/detect_sub_overflow.sol — `f(5, 6)` reverts.
    /// @custom:key box
    function checkedSubUnderflowReverts() public pure {
        uint r = subU(5, 6);
        assert(false);
    }

    function subI8(int8 a, int8 b) internal pure returns (int8 x) {
        x = a - b;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/detect_sub_overflow_signed.sol — `g(-127, 2)` reverts.
    /// @custom:key box
    function checkedSignedSubOverflowReverts() public pure {
        int8 r = subI8(-127, 2);
        assert(false);
    }

    function exp2(uint y) internal pure returns (uint) {
        return 2**y;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/exp_literals.sol — `exp_2(256)` reverts.
    /// @custom:key box
    function expLiteralBaseOverflowReverts() public pure {
        uint r = exp2(256);
        assert(false);
    }

    function expI8(int8 x, uint8 y) internal pure returns (int) {
        return x**y;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/exp_neg_overflow.sol — `f(2, 7)` reverts.
    /// @custom:key box
    function expSignedSmallOverflowReverts() public pure {
        int r = expI8(2, 7);
        assert(false);
    }

    function expU8(uint8 x, uint8 y) internal pure returns (uint) {
        return x**y;
    }

    // open: design-limitation: unbounded integers, checked overflow does not revert
    /// solc: semanticTests/viaYul/exp_overflow.sol — `f(2, 8)` reverts.
    /// @custom:key box
    function expUnsignedSmallOverflowReverts() public pure {
        uint r = expU8(2, 8);
        assert(false);
    }
}
