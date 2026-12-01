// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

library SolcModifiersL {
    struct S {
        uint256 v;
    }

    modifier mod(S storage s) {
        s.v++;
        _;
    }

    function libFun(S storage s) internal mod(s) {
        s.v += 0x100;
    }
}

contract SolcModifiers {
    using SolcModifiersL for *;
    SolcModifiersL.S s;

    modifier mod(SolcModifiersL.S storage) {
        revert();
        _;
    }

    modifier mRec(uint u, uint w) {
        require(gRec(u, w));
        _;
    }

    function gRec(uint u, uint w) internal pure mRec(u, w) returns (bool) {
        return u > w;
    }

    /// solc: semanticTests/modifiers/function_modifier_library_inheritance.sol
    // open: a library function called through using-for, s.libFun(), has no rule; the proof stops on it
    /// @custom:key box
    function libraryModifierLookup() public {
        require(s.v == 0);
        s.libFun();
        SolcModifiersL.libFun(s);
        uint256 r = s.v;
        assert(r == 0x202);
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
