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

    function setDyn(uint24[3][][4] memory x) internal pure returns (uint24[3][][4] memory) {
        x[1][2][2] = 1;
        x[1][3][2] = 7;
        return x;
    }

}
