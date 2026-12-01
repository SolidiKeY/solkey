// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcFunctionCalls {
    uint a;

    function internalFunction(uint p, uint q, uint s) internal pure returns (uint r) {
        r = p * 100 + q * 10 + s * 1;
    }

    function publicFunction(uint p, uint q, uint s) internal pure returns (uint r) {
        r = p * 100 + q * 10 + s * 1;
    }

    function setA(uint v) internal {
        uint y;
        a = (y = v);
    }

    /// solc: smtCheckerTests/functions/functions_recursive.sol
    // open: a uint state variable is not known to be non-negative, and the recursion unfolds without end
    function functionsRecursiveUnbounded() public {
        if (a > 0)
        {
            a = a - 1;
            functionsRecursiveUnbounded();
        }
        else
            assert(a == 0);
    }

    function ternaryOne() internal pure returns (uint256) {
        return 1;
    }

    function ternaryTwo() internal pure returns (uint256) {
        return 2;
    }

    /// solc: semanticTests/functionTypes/ternary_contract_internal_function.sol
    // open: an internal call qualified by the contract name, `C.f()`, is not executed by any rule
    /// @custom:key box
    function ternaryContractInternalQualified(uint flag) public {
        require(flag <= 1);
        bool c = flag == 1;
        uint r = (c ? SolcFunctionCalls.ternaryOne : SolcFunctionCalls.ternaryTwo)();
        assert(r == (c ? 1 : 2));
    }

    function publicOne() public pure returns (uint256) {
        return 1;
    }

    function publicTwo() public pure returns (uint256) {
        return 2;
    }

    /// solc: semanticTests/functionTypes/ternary_contract_public_function.sol
    // open: an internal call qualified by the contract name, `C.f()`, is not executed by any rule
    /// @custom:key box
    function ternaryContractPublicQualified(uint flag) public {
        require(flag <= 1);
        bool c = flag == 1;
        uint r = (c ? SolcFunctionCalls.publicOne : SolcFunctionCalls.publicTwo)();
        assert(r == (c ? 1 : 2));
    }
}
