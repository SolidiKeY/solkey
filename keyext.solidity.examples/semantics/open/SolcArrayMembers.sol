// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcArrayMembers {
    uint[3][90][] copyLarge;
    uint[3][3][] copySmall;

    // open: no rule executes bitwise |; the empty pushes also leave small[2][2][0] unconstrained (closing twin: copyIncludingArrayCleared)
    /// solc: semanticTests/array/copying/array_copy_including_array.sol
    /// @custom:key box
    function copyIncludingArray() public {
        require(copyLarge.length == 0 && copySmall.length == 0);
        for (uint i = 0; i < 7; i++) {
            copyLarge.push();
            copySmall.push();
        }
        copyLarge[3][2][0] = 2;
        copyLarge[1] = copyLarge[3];
        copySmall[3][2][0] = 2;
        copySmall[1] = copySmall[2];
        uint r = ((
            copySmall[3][2][0] * 0x100 |
            copySmall[1][2][0]) * 0x100 |
            copyLarge[3][2][0]) * 0x100 |
            copyLarge[1][2][0];
        delete copySmall;
        delete copyLarge;
        assert(r == 0x02000202);
    }

    struct S8 { uint8[] a; uint8[2] b; }

    uint8[2][2] elemA;
    uint8[2][2] elemMemA1;
    uint8[][] dynElemA;
    S8[1][][1] elemS3;
    uint24[3][][4] idxData;

    // open: memory allocation has no size limit in the calculus, so the Panic(0x41) of an oversized new uint256[](2**251) is not derived
    /// solc: semanticTests/array/create_memory_array_too_large.sol
    /// @custom:key box
    function memoryArrayTooLarge() public pure {
        uint256 l = 2**256 / 32;
        uint256[] memory x = new uint256[](l);
        uint256[] memory y = new uint256[](1);
        x[1] = 42;
        y[0] = 23;
        assert(false);
    }

    // open: no rule executes a storage array assigned from a memory array element (elemA = x[0]) (closing twin: nestedElementCalldataToStorage)
    /// solc: semanticTests/array/copying/nested_array_element_calldata_to_storage.sol
    function nestedElementCalldataToStorageFaithful() public {
        uint8[2][2][2] memory x;
        x[0][0][0] = 1; x[0][0][1] = 2; x[0][1][0] = 3; x[0][1][1] = 4;
        x[1][0][0] = 5; x[1][0][1] = 6; x[1][1][0] = 7; x[1][1][1] = 8;
        elemA = x[0];
        assert(elemA[0][0] == 1);
        assert(elemA[0][1] == 2);
        assert(elemA[1][0] == 3);
        assert(elemA[1][1] == 4);
    }

    // open: no rule executes a storage array assigned from a memory array element (elemMemA1 = x[0]) (closing twin: nestedElementMemoryToStorage)
    /// solc: semanticTests/array/copying/nested_array_element_memory_to_storage.sol
    function nestedElementMemoryToStorageFaithful() public {
        uint8[2][2][2] memory x;
        x[0][0][0] = 1; x[0][0][1] = 2; x[0][1][0] = 3; x[0][1][1] = 4;
        x[1][0][0] = 5; x[1][0][1] = 6; x[1][1][0] = 7; x[1][1][1] = 8;
        elemMemA1 = x[0];
        assert(elemMemA1[0][0] == 1);
        assert(elemMemA1[0][1] == 2);
        assert(elemMemA1[1][0] == 3);
        assert(elemMemA1[1][1] == 4);
    }

    // open: no rule executes a storage array assigned from a memory array element (dynElemA = x[1]) (closing twin: nestedDynElementCalldataToStorage)
    /// solc: semanticTests/array/copying/nested_dynamic_array_element_calldata_to_storage.sol
    function nestedDynElementCalldataToStorageFaithful() public {
        uint8[][][] memory x = new uint8[][][](2);
        x[1] = new uint8[][](2);
        x[1][0] = new uint8[](1);
        x[1][0][0] = 7;
        x[1][1] = new uint8[](2);
        x[1][1][0] = 8;
        x[1][1][1] = 9;
        dynElemA = x[1];
        assert(dynElemA.length == 2);
        assert(dynElemA[0].length == 1);
        assert(dynElemA[0][0] == 7);
        assert(dynElemA[1].length == 2);
        assert(dynElemA[1][0] == 8);
        assert(dynElemA[1][1] == 9);
    }

    // open: no rule executes a storage array assigned from a memory array element (elemS3[0] = a[1]) (closing twin: elementsNestedStructsMemoryToStorage)
    /// solc: semanticTests/array/copying/elements_of_nested_array_of_structs_memory_to_storage.sol
    function elementsNestedStructsMemoryToStorageFaithful() public {
        S8[1][][2] memory a;
        a[1] = new S8[1][](1);
        a[1][0][0].a = new uint8[](2);
        a[1][0][0].a[1] = 7;
        a[1][0][0].b[1] = 9;
        elemS3[0] = a[1];
        assert(elemS3[0].length == 1);
        assert(elemS3[0][0][0].a[1] == 7);
        assert(elemS3[0][0][0].b[1] == 9);
    }

    function setDyn(uint24[3][][4] memory x) internal pure returns (uint24[3][][4] memory) {
        x[1][2][2] = 1;
        x[1][3][2] = 7;
        return x;
    }

    // open: no rule executes an index on a call result (setDyn(idxData)[1]) (closing twin: memoryDynamicIndexWrite)
    /// solc: semanticTests/array/indexAccess/memory_arrays_dynamic_index_access_write.sol
    /// @custom:key box
    function memoryDynamicIndexWriteFaithful() public {
        require(idxData[1].length == 0);
        while (idxData[1].length < 4) idxData[1].push();
        uint24[3][] memory r = setDyn(idxData)[1];
        assert(r.length == 4);
        assert(r[2][2] == 1);
        assert(r[3][2] == 7);
    }
}
