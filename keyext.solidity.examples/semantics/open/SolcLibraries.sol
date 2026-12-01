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

    function libraryDynamicStruct(DynS1 memory c, uint32 p) internal returns (uint32, uint128, uint256, uint256, uint32) {
        return LDyn.f(c, p);
    }

}
