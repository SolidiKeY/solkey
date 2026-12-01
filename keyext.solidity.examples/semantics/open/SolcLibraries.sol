// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

struct DynS {
    uint128 p1;
    uint256[][2] a;
    uint32 p2;
}

struct DynS1 {
    uint128 u;
    DynS s;
}

library LDyn {
    function f(DynS1 memory mp, uint32 p) external returns (uint32, uint128, uint256, uint256, uint32) {
        return (p, mp.s.p1, mp.s.a[0][0], mp.s.a[1][1], mp.s.p2);
    }
}

library L {
    struct S {
        uint256[] data;
    }

    function addTwoToField(S memory sp) internal {
        sp.data[3] += 2;
    }

    function setFieldAndReturn(S memory sp) internal returns (uint256[] memory) {
        sp.data[3] = 2;
        return sp.data;
    }

    function one() internal pure returns (uint256) {
        return 1;
    }

    function square(uint256 v) external returns (uint256) {
        return v * v;
    }

    function fe(uint256 p, uint256 q, uint256 r) external returns (uint256) {
        return 1 * p + 2 * q + 3 * r;
    }

    function externalFunction(uint p) external pure returns (uint) {
        return p * 1;
    }

    function publicFunction(uint p) public pure returns (uint) {
        return p * 2;
    }

    function product(uint256[2] storage arr) external returns (uint256) {
        return arr[0] * arr[1];
    }

    function product(mapping(uint256 => uint256) storage mp) external returns (uint256) {
        return mp[0] * mp[1];
    }
}

library Lib {
    function m() public returns (address) {
        return msg.sender;
    }

    function seven() public returns (uint) {
        return 7;
    }

    function set(mapping(uint => uint) storage mp, uint key, uint value) public {
        mp[key] = value;
    }

    function choose(mapping(uint => mapping(uint => uint)) storage mp, uint key) external returns (mapping(uint => uint) storage) {
        return mp[key];
    }
}

library D {
    function double(uint self) public returns (uint) {
        return 2 * self;
    }
}

abstract contract SolcLibrariesBaseBase {
    uint x;
    uint y;

    function init(uint p, uint q) public virtual {
        x = q;
        y = p;
    }

    function init(uint p) public virtual {
        x = p + 1;
    }

    function f(uint n) public virtual returns (uint) {
        return 2 * n;
    }

    function s(uint n) public returns (uint) {
        return 4 * n;
    }

    function value() internal view virtual returns (uint256);
}

abstract contract SolcLibrariesBase is SolcLibrariesBaseBase {
    function init(uint p, uint q) public override {
        x = p;
        y = q;
    }

    function init(uint p) public override {
        x = p;
    }

    function f(uint n) public virtual override returns (uint) {
        return 3 * n;
    }

    function value() internal view virtual override returns (uint256);

    function b() public view returns (uint256) {
        return value();
    }
}

contract SolcLibraries is SolcLibrariesBase {
    using L for L.S;
    using D for uint;
    using {L.externalFunction} for uint;
    using {L.publicFunction} for uint;

    address sender;
    uint256[2] pair;
    mapping(uint256 => uint256) single;
    mapping(uint => uint) m1;
    mapping(uint => uint) m2;
    mapping(uint => mapping(uint => uint)) nested;

    function value() internal view override returns (uint256) {
        return 42;
    }

    function two() internal pure returns (uint256) {
        return 2;
    }

    /// solc: semanticTests/libraries/internal_call_attached_with_parentheses.sol
    // open: a parenthesized attached call `(x.f)()` is not executed by any rule
    function attachedWithParentheses() public {
        L.S memory sm;
        sm.data = new uint256[](7);
        sm.data[3] = 8;
        (sm.addTwoToField)();
        assert(sm.data[3] == 0x0a);
    }

    /// solc: semanticTests/libraries/internal_library_function_return_var_size.sol
    // open: indexing the result of a call, `x.f()[3]`, is not executed by any rule
    function internalLibraryReturnVarSizeFaithful() public {
        L.S memory sm;
        sm.data = new uint256[](7);
        sm.data[3] = 8;
        uint r = sm.setFieldAndReturn()[3];
        assert(r == 2);
    }

    /// solc: semanticTests/functionTypes/ternary_contract_library_internal_function.sol
    // open: an internal call qualified by the contract name, `C.g()`, is not executed by any rule
    /// @custom:key box
    function ternaryLibraryInternalQualified(uint flag) public {
        require(flag <= 1);
        bool c = flag == 1;
        uint r = (c ? L.one : SolcLibraries.two)();
        assert(r == (c ? 1 : 2));
    }

    /// solc: semanticTests/functionCall/inheritance/base_base_overload.sol
    // open: a call qualified by a base contract name, `Base.init(c)`, is not executed by any rule
    /// @custom:key box
    function baseBaseOverload() public {
        require(x == 0 && y == 0);
        cInit(2);
        assert(x == 2 && y == 0);
        cInit(3, 3);
        assert(x == 3 && y == 3);
        bInit(4);
        assert(x == 5);
        bInit(9, 10);
        assert(x == 10 && y == 9);
    }

    function cInit(uint c) internal {
        SolcLibrariesBase.init(c);
    }

    function cInit(uint c, uint d) internal {
        SolcLibrariesBase.init(c, d);
    }

    function bInit(uint c) internal {
        SolcLibrariesBaseBase.init(c);
    }

    function bInit(uint c, uint d) internal {
        SolcLibrariesBaseBase.init(c, d);
    }

    /// solc: semanticTests/functionCall/inheritance/call_base_base_explicit.sol
    // open: a call qualified by a base contract name, `BaseBase.f(n)`, is not executed by any rule
    function callBaseBaseExplicit() public {
        uint g = SolcLibrariesBaseBase.f(4);
        uint k = SolcLibrariesBaseBase.s(4);
        assert(g == 8);
        assert(k == 16);
    }

    /// solc: semanticTests/functionCall/inheritance/call_unimplemented_base.sol
    // open: a base function calling an abstract virtual function binds the call to the bodiless declaration, not to the override
    function callUnimplementedBase() public view {
        uint r = b();
        assert(r == 42);
    }

    function libraryDynamicStruct(DynS1 memory c, uint32 p) internal returns (uint32, uint128, uint256, uint256, uint32) {
        return LDyn.f(c, p);
    }

}
