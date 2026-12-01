// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

/// Ports of solc's `structs/copy_recursive_struct_overlap_*` tests: a copy whose target lies
/// inside its source fails. Each is a box function ending in `assert(false)` after the copy; on
/// the legacy EVM run the copy recurses until the stack overflows.
contract SolcStructsRecursiveCopy {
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

    function sneakyPush(RcNode[] storage array, RcNode storage node) internal {
        array.push(node);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_push_self_parent.sol
    /// @custom:key box
    function recursiveCopyPushSelfParentReverts() public {
        rcRoot.children.push();
        rcRoot.children[0].balance = 11;
        sneakyPush(rcRoot.children, rcRoot);
        assert(false);
    }

    function sneakyAssignChildren(RcNode[] storage source) internal {
        rcRoots[0].children = source;
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_array_to_array_via_storage_pointer.sol
    /// @custom:key box
    function recursiveCopyArrayIntoOwnElementReverts() public {
        rcRoots.push();
        rcRoots[0].balance = 11;
        sneakyAssignChildren(rcRoots);
        assert(false);
    }

    function rcZero() internal pure returns (uint) {
        return 0;
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_cycle_through_fixed_array.sol
    /// @custom:key box
    function recursiveCopyCycleThroughFixedArrayReverts() public {
        rcFixRoot.children[0].inner.push();
        rcFixRoot.children[0].inner[0].children[0].inner.push();
        rcFixRoot.children[0].inner[rcZero()].children[0].inner[rcZero()] = rcFixRoot.children[0].inner[rcZero()];
        assert(false);
    }

    function sneakyAssignDeep(RcNode storage source) internal {
        rcRoot.children[0].children[0] = source;
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_deep.sol
    /// @custom:key box
    function recursiveCopyIntoGrandchildReverts() public {
        rcRoot.children.push();
        rcRoot.children[0].children.push();
        rcRoot.children[0].children[0].balance = 11;
        sneakyAssignDeep(rcRoot);
        assert(false);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_in_tuple.sol
    /// @custom:key box
    function recursiveCopyIntoChildInTupleReverts() public {
        rcRoot.children.push();
        rcRoot.children[0].balance = 11;
        rcRoot.children[0].children.push();
        rcRoot.children[0].children[0].balance = 22;
        (rcRoot.children[rcZero()].children[rcZero()], rcOther) = (rcRoot.children[rcZero()], 1);
        assert(false);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_mutual_recursion.sol
    /// @custom:key box
    function recursiveCopyMutualIntoOwnChildReverts() public {
        rcMutRoot.children.push();
        rcMutRoot.children[0].inner.children.push();
        rcMutRoot.children[rcZero()].inner.children[rcZero()].inner = rcMutRoot.children[rcZero()].inner;
        assert(false);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_arithmetic_index.sol
    /// @custom:key box
    function recursiveCopyArithmeticIndexReverts() public {
        rcRoot.children.push();
        rcRoot.children.push();
        rcRoot.children[1].children.push();
        rcRoot.children[1].children.push();
        rcRoot.children[rcZero() + 1].children[rcZero() + 1] = rcRoot.children[rcZero() + 1];
        assert(false);
    }

    function rcFlag() internal pure returns (bool) {
        return true;
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_conditional_index.sol
    /// @custom:key box
    function recursiveCopyConditionalIndexReverts() public {
        rcRoot.children.push();
        rcRoot.children.push();
        rcRoot.children[1].children.push();
        rcRoot.children[1].children.push();
        rcRoot.children[rcFlag() ? 1 : 0].children[rcFlag() ? 1 : 0] = rcRoot.children[rcFlag() ? 1 : 0];
        assert(false);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_function_call_index.sol
    /// @custom:key box
    function recursiveCopyFunctionCallIndexReverts() public {
        rcRoot.children.push();
        rcRoot.children[0].balance = 11;
        rcRoot.children[0].children.push();
        rcRoot.children[0].children[0].balance = 22;
        rcRoot.children[rcZero()].children[rcZero()] = rcRoot.children[rcZero()];
        assert(false);
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_literal_index_mismatch.sol
    /// @custom:key box
    function recursiveCopyLiteralIndexReverts() public {
        rcRoots.push();
        rcRoots[0].children.push();
        rcRoots[0].children[0] = rcRoots[0x0];
        assert(false);
    }

    function sneakyAssignChild(RcNode storage source) internal {
        rcRoot.children[0] = source;
    }

    /// solc: semanticTests/structs/copy_recursive_struct_overlap_source_contains_target_via_storage_pointer.sol
    /// @custom:key box
    function recursiveCopyIntoChildViaPointerReverts() public {
        rcRoot.children.push();
        rcRoot.children[0].balance = 11;
        sneakyAssignChild(rcRoot);
        assert(false);
    }

}
