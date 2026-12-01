// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of the SMTChecker's storage-aliasing tests whose upstream call into the checked
/// function is disabled ("Spacer nondeterminism"): the call is restored and only the asserts
/// upstream says hold are kept.
contract SolcSmtAliasing {
    uint[] al1Array;
    uint[][] al1Array2d;
    uint[][][][] al1Array4d;
    uint8[] al1Tiny;
    uint8[][][] al1Tiny3d;
    uint[] al4Array;
    uint[][] al4Array2d;
    uint[] al5B;
    uint[] al5D;
    uint[][] al5Array2d;

    /// solc: smtCheckerTests/types/array_aliasing_storage_1.sol
    /// @custom:key box
    function aliasingStorage1(uint a, uint b, uint c, uint d, uint e) public {
        require(a >= 0 && a < 1);
        require(b >= 0 && b < 1);
        require(c >= 0 && c < 1);
        require(d >= 0 && d < 1);
        require(e >= 0 && e < 1);
        require(a < al1Array2d.length);
        require(b < al1Array2d.length);
        require(c < al1Array4d.length);
        require(c < al1Array4d[c].length);
        require(d < al1Tiny3d.length);
        require(e < al1Array4d.length);
        aliasStorage1(al1Array2d[a], al1Array2d[b], al1Array4d[c][c], al1Tiny3d[d], al1Array4d[e]);
    }

    function aliasStorage1(
        uint[] storage a,
        uint[] storage b,
        uint[][] storage cc,
        uint8[][] storage dd,
        uint[][][] storage eee
    ) internal {
        a[0] = 2;
        al1Array[0] = 42;
        al1Array2d[0][0] = 42;
        al1Tiny[0] = 42;
        cc[0][0] = 42;
        dd[0][0] = 42;
        eee[0][0][0] = 42;
        b[0] = 1;
        assert(al1Tiny[0] == 42);
        assert(dd[0][0] == 42);
        assert(b[0] == 1);
    }

    /// solc: smtCheckerTests/types/array_aliasing_storage_4.sol
    /// @custom:key box
    function aliasingStorage4(uint x, uint y) public {
        require(x >= 0 && x < 1);
        require(y >= 0 && y < 1);
        require(x < al4Array2d.length);
        require(y < al4Array2d.length);
        aliasStorage4(al4Array2d[x], al4Array2d[y]);
    }

    function aliasStorage4(uint[] storage a, uint[] storage b) internal {
        require(a.length > 0);
        require(b.length > 0);
        a[0] = 2;
        b[0] = 42;
        al4Array[0] = 1;
        assert(al4Array[0] == 1);
    }

    /// solc: smtCheckerTests/types/array_aliasing_storage_5.sol
    /// @custom:key box
    function aliasingStorage5(uint x) public {
        require(x >= 0 && x < 1);
        require(x < al5Array2d.length);
        uint[] memory c = new uint[](1);
        aliasStorage5(al5Array2d[0], c);
    }

    function aliasStorage5(uint[] storage a, uint[] memory c) internal {
        al5D[0] = 42;
        c[0] = 42;
        a[0] = 2;
        al5B[0] = 1;
        assert(c[0] == 42);
        assert(al5B[0] == 1);
    }
}
