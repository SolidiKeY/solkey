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

contract SolcLibrariesExternal {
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

    /// solc: semanticTests/libraries/stub.sol
    /// @custom:key box
    function stubExternal(uint p) public {
        require(p >= 0 && p < 5);
        uint r = L.square(p);
        assert(r == p * p);
    }

    /// solc: semanticTests/libraries/library_call.sol
    function libraryCallKeepsSender() public {
        sender = Lib.m();
        assert(sender == msg.sender);
    }

    /// solc: semanticTests/libraries/payable_function_calls_library.sol
    function payableCallsLibrary() public payable {
        uint r = Lib.seven();
        assert(r == 7);
    }

    /// solc: semanticTests/libraries/using_for_function_on_int.sol
    /// @custom:key box
    function usingForPublicOnInt(uint p) public {
        require(p == 9);
        uint r = p.double();
        assert(r == 18);
    }

    /// solc: semanticTests/libraries/library_function_named_parameters.sol
    function libraryNamedParametersExternal() public {
        uint ordered = L.fe({p: 1, q: 2, r: 3});
        uint unordered = L.fe({r: 3, p: 1, q: 2});
        assert(ordered == 14);
        assert(unordered == 14);
    }

    /// solc: semanticTests/using/library_functions_inside_contract.sol
    function libraryFunctionsInsideContractExternal() public {
        uint p = 1;
        uint re = p.externalFunction();
        uint rp = p.publicFunction();
        assert(re == 1);
        assert(rp == 2);
    }

    /// solc: semanticTests/libraries/external_call_with_storage_array_parameter.sol
    /// @custom:key box
    function externalCallStorageArray(uint v) public {
        require(v == 4);
        pair[0] = pair[1] = v;
        uint r = L.product(pair);
        assert(r == 16);
    }

    /// solc: semanticTests/libraries/external_call_with_storage_mapping_parameter.sol
    /// @custom:key box
    function externalCallStorageMapping(uint v) public {
        require(v == 4);
        single[0] = single[1] = v;
        uint r = L.product(single);
        assert(r == 16);
    }

    /// solc: semanticTests/libraries/using_library_mappings_public.sol
    /// @custom:key box
    function usingLibraryMappingsPublic() public {
        require(m1[1] == 0 && m2[1] == 0);
        Lib.set(m1, 0, 1);
        Lib.set(m1, 2, 42);
        Lib.set(m2, 0, 23);
        Lib.set(m2, 2, 99);
        assert(m1[0] == 1 && m1[1] == 0 && m1[2] == 0x2a);
        assert(m2[0] == 0x17 && m2[1] == 0 && m2[2] == 0x63);
    }

    /// solc: semanticTests/libraries/using_library_mappings_return.sol
    /// @custom:key box
    function usingLibraryMappingsReturn() public {
        require(nested[0][1] == 0 && nested[1][1] == 0);
        Lib.choose(nested, 0)[0] = 1;
        Lib.choose(nested, 0)[2] = 42;
        Lib.choose(nested, 1)[0] = 23;
        Lib.choose(nested, 1)[2] = 99;
        assert(nested[0][0] == 1 && nested[0][1] == 0 && nested[0][2] == 0x2a);
        assert(nested[1][0] == 0x17 && nested[1][1] == 0 && nested[1][2] == 0x63);
    }

    function libraryDynamicStruct(DynS1 memory c, uint32 p) internal returns (uint32, uint128, uint256, uint256, uint32) {
        return LDyn.f(c, p);
    }

    /// solc: semanticTests/functionCall/calldata_argument_internal_library_dynamic_struct_v2.sol
    function libraryDynamicStructArgument() public {
        DynS1 memory c;
        c.u = 11;
        c.s.p1 = 22;
        c.s.a[0] = new uint256[](2);
        c.s.a[0][0] = 1;
        c.s.a[0][1] = 2;
        c.s.a[1] = new uint256[](2);
        c.s.a[1][0] = 1;
        c.s.a[1][1] = 2;
        c.s.p2 = 33;
        (uint32 r1, uint128 r2, uint256 r3, uint256 r4, uint32 r5) = libraryDynamicStruct(c, 44);
        assert(r1 == 44);
        assert(r2 == 22);
        assert(r3 == 1);
        assert(r4 == 2);
        assert(r5 == 33);
    }
}
