// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of the SMTChecker's natspec tests: the SMTChecker abstraction directive is a checker
/// option, so the port keeps the function bodies and asserts every claim that holds.
contract SolcSmtNatspec {
    uint x;
    uint y;

    /// solc: smtCheckerTests/natspec/safe_assert_false_positive_pure.sol
    /// @custom:key box
    function safeAssertFalsePositivePure(uint p) public {
        require(p >= 0 && p < 100);
        require(x == 0 && y == 0);
        uint z = f1(p);
        assert(x == 0);
        assert(z == p);
        uint t = f2(p);
        assert(y == 0);
        assert(t == p);
    }

    function f1(uint a) internal pure returns (uint) {
        return a;
    }

    function f2(uint b) internal view returns (uint) {
        return b;
    }
}
