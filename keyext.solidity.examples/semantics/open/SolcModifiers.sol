// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcModifiers {
    modifier mRec(uint u, uint w) {
        require(gRec(u, w));
        _;
    }

    function gRec(uint u, uint w) internal pure mRec(u, w) returns (bool) {
        return u > w;
    }

    /// solc: smtCheckerTests/modifiers/modifier_multi_functions_recursive.sol
    // open: the modifier and gRec call each other without end, so the unfolding never terminates; both asserts hold only vacuously
    /// @custom:key box
    function smtMultiFunctionsRecursive(uint p) public pure mRec(p, 0) {
        require(p >= 0 && p < 10);
        assert(p > 0);
        assert(p > 1);
        assert(false);
    }
}
