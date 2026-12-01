// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of solc's array tests not covered by `SolcArrays.sol` and `SolcMemory.sol`:
/// `semanticTests/array/` (push, pop, delete, copying, memory allocation), `semanticTests/storage/`,
/// and `smtCheckerTests/array_members/` and `out_of_bounds/`. Each function names the upstream file
/// it comes from (see `README.md` for the adaptation rules).
contract SolcArrayMembers {
    struct S { uint x; }
    struct B { int[] b; }
    struct TS { B[] s; }
    struct Data { uint x; uint y; }
    struct St { uint a; uint[] finalArray; }
    struct SA { uint[][] arr; }
    struct T { B s; }
    struct PS { uint a; uint b; uint[3] c; uint[] d; }

    uint[] popData;
    uint[] pushData;
    uint[] popEmpty;
    int[] parenData;
    S[] noArgsStruct;
    uint[] deleted;
    uint[] cleared;
    uint[] fromMemory;
    uint[][] nestedFromMem;
    uint[][] nestedFromMemory;
    B sb;
    T tsb;
    uint[][] push2dArg;
    PS[] structData;
    uint[] pushArg;
    int[][] pushPush2;
    int[][][] pushPush3;
    uint[] lhs1d;
    uint[] lhs1dLast;
    B sb2;
    TS tsb2;
    uint[][] refAlias;
    uint[][] refAlias2;
    uint[][] pop2d;
    uint[] popLoop;
    uint[] overflow;
    uint[] overflow2;
    uint[] lenA;
    uint[] lenB;
    uint[] lenC;
    uint[] lenD;
    mapping(uint => uint[]) lenMap;
    mapping(uint => uint[][]) lenMap2d;
    uint[] addrLike;
    Data[1024] fixedData;
    uint[1027] ids;
    uint[5][] nestedFixed;
    mapping(uint => uint[][]) arrMap;
    uint[][] arrMapSrc;
    uint[] dynA;
    uint[3] fixedB;
    mapping(uint => uint)[][] map2d;
    mapping(uint => uint)[][] map2dPop;
    uint[][] same3;
    uint[][] same2;
    uint[][] same4;
    uint[] sameMem;
    uint[] dyn1;
    uint[] dyn2;
    uint[] dynamicData;
    uint[] smallTypeData;
    uint[9] staticData1;
    uint[] staticData2;
    uint[40] big;
    uint[20] small;
    mapping(uint => mapping(uint => St[5])) multipleMap;
    uint[][][] src1;
    uint[][] dst1;
    SA s1;
    SA s2;
    uint[] fnArr;
    int[][] pointer2d;
    uint[] delArr;
    uint[] delIdx;
    uint[][] del2d;
    uint[] delMultiA;
    uint[][] delMultiB;
    int[][] delPush2d;
    uint[3][90][] copyLarge;
    uint[3][3][] copySmall;
    uint48[5][2] baseData1;
    uint120[6][3] baseData2;

    function emptyMemory() internal pure returns (uint[] memory) {
    }

    function threeRows() internal returns (int[] storage) {
        pointer2d.push();
        pointer2d.push();
        pointer2d.push();
        return pointer2d[2];
    }

    /// solc: semanticTests/array/arrayMemoryAllocation/array_zeroed_memory_index_access.sol
    /// @custom:key box
    function memoryArrayZeroed(uint n, uint a) public pure {
        require(n == 5 && a == 4);
        uint[] memory x = new uint[](n);
        uint r = x[a];
        assert(r == 0);
    }

    /// solc: semanticTests/array/arrayMemoryAllocation/array_2d_zeroed_memory_index_access.sol
    /// @custom:key box
    function memory2dZeroed(uint n, uint m, uint a, uint b) public pure {
        require(n == 2 && m == 4 && a == 1 && b == 3);
        uint[][] memory x = new uint[][](n);
        for (uint i = 0; i < n; ++i)
            x[i] = new uint[](m);
        uint r = x[a][b];
        assert(r == 0);
    }

    /// solc: semanticTests/array/arrayMemoryAllocation/array_static_zeroed_memory_index_access.sol
    function memoryStaticZeroed() public pure {
        uint[3] memory x;
        uint r = x[2];
        assert(r == 0);
    }

    /// solc: semanticTests/array/arrayMemoryAllocation/array_array_static.sol
    /// @custom:key box
    function memoryArrayOfStaticZeroed(uint n, uint m) public pure {
        require(n == 2 && m == 1);
        uint[4][] memory x = new uint[4][](n);
        uint r = x[m][0];
        assert(r == 0);
    }

    /// solc: semanticTests/array/array_memory_create.sol
    /// @custom:key box
    function memoryCreateLength(uint len) public pure {
        require(len == 7);
        uint[] memory array = new uint[](len);
        uint r = array.length;
        assert(r == len);
    }

    /// solc: semanticTests/array/create_dynamic_array_with_zero_length.sol
    function memoryZeroLength2d() public pure {
        uint[][] memory a = new uint[][](0);
        uint r = a.length;
        assert(r == 0);
    }

    /// solc: semanticTests/array/create_multiple_dynamic_arrays.sol
    function memoryMultipleDynamic() public pure {
        uint[][] memory x = new uint[][](42);
        assert(x[0].length == 0);
        x[0] = new uint[](1);
        x[0][0] = 1;
        assert(x[4].length == 0);
        x[4] = new uint[](1);
        x[4][0] = 2;
        assert(x[10].length == 0);
        x[10] = new uint[](1);
        x[10][0] = 44;
        uint[][] memory y = new uint[][](24);
        assert(y[0].length == 0);
        y[0] = new uint[](1);
        y[0][0] = 1;
        assert(y[4].length == 0);
        y[4] = new uint[](1);
        y[4][0] = 2;
        assert(y[10].length == 0);
        y[10] = new uint[](1);
        y[10][0] = 88;
        uint x0 = x[0][0];
        uint y0 = y[0][0];
        uint x4 = x[4][0];
        uint y4 = y[4][0];
        uint x10 = x[10][0];
        uint y10 = y[10][0];
        assert(x0 == y0);
        assert(x4 == y4);
        assert(x10 == 44);
        assert(y10 == 88);
    }

    /// solc: semanticTests/array/create_memory_array.sol
    function memoryArrayOfFixed() public pure {
        uint[2][] memory y = new uint[2][](300);
        y[203][1] = 8;
        uint r = y[203][1];
        assert(r == 8);
    }

    /// solc: semanticTests/array/delete/delete_memory_array.sol
    function deleteMemoryArray() public pure {
        uint[] memory data = new uint[](2);
        data[0] = 234;
        data[1] = 123;
        delete data;
        uint r = data.length;
        assert(r == 0);
    }

    /// solc: semanticTests/array/pop/array_pop_isolated.sol
    function popIsolated() public view {
        uint x = 2;
        popData.pop;
        x = 3;
        assert(x == 3);
    }

    /// solc: semanticTests/array/pop/array_pop.sol
    /// @custom:key box
    function popTracksLength() public {
        require(popData.length == 0);
        popData.push(7);
        popData.push(3);
        popData.pop();
        uint x = popData.length;
        popData.pop();
        uint l = popData.length;
        assert(x == 1);
        assert(l == 0);
    }

    /// solc: semanticTests/array/push/array_push.sol
    /// @custom:key box
    function pushReadsBack() public {
        require(pushData.length == 0);
        pushData.push(5);
        uint x = pushData[0];
        pushData.push(4);
        uint y = pushData[1];
        pushData.push(3);
        uint l = pushData.length;
        uint z = pushData[2];
        assert(x == 5);
        assert(y == 4);
        assert(z == 3);
        assert(l == 3);
    }

    /// solc: semanticTests/array/pop/array_pop_storage_empty.sol
    /// @custom:key box
    function pushPopLeavesEmpty() public {
        require(popEmpty.length == 0);
        popEmpty.push(7);
        popEmpty.pop();
        uint l = popEmpty.length;
        assert(l == 0);
    }

    /// solc: semanticTests/array/pop/parenthesized.sol
    /// @custom:key box
    function parenthesizedPop() public {
        require(parenData.length == 0);
        parenData.push(1);
        (parenData.pop)();
        uint l = parenData.length;
        assert(l == 0);
    }

    /// solc: semanticTests/array/push/push_no_args_struct.sol
    /// @custom:key box
    function pushNoArgsStructLvalue(uint y) public {
        require(y == 4096);
        require(noArgsStruct.length == 0);
        noArgsStruct.push().x = y;
        assert(noArgsStruct.length == 1);
        uint r = noArgsStruct[0].x;
        assert(r == 4096);
    }

    /// solc: semanticTests/array/delete/delete_storage_array.sol
    function deleteStorageArray() public {
        deleted.push(234);
        deleted.push(123);
        delete deleted;
        uint r = deleted.length;
        assert(r == 0);
    }

    /// solc: semanticTests/array/copying/array_copy_clear_storage.sol
    function copyShrinksStorage() public {
        cleared.push(42);
        cleared.push(42);
        cleared.push(42);
        cleared.push(42);
        uint[] memory y = new uint[](1);
        y[0] = 23;
        cleared = y;
        uint l = cleared.length;
        uint r = cleared[0];
        assert(l == 1);
        assert(r == 23);
    }

    /// solc: semanticTests/array/copying/array_copy_memory_to_storage.sol
    function copyMemoryToStorage() public {
        uint[] memory m = new uint[](3);
        m[0] = 1;
        m[1] = 2;
        m[2] = 3;
        fromMemory = m;
        assert(fromMemory[0] == m[0]);
        assert(fromMemory[1] == m[1]);
        assert(fromMemory[2] == m[2]);
        uint l = fromMemory.length;
        assert(l == 3);
    }

    /// solc: semanticTests/array/copying/array_copy_memory_to_storage.sol
    function copyMemoryFixedToStorage() public {
        uint[3] memory m;
        m[0] = 1;
        m[1] = 2;
        m[2] = 3;
        dynA = m;
        fixedB = m;
        uint a0 = dynA[0];
        uint b1 = fixedB[1];
        uint a2 = dynA[2];
        assert(a0 == 1);
        assert(b1 == 2);
        assert(a2 == 3);
        uint la = dynA.length;
        uint lb = fixedB.length;
        assert(la == lb);
    }

    /// solc: semanticTests/array/copying/nested_array_memory_to_storage.sol
    function copyNestedMemoryToStorage() public {
        uint[][] memory m = new uint[][](2);
        m[0] = new uint[](3);
        m[0][0] = 7;
        m[0][1] = 8;
        m[0][2] = 9;
        m[1] = new uint[](4);
        m[1][1] = 7;
        m[1][2] = 8;
        m[1][3] = 9;
        nestedFromMem = m;
        uint a = nestedFromMem[0][0];
        uint b = nestedFromMem[0][1];
        uint c = nestedFromMem[1][3];
        uint r = a + b + c;
        assert(r == 24);
    }

    /// solc: semanticTests/array/copying/array_copy_storage_storage_dyn_dyn.sol
    function copyStorageStorageDynDyn() public {
        dyn1 = new uint[](10);
        dyn1[5] = 4;
        dyn2 = dyn1;
        uint len = dyn2.length;
        uint val = dyn2[5];
        assert(len == 10);
        assert(val == 4);
    }

    /// solc: semanticTests/array/copying/storage_memory_nested.sol
    /// @custom:key box
    function storageMemoryNestedFixed() public {
        require(nestedFixed.length == 0);
        for (uint i = 0; i < 4; i++)
            nestedFixed.push();
        nestedFixed[0][0] = 1;
        nestedFixed[0][3] = 2;
        nestedFixed[1][1] = 3;
        nestedFixed[1][4] = 4;
        nestedFixed[2][0] = 5;
        nestedFixed[3][2] = 6;
        nestedFixed[3][3] = 7;
        uint[5][] memory m = nestedFixed;
        uint a = m[0][0];
        uint b = m[0][3];
        uint c = m[1][1];
        uint d = m[1][4];
        uint e = m[2][0];
        uint f = m[3][2];
        uint g = m[3][3];
        assert(a == 1);
        assert(b == 2);
        assert(c == 3);
        assert(d == 4);
        assert(e == 5);
        assert(f == 6);
        assert(g == 7);
    }

    /// solc: semanticTests/array/copying/array_to_mapping.sol
    function arrayToMappingFromStorage() public {
        uint[][] memory t = new uint[][](2);
        t[0] = new uint[](2);
        t[0][0] = 10;
        t[0][1] = 11;
        t[1] = new uint[](3);
        t[1][2] = 14;
        arrMapSrc = t;
        arrMap[0] = arrMapSrc;
        uint l = arrMap[0].length;
        uint a = arrMap[0][0][1];
        uint b = arrMap[0][1][2];
        assert(l == 2);
        assert(a == 11);
        assert(b == 14);
    }

    /// solc: semanticTests/array/copying/nested_array_element_storage_to_storage.sol
    /// @custom:key box
    function nestedElementStorageToStorage() public {
        require(src1.length == 0);
        uint[][] memory t = new uint[][](2);
        t[0] = new uint[](2);
        t[0][0] = 3;
        t[0][1] = 4;
        t[1] = new uint[](2);
        t[1][0] = 5;
        t[1][1] = 6;
        src1.push();
        src1.push();
        src1[1] = t;
        dst1 = src1[1];
        uint l = dst1.length;
        assert(l == 2);
        uint d00 = dst1[0][0];
        uint s00 = src1[1][0][0];
        assert(d00 == s00);
        uint d11 = dst1[1][1];
        uint s11 = src1[1][1][1];
        assert(d11 == s11);
    }

    /// solc: semanticTests/array/copying/nested_array_element_memory_to_memory.sol
    function nestedMemoryElementToMemory() public pure {
        uint[][] memory a = new uint[][](2);
        a[0] = new uint[](1);
        a[0][0] = 7;
        a[1] = new uint[](2);
        a[1][0] = 8;
        a[1][1] = 9;
        uint[][][] memory tmp = new uint[][][](2);
        tmp[1] = a;
        uint[][] memory r = tmp[1];
        uint l = r.length;
        uint v = r[1][1];
        assert(l == 2);
        assert(v == 9);
    }

    /// solc: semanticTests/array/fixed_arrays_in_storage.sol
    function fixedArraysInStorage() public {
        ids[2] = 11;
        uint g2 = ids[2];
        assert(g2 == 11);
        ids[7] = 8;
        uint g7 = ids[7];
        assert(g7 == 8);
        fixedData[7].x = 8;
        fixedData[7].y = 9;
        fixedData[8].x = 10;
        fixedData[8].y = 11;
        uint x7 = fixedData[7].x;
        uint y7 = fixedData[7].y;
        uint x8 = fixedData[8].x;
        uint y8 = fixedData[8].y;
        assert(x7 == 8);
        assert(y7 == 9);
        assert(x8 == 10);
        assert(y8 == 11);
        uint l1 = fixedData.length;
        uint l2 = ids.length;
        assert(l1 == 1024);
        assert(l2 == 1027);
    }

    /// solc: semanticTests/array/array_storage_push_empty_length_address.sol
    /// @custom:key box
    function setGetLength(uint len) public {
        require(len == 3);
        /// @custom:key invariant len == 3
        while (addrLike.length < len)
            addrLike.push();
        /// @custom:key invariant len == 3 && addrLike.length >= len
        while (addrLike.length > len)
            addrLike.pop();
        uint r = addrLike.length;
        assert(r == len);
    }

    /// solc: semanticTests/storage/array_accessor.sol
    /// @custom:key box
    function arrayAccessor() public {
        require(dynamicData.length == 0);
        require(multipleMap[2][1][2].finalArray.length == 0);
        dynamicData.push();
        dynamicData.push();
        dynamicData.push(8);
        uint[] memory t = new uint[](128);
        smallTypeData = t;
        smallTypeData[1] = 22;
        smallTypeData[127] = 2;
        multipleMap[2][1][2].a = 3;
        for (uint i = 0; i < 4; i++)
            multipleMap[2][1][2].finalArray.push();
        multipleMap[2][1][2].finalArray[3] = 5;
        uint d2 = dynamicData[2];
        uint s1v = smallTypeData[1];
        uint s127 = smallTypeData[127];
        uint m = multipleMap[2][1][2].a;
        uint f3 = multipleMap[2][1][2].finalArray[3];
        assert(d2 == 8);
        assert(s1v == 22);
        assert(s127 == 2);
        assert(m == 3);
        assert(f3 == 5);
    }

    /// solc: semanticTests/storage/mappings_array2d_pop_delete.sol
    /// @custom:key box
    function mappingArray2dDelete(uint key, uint value) public {
        require(key == 42 && value == 64);
        require(map2d.length == 0);
        map2d.push();
        mapping(uint => uint)[] storage b = map2d[map2d.length - 1];
        b.push();
        b[b.length - 1][key] = value;
        uint r = b[b.length - 1][key];
        assert(r == 64);
        delete map2d;
        uint l = map2d.length;
        assert(l == 0);
    }

    /// solc: semanticTests/storage/mappings_array2d_pop_delete.sol
    /// @custom:key box
    function mappingArray2dPopRepush(uint key, uint value) public {
        require(key == 42 && value == 64);
        require(map2dPop.length == 0);
        map2dPop.push();
        mapping(uint => uint)[] storage b = map2dPop[map2dPop.length - 1];
        require(b.length == 0);
        b.push();
        b[b.length - 1][key] = value;
        map2dPop.pop();
        map2dPop.push();
        mapping(uint => uint)[] storage c = map2dPop[map2dPop.length - 1];
        c.push();
        uint r = c[c.length - 1][key];
        assert(r == 64);
    }

    /// solc: smtCheckerTests/array_members/push_arg_1.sol
    /// @custom:key box
    function pushArgReadsBackAtEnd(uint x) public {
        require(x == 5);
        pushArg.push(x);
        uint r = pushArg[pushArg.length - 1];
        assert(r == x);
    }

    /// solc: smtCheckerTests/array_members/push_push_no_args_1.sol
    function pushPushNoArgs2d() public {
        pushPush2.push().push();
        assert(pushPush2.length > 0);
        assert(pushPush2[pushPush2.length - 1].length > 0);
    }

    /// solc: smtCheckerTests/array_members/push_push_no_args_2.sol
    function pushPushNoArgs3d() public {
        pushPush3.push().push().push();
        assert(pushPush3.length > 0);
        uint last = pushPush3[pushPush3.length - 1].length;
        assert(last > 0);
        assert(pushPush3[pushPush3.length - 1][last - 1].length > 0);
    }

    /// solc: smtCheckerTests/array_members/push_as_lhs_1d.sol
    /// @custom:key box
    function pushLhs1dEmpty() public {
        require(lhs1d.length == 0);
        lhs1d.push() = 1;
        assert(lhs1d[0] == 1);
    }

    /// solc: smtCheckerTests/array_members/push_as_lhs_1d.sol
    function pushLhs1dLast() public {
        lhs1dLast.push() = 1;
        assert(lhs1dLast[lhs1dLast.length - 1] == 1);
    }

    /// solc: smtCheckerTests/array_members/push_struct_member_2.sol
    function pushStructMember2() public {
        sb2.b.push();
        tsb2.s.push();
        tsb2.s[0].b.push();
    }

    /// solc: smtCheckerTests/array_members/push_storage_ref_safe_aliasing.sol
    function pushRefAliasing() public {
        refAlias.push();
        uint[] storage b = refAlias[0];
        b.push(8);
        assert(b[b.length - 1] == 8);
        assert(refAlias[0][refAlias[0].length - 1] == 8);
    }

    /// solc: smtCheckerTests/array_members/push_storage_ref_unsafe_aliasing.sol
    function pushRefAliasingWrite() public {
        refAlias2.push();
        refAlias2[0].push();
        refAlias2[0][0] = 16;
        uint[] storage b = refAlias2[0];
        b[0] = 32;
        uint r = refAlias2[0][0];
        assert(r == 32);
    }

    /// solc: smtCheckerTests/array_members/storage_pointer_push_1_safe.sol
    function storagePointerPushSafe() public {
        threeRows();
        pointer2d[2].push();
        assert(pointer2d[2].length > 0);
    }

    /// solc: smtCheckerTests/array_members/pop_2d_safe.sol
    function pop2dSafe() public {
        pop2d.push();
        pop2d[0].push();
        pop2d[0].pop();
    }

    /// solc: smtCheckerTests/array_members/pop_loop_safe.sol
    function popLoopSafe() public {
        uint l = 3;
        for (uint i = 0; i < l; ++i) {
            popLoop.push();
            popLoop.pop();
        }
    }

    /// solc: smtCheckerTests/array_members/push_overflow_1_safe_no_overflow_assumption.sol
    /// @custom:key box
    function pushKeepsFirst() public {
        require(overflow.length == 0);
        overflow.push(42);
        overflow.push(23);
        assert(overflow[0] == 42);
    }

    /// solc: smtCheckerTests/array_members/push_overflow_2_safe_no_overflow_assumption.sol
    /// @custom:key box
    function pushLoopKeepsFirst(uint l) public {
        require(l == 3);
        require(overflow2.length == 0);
        overflow2.push(42);
        overflow2.push(84);
        for (uint i = 0; i < l; ++i)
            overflow2.push(23);
        assert(overflow2[0] == 42);
    }

    /// solc: smtCheckerTests/array_members/length_basic.sol
    function lengthBasic() public view {
        uint x = lenA.length;
        uint y = x;
        assert(lenA.length == y);
    }

    /// solc: smtCheckerTests/array_members/length_assignment_storage_to_storage.sol
    function lengthStorageToStorage() public {
        lenB = lenA;
        uint l2 = lenB.length;
        uint l1 = lenA.length;
        assert(l2 == l1);
    }

    /// solc: smtCheckerTests/array_members/length_copy_storage_to_memory.sol
    function lengthStorageToMemory() public view {
        uint[] memory marr = lenC;
        assert(marr.length == lenC.length);
    }

    /// solc: smtCheckerTests/array_members/length_copy_memory_to_storage.sol
    function lengthMemoryToStorage() public {
        uint[] memory marr = new uint[](3);
        lenD = marr;
        uint l = lenD.length;
        assert(marr.length == l);
    }

    /// solc: smtCheckerTests/array_members/length_1d_assignment_2d_memory_to_memory.sol
    function length2dMemoryToMemory() public pure {
        uint[][] memory arr = new uint[][](2);
        arr[0] = new uint[](5);
        uint[][] memory arr2 = arr;
        assert(arr2[0].length == arr[0].length);
        assert(arr.length == arr2.length);
    }

    /// solc: smtCheckerTests/array_members/length_1d_copy_2d_storage_to_memory.sol
    /// @custom:key box
    function length2dStorageToMemory() public {
        require(same2.length == 0);
        same2.push();
        same2.push();
        same2.push();
        same2.push();
        uint[][] memory arr2 = same2;
        uint a = arr2[0].length;
        uint b = same2[0].length;
        assert(a == b);
        uint c = arr2.length;
        uint d = same2.length;
        assert(c == d);
    }

    /// solc: smtCheckerTests/array_members/length_1d_mapping_array_2.sol
    /// @custom:key box
    function lengthMappingArray(uint x, uint y) public view {
        require(x == 3 && y == 3);
        uint a = lenMap[x].length;
        uint b = lenMap[y].length;
        assert(a == b);
    }

    /// solc: smtCheckerTests/array_members/length_1d_mapping_array_2d_1.sol
    /// @custom:key box
    function lengthMappingArray2d(uint x, uint y) public {
        require(x == 3 && y == 3);
        lenMap2d[x].push();
        uint a = lenMap2d[x][0].length;
        uint b = lenMap2d[y][0].length;
        assert(a == b);
    }

    /// solc: smtCheckerTests/array_members/length_1d_struct_array_2d_1.sol
    /// @custom:key box
    function lengthStructArray2d() public {
        require(s1.arr.length == 0);
        require(s2.arr.length == 0);
        s1.arr.push();
        s2.arr.push();
        require(s1.arr[0].length == 0);
        require(s2.arr[0].length == 0);
        s1.arr[0].push();
        s1.arr[0].push();
        s1.arr[0].push();
        s2.arr[0].push();
        s2.arr[0].push();
        s2.arr[0].push();
        uint a = s1.arr[0].length;
        uint b = s2.arr[0].length;
        assert(a == b);
    }

    /// solc: smtCheckerTests/array_members/length_function_call.sol
    /// @custom:key box
    function lengthFunctionCall() public view {
        require(fnArr.length == 0);
        uint[] memory r = emptyMemory();
        uint l = fnArr.length;
        assert(l == r.length);
    }

    /// solc: smtCheckerTests/array_members/length_same_after_assignment.sol
    /// @custom:key box
    function lengthSameAfterMemoryCopy() public {
        require(sameMem.length == 0);
        sameMem.push();
        sameMem.push();
        sameMem.push();
        sameMem.push();
        uint[] memory arr2 = sameMem;
        arr2[2] = 3;
        assert(sameMem.length == arr2.length);
    }

    /// solc: smtCheckerTests/array_members/length_same_after_assignment_2.sol
    /// @custom:key box
    function lengthSameAfterElementWrite() public {
        require(same4.length == 0);
        same4.push();
        same4.push();
        same4.push();
        same4.push();
        require(same4[2].length == 0);
        same4[2].push();
        same4[2].push();
        same4[2].push();
        same4[2].push();
        uint x = same4[2].length;
        uint y = same4[3].length;
        uint z = same4.length;
        same4[2][3] = 444;
        assert(same4[2].length == x);
        assert(same4[3].length == y);
        assert(same4.length == z);
    }

    /// solc: smtCheckerTests/array_members/length_same_after_assignment_3.sol
    /// @custom:key box
    function lengthSameAfterRowCopy() public {
        require(same3.length == 0);
        for (uint i = 0; i < 9; i++)
            same3.push();
        require(same3[5].length == 0);
        require(same3[8].length == 0);
        uint x = same3[2].length;
        uint y = same3[3].length;
        uint z = same3.length;
        uint t = same3[5].length;
        same3[5] = same3[8];
        assert(same3[2].length == x);
        assert(same3[3].length == y);
        assert(same3.length == z);
        assert(same3[5].length == t);
    }

    function setX(S storage s, uint y) internal {
        s.x = y;
    }

    /// solc: semanticTests/array/push/push_no_args_struct.sol
    /// @custom:key box
    function pushNoArgsStruct(uint y) public {
        require(y == 42);
        require(noArgsStruct.length == 0);
        S storage s = noArgsStruct.push();
        setX(s, y);
        setX(noArgsStruct.push(), 84);
        assert(noArgsStruct.length == 2);
        uint a0 = noArgsStruct[0].x;
        uint a1 = noArgsStruct[1].x;
        assert(a0 == 42);
        assert(a1 == 84);
    }

    /// solc: semanticTests/array/copying/array_copy_storage_storage_static_dynamic.sol
    function copyStaticToDynamic() public {
        staticData1[8] = 4;
        staticData2 = staticData1;
        uint x = staticData2.length;
        uint y = staticData2[8];
        assert(x == 9);
        assert(y == 4);
    }

    /// solc: semanticTests/array/copying/array_copy_storage_storage_static_static.sol
    function copyStaticToLargerStatic() public {
        big[30] = 4;
        big[2] = 7;
        big[3] = 9;
        small[3] = 8;
        big = small;
        uint x = big[3];
        uint y = big[30];
        assert(x == 8);
        assert(y == 0);
    }

    /// solc: semanticTests/array/push/array_push_nested_from_memory.sol
    function pushNestedFromMemory() public {
        delete nestedFromMemory;
        uint[] memory m = new uint[](3);
        m[0] = 1;
        nestedFromMemory.push(m);
        assert(nestedFromMemory.length == 1);
        assert(nestedFromMemory[0].length == m.length);
        assert(nestedFromMemory[0].length > 0);
        uint r = nestedFromMemory[0][0];
        assert(r == 1);
    }

    /// solc: smtCheckerTests/array_members/push_as_lhs_struct.sol
    function pushLhsStruct() public {
        sb.b.push() = tsb.s.b.push();
        int l = sb.b[sb.b.length - 1];
        int r = tsb.s.b[tsb.s.b.length - 1];
        assert(l == r);
    }

    /// solc: smtCheckerTests/array_members/push_2d_arg_1_safe.sol
    function pushMemoryRowThenValue() public {
        uint[] memory x = new uint[](2);
        uint y = 9;
        push2dArg.push(x);
        push2dArg[0].push(y);
        assert(push2dArg[0][push2dArg[0].length - 1] == y);
    }

    /// solc: smtCheckerTests/array_members/storage_pointer_push_1.sol
    function storagePointerPush() public {
        threeRows().push();
        assert(pointer2d[2].length > 0);
    }

    /// solc: semanticTests/array/push/array_push_struct.sol
    /// @custom:key box
    function pushStructFromMemory() public {
        require(structData.length == 0);
        PS memory s;
        s.a = 2;
        s.b = 3;
        s.c[2] = 4;
        s.d = new uint[](4);
        s.d[2] = 5;
        structData.push(s);
        uint a = structData[0].a;
        uint b = structData[0].b;
        uint c = structData[0].c[2];
        uint d = structData[0].d[2];
        assert(a == 2);
        assert(b == 3);
        assert(c == 4);
        assert(d == 5);
    }

    function delIdxInit() internal {
        delIdx.push();
        delIdx.push();
        delIdx.push();
        delIdx.push();
    }

    function del2dInit() internal {
        del2d.push(); del2d.push(); del2d.push();
        del2d[2].push();
        del2d[2].push();
        del2d[2].push();
        del2d[2].push();
    }

    /// solc: smtCheckerTests/operators/delete_array.sol
    /// @custom:key box
    function deleteArrayBranch(uint bp) public {
        require(bp <= 1);
        bool b = bp == 1;
        delArr.push();
        delArr.push();
        delArr.push();
        delArr[2] = 3;
        require(b);
        if (b)
            delete delArr;
        else
            delete delArr[2];
        assert(delArr.length == 0);
    }

    /// solc: smtCheckerTests/operators/delete_array_index.sol
    /// @custom:key box
    function deleteArrayIndexBranch(uint bp) public {
        require(bp >= 0 && bp <= 1);
        bool b = bp == 1;
        require(delIdx.length == 0);
        delIdxInit();
        delIdx[2] = 3;
        require(!b);
        if (b)
            delete delIdx;
        else
            delete delIdx[2];
        assert(delIdx[2] == 0);
    }

    /// solc: smtCheckerTests/operators/delete_array_2d.sol
    /// @custom:key box
    function deleteArray2d() public {
        require(del2d.length == 0);
        del2dInit();
        require(del2d[2][3] == 4);
        delete del2d;
        assert(del2d[2][3] == 0);
    }

    /// solc: smtCheckerTests/operators/delete_multid_array.sol
    /// @custom:key box
    function deleteMultidF(uint x, uint v) public {
        require(x >= 0 && x < 1);
        require(v >= 0 && v < 10);
        require(x < delMultiA.length);
        delMultiA[x] = v;
        delete delMultiA;
        assert(delMultiA.length == 0);
    }

    /// solc: smtCheckerTests/operators/delete_multid_array.sol
    /// @custom:key box
    function deleteMultidG(uint x, uint y, uint v) public {
        require(x >= 0 && x < 1);
        require(y >= 0 && y < 1);
        require(v >= 0 && v < 10);
        require(x < delMultiB.length);
        require(y < delMultiB[x].length);
        delMultiB[x][y] = v;
        delete delMultiB;
        assert(delMultiB.length == 0);
    }

    /// solc: smtCheckerTests/operators/delete_multid_array.sol
    /// @custom:key box
    function deleteMultidH(uint x, uint y, uint v) public {
        require(x >= 0 && x < 1);
        require(y >= 0 && y < 1);
        require(v >= 0 && v < 10);
        require(x < delMultiB.length);
        require(y < delMultiB[x].length);
        delMultiB[x][y] = v;
        delete delMultiB[x];
        assert(delMultiB[x].length == 0);
    }

    /// solc: smtCheckerTests/operators/delete_multid_array.sol
    /// @custom:key box
    function deleteMultidI(uint x, uint y, uint v) public {
        require(x >= 0 && x < 1);
        require(y >= 0 && y < 1);
        require(v >= 0 && v < 10);
        require(x < delMultiB.length);
        require(y < delMultiB[x].length);
        delMultiB[x][y] = v;
        require(y < delMultiB.length);
        delete delMultiB[y];
        assert(delMultiB[y].length == 0);
    }

    /// solc: smtCheckerTests/operators/delete_array_push.sol
    function deletePushResult() public {
        delete delPush2d.push();
        assert(delPush2d[delPush2d.length - 1].length == 0);
        delete delPush2d.push().push();
        uint length = delPush2d.length;
        uint length2 = delPush2d[length - 1].length;
        assert(delPush2d[length - 1][length2 - 1] == 0);
    }

    /// solc: semanticTests/array/copying/array_copy_including_array.sol
    /// @custom:key box
    function copyIncludingArrayCleared() public {
        require(copyLarge.length == 0 && copySmall.length == 0);
        for (uint i = 0; i < 7; i++) {
            delete copyLarge.push();
            delete copySmall.push();
        }
        copyLarge[3][2][0] = 2;
        copyLarge[1] = copyLarge[3];
        copySmall[3][2][0] = 2;
        copySmall[1] = copySmall[2];
        uint r = ((
            copySmall[3][2][0] * 0x100 +
            copySmall[1][2][0]) * 0x100 +
            copyLarge[3][2][0]) * 0x100 +
            copyLarge[1][2][0];
        delete copySmall;
        delete copyLarge;
        assert(r == 0x02000202);
    }

    /// solc: semanticTests/array/copying/array_copy_including_array.sol
    /// @custom:key box
    function copyIncludingArrayClear() public {
        require(copyLarge.length == 0 && copySmall.length == 0);
        for (uint i = 0; i < 7; i++) {
            copyLarge.push();
            copySmall.push();
        }
        copySmall[3][2][0] = 0;
        copyLarge[3][2][0] = 0;
        while (copySmall.length > 0)
            copySmall.pop();
        while (copyLarge.length > 0)
            copyLarge.pop();
        assert(copySmall.length == 0);
        assert(copyLarge.length == 0);
    }

    /// solc: semanticTests/array/copying/array_copy_storage_storage_different_base_nested.sol
    function copyDifferentBaseNested() public {
        baseData2[0][0] = 11;
        baseData2[1][0] = 22;
        baseData2[2][0] = 33;

        baseData1[0][0] = 0;
        baseData1[0][1] = 1;
        baseData1[0][2] = 2;
        baseData1[0][3] = 3;
        baseData1[0][4] = 4;
        baseData1[1][0] = 3;
        baseData2 = baseData1;
        assert(baseData1[0][1] == baseData2[0][1]);
        uint256 x = baseData2.length;
        uint120 y = baseData2[0][4];
        assert(x == 3);
        assert(y == 4);
    }

    /// solc: smtCheckerTests/array_members/length_assignment_memory_to_memory.sol
    /// @custom:key box
    function lengthMemoryToMemory(uint n) public pure {
        require(n >= 0 && n < 4);
        uint[] memory arr = new uint[](n);
        uint[] memory arr2 = arr;
        assert(arr2.length == arr.length);
    }

    struct S128 { uint128 a; uint64 b; uint128 c; }
    struct SArr { uint[] a; }
    struct T8 { uint8 x; uint8 y; uint[] z; }
    uint constant LEN = 3;
    uint24[3][] complexData;
    uint[3] constLenA;
    uint[9] cdData;
    uint[] cdDataDyn;
    uint8[][] cdByteData;
    uint64[] baseData64;
    uint[] baseData256;
    uint[] dynDyn1;
    uint[] dynDyn2;
    int16[] signedX;
    uint8[33] slotA;
    uint32[9] slotB;
    uint120[3] slotC;
    uint24[] fromToData;
    uint[] cdDynS;
    mapping(uint => uint8[][]) cdMap;
    struct SAB { uint a; uint b; }
    struct SXY { uint8 x; uint8 y; }
    uint[4][] nestA;
    uint[10][] nestB;
    uint[][] nestC;
    uint[][] ncsA1;
    uint[][2] ncsA2;
    uint[2][] ncsA3;
    uint[2][2] ncsA4;
    uint[][] tmpI;
    uint[][2] tmpI2;
    uint8[2][2] elemA;
    uint8[2][2][2] elemA2;
    uint8[2][2] elemMemA1;
    uint8[2][2][2] elemMemA2;
    uint8[][] dynElemA;
    uint8[][][] dynElemA2;
    uint72[5][] fromPtr;
    T8[3][] nestedStruct;
    uint8[33] packedA;
    uint8[] packedDyn;
    struct S16 { uint16 a; uint16 b; uint16[3] c; uint16[] d; }
    uint120[][] pushNestedS;
    uint80[] packedPush;
    S16[] pushStructData;
    uint[] oobData;
    uint[4] oobFixed;
    uint[20] cleanupData;
    uint[3] shortCleanupData;
    uint ctorR;
    address ctorCh;
    uint24[3][][4] idxData;
    uint[][] len2dArr;
    mapping(uint => uint[]) len1dMap;
    int[][] lhs2d;
    struct ShouldBug { uint[][2] deadly; }
    struct S8 { uint8[] a; uint8[2] b; }
    S8[1][][1] elemS3;
    S8[][] nestS1;
    struct SLen { uint[] arr; }
    SLen lenStruct1;
    SLen lenStruct2;

    /// solc: semanticTests/array/arrays_complex_from_and_to_storage.sol
    function complexFromAndToStorage() public {
        uint24[3][] memory d = new uint24[3][](6);
        uint24 v = 1;
        for (uint i = 0; i < 6; i++) {
            for (uint j = 0; j < 3; j++) {
                d[i][j] = v;
                v++;
            }
        }
        complexData = d;
        uint l = complexData.length;
        uint24 a = complexData[2][2];
        uint24 b = complexData[5][1];
        assert(l == 6);
        assert(a == 9);
        assert(b == 0x11);
    }

    /// solc: semanticTests/array/constant_var_as_array_length.sol
    function constantVarAsArrayLength() public {
        uint[LEN] memory m;
        m[0] = 1;
        m[1] = 2;
        m[2] = 3;
        constLenA = m;
        assert(constLenA[0] == 1);
        assert(constLenA[1] == 2);
        assert(constLenA[2] == 3);
    }

    /// solc: semanticTests/array/copying/array_copy_calldata_storage.sol
    function copyCalldataStorage() public {
        uint[9] memory a;
        for (uint i = 0; i < 9; i++)
            a[i] = 21 + i;
        uint8[3][] memory b = new uint8[3][](4);
        b[0][0] = 1; b[0][1] = 2; b[0][2] = 3;
        b[1][0] = 11; b[1][1] = 12; b[1][2] = 13;
        b[2][0] = 21; b[2][1] = 22; b[2][2] = 23;
        b[3][0] = 31; b[3][1] = 32; b[3][2] = 33;
        cdData = a;
        cdDataDyn = a;
        cdByteData = b;
        uint8 r = b[3][1];
        assert(r == 32);
        assert(cdData.length == 9);
        assert(cdData[7] == 28);
        assert(cdDataDyn.length == 9);
        assert(cdDataDyn[7] == 28);
        assert(cdByteData.length == 4);
        assert(cdByteData[3].length == 3);
        assert(cdByteData[3][1] == 32);
    }

    /// solc: semanticTests/array/copying/array_copy_storage_storage_different_base.sol
    /// @custom:key box
    function copyDifferentBase() public {
        require(baseData64.length == 0 && baseData256.length == 0);
        baseData256.push(11);
        baseData64.push(0);
        baseData64.push(1);
        baseData64.push(2);
        baseData64.push(3);
        baseData64.push(4);
        baseData256 = baseData64;
        assert(baseData64[0] == baseData256[0]);
        uint x = baseData256.length;
        uint y = baseData256[4];
        assert(x == 5);
        assert(y == 4);
    }

    /// solc: semanticTests/array/copying/array_copy_storage_storage_dynamic_dynamic.sol
    /// @custom:key box
    function copyDynamicDynamic() public {
        require(dynDyn1.length == 0 && dynDyn2.length == 0);
        dynDyn2.push(11);
        dynDyn1.push(0);
        dynDyn1.push(1);
        dynDyn1.push(2);
        dynDyn1.push(3);
        dynDyn1.push(4);
        dynDyn2 = dynDyn1;
        assert(dynDyn1[0] == dynDyn2[0]);
        uint x = dynDyn2.length;
        uint y = dynDyn2[4];
        assert(x == 5);
        assert(y == 4);
    }

    /// solc: semanticTests/array/copying/array_copy_storage_abi_signed.sol
    /// @custom:key box
    function copyStorageSigned() public {
        require(signedX.length == 0);
        signedX.push(int16(-1));
        signedX.push(int16(-1));
        signedX.push(int16(8));
        signedX.push(int16(-16));
        signedX.push(int16(-2));
        signedX.push(int16(6));
        signedX.push(int16(8));
        signedX.push(int16(-1));
        int16[] memory r = signedX;
        assert(r.length == 8);
        assert(r[0] == -1);
        assert(r[3] == -16);
        assert(r[4] == -2);
        assert(r[5] == 6);
        assert(r[7] == -1);
    }

    /// solc: semanticTests/array/copying/array_of_struct_calldata_to_memory.sol
    function structArrayCalldataToMemory() public pure {
        S128[3] memory c;
        c[2].a = 10;
        c[1].b = 11;
        c[0].c = 12;
        S128[3] memory m = c;
        assert(m[2].a == 10);
        assert(m[1].b == 11);
        assert(m[0].c == 12);
        S128[] memory cd = new S128[](3);
        cd[2].a = 10;
        cd[1].b = 11;
        cd[0].c = 12;
        S128[] memory md = cd;
        assert(md[2].a == 10);
        assert(md[1].b == 11);
        assert(md[0].c == 12);
    }

    /// solc: semanticTests/array/copying/array_storage_multi_items_per_slot.sol
    function multiItemsPerSlot() public {
        slotA[32] = 1; slotA[31] = 2; slotA[30] = 3;
        slotB[0] = 1; slotB[1] = 2; slotB[2] = 3;
        slotC[2] = 3; slotC[1] = 1;
        uint8 a = slotA[32];
        uint32 b = slotB[1];
        uint120 c = slotC[2];
        assert(a == 1);
        assert(b == 2);
        assert(c == 3);
    }

    /// solc: semanticTests/array/copying/arrays_from_and_to_storage.sol
    function arraysFromAndToStorage() public {
        uint24[] memory d = new uint24[](18);
        for (uint i = 0; i < 18; i++)
            d[i] = uint24(i + 1);
        fromToData = d;
        uint l = fromToData.length;
        uint24 a = fromToData[7];
        uint24 b = fromToData[15];
        uint24[] memory g = fromToData;
        assert(l == 18);
        assert(a == 8);
        assert(b == 16);
        assert(g.length == 18);
        assert(g[17] == 18);
    }

    /// solc: semanticTests/array/copying/calldata_array_dynamic_to_storage.sol
    function calldataDynamicToStorage() public {
        uint[] memory data = new uint[](3);
        data[0] = 1;
        data[1] = 2;
        data[2] = 3;
        cdDynS = data;
        uint r = cdDynS[0];
        assert(r == 1);
    }

    /// solc: semanticTests/array/copying/calldata_array_to_mapping.sol
    function calldataArrayToMapping() public {
        uint8[][] memory a = new uint8[][](2);
        a[0] = new uint8[](2);
        a[0][0] = 10;
        a[0][1] = 11;
        a[1] = new uint8[](3);
        a[1][0] = 12;
        a[1][1] = 13;
        a[1][2] = 14;
        cdMap[0] = a;
        uint8[][] memory r = cdMap[0];
        assert(r.length == 2);
        assert(r[0].length == 2);
        assert(r[1].length == 3);
        assert(r[0][1] == 11);
        assert(r[1][2] == 14);
    }

    /// solc: semanticTests/array/copying/array_copy_nested_array.sol
    /// @custom:key box
    function copyNestedArray() public {
        require(nestA.length == 0 && nestB.length == 0 && nestC.length == 0);
        uint[2][] memory d = new uint[2][](3);
        d[0][0] = 7; d[0][1] = 8;
        d[1][0] = 9; d[1][1] = 10;
        d[2][0] = 11; d[2][1] = 12;
        nestA = d;
        nestB = nestA;
        nestC = nestB;
        uint r = nestC[1][1] + nestC[1][2] + nestC[1][3] + nestC[1][4];
        assert(r == 10);
    }

    /// solc: semanticTests/array/copying/array_of_structs_containing_arrays_calldata_to_memory.sol
    function structsWithArraysCalldataToMemory() public pure {
        uint[] memory inner = new uint[](3);
        inner[0] = 1;
        inner[1] = 2;
        inner[2] = 3;
        SArr[] memory c = new SArr[](3);
        c[0].a = inner;
        c[1].a = inner;
        c[2].a = inner;
        SArr[] memory s = c;
        assert(s.length == c.length);
        for (uint i = 0; i < s.length; i++) {
            assert(s[i].a.length == c[i].a.length);
            for (uint j = 0; j < s[i].a.length; j++) {
                assert(s[i].a[j] == c[i].a[j]);
            }
        }
        uint l = s[1].a.length;
        uint v = s[1].a[0];
        assert(l == 3);
        assert(v == 1);
    }

    /// solc: semanticTests/array/copying/calldata_1d_array_into_2d_memory_array_element.sol
    function calldata1dInto2dMemoryElement() public pure {
        uint[] memory arr = new uint[](4);
        arr[0] = 13;
        arr[1] = 14;
        arr[2] = 15;
        arr[3] = 16;
        uint[][] memory ret = into2d(arr);
        assert(ret.length == 2);
        assert(ret[0].length == 4);
        assert(ret[0][0] == 13);
        assert(ret[0][1] == 14);
        assert(ret[0][2] == 15);
        assert(ret[0][3] == 16);
        assert(ret[1].length == 0);
    }

    function into2d(uint[] memory a) internal pure returns (uint[][] memory) {
        uint[][] memory m = new uint[][](2);
        m[0] = a;
        return m;
    }

    /// solc: semanticTests/array/copying/calldata_array_of_struct_to_memory.sol
    function calldataStructArrayToMemory() public pure {
        SAB[] memory s = new SAB[](2);
        s[0].a = 1;
        s[0].b = 2;
        s[1].a = 3;
        s[1].b = 4;
        SAB[] memory m = s;
        assert(m.length == 2);
        assert(m[0].a == 1);
        assert(m[0].b == 2);
        assert(m[1].a == 3);
        assert(m[1].b == 4);
    }

    /// solc: semanticTests/array/copying/calldata_array_static_to_memory.sol
    function calldataStaticToMemory() public pure {
        uint[2] memory c;
        c[0] = 43;
        c[1] = 57;
        uint[2] memory m1 = c;
        assert(m1[0] == 43);
        assert(m1[1] == 57);
    }

    /// solc: semanticTests/array/copying/calldata_dynamic_array_to_memory.sol
    function calldataDynamicToMemory() public pure {
        uint[][] memory a = new uint[][](1);
        a[0] = new uint[](2);
        a[0][0] = 0x17;
        a[0][1] = 0x2a;
        uint[] memory m = a[0];
        assert(a.length == 1);
        assert(m.length == 2);
        assert(m[0] == 0x17);
        assert(m[1] == 0x2a);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_memory.sol
    function nestedCalldataToMemory1() public pure {
        uint[] memory row = new uint[](2);
        row[0] = 23;
        row[1] = 42;
        uint[][] memory c = new uint[][](2);
        c[0] = row;
        c[1] = row;
        uint[][] memory a1 = c;
        assert(a1[0][0] == c[0][0]);
        assert(a1[0][1] == c[0][1]);
        assert(a1.length == 2);
        assert(a1[0][0] + a1[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_memory.sol
    function nestedCalldataToMemory2() public pure {
        uint[] memory row = new uint[](2);
        row[0] = 23;
        row[1] = 42;
        uint[][2] memory c;
        c[0] = row;
        c[1] = row;
        uint[][2] memory a2 = c;
        assert(a2[0][0] == c[0][0]);
        assert(a2[0][1] == c[0][1]);
        assert(a2[0].length == 2);
        assert(a2[0][0] + a2[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_memory.sol
    function nestedCalldataToMemory3() public pure {
        uint[2][] memory c = new uint[2][](2);
        c[0][0] = 23; c[0][1] = 42;
        c[1][0] = 23; c[1][1] = 42;
        uint[2][] memory a3 = c;
        assert(a3[0][0] == c[0][0]);
        assert(a3[0][1] == c[0][1]);
        assert(a3.length == 2);
        assert(a3[0][0] + a3[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_memory.sol
    function nestedCalldataToMemory4() public pure {
        uint[2][2] memory c;
        c[0][0] = 23; c[0][1] = 42;
        c[1][0] = 23; c[1][1] = 42;
        uint[2][2] memory a4 = c;
        assert(a4[0][0] == c[0][0]);
        assert(a4[0][1] == c[0][1]);
        assert(a4[0][0] + a4[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_storage.sol
    function nestedCalldataToStorage1() public {
        uint[] memory row = new uint[](2);
        row[0] = 23;
        row[1] = 42;
        uint[][] memory c = new uint[][](2);
        c[0] = row;
        c[1] = row;
        ncsA1 = c;
        assert(ncsA1[0][0] == c[0][0]);
        assert(ncsA1[0][1] == c[0][1]);
        assert(ncsA1.length == 2);
        assert(ncsA1[0][0] + ncsA1[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_storage.sol
    function nestedCalldataToStorage2() public {
        uint[] memory row = new uint[](2);
        row[0] = 23;
        row[1] = 42;
        uint[][2] memory c;
        c[0] = row;
        c[1] = row;
        ncsA2 = c;
        assert(ncsA2[0][0] == c[0][0]);
        assert(ncsA2[0][1] == c[0][1]);
        assert(ncsA2[0].length == 2);
        assert(ncsA2[0][0] + ncsA2[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_storage.sol
    function nestedCalldataToStorage3() public {
        uint[2][] memory c = new uint[2][](2);
        c[0][0] = 23; c[0][1] = 42;
        c[1][0] = 23; c[1][1] = 42;
        ncsA3 = c;
        assert(ncsA3[0][0] == c[0][0]);
        assert(ncsA3[0][1] == c[0][1]);
        assert(ncsA3.length == 2);
        assert(ncsA3[0][0] + ncsA3[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_calldata_to_storage.sol
    function nestedCalldataToStorage4() public {
        uint[2][2] memory c;
        c[0][0] = 23; c[0][1] = 42;
        c[1][0] = 23; c[1][1] = 42;
        ncsA4 = c;
        assert(ncsA4[0][0] == c[0][0]);
        assert(ncsA4[0][1] == c[0][1]);
        assert(ncsA4[0][0] + ncsA4[1][1] == 65);
    }

    /// solc: semanticTests/array/copying/nested_array_dynamic_dynamic_calldata_to_storage.sol
    function nestedDynDynCalldataToStorage() public {
        uint[][] memory s = new uint[][](2);
        s[0] = new uint[](3);
        s[0][0] = 0x0A01; s[0][1] = 0x0A02; s[0][2] = 0x0A03;
        s[1] = new uint[](4);
        s[1][0] = 0x0B01; s[1][1] = 0x0B02; s[1][2] = 0x0B03; s[1][3] = 0x0B04;
        tmpI = s;
        uint a = tmpI[0][0];
        uint b = tmpI[1][0];
        assert(a == 0x0A01);
        assert(b == 0x0B01);
    }

    /// solc: semanticTests/array/copying/nested_array_dynamic_static_calldata_to_storage.sol
    function nestedDynStaticCalldataToStorage() public {
        uint[][2] memory s;
        s[0] = new uint[](3);
        s[0][0] = 0x0A01; s[0][1] = 0x0A02; s[0][2] = 0x0A03;
        s[1] = new uint[](4);
        s[1][0] = 0x0B01; s[1][1] = 0x0B02; s[1][2] = 0x0B03; s[1][3] = 0x0B04;
        tmpI2 = s;
        uint a = tmpI2[0][0];
        uint b = tmpI2[1][0];
        assert(a == 0x0A01);
        assert(b == 0x0B01);
    }

    /// solc: semanticTests/array/copying/nested_array_element_calldata_to_storage.sol
    /// @custom:key box
    function nestedElementCalldataToStorage2() public {
        require(elemA2[1][0][0] == 0 && elemA2[1][0][1] == 0 && elemA2[1][1][0] == 0 && elemA2[1][1][1] == 0);
        uint8[2][2] memory x;
        x[0][0] = 1; x[0][1] = 2; x[1][0] = 3; x[1][1] = 4;
        elemA2[0] = x;
        assert(elemA2[0][0][0] == 1);
        assert(elemA2[0][0][1] == 2);
        assert(elemA2[0][1][0] == 3);
        assert(elemA2[0][1][1] == 4);
        assert(elemA2[1][0][0] == 0);
        assert(elemA2[1][0][1] == 0);
        assert(elemA2[1][1][0] == 0);
        assert(elemA2[1][1][1] == 0);
    }

    /// solc: semanticTests/array/copying/nested_array_element_memory_to_storage.sol
    /// @custom:key box
    function nestedElementMemoryToStorage2() public {
        require(elemMemA2[1][0][0] == 0 && elemMemA2[1][0][1] == 0 && elemMemA2[1][1][0] == 0 && elemMemA2[1][1][1] == 0);
        uint8[2][2] memory x;
        x[0][0] = 1; x[0][1] = 2; x[1][0] = 3; x[1][1] = 4;
        elemMemA2[0] = x;
        assert(elemMemA2[0][0][0] == 1);
        assert(elemMemA2[0][0][1] == 2);
        assert(elemMemA2[0][1][0] == 3);
        assert(elemMemA2[0][1][1] == 4);
        assert(elemMemA2[1][0][0] == 0);
        assert(elemMemA2[1][0][1] == 0);
        assert(elemMemA2[1][1][0] == 0);
        assert(elemMemA2[1][1][1] == 0);
    }

    /// solc: semanticTests/array/copying/nested_dynamic_array_element_calldata_to_storage.sol
    function nestedDynElementCalldataToStorage2() public {
        uint8[][] memory x = new uint8[][](2);
        x[0] = new uint8[](1);
        x[0][0] = 7;
        x[1] = new uint8[](2);
        x[1][0] = 8;
        x[1][1] = 9;
        dynElemA2 = new uint8[][][](2);
        dynElemA2[0] = x;
        assert(dynElemA2[0].length == 2);
        assert(dynElemA2[0][0].length == 1);
        assert(dynElemA2[0][0][0] == 7);
        assert(dynElemA2[0][1].length == 2);
        assert(dynElemA2[0][1][0] == 8);
        assert(dynElemA2[0][1][1] == 9);
        assert(dynElemA2[1].length == 0);
    }

    /// solc: semanticTests/array/copying/storage_memory_nested_from_pointer.sol
    /// @custom:key box
    function storageMemoryNestedFromPointer() public {
        require(fromPtr.length == 0);
        for (uint i = 0; i < 4; i++)
            fromPtr.push();
        fromPtr[0][0] = 1;
        fromPtr[0][3] = 2;
        fromPtr[1][1] = 3;
        fromPtr[1][4] = 4;
        fromPtr[2][0] = 5;
        fromPtr[3][2] = 6;
        fromPtr[3][3] = 7;
        uint72[5][] storage a_ = fromPtr;
        uint72[5][] memory m = a_;
        assert(m[0][0] == 1);
        assert(m[0][3] == 2);
        assert(m[1][1] == 3);
        assert(m[1][4] == 4);
        assert(m[2][0] == 5);
        assert(m[3][2] == 6);
        assert(m[3][3] == 7);
    }

    /// solc: semanticTests/array/copying/storage_memory_nested_struct.sol
    /// @custom:key box
    function storageMemoryNestedStruct() public {
        require(nestedStruct.length == 0);
        nestedStruct.push();
        nestedStruct.push();
        require(nestedStruct[0][1].z.length == 0 && nestedStruct[1][2].z.length == 0);
        nestedStruct[0][1].x = 11;
        nestedStruct[0][1].y = 12;
        nestedStruct[0][1].z.push(1);
        nestedStruct[0][1].z.push(2);
        nestedStruct[0][1].z.push(3);
        nestedStruct[1][2].x = 21;
        nestedStruct[1][2].y = 22;
        nestedStruct[1][2].z.push(4);
        nestedStruct[1][2].z.push(5);
        nestedStruct[1][2].z.push(6);
        T8[3][] memory m = nestedStruct;
        assert(m[0][1].x == 11);
        assert(m[0][1].y == 12);
        assert(m[0][1].z[0] == 1);
        assert(m[1][2].x == 21);
        assert(m[1][2].y == 22);
        assert(m[1][2].z[0] == 4);
    }

    /// solc: semanticTests/array/copying/storage_memory_packed.sol
    function storageMemoryPacked() public {
        packedA[0] = 2;
        packedA[16] = 3;
        packedA[32] = 4;
        uint8[33] memory m = packedA;
        assert(m[0] == 2);
        assert(m[16] == 3);
        assert(m[32] == 4);
    }

    /// solc: semanticTests/array/copying/storage_memory_packed_dyn.sol
    /// @custom:key box
    function storageMemoryPackedDyn() public {
        require(packedDyn.length == 0);
        for (uint i = 0; i < 33; i++)
            packedDyn.push(7);
        packedDyn[0] = 2;
        packedDyn[16] = 3;
        packedDyn[32] = 4;
        uint8[] memory m = packedDyn;
        assert(m[0] == 2);
        assert(m[16] == 3);
        assert(m[32] == 4);
    }

    /// solc: semanticTests/array/copying/nested_array_element_calldata_to_storage.sol
    function nestedElementCalldataToStorage() public {
        uint8[2][2][2] memory x;
        x[0][0][0] = 1; x[0][0][1] = 2; x[0][1][0] = 3; x[0][1][1] = 4;
        x[1][0][0] = 5; x[1][0][1] = 6; x[1][1][0] = 7; x[1][1][1] = 8;
        uint8[2][2] memory x0 = x[0];
        elemA = x0;
        assert(elemA[0][0] == 1);
        assert(elemA[0][1] == 2);
        assert(elemA[1][0] == 3);
        assert(elemA[1][1] == 4);
    }

    /// solc: semanticTests/array/copying/nested_array_element_memory_to_storage.sol
    function nestedElementMemoryToStorage() public {
        uint8[2][2][2] memory x;
        x[0][0][0] = 1; x[0][0][1] = 2; x[0][1][0] = 3; x[0][1][1] = 4;
        x[1][0][0] = 5; x[1][0][1] = 6; x[1][1][0] = 7; x[1][1][1] = 8;
        uint8[2][2] memory x0 = x[0];
        elemMemA1 = x0;
        assert(elemMemA1[0][0] == 1);
        assert(elemMemA1[0][1] == 2);
        assert(elemMemA1[1][0] == 3);
        assert(elemMemA1[1][1] == 4);
    }

    /// solc: semanticTests/array/copying/nested_dynamic_array_element_calldata_to_storage.sol
    function nestedDynElementCalldataToStorage() public {
        uint8[][][] memory x = new uint8[][][](2);
        x[1] = new uint8[][](2);
        x[1][0] = new uint8[](1);
        x[1][0][0] = 7;
        x[1][1] = new uint8[](2);
        x[1][1][0] = 8;
        x[1][1][1] = 9;
        uint8[][] memory x1 = x[1];
        dynElemA = x1;
        assert(dynElemA.length == 2);
        assert(dynElemA[0].length == 1);
        assert(dynElemA[0][0] == 7);
        assert(dynElemA[1].length == 2);
        assert(dynElemA[1][0] == 8);
        assert(dynElemA[1][1] == 9);
    }

    /// solc: semanticTests/array/push/array_push_nested_from_calldata.sol
    /// @custom:key box
    function pushNestedFromCalldata() public {
        require(pushNestedS.length == 0);
        uint120[] memory c = new uint120[](3);
        c[0] = 1;
        c[1] = 2;
        c[2] = 3;
        pushNestedS.push(c);
        assert(pushNestedS.length == 1);
        assert(pushNestedS[0].length == c.length);
        assert(pushNestedS[0].length > 0);
        uint120 r = pushNestedS[0][0];
        assert(r == 1);
    }

    /// solc: semanticTests/array/push/array_push_packed_array.sol
    /// @custom:key box
    function pushPackedArray() public {
        require(packedPush.length == 0);
        packedPush.push(1);
        packedPush.push(2);
        packedPush.push(3);
        packedPush.push(4);
        packedPush.push(5);
        packedPush.pop();
        uint80 a = packedPush[0];
        uint80 b = packedPush[1];
        uint80 c = packedPush[2];
        uint80 d = packedPush[3];
        assert(a == 1);
        assert(b == 2);
        assert(c == 3);
        assert(d == 4);
    }

    /// solc: semanticTests/array/push/array_push_struct_from_calldata.sol
    /// @custom:key box
    function pushStructFromCalldata() public {
        require(pushStructData.length == 0);
        S16 memory c;
        c.a = 2;
        c.b = 3;
        c.c[2] = 4;
        c.d = new uint16[](4);
        c.d[2] = 5;
        pushStructData.push(c);
        uint16 a = pushStructData[0].a;
        uint16 b = pushStructData[0].b;
        uint16 cc = pushStructData[0].c[2];
        uint16 d = pushStructData[0].d[2];
        assert(a == 2);
        assert(b == 3);
        assert(cc == 4);
        assert(d == 5);
    }

    /// solc: semanticTests/array/dynamic_out_of_bounds_array_access.sol
    /// @custom:key box
    function dynamicOutOfBounds() public {
        require(oobData.length == 0);
        uint amount = 4;
        while (oobData.length < amount) oobData.push();
        uint l = oobData.length;
        assert(l == 4);
        oobData[3] = 4;
        uint g = oobData[3];
        assert(g == 4);
        assert(oobData.length == 4);
    }

    /// solc: semanticTests/array/fixed_out_of_bounds_array_access.sol
    function fixedOutOfBounds() public {
        assert(oobFixed.length == 4);
        oobFixed[3] = 4;
        uint g = oobFixed[3];
        assert(g == 4);
    }

    /// solc: semanticTests/array/external_array_args.sol
    /// @custom:key box
    function externalArrayArgs(uint aIndex, uint bIndex, uint cIndex) public pure {
        require(aIndex == 0 && bIndex == 1 && cIndex == 2);
        uint[8] memory a;
        for (uint i = 0; i < 8; i++)
            a[i] = i + 1;
        uint[] memory b = new uint[](4);
        b[0] = 11; b[1] = 12; b[2] = 13; b[3] = 14;
        uint[5] memory c;
        for (uint i = 0; i < 5; i++)
            c[i] = 21 + i;
        uint av = a[aIndex];
        uint bv = b[bIndex];
        uint cv = c[cIndex];
        assert(av == 1);
        assert(bv == 12);
        assert(cv == 23);
    }

    /// solc: semanticTests/array/fixed_array_cleanup.sol
    function fixedArrayCleanup() public {
        for (uint i = 0; i < cleanupData.length; ++i) cleanupData[i] = i + 1;
        assert(cleanupData[19] == 20);
        delete cleanupData;
        assert(cleanupData[0] == 0);
        assert(cleanupData[19] == 0);
    }

    /// solc: semanticTests/array/short_fixed_array_cleanup.sol
    function shortFixedArrayCleanup() public {
        for (uint i = 0; i < shortCleanupData.length; ++i) shortCleanupData[i] = i + 1;
        assert(shortCleanupData[2] == 3);
        delete shortCleanupData;
        assert(shortCleanupData[0] == 0);
        assert(shortCleanupData[1] == 0);
        assert(shortCleanupData[2] == 0);
    }

    function fiveFrom(uint16 input) internal pure returns (uint16[5] memory arr) {
        arr[0] = input;
        arr[1] = ++input;
        arr[2] = ++input;
        arr[3] = ++input;
        arr[4] = ++input;
    }

    /// solc: semanticTests/array/fixed_arrays_as_return_type.sol
    function fixedArraysAsReturnType() public pure {
        uint16[5] memory res = fiveFrom(2);
        uint16[5] memory res2 = fiveFrom(1000);
        assert(res[0] == 2);
        assert(res[4] == 6);
        assert(res2[0] == 1000);
        assert(res2[4] == 1004);
    }

    /// solc: semanticTests/array/fixed_arrays_in_constructors.sol
    function fixedArraysInConstructors() public {
        address[3] memory s;
        s[0] = address(1);
        s[1] = address(2);
        s[2] = address(3);
        uint x = 4;
        ctorR = x;
        ctorCh = s[2];
        assert(ctorR == 4);
        assert(ctorCh == address(3));
    }

    /// solc: semanticTests/array/indexAccess/arrays_complex_memory_index_access.sol
    /// @custom:key box
    function complexMemoryIndexAccess(uint a, uint b) public pure {
        require(a == 3 && b == 2);
        uint24[3][] memory d = new uint24[3][](6);
        uint24 v = 1;
        for (uint i = 0; i < 6; i++) {
            for (uint j = 0; j < 3; j++) {
                d[i][j] = v;
                v++;
            }
        }
        uint l = d.length;
        uint24 e = d[a][b];
        assert(l == 6);
        assert(e == 0x0c);
    }

    function setDyn(uint24[3][][4] memory x) internal pure returns (uint24[3][][4] memory) {
        x[1][2][2] = 1;
        x[1][3][2] = 7;
        return x;
    }

    /// solc: semanticTests/array/indexAccess/memory_arrays_dynamic_index_access_write.sol
    /// @custom:key box
    function memoryDynamicIndexWrite() public {
        require(idxData[1].length == 0);
        while (idxData[1].length < 4) idxData[1].push();
        uint24[3][][4] memory full = setDyn(idxData);
        uint24[3][] memory r = full[1];
        assert(r.length == 4);
        assert(r[2][2] == 1);
        assert(r[3][2] == 7);
    }

    function setFixed(uint24[3][4] memory x) internal pure {
        x[2][2] = 1;
        x[3][2] = 7;
    }

    /// solc: semanticTests/array/indexAccess/memory_arrays_index_access_write.sol
    function memoryIndexWrite() public pure {
        uint24[3][4] memory data;
        setFixed(data);
        assert(data[2][2] == 1);
        assert(data[3][2] == 7);
        assert(data[0][0] == 0);
        assert(data[3][1] == 0);
    }

    function sumFour(uint[4] memory n) internal pure returns (uint) {
        return n[0] + n[1] + n[2] + n[3];
    }

    /// solc: semanticTests/array/memory.sol
    function memoryArrayArgument() public pure {
        uint[4] memory n;
        n[0] = 1; n[1] = 2; n[2] = 3; n[3] = 4;
        uint h = sumFour(n);
        uint i = sumFour(n) * 2;
        assert(h == 10);
        assert(i == 20);
    }

    /// solc: smtCheckerTests/array_members/length_1d_copy_2d_memory_to_storage.sol
    function length1dCopy2dMemoryToStorage() public {
        uint[][] memory arr2 = new uint[][](2);
        arr2[0] = new uint[](3);
        require(arr2.length > 0);
        len2dArr = arr2;
        assert(arr2[0].length == len2dArr[0].length);
        assert(arr2.length == len2dArr.length);
    }

    /// solc: smtCheckerTests/array_members/length_1d_mapping_array_1.sol
    /// @custom:key box
    function length1dMappingArray() public view {
        require(len1dMap[0].length == 0 && len1dMap[1].length == 0);
        assert(len1dMap[0].length == len1dMap[1].length);
    }

    /// solc: smtCheckerTests/array_members/length_assignment_2d_memory_to_memory.sol
    /// @custom:key box
    function length2dAssignMemoryToMemory(uint n) public pure {
        require(n >= 0 && n < 4);
        uint[][] memory arr = new uint[][](n);
        uint[][] memory arr2 = arr;
        assert(arr2.length == arr.length);
    }

    /// solc: smtCheckerTests/array_members/push_as_lhs_2d_2.sol
    /// @custom:key box
    function pushLhs2d2() public {
        require(lhs2d.length == 0);
        lhs2d.push() = lhs2d.push();
        assert(lhs2d[lhs2d.length - 1].length == lhs2d[lhs2d.length - 2].length);
    }

    /// solc: semanticTests/array/copying/calldata_nested_array_copy_to_memory.sol
    function nestedArrayCopyToStructMember() public pure {
        uint[] memory row = new uint[](2);
        row[0] = 1;
        row[1] = 2;
        uint[][2] memory weapon;
        weapon[0] = row;
        weapon[1] = row;
        ShouldBug memory r;
        r.deadly = weapon;
        assert(r.deadly[0].length == 2);
        assert(r.deadly[1][0] == 1);
        assert(r.deadly[1][1] == 2);
    }

    /// solc: semanticTests/array/copying/nested_array_element_calldata_to_memory.sol
    function nestedElementCalldataToMemory() public pure {
        uint8[][][] memory a = new uint8[][][](2);
        a[1] = new uint8[][](2);
        a[1][0] = new uint8[](1);
        a[1][0][0] = 7;
        a[1][1] = new uint8[](2);
        a[1][1][0] = 8;
        a[1][1][1] = 9;
        uint8[][] memory r1 = a[1];
        assert(r1.length == 2);
        assert(r1[0][0] == 7);
        assert(r1[1][1] == 9);
        uint16[][] memory b = new uint16[][](2);
        b[0] = new uint16[](1);
        b[0][0] = 7;
        b[1] = new uint16[](2);
        b[1][0] = 8;
        b[1][1] = 9;
        uint16[][][] memory tmp = new uint16[][][](2);
        tmp[1] = b;
        uint16[][] memory r4 = tmp[1];
        assert(r4.length == 2);
        assert(r4[1][1] == 9);
        uint32[2][] memory c = new uint32[2][](2);
        c[0][0] = 5; c[0][1] = 6; c[1][0] = 7; c[1][1] = 8;
        uint32[2][][] memory tmp6 = new uint32[2][][](1);
        tmp6[0] = c;
        uint32[2][] memory r6 = tmp6[0];
        assert(r6.length == 2);
        assert(r6[1][1] == 8);
    }

    /// solc: semanticTests/array/copying/nested_array_of_structs_calldata_to_memory.sol
    function nestedStructsCalldataToMemory() public pure {
        SXY[1][2] memory a;
        a[0][0].x = 1; a[0][0].y = 2; a[1][0].x = 3; a[1][0].y = 4;
        SXY[1][2] memory r = a;
        assert(r[0][0].x == 1);
        assert(r[1][0].y == 4);
        SXY[1][] memory b = new SXY[1][](3);
        b[2][0].x = 19; b[2][0].y = 23;
        SXY[1][] memory r2 = b;
        assert(r2.length == 3);
        assert(r2[2][0].y == 23);
    }

    /// solc: semanticTests/array/copying/nested_array_of_structs_memory_to_memory.sol
    function nestedStructsMemoryToMemory() public pure {
        SXY[][2] memory a;
        a[0] = new SXY[](1);
        a[0][0].x = 3; a[0][0].y = 7;
        a[1] = new SXY[](2);
        a[1][1].x = 17; a[1][1].y = 19;
        SXY[][2] memory r;
        r = a;
        assert(r[0].length == 1);
        assert(r[0][0].y == 7);
        assert(r[1][1].x == 17);
    }

    /// solc: semanticTests/array/copying/nested_array_of_structs_memory_to_storage.sol
    function nestedStructsMemoryToStorage() public {
        S8[][] memory a = new S8[][](1);
        a[0] = new S8[](1);
        a[0][0].a = new uint8[](2);
        a[0][0].a[1] = 7;
        a[0][0].b[1] = 9;
        nestS1 = a;
        assert(nestS1.length == 1);
        assert(nestS1[0][0].a[1] == 7);
        assert(nestS1[0][0].b[1] == 9);
    }

    /// solc: semanticTests/array/slices/array_calldata_assignment.sol
    /// @custom:key box
    function calldataAssignment(uint i) public pure {
        require(i == 1);
        uint[] memory x = new uint[](1);
        uint[] memory y = new uint[](2);
        y[0] = 1;
        y[1] = 2;
        x = y;
        uint r = x[i];
        assert(r == 2);
    }

    /// solc: smtCheckerTests/array_members/length_1d_struct_array_1.sol
    /// @custom:key box
    function length1dStructArray() public view {
        require(lenStruct1.arr.length == 0 && lenStruct2.arr.length == 0);
        assert(lenStruct1.arr.length == lenStruct2.arr.length);
    }

    /// solc: semanticTests/array/copying/elements_of_nested_array_of_structs_memory_to_storage.sol
    function elementsNestedStructsMemoryToStorage() public {
        S8[1][][2] memory a;
        a[1] = new S8[1][](1);
        a[1][0][0].a = new uint8[](2);
        a[1][0][0].a[1] = 7;
        a[1][0][0].b[1] = 9;
        S8[1][] memory a1 = a[1];
        elemS3[0] = a1;
        assert(elemS3[0].length == 1);
        assert(elemS3[0][0][0].a[1] == 7);
        assert(elemS3[0][0][0].b[1] == 9);
    }

    uint[] popZeroLen;
    uint[] popEmptyExc;

    /// solc: semanticTests/array/array_storage_pop_zero_length.sol
    /// @custom:key box
    function popZeroLengthReverts() public {
        require(popZeroLen.length == 0);
        popZeroLen.pop();
        assert(false);
    }

    /// solc: semanticTests/array/pop/array_pop_empty_exception.sol
    /// @custom:key box
    function popEmptyException() public {
        require(popEmptyExc.length == 0);
        popEmptyExc.pop();
        assert(false);
    }

    /// solc: semanticTests/array/dynamic_out_of_bounds_array_access.sol
    /// @custom:key box
    function dynamicOutOfBoundsSetReverts() public {
        require(oobData.length == 0);
        while (oobData.length < 4) oobData.push();
        oobData[4] = 8;
        assert(false);
    }

    /// solc: semanticTests/array/fixed_out_of_bounds_array_access.sol
    /// @custom:key box
    function fixedOutOfBoundsSetReverts(uint index) public {
        require(index >= 4 && index < 401);
        oobFixed[index] = 5;
        assert(false);
    }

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
