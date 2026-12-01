// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcHigherLevelQualifiedBaseBase {
    uint x;

    function bg() internal pure virtual returns (uint256 r) {
        return 1;
    }

    function init(uint a, uint b) internal virtual {
        x = a;
    }

    function nf(uint256 a, uint256 b, uint256 c) internal pure virtual returns (uint256) {
        return 1 * a + 2 * b + 3 * c;
    }
}

contract SolcHigherLevelQualifiedBase is SolcHigherLevelQualifiedBaseBase {
    function bg() internal pure virtual override returns (uint256 r) {
        return 2;
    }

    function init(uint a, uint b) internal override {
    }
}

/// Ports of solc's calls qualified by a base contract name, `Base.f()`: the call binds to that
/// contract's implementation, not to the most-derived override.
contract SolcHigherLevelQualified is SolcHigherLevelQualifiedBase {
    function bg() internal pure override returns (uint256 r) {
        return 3;
    }

    function nf(uint256 b, uint256 a, uint256 c) internal pure override returns (uint256) {
        return 2 * b + 3 * a + 4 * c;
    }

    /// solc: semanticTests/inheritance/explicit_base_class.sol
    function explicitBaseClass() public pure {
        uint256 g = bg();
        uint256 f = SolcHigherLevelQualifiedBaseBase.bg();
        assert(g == 3);
        assert(f == 1);
    }

    /// solc: semanticTests/inheritance/inherited_function.sol
    function inheritedFunction() public pure {
        uint256 r = SolcHigherLevelQualifiedBase.bg();
        assert(r == 2);
    }

    /// solc: semanticTests/inheritance/inherited_function_named_parameters.sol
    function inheritedNamedBaseOrdered() public pure {
        uint256 r = SolcHigherLevelQualifiedBaseBase.nf({a: 1, b: 2, c: 3});
        assert(r == 14);
    }

    /// solc: smtCheckerTests/inheritance/overridden_function_static_call_parent.sol
    /// @custom:key box
    function overriddenFunctionStaticCallParent(uint c, uint d) public {
        require(c == 1 && d == 0);
        SolcHigherLevelQualifiedBaseBase.init(c, d);
        uint r = x;
        assert(r == c);
    }
}
