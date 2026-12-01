// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of solc's struct and mapping tests (see `../SolcStructsMappings.sol`) that load but
/// do not close.
contract SolcStructsMappings {
    struct S8 { uint8 x; }
    struct RcNode { RcNode[] children; uint balance; }
    struct RcFixA { RcFixB[3] children; uint balance; }
    struct RcFixB { RcFixA[] inner; }
    struct RcMutA { RcMutB[] children; uint balance; }
    struct RcMutB { RcMutA inner; }
    struct MulS { uint a; }

    S8 s8;
    mapping(uint8 => S8[2]) m1s;
    mapping(uint8 => S8[]) m2s;
    RcNode rcRoot;
    RcNode[] rcRoots;
    uint rcOther;
    RcFixA rcFixRoot;
    RcMutA rcMutRoot;
    MulS mulY;
    int8 signedA;
    uint8 signedB;
    int8 signedC;
    uint8 signedD;

    /// solc: semanticTests/types/mapping/copy_struct_to_array_stored_in_mapping.sol
    /// @custom:key box
    function structFromCalldataToStaticArrayInMapping(S8 calldata sCalldata) public {
        // open: unsupported: a public function's struct parameter (S8 calldata) has no .key sort, so no obligation is generated
        require(m1s[0][0].x == 0);
        require(sCalldata.x == 8);
        s8.x = 7;
        m1s[0][1] = sCalldata;
        S8[2] memory r = m1s[0];
        assert(r[0].x == 0);
        assert(r[1].x == 8);
    }

    /// solc: semanticTests/types/mapping/copy_struct_to_array_stored_in_mapping.sol
    /// @custom:key box
    function structFromCalldataToDynamicArrayInMapping(S8 calldata sCalldata) public {
        // open: unsupported: a public function's struct parameter (S8 calldata) has no .key sort, so no obligation is generated
        require(m2s[0].length == 0);
        require(sCalldata.x == 8);
        s8.x = 7;
        m2s[0].push();
        m2s[0][0] = sCalldata;
        S8[] memory r = m2s[0];
        assert(r.length == 1);
        assert(r[0].x == 8);
    }

    function sneakyPush(RcNode[] storage array, RcNode storage node) internal {
        array.push(node);
    }

    function sneakyAssignChildren(RcNode[] storage source) internal {
        rcRoots[0].children = source;
    }

    function rcZero() internal pure returns (uint) {
        return 0;
    }

    function sneakyAssignDeep(RcNode storage source) internal {
        rcRoot.children[0].children[0] = source;
    }

    function rcFlag() internal pure returns (bool) {
        return true;
    }

    function sneakyAssignChild(RcNode storage source) internal {
        rcRoot.children[0] = source;
    }

    function mulSFaithful(MulS storage self, uint factor) internal returns (uint) {
        return self.a *= factor;
    }

    /// solc: semanticTests/structs/using_for_function_on_struct.sol
    function libraryFunctionOnStructFaithful() public {
        // open: a compound assignment used as an expression (`return self.a *= factor;`) has no rule; the closing twin `libraryFunctionOnStruct` splits it
        mulY.a = 3;
        uint r = mulSFaithful(mulY, 7);
        assert(r == 0x15);
        assert(mulY.a == 0x15);
    }

    /// solc: semanticTests/storage/packed_storage_signed.sol
    /// @custom:key box
    function packedStorageSigned() public {
        // open: sign-changing conversions are the identity (`uint8(int8(-2))` stays -2, docs/limitations.md) and the unchecked `int8` product does not wrap
        require(signedD == 0);
        signedA = -2;
        unchecked {
            signedB = (0 - uint8(signedA)) * 2;
            signedC = signedA * int8(120) * int8(121);
        }
        uint256 x1 = uint256(int256(signedA));
        uint256 x2 = signedB;
        uint256 x3 = uint256(int256(signedC));
        uint256 x4 = signedD;
        assert(int256(x1) == -2);
        assert(x2 == 4);
        assert(int256(x3) == -112);
        assert(x4 == 0);
    }

    /// solc: semanticTests/types/packing_unpacking_types.sol
    /// @custom:key box
    function packingUnpackingTypes(uint flag, uint32 b, uint64 c) public pure {
        // open: bitwise `~` and `|` on typed operands have no rules
        require(flag == 1 && b == 0x0f0f0f0f && c == 0xf0f0f0f0f0f0f0f0);
        bool a = flag == 1;
        uint256 y;
        if (a) y = 1;
        y = y * 0x100000000 | ~b;
        y = y * 0x10000000000000000 | ~c;
        assert(y == 0x0000000000000000000000000000000000000001f0f0f0f00f0f0f0f0f0f0f0f);
    }
}
