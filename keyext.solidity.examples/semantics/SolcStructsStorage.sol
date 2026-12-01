// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of solc's remaining struct, storage and mapping tests (`semanticTests/structs/`,
/// `storage/`, `variables/`, `types/`), kept apart from `SolcStructsMappings.sol` so that its
/// obligations do not grow with these state variables. Each function names the upstream file it
/// comes from (see `README.md` for the adaptation rules).
contract SolcStructsStorage {

    enum Small4 { A, B, C, D }
    enum Larger5 { A, B, C, D, E }
    enum EKey { A, B, C }
    struct EnumStr { Small4 a; Small4 b; Larger5 c; Larger5 d; }
    struct UintStr { uint8 a; uint16 b; uint248 c; }
    struct AccData { uint a; uint8 b; mapping(uint => uint) c; bool d; }
    struct MulS { uint a; }
    MulS mulY;
    struct MapHolder { mapping(uint => uint) m; }
    type UdA is uint;
    type UdB is uint;

    uint constant lottoConstTicketPrice = 555;
    uint lottoTicketPrice;
    uint overlapX;
    uint transient overlapT;
    uint overlapStorage;
    mapping(uint => uint) overlapM;
    mapping(address => bool) ballotCanVote;
    mapping(address => uint) ballotVoteCount;
    mapping(address => bool) ballotVoted;
    EnumStr enumData;
    UintStr uintData;
    uint accessorData;
    uint smokeValue1;
    uint smokeValue2;
    mapping(uint => AccData) accessorMap;
    MulS mulX;
    mapping(uint => mapping(uint => uint)[]) mappingArrays;
    mapping(uint => uint) ctorParamMap;
    mapping(uint => MapHolder) holderMap;
    mapping(uint => uint) udUintMap;
    mapping(UdA => UdB) udAbMap;
    mapping(EKey => uint8) enumTable;
    uint transient transientX;
    uint128 transient transientA;
    uint64 transient transientB;
    uint64 transient transientC;
    uint256 transient transientD;
    uint transient tupleX;
    uint tupleY;
    uint transient tupleW;
    uint tupleZ;

    struct RcNode { RcNode[] children; uint balance; }
    struct RcNodeLast { uint balance; RcNodeLast[] children; }
    struct RcNodeMid { uint low; RcNodeMid[] children; uint high; }
    struct RcWrapper { RcNode node; uint tag; }
    struct RcWrapOnly { RcNode node; }
    struct RcPairA { RcPairB[] children; uint v; }
    struct RcPairB { RcPairA[2] pair; uint w; }
    struct RcPairNode { RcPairNode[2][] pairs; uint v; }
    struct RcFixA { RcFixB[3] children; uint balance; }
    struct RcFixB { RcFixA[] inner; }
    struct RcMutA { RcMutB[] children; uint balance; }
    struct RcMutB { RcMutA inner; }
    struct RcMulti { uint balance; RcMulti[] children; RcMulti[] secondChildren; }
    struct RcScalar { uint head; RcScalar[] a; uint mid; RcScalar[] b; }
    struct RcVals { RcVals[] children; uint[] values; }
    struct RcFixed { RcFixed[] children; uint[3] fixedArr; uint balance; }
    struct RcVNode { RcVNode[] children; uint v; }
    struct RcLeaf { RcLeaf[] ll; uint v; }
    struct RcOther { RcLeaf[] l; }
    struct RcThrough { RcThrough[] children; RcOther o; }
    struct RcUnrelated { RcUnrelated[] children; uint v; }
    struct RcWithUnrelated { RcWithUnrelated[] children; RcUnrelated[] others; uint v; }

    RcNode rcRoot;
    RcNode rcRoot2;
    RcNode[] rcRoots;
    uint rcOther;
    RcNodeLast rcRootLast;
    RcNodeMid rcRootMid;
    RcWrapper rcWrapA;
    RcWrapper rcWrapB;
    RcWrapOnly rcWrapOnly;
    RcPairA[] rcPairNodes;
    RcPairNode[3] rcPairTriple;
    RcFixA rcFixRoot;
    RcMutA rcMutRoot;
    RcMulti rcMultiRoot;
    RcScalar rcScalarRoot;
    RcVals rcValsRoot;
    RcFixed rcFixedRoot;
    RcVNode[3] rcFixedNodes;
    RcVNode[] rcDynamicNodes;
    RcVNode[2] rcStaticA;
    RcVNode[2] rcStaticB;
    RcThrough rcThrough1;
    RcThrough rcThrough2;
    RcWithUnrelated rcUnrel1;
    RcWithUnrelated rcUnrel2;

    struct CxTree { uint data; CxTree[] children; }

    CxTree cxStorageTree;
    CxTree cxChildStorageTree;
    uint16 packX;
    uint16 packA;
    uint16 packB;

    /// solc: semanticTests/accessor/accessor_for_const_state_variable.sol
    function constantTicketPrice() public pure {
        uint p = lottoConstTicketPrice;
        assert(p == 555);
    }

    /// solc: semanticTests/accessor/accessor_for_state_variable.sol
    function initializedTicketPrice() public {
        lottoTicketPrice = 500;
        uint p = lottoTicketPrice;
        assert(p == 500);
    }

    function deleteOverlapX() internal {
        delete overlapX;
    }

    /// solc: semanticTests/storage/delete_overlapping_transient_after_inherited_storage_same_value_type.sol
    function transientDeleteAfterInheritedDelete() public {
        overlapX = 1;
        overlapT = 2;
        deleteOverlapX();
        delete overlapT;
        assert(overlapT == 0);
        assert(overlapX == 0);
    }

    /// solc: semanticTests/storage/delete_overlapping_transient_before_inherited_storage_same_value_type.sol
    function transientDeleteBeforeInheritedDelete() public {
        overlapX = 1;
        overlapT = 2;
        delete overlapT;
        assert(overlapT == 0);
        deleteOverlapX();
        assert(overlapX == 0);
    }

    /// solc: semanticTests/storage/delete_overlapping_transient_after_storage_delete_same_value_type.sol
    function transientDeleteAfterStorageDelete() public {
        overlapStorage = 0xeeeeeeeeee;
        assert(overlapStorage == 0xeeeeeeeeee);
        overlapT = 0xffffffff;
        delete overlapStorage;
        delete overlapT;
        assert(overlapT == 0);
        assert(overlapStorage == 0);
    }

    /// solc: semanticTests/storage/delete_overlapping_transient_before_storage_delete_same_value_type.sol
    function transientDeleteBeforeStorageDelete() public {
        overlapStorage = 0xeeeeeeeeee;
        assert(overlapStorage == 0xeeeeeeeeee);
        overlapT = 0xffffffff;
        delete overlapT;
        assert(overlapT == 0);
        delete overlapStorage;
        assert(overlapStorage == 0);
    }

    /// solc: semanticTests/storage/delete_overlapping_transient_after_storage_mapping_delete_same_value_type.sol
    function transientDeleteAfterMappingDelete() public {
        overlapM[0] = 1;
        overlapT = 2;
        delete overlapM[0];
        delete overlapT;
        assert(overlapT == 0);
        assert(overlapM[0] == 0);
    }

    /// solc: semanticTests/storage/delete_overlapping_transient_before_storage_mapping_delete_same_value_type.sol
    function transientDeleteBeforeMappingDelete() public {
        overlapM[0] = 1;
        overlapT = 2;
        delete overlapT;
        assert(overlapT == 0);
        delete overlapM[0];
        assert(overlapM[0] == 0);
    }

    function ballotGrant(address addr) internal {
        ballotCanVote[addr] = true;
    }

    function ballotVote(address voter, address target) internal returns (bool success) {
        if (!ballotCanVote[voter] || ballotVoted[voter]) return false;
        ballotVoted[voter] = true;
        ballotVoteCount[target] = ballotVoteCount[target] + 1;
        return true;
    }

    /// solc: semanticTests/storage/mapping_state.sol
    /// @custom:key box
    function ballotVoting() public {
        require(!ballotCanVote[address(0)] && !ballotCanVote[address(1)] && !ballotCanVote[address(2)]);
        require(!ballotVoted[address(0)] && !ballotVoted[address(2)]);
        require(ballotVoteCount[address(0)] == 0 && ballotVoteCount[address(1)] == 0 && ballotVoteCount[address(2)] == 0);
        bool ok = ballotVote(address(0), address(2));
        assert(!ok);
        assert(ballotVoteCount[address(0)] == 0 && ballotVoteCount[address(1)] == 0 && ballotVoteCount[address(2)] == 0);
        ballotGrant(address(0));
        ballotGrant(address(1));
        ok = ballotVote(address(0), address(2));
        assert(ok);
        assert(ballotVoteCount[address(0)] == 0 && ballotVoteCount[address(1)] == 0 && ballotVoteCount[address(2)] == 1);
        ok = ballotVote(address(0), address(1));
        assert(!ok);
        ok = ballotVote(address(2), address(1));
        assert(!ok);
        assert(ballotVoteCount[address(0)] == 0 && ballotVoteCount[address(1)] == 0 && ballotVoteCount[address(2)] == 1);
        ballotGrant(address(2));
        ok = ballotVote(address(2), address(1));
        assert(ok);
        assert(ballotVoteCount[address(0)] == 0 && ballotVoteCount[address(1)] == 1 && ballotVoteCount[address(2)] == 1);
    }

    /// solc: semanticTests/storage/packed_storage_structs_enum.sol
    function packedEnumStructFields() public {
        enumData.a = Small4.B;
        assert(enumData.a == Small4.B);
        enumData.b = Small4.C;
        assert(enumData.b == Small4.C);
        enumData.c = Larger5.D;
        assert(enumData.c == Larger5.D);
        assert(enumData.a == Small4.B);
        enumData.a = Small4.C;
        assert(enumData.a == Small4.C);
        assert(enumData.b == Small4.C);
        enumData.b = Small4.D;
        assert(enumData.b == Small4.D);
        assert(enumData.c == Larger5.D);
        enumData.c = Larger5.B;
        assert(enumData.c == Larger5.B);
    }

    /// solc: semanticTests/storage/packed_storage_structs_uint.sol
    function packedUintStructFields() public {
        uintData.a = 2;
        assert(uintData.a == 2);
        uintData.b = 0xabcd;
        assert(uintData.b == 0xabcd);
        uintData.c = 0x1234567890;
        assert(uintData.c == 0x1234567890);
        assert(uintData.a == 2);
        uintData.a = 8;
        assert(uintData.a == 8);
        assert(uintData.b == 0xabcd);
        uintData.b = 0xdcab;
        assert(uintData.b == 0xdcab);
        assert(uintData.c == 0x1234567890);
        uintData.c = 0x9876543210;
        assert(uintData.c == 0x9876543210);
    }

    /// solc: semanticTests/storage/simple_accessor.sol
    function constructorSetAccessor() public {
        accessorData = 8;
        uint d = accessorData;
        assert(d == 8);
    }

    function smokeGet(uint8 which) internal view returns (uint256 value) {
        if (which == 0) return smokeValue1;
        else return smokeValue2;
    }

    function smokeSet(uint8 which, uint256 value) internal {
        if (which == 0) smokeValue1 = value;
        else smokeValue2 = value;
    }

    /// solc: semanticTests/storage/state_smoke_test.sol
    /// @custom:key box
    function stateSmokeSequence() public {
        require(smokeValue1 == 0 && smokeValue2 == 0);
        assert(smokeGet(0) == 0);
        assert(smokeGet(1) == 0);
        smokeSet(0, 0x1234);
        smokeSet(1, 0x8765);
        assert(smokeGet(0) == 0x1234);
        assert(smokeGet(1) == 0x8765);
        smokeSet(0, 0x03);
        assert(smokeGet(0) == 0x03);
    }

    /// solc: semanticTests/storage/struct_accessor.sol
    function structInMappingAccessor() public {
        accessorMap[7].a = 1;
        accessorMap[7].b = 2;
        accessorMap[7].c[0] = 3;
        accessorMap[7].d = true;
        assert(accessorMap[7].a == 1);
        assert(accessorMap[7].b == 2);
        assert(accessorMap[7].d);
    }

    function mulS(MulS storage self, uint factor) internal returns (uint) {
        self.a *= factor;
        return self.a;
    }

    /// solc: semanticTests/structs/using_for_function_on_struct.sol
    function libraryFunctionOnStruct() public {
        mulX.a = 3;
        uint r = mulS(mulX, 7);
        assert(r == 0x15);
        assert(mulX.a == 0x15);
    }

    function initMappingArray(mapping(uint => uint)[] storage mParam) internal {
        mParam.push();
        mParam[0][1] = 2;
    }

    /// solc: semanticTests/types/array_mapping_abstract_constructor_param.sol
    /// @custom:key box
    function mappingArrayConstructorParam() public {
        require(mappingArrays[0].length == 0 && mappingArrays[1].length == 0);
        initMappingArray(mappingArrays[1]);
        assert(mappingArrays[0].length == 0);
        assert(mappingArrays[1].length == 1);
        assert(mappingArrays[1][0][1] == 2);
    }

    /// solc: semanticTests/types/assign_calldata_value_type.sol
    /// @custom:key box
    function assignValueParameter(uint xp) public pure {
        require(xp == 23);
        uint b = xp;
        xp = 42;
        assert(xp == 42);
        assert(b == 23);
    }

    function setUdAb(mapping(UdA => UdB) storage mParam, UdB v) internal {
        mParam[UdA.wrap(uint(2))] = v;
    }

    function setUdUint(mapping(uint => uint) storage mParam, uint v) internal {
        mParam[uint(3)] = v;
    }

    /// solc: semanticTests/types/mapping/user_defined_types_mapping_storage.sol
    function userDefinedTypesMappingStorage() public {
        setUdAb(udAbMap, UdB.wrap(3));
        assert(UdB.unwrap(udAbMap[UdA.wrap(uint(2))]) == 3);
        setUdUint(udUintMap, 4);
        assert(udUintMap[3] == 4);
    }

    function setMappingParam(mapping(uint => uint) storage mParam) internal {
        mParam[5] = 20;
    }

    /// solc: semanticTests/types/mapping_abstract_constructor_param.sol
    /// @custom:key box
    function mappingConstructorParam() public {
        require(ctorParamMap[1] == 0);
        setMappingParam(ctorParamMap);
        assert(ctorParamMap[1] == 0);
        assert(ctorParamMap[5] == 20);
    }

    function enumTableGet(EKey k) internal view returns (uint8) {
        return enumTable[k];
    }

    function enumTableSet(EKey k, uint8 v) internal {
        enumTable[k] = v;
    }

    /// solc: semanticTests/types/mapping_enum_key_library_v2.sol
    /// @custom:key box
    function enumKeyMappingThroughLibrary() public {
        require(enumTable[EKey.A] == 0 && enumTable[EKey.B] == 0);
        assert(enumTableGet(EKey.A) == 0);
        assert(enumTableGet(EKey.B) == 0);
        enumTableSet(EKey.B, 0xa1);
        assert(enumTableGet(EKey.A) == 0);
        assert(enumTableGet(EKey.B) == 0xa1);
        enumTableSet(EKey.A, 0xef);
        assert(enumTableGet(EKey.A) == 0xef);
        assert(enumTableGet(EKey.B) == 0xa1);
        enumTableSet(EKey.B, 0x05);
        assert(enumTableGet(EKey.A) == 0xef);
        assert(enumTableGet(EKey.B) == 0x05);
    }

    function setHolder(MapHolder storage s) internal {
        s.m[5] = 16;
    }

    /// solc: semanticTests/types/struct_mapping_abstract_constructor_param.sol
    /// @custom:key box
    function structMappingConstructorParam() public {
        require(holderMap[0].m[0] == 0 && holderMap[1].m[0] == 0);
        setHolder(holderMap[1]);
        assert(holderMap[0].m[0] == 0);
        assert(holderMap[1].m[5] == 0x10);
        assert(holderMap[1].m[0] == 0);
    }

    /// solc: semanticTests/variables/delete_transient_state_variable.sol
    function deleteTransientVariable() public {
        transientX = 10;
        delete transientX;
        uint r = transientX;
        assert(r == 0);
    }

    /// solc: semanticTests/variables/transient_state_variable_slots_and_offsets.sol
    function transientSlotsAndOffsets() public {
        transientA = 1;
        transientB = 2;
        transientC = 3;
        transientD = 4;
        assert(transientA == 1);
        assert(transientB == 2);
        assert(transientC == 3);
        assert(transientD == 4);
    }

    /// solc: semanticTests/variables/transient_state_variable_tuple_assignment.sol
    function transientTupleAssignment() public {
        tupleX = 1;
        tupleY = 2;
        tupleW = 3;
        tupleZ = 4;
        (tupleX, tupleY, tupleW) = (tupleY, tupleW, tupleZ);
        assert(tupleX == 2);
        assert(tupleY == 3);
        assert(tupleW == 4);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_between_disjoint_roots.sol
    /// @custom:key box
    function recursiveCopyBetweenDisjointRoots() public {
        require(rcRoot2.children.length == 0);
        rcRoot2.children.push();
        require(rcRoot2.children[0].children.length == 0);
        rcRoot2.children[0].balance = 1;
        uint sourceBalance = rcRoot2.children[0].balance;
        rcRoot = rcRoot2.children[0];
        assert(sourceBalance == 1);
        assert(rcRoot.balance == 1);
        assert(rcRoot.children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_in_non_recursive_wrapper.sol
    /// @custom:key box
    function recursiveCopyInNonRecursiveWrapper() public {
        require(rcWrapB.node.children.length == 0);
        rcWrapB.node.children.push();
        rcWrapB.node.children[0].balance = 7;
        rcWrapB.node.balance = 5;
        rcWrapB.tag = 99;
        rcWrapA = rcWrapB;
        assert(rcWrapA.node.balance == 5);
        assert(rcWrapA.node.children[0].balance == 7);
        assert(rcWrapA.node.children.length == 1);
        assert(rcWrapA.tag == 99);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_memory_source_contains_target.sol
    function recursiveMemorySourceContainsTarget() public pure {
        RcNode memory root;
        root.balance = 42;
        root.children = new RcNode[](2);
        root.children[0].balance = 99;
        root.children[1].balance = 7;
        root.children[0] = root;
        assert(root.balance == 42);
        assert(root.children.length == 2);
        assert(root.children[0].balance == 42);
        assert(root.children[0].children.length == 2);
        assert(root.children[0].children[1].balance == 7);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_memory_to_memory.sol
    function recursiveMemoryToMemory() public pure {
        RcNode memory root;
        root.balance = 11;
        root.children = new RcNode[](1);
        root.children[0].balance = 22;
        root = root.children[0];
        assert(root.balance == 22);
        assert(root.children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_mutual_recursion_static_pair.sol
    /// @custom:key box
    function recursiveCopyStaticPairToArray() public {
        require(rcPairNodes.length == 0);
        rcPairNodes.push();
        require(rcPairNodes[0].children.length == 0);
        rcPairNodes[0].children.push();
        rcPairNodes[0].children[0].pair[0].v = 2;
        rcPairNodes[0].children[0].pair[1].v = 3;
        rcPairNodes = rcPairNodes[0].children[0].pair;
        assert(rcPairNodes.length == 2);
        assert(rcPairNodes[0].v == 2);
        assert(rcPairNodes[1].v == 3);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_partial_assignment.sol
    /// @custom:key box
    function recursiveCopyPairIntoTriple() public {
        require(rcPairTriple[0].pairs.length == 0);
        rcPairTriple[0].pairs.push();
        require(rcPairTriple[0].pairs[0][1].v == 0);
        rcPairTriple[0].pairs[0][0].v = 1;
        rcPairTriple[1].v = 7;
        rcPairTriple[2].v = 9;
        rcPairTriple = rcPairTriple[0].pairs[0];
        assert(rcPairTriple[0].v == 1);
        assert(rcPairTriple[1].v == 0);
        assert(rcPairTriple[2].v == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_push_self_element.sol
    /// @custom:key box
    function recursiveCopyPushSelfElement() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        require(rcRoot.children[0].children.length == 0);
        rcRoot.children[0].balance = 5;
        rcRoot.children.push(rcRoot.children[0]);
        assert(rcRoot.children.length == 2);
        assert(rcRoot.children[0].balance == 5);
        assert(rcRoot.children[1].balance == 5);
        assert(rcRoot.children[0].children.length == 0);
        assert(rcRoot.children[1].children.length == 0);
    }

    function growVals() internal returns (RcVals storage) {
        rcValsRoot.children.push();
        require(rcValsRoot.children[0].values.length == 0);
        rcValsRoot.children[0].values.push(111);
        rcValsRoot.children[0].values.push(222);
        return rcValsRoot.children[0];
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_initializer.sol
    /// @custom:key box
    function recursiveCopyFromInitializer() public {
        require(rcValsRoot.children.length == 0);
        rcValsRoot = growVals();
        assert(rcValsRoot.values.length == 2);
        assert(rcValsRoot.values[0] == 111);
        assert(rcValsRoot.values[1] == 222);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_element.sol
    /// @custom:key box
    function recursiveCopyChildIntoArrayElement() public {
        require(rcRoots.length == 0);
        rcRoots.push();
        require(rcRoots[0].children.length == 0);
        rcRoots[0].children.push();
        require(rcRoots[0].children[0].children.length == 0);
        rcRoots[0].children[0].balance = 42;
        uint sourceBalance = rcRoots[0].children[0].balance;
        rcRoots[0] = rcRoots[0].children[0];
        assert(sourceBalance == 42);
        assert(rcRoots[0].balance == 42);
        assert(rcRoots[0].children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_first.sol
    /// @custom:key box
    function recursiveCopyChildIntoRoot() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        require(rcRoot.children[0].children.length == 0);
        rcRoot.children[0].balance = 1;
        uint sourceBalance = rcRoot.children[0].balance;
        rcRoot = rcRoot.children[0];
        assert(sourceBalance == 1);
        assert(rcRoot.balance == 1);
        assert(rcRoot.children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_last_deep.sol
    /// @custom:key box
    function recursiveCopyGrandchildIntoRootMemberLast() public {
        require(rcRootLast.children.length == 0);
        rcRootLast.children.push();
        rcRootLast.children[0].balance = 111;
        require(rcRootLast.children[0].children.length == 0);
        rcRootLast.children[0].children.push();
        rcRootLast.children[0].children[0].balance = 222;
        require(rcRootLast.children[0].children[0].children.length == 0);
        rcRootLast.children[0].children[0].children.push();
        rcRootLast.children[0].children[0].children.push();
        rcRootLast.children[0].children[0].children.push();
        rcRootLast.children[0].children[0].children[0].balance = 1;
        rcRootLast.children[0].children[0].children[1].balance = 2;
        rcRootLast.children[0].children[0].children[2].balance = 3;
        rcRootLast = rcRootLast.children[0].children[0];
        assert(rcRootLast.balance == 222);
        assert(rcRootLast.children.length == 3);
        assert(rcRootLast.children[0].balance == 1);
        assert(rcRootLast.children[1].balance == 2);
        assert(rcRootLast.children[2].balance == 3);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_last_wide.sol
    /// @custom:key box
    function recursiveCopyWideChildIntoRootMemberLast() public {
        require(rcRootLast.children.length == 0);
        rcRootLast.children.push();
        rcRootLast.children[0].balance = 7;
        require(rcRootLast.children[0].children.length == 0);
        rcRootLast.children[0].children.push();
        rcRootLast.children[0].children.push();
        rcRootLast.children[0].children.push();
        rcRootLast.children[0].children[0].balance = 8;
        rcRootLast.children[0].children[1].balance = 9;
        rcRootLast.children[0].children[2].balance = 10;
        require(rcRootLast.children[0].children[0].children.length == 0);
        rcRootLast.children[0].children[0].children.push();
        rcRootLast.children[0].children[0].children.push();
        rcRootLast.children[0].children[0].children.push();
        rcRootLast.children[0].children[0].children[0].balance = 11;
        rcRootLast.children[0].children[0].children[1].balance = 12;
        rcRootLast.children[0].children[0].children[2].balance = 13;
        rcRootLast = rcRootLast.children[0];
        assert(rcRootLast.balance == 7);
        assert(rcRootLast.children.length == 3);
        assert(rcRootLast.children[0].balance == 8);
        assert(rcRootLast.children[1].balance == 9);
        assert(rcRootLast.children[2].balance == 10);
        assert(rcRootLast.children[0].children[0].balance == 11);
        assert(rcRootLast.children[0].children[1].balance == 12);
        assert(rcRootLast.children[0].children[2].balance == 13);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_member_middle.sol
    /// @custom:key box
    function recursiveCopyChildIntoRootMemberMiddle() public {
        require(rcRootMid.children.length == 0);
        rcRootMid.children.push();
        rcRootMid.children[0].low = 1;
        rcRootMid.children[0].high = 2;
        require(rcRootMid.children[0].children.length == 0);
        rcRootMid.children[0].children.push();
        rcRootMid.children[0].children.push();
        rcRootMid.children[0].children[0].low = 3;
        rcRootMid.children[0].children[0].high = 4;
        rcRootMid.children[0].children[1].low = 5;
        rcRootMid.children[0].children[1].high = 6;
        rcRootMid = rcRootMid.children[0];
        assert(rcRootMid.low == 1);
        assert(rcRootMid.high == 2);
        assert(rcRootMid.children.length == 2);
        assert(rcRootMid.children[0].low == 3);
        assert(rcRootMid.children[0].high == 4);
        assert(rcRootMid.children[1].low == 5);
        assert(rcRootMid.children[1].high == 6);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_to_array.sol
    /// @custom:key box
    function recursiveCopyChildArrayIntoRootArray() public {
        require(rcRoots.length == 0);
        rcRoots.push();
        rcRoots.push();
        rcRoots.push();
        require(rcRoots[2].children.length == 0);
        rcRoots[2].children.push();
        rcRoots[2].children.push();
        rcRoots[2].children[0].balance = 11;
        require(rcRoots[2].children[0].children.length == 0);
        rcRoots[2].children[0].children.push();
        rcRoots[2].children[1].balance = 22;
        require(rcRoots[2].children[1].children.length == 0);
        rcRoots[2].children[1].children.push();
        rcRoots[2].children[1].children.push();
        rcRoots = rcRoots[2].children;
        assert(rcRoots.length == 2);
        assert(rcRoots[0].balance == 11);
        assert(rcRoots[1].balance == 22);
        assert(rcRoots[0].children.length == 1);
        assert(rcRoots[1].children.length == 2);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_array_to_array_deep.sol
    /// @custom:key box
    function recursiveCopyGrandchildArrayIntoRootArray() public {
        require(rcRoots.length == 0);
        rcRoots.push();
        require(rcRoots[0].children.length == 0);
        rcRoots[0].children.push();
        require(rcRoots[0].children[0].children.length == 0);
        rcRoots[0].children[0].children.push();
        rcRoots[0].children[0].children.push();
        rcRoots[0].children[0].children[0].balance = 11;
        rcRoots[0].children[0].children[1].balance = 22;
        rcRoots = rcRoots[0].children[0].children;
        assert(rcRoots.length == 2);
        assert(rcRoots[0].balance == 11);
        assert(rcRoots[1].balance == 22);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_cycle_through_fixed_array.sol
    /// @custom:key box
    function recursiveCopyThroughFixedArrayIntoRoot() public {
        rcFixRoot.balance = 1;
        require(rcFixRoot.children[0].inner.length == 0);
        rcFixRoot.children[0].inner.push();
        rcFixRoot.children[0].inner[0].balance = 42;
        require(rcFixRoot.children[0].inner[0].children[0].inner.length == 0);
        rcFixRoot.children[0].inner[0].children[0].inner.push();
        rcFixRoot.children[0].inner[0].children[0].inner.push();
        rcFixRoot.children[0].inner[0].children[0].inner[0].balance = 8;
        rcFixRoot.children[0].inner[0].children[0].inner[1].balance = 9;
        rcFixRoot = rcFixRoot.children[0].inner[0];
        assert(rcFixRoot.balance == 42);
        assert(rcFixRoot.children[0].inner.length == 2);
        assert(rcFixRoot.children[0].inner[0].balance == 8);
        assert(rcFixRoot.children[0].inner[1].balance == 9);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_deep.sol
    /// @custom:key box
    function recursiveCopyGrandchildIntoRoot() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        require(rcRoot.children[0].children.length == 0);
        rcRoot.children[0].children.push();
        require(rcRoot.children[0].children[0].children.length == 0);
        rcRoot.children[0].children[0].balance = 1;
        uint sourceBalance = rcRoot.children[0].children[0].balance;
        rcRoot = rcRoot.children[0].children[0];
        assert(sourceBalance == 1);
        assert(rcRoot.balance == 1);
        assert(rcRoot.children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_in_non_recursive_wrapper.sol
    /// @custom:key box
    function recursiveCopyChildIntoWrapperNode() public {
        rcWrapOnly.node.balance = 5;
        require(rcWrapOnly.node.children.length == 0);
        rcWrapOnly.node.children.push();
        rcWrapOnly.node.children[0].balance = 11;
        require(rcWrapOnly.node.children[0].children.length == 0);
        rcWrapOnly.node.children[0].children.push();
        rcWrapOnly.node.children[0].children[0].balance = 22;
        uint sourceBalance = rcWrapOnly.node.children[0].balance;
        rcWrapOnly.node = rcWrapOnly.node.children[0];
        assert(sourceBalance == 11);
        assert(rcWrapOnly.node.balance == 11);
        assert(rcWrapOnly.node.children.length == 1);
        assert(rcWrapOnly.node.children[0].balance == 22);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_in_tuple.sol
    /// @custom:key box
    function recursiveCopyChildIntoRootInTuple() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        rcRoot.children[0].balance = 11;
        require(rcRoot.children[0].children.length == 0);
        rcRoot.children[0].children.push();
        rcRoot.children[0].children.push();
        rcRoot.children[0].children[0].balance = 22;
        (rcRoot, rcOther) = (rcRoot.children[0], 1);
        assert(rcRoot.balance == 11);
        assert(rcRoot.children.length == 2);
        assert(rcRoot.children[0].balance == 22);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_multi_array.sol
    /// @custom:key box
    function recursiveCopyChildWithTwoArraysIntoRoot() public {
        require(rcMultiRoot.children.length == 0);
        rcMultiRoot.children.push();
        require(rcMultiRoot.children[0].children.length == 0 && rcMultiRoot.children[0].secondChildren.length == 0);
        rcMultiRoot.children[0].balance = 42;
        rcMultiRoot.children[0].secondChildren.push();
        rcMultiRoot.children[0].secondChildren[0].balance = 99;
        rcMultiRoot = rcMultiRoot.children[0];
        assert(rcMultiRoot.balance == 42);
        assert(rcMultiRoot.children.length == 0);
        assert(rcMultiRoot.secondChildren.length == 1);
        assert(rcMultiRoot.secondChildren[0].balance == 99);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_mutual_recursion.sol
    /// @custom:key box
    function recursiveCopyMutualChildIntoRoot() public {
        rcMutRoot.balance = 1;
        require(rcMutRoot.children.length == 0);
        rcMutRoot.children.push();
        rcMutRoot.children.push();
        rcMutRoot.children.push();
        require(rcMutRoot.children[0].inner.children.length == 0);
        rcMutRoot.children[0].inner.balance = 42;
        rcMutRoot.children[0].inner.children.push();
        rcMutRoot.children[0].inner.children.push();
        rcMutRoot.children[0].inner.children[0].inner.balance = 8;
        rcMutRoot.children[0].inner.children[1].inner.balance = 9;
        rcMutRoot = rcMutRoot.children[0].inner;
        assert(rcMutRoot.balance == 42);
        assert(rcMutRoot.children.length == 2);
        assert(rcMutRoot.children[0].inner.balance == 8);
        assert(rcMutRoot.children[1].inner.balance == 9);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_nested.sol
    /// @custom:key box
    function recursiveCopyGrandchildIntoChild() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        require(rcRoot.children[0].children.length == 0);
        rcRoot.children[0].children.push();
        require(rcRoot.children[0].children[0].children.length == 0);
        rcRoot.children[0].balance = 11;
        rcRoot.children[0].children[0].balance = 22;
        uint sourceBalance = rcRoot.children[0].children[0].balance;
        rcRoot.children[0] = rcRoot.children[0].children[0];
        assert(sourceBalance == 22);
        assert(rcRoot.children[0].balance == 22);
        assert(rcRoot.children[0].children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_nonempty_source_array.sol
    /// @custom:key box
    function recursiveCopyChildWithChildrenIntoRoot() public {
        rcRoot.balance = 1;
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        rcRoot.children.push();
        rcRoot.children[0].balance = 42;
        rcRoot.children[1].balance = 99;
        require(rcRoot.children[0].children.length == 0);
        rcRoot.children[0].children.push();
        rcRoot.children[0].children[0].balance = 111;
        rcRoot.children[0].children.push();
        rcRoot.children[0].children[1].balance = 222;
        require(rcRoot.children[0].children[0].children.length == 0);
        rcRoot.children[0].children[0].children.push();
        rcRoot.children[0].children[0].children[0].balance = 1111;
        rcRoot = rcRoot.children[0];
        assert(rcRoot.balance == 42);
        assert(rcRoot.children.length == 2);
        assert(rcRoot.children[0].balance == 111);
        assert(rcRoot.children[1].balance == 222);
        assert(rcRoot.children[0].children[0].balance == 1111);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_scalar_between_arrays.sol
    /// @custom:key box
    function recursiveCopyChildScalarBetweenArrays() public {
        require(rcScalarRoot.a.length == 0);
        rcScalarRoot.a.push();
        rcScalarRoot.a[0].head = 111;
        rcScalarRoot.a[0].mid = 222;
        require(rcScalarRoot.a[0].a.length == 0);
        rcScalarRoot.a[0].a.push();
        rcScalarRoot.a[0].a[0].head = 333;
        rcScalarRoot = rcScalarRoot.a[0];
        assert(rcScalarRoot.head == 111);
        assert(rcScalarRoot.mid == 222);
        assert(rcScalarRoot.a.length == 1);
        assert(rcScalarRoot.a[0].head == 333);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_third_child.sol
    /// @custom:key box
    function recursiveCopyThirdChildIntoRoot() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        rcRoot.children.push();
        rcRoot.children.push();
        rcRoot.children[0].balance = 10;
        rcRoot.children[1].balance = 20;
        rcRoot.children[2].balance = 30;
        require(rcRoot.children[2].children.length == 0);
        rcRoot.children[2].children.push();
        rcRoot.children[2].children[0].balance = 300;
        rcRoot.children[2].children.push();
        rcRoot.children[2].children[1].balance = 301;
        rcRoot = rcRoot.children[2];
        assert(rcRoot.balance == 30);
        assert(rcRoot.children.length == 2);
        assert(rcRoot.children[0].balance == 300);
        assert(rcRoot.children[1].balance == 301);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_via_storage_pointer.sol
    /// @custom:key box
    function recursiveCopyChildViaPointerIntoRoot() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        require(rcRoot.children[0].children.length == 0);
        rcRoot.children[0].balance = 42;
        RcNode storage firstChild = rcRoot.children[0];
        uint sourceBalance = firstChild.balance;
        rcRoot = firstChild;
        assert(sourceBalance == 42);
        assert(rcRoot.balance == 42);
        assert(rcRoot.children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_with_dynamic_array_member.sol
    /// @custom:key box
    function recursiveCopyChildWithValuesIntoRoot() public {
        require(rcValsRoot.children.length == 0);
        rcValsRoot.children.push();
        require(rcValsRoot.children[0].values.length == 0);
        rcValsRoot.children[0].values.push(111);
        rcValsRoot.children[0].values.push(222);
        rcValsRoot = rcValsRoot.children[0];
        assert(rcValsRoot.values.length == 2);
        assert(rcValsRoot.values[0] == 111);
        assert(rcValsRoot.values[1] == 222);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_with_fixed_array_member.sol
    /// @custom:key box
    function recursiveCopyChildWithFixedArrayIntoRoot() public {
        require(rcFixedRoot.children.length == 0);
        rcFixedRoot.children.push();
        require(rcFixedRoot.children[0].children.length == 0);
        rcFixedRoot.children[0].fixedArr[0] = 1;
        rcFixedRoot.children[0].fixedArr[1] = 2;
        rcFixedRoot.children[0].fixedArr[2] = 3;
        rcFixedRoot.children[0].balance = 42;
        rcFixedRoot = rcFixedRoot.children[0];
        assert(rcFixedRoot.fixedArr[0] == 1);
        assert(rcFixedRoot.fixedArr[1] == 2);
        assert(rcFixedRoot.fixedArr[2] == 3);
        assert(rcFixedRoot.balance == 42);
        assert(rcFixedRoot.children.length == 0);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_self_copy.sol
    /// @custom:key box
    function recursiveSelfCopy() public {
        require(rcRoot.children.length == 0);
        rcRoot.children.push();
        rcRoot.children[0].balance = 99;
        rcRoot.balance = 42;
        rcRoot = rcRoot;
        assert(rcRoot.balance == 42);
        assert(rcRoot.children.length == 1);
        assert(rcRoot.children[0].balance == 99);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_static_to_dynamic_array.sol
    /// @custom:key box
    function recursiveStaticToDynamicArray() public {
        rcFixedNodes[0].v = 1;
        require(rcFixedNodes[1].children.length == 0);
        rcFixedNodes[1].children.push();
        rcFixedNodes[1].children[0].v = 7;
        rcFixedNodes[2].v = 3;
        rcDynamicNodes = rcFixedNodes;
        assert(rcDynamicNodes.length == 3);
        assert(rcDynamicNodes[0].v == 1);
        assert(rcDynamicNodes[2].v == 3);
        assert(rcDynamicNodes[1].children[0].v == 7);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_static_to_static_array.sol
    /// @custom:key box
    function recursiveStaticToStaticArray() public {
        rcStaticB[0].v = 1;
        require(rcStaticB[1].children.length == 0);
        rcStaticB[1].children.push();
        rcStaticB[1].children[0].v = 7;
        rcStaticA = rcStaticB;
        assert(rcStaticA[0].v == 1);
        assert(rcStaticA[1].children.length == 1);
        assert(rcStaticA[1].children[0].v == 7);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_through_noncyclic_member.sol
    /// @custom:key box
    function recursiveCopyThroughNoncyclicMember() public {
        require(rcThrough2.children.length == 0 && rcThrough2.o.l.length == 0);
        rcThrough2.children.push();
        rcThrough2.o.l.push();
        require(rcThrough2.o.l[0].ll.length == 0);
        rcThrough2.o.l[0].v = 7;
        rcThrough2.o.l[0].ll.push();
        rcThrough2.o.l[0].ll[0].v = 11;
        rcThrough1 = rcThrough2;
        assert(rcThrough1.o.l[0].v == 7);
        assert(rcThrough1.o.l[0].ll[0].v == 11);
        assert(rcThrough1.o.l[0].ll.length == 1);
        assert(rcThrough1.children.length == 1);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_with_unrelated_recursive_member.sol
    /// @custom:key box
    function recursiveCopyWithUnrelatedRecursiveMember() public {
        require(rcUnrel2.children.length == 0 && rcUnrel2.others.length == 0);
        rcUnrel2.children.push();
        rcUnrel2.children[0].v = 3;
        rcUnrel2.others.push();
        require(rcUnrel2.others[0].children.length == 0);
        rcUnrel2.others[0].v = 7;
        rcUnrel2.others[0].children.push();
        rcUnrel2.others[0].children[0].v = 11;
        rcUnrel2.v = 1;
        rcUnrel1 = rcUnrel2;
        assert(rcUnrel1.v == 1);
        assert(rcUnrel1.children[0].v == 3);
        assert(rcUnrel1.others[0].v == 7);
        assert(rcUnrel1.others[0].children[0].v == 11);
    }

    /// solc: semanticTests/storage/packed_storage_overflow.sol
    /// @custom:key box
    function packedStorageOverflow() public {
        require(packB == 0);
        packX = 0x1234;
        packA = 0xffff;
        unchecked { packA++; }
        uint256 c = packB;
        delete packB;
        unchecked { packA -= 2; }
        assert(packX == 0x1234);
        assert(packB == 0);
        assert(c == 0);
        assert(packA == 0xfffe);
    }

    function countCxData(CxTree memory tree) internal returns (uint c) {
        c = 1;
        for (uint i = 0; i < tree.children.length; i++) {
            c += countCxData(tree.children[i]);
        }
    }

    function copyFromCxTree(CxTree memory tree, uint[] memory out, uint offset) internal returns (uint) {
        out[offset++] = tree.data;
        for (uint i = 0; i < tree.children.length; i++) {
            offset = copyFromCxTree(tree.children[i], out, offset);
        }
        return offset;
    }

    /// solc: semanticTests/structs/conversion/recursive_storage_memory_complex.sol
    /// @custom:key box
    function recursiveStorageToMemoryComplex() public {
        require(cxStorageTree.children.length == 0 && cxChildStorageTree.children.length == 0 && cxChildStorageTree.data == 0);
        cxStorageTree.data = 0x42;
        for (uint i = 0; i < 2; i++)
            cxStorageTree.children.push(cxChildStorageTree);
        cxStorageTree.children[0].data = 0x4200;
        cxStorageTree.children[1].data = 0x4201;
        for (uint i = 0; i < 3; i++)
            cxStorageTree.children[0].children.push(cxChildStorageTree);
        for (uint i = 0; i < 3; i++)
            cxStorageTree.children[0].children[i].data = 0x420000 + i;
        for (uint i = 0; i < 4; i++)
            cxStorageTree.children[1].children.push(cxChildStorageTree);
        for (uint i = 0; i < 4; i++)
            cxStorageTree.children[1].children[i].data = 0x420100 + i;
        CxTree memory memoryTree;
        memoryTree = cxStorageTree;
        uint length = countCxData(memoryTree);
        uint[] memory result = new uint[](length);
        copyFromCxTree(memoryTree, result, 0);
        assert(length == 10);
        assert(result[0] == 0x42);
        assert(result[1] == 0x4200);
        assert(result[2] == 0x420000);
        assert(result[4] == 0x420002);
        assert(result[5] == 0x4201);
        assert(result[9] == 0x420103);
    }

    function mulSFaithful(MulS storage self, uint factor) internal returns (uint) {
        return self.a *= factor;
    }

    /// solc: semanticTests/structs/using_for_function_on_struct.sol
    function libraryFunctionOnStructFaithful() public {
        mulY.a = 3;
        uint r = mulSFaithful(mulY, 7);
        assert(r == 0x15);
        assert(mulY.a == 0x15);
    }
}
