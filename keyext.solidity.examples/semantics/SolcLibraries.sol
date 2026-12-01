// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

struct Struct {
    uint x;
}

struct Pair {
    uint x;
    uint y;
}

function id(uint p) pure returns (uint) {
    return p;
}

function zero(uint) pure returns (uint) {
    return 0;
}

function sum(uint[] memory arr) pure returns (uint result) {
    for (uint i = 0; i < arr.length; i++) {
        result += arr[i];
    }
}

function namesake() pure returns (uint) {
    return 1337;
}

using {zero} for uint;
using {sum} for uint[];

library L {
    struct S {
        uint256[] data;
    }

    enum E { A, B }

    function add(uint p, uint q) internal pure returns (uint) {
        return p + q;
    }

    function addBounded(uint p, uint q) internal pure returns (uint) {
        require(p < 1000);
        require(q < 1000);
        return p + q;
    }

    function xor(bool p, bool q) internal pure returns (bool) {
        return p != q;
    }

    function equals(address p, address q) internal pure returns (bool) {
        return p == q;
    }

    function equals(E p, E q) internal pure returns (bool) {
        return p == q;
    }

    function transfer(address p) internal {}

    function send(address p) internal {}

    function pop(uint[2] memory p) internal {}

    function push(uint[2] memory p) internal {}

    function itemAt(uint[] memory arr, uint i) internal pure returns (uint) {
        return arr[i];
    }

    function itemAt(uint[2] memory arr, uint i) internal pure returns (uint) {
        return arr[i];
    }

    function itemAt(mapping(uint => uint) storage mp, uint i) internal view returns (uint) {
        return mp[i];
    }

    function three() internal returns (uint) {
        return 3;
    }

    function one() internal pure returns (uint256) {
        return 1;
    }

    function setThird(uint256[] memory dataParam) internal {
        dataParam[3] = 2;
    }

    function setThirdPrivate(uint256[] memory dataParam) private {
        dataParam[3] = 2;
    }

    function setThirdViaPrivate(uint256[] memory dataParam) internal {
        setThirdPrivate(dataParam);
    }

    function setField(S memory sp) internal {
        sp.data[3] = 2;
    }

    function setFieldAndReturn(S memory sp) internal returns (uint256[] memory) {
        sp.data[3] = 2;
        return sp.data;
    }

    function reverse(uint[] memory arr) internal pure returns (uint, uint) {
        return (arr[1], arr[0]);
    }

    function reverse(uint[2] memory arr) internal pure returns (uint, uint) {
        return (arr[1], arr[0]);
    }

    function reverse(Pair memory sp) internal pure returns (uint, uint) {
        return (sp.y, sp.x);
    }

    function square(uint256 v) internal returns (uint256) {
        return v * v;
    }

    function fi(uint256 p, uint256 q, uint256 r) internal returns (uint256) {
        return 1 * p + 2 * q + 3 * r;
    }

    function internalFunction(uint c) internal pure returns (uint) {
        return c * 3;
    }

    function field(Struct storage sp) internal view returns (uint256) {
        return sp.x;
    }
}

library Lib {
    function set(mapping(uint => uint) storage mp, uint key, uint value) internal {
        mp[key] = value;
    }

    function get(mapping(uint => uint) storage mp, uint key) internal view returns (uint) {
        return mp[key];
    }

    function chooseMapping(mapping(uint => uint) storage p, mapping(uint => uint) storage q, bool c) internal pure returns (mapping(uint => uint) storage) {
        return c ? p : q;
    }

    function setBoth(mapping(uint => uint) storage p, mapping(uint => uint) storage q) internal returns (mapping(uint => uint) storage r) {
        r = p;
        r[1] = 42;
        r = q;
        r[1] = 21;
    }
}

library l1 {
    uint private constant TON = 1000;

    function f2(uint p, uint q) internal pure returns (uint) {
        return p + q;
    }
}

contract SolcLibrariesBaseBase {
    uint x;

    function f(uint n) public virtual returns (uint) {
        return 2 * n;
    }

    function s(uint n) public returns (uint) {
        return 4 * n;
    }

    function ext() external virtual returns (uint256) {
        return 1;
    }

    function v() internal virtual {
        x = 2;
    }

    function initV() internal {
        v();
    }
}

contract SolcLibrariesBase is SolcLibrariesBaseBase {
    function f(uint n) public virtual override returns (uint) {
        return 3 * n;
    }
}

contract SolcLibraries is SolcLibrariesBase {
    using L for uint;
    using L for bool;
    using L for address;
    using L for uint[2];
    using L for uint[];
    using L for mapping(uint => uint);
    using L for L.S;
    using L for L.E;
    using L for Pair;
    using L for Struct;
    using {id} for uint;
    using {id, zero} for uint;
    using {id, zero, zero, id} for uint;
    using {L.internalFunction} for uint;

    mapping(uint => uint) map;
    mapping(uint => uint) m;
    mapping(uint => uint) ma;
    mapping(uint => uint) mb;
    Struct st;

    function ext() public override returns (uint256) {
        return 2;
    }

    function v() internal override {
        x = 10;
    }

    function namesake() internal pure returns (uint) {
        return 42;
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_integer.sol
    /// @custom:key box
    function attachedToInteger(uint p, uint q) public pure {
        require(p == 8 && q == 42);
        uint r = p.add(q);
        assert(r == 50);
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_bool.sol
    function attachedToBool() public pure {
        bool t = true;
        bool fl = false;
        assert(!t.xor(t));
        assert(t.xor(fl));
        assert(fl.xor(t));
        assert(!fl.xor(fl));
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_address.sol
    function attachedToAddress() public pure {
        address p = address(0x12345678);
        address q = address(0);
        assert(p.equals(p));
        assert(!p.equals(q));
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_address_named_send_transfer.sol
    function attachedNamedSendTransfer() public {
        address p = address(0x12345678);
        p.transfer();
        p.send();
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_array_named_pop_push.sol
    function attachedNamedPopPush() public {
        uint[2] memory input;
        input.push();
        input.pop();
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_dynamic_array.sol
    function attachedToDynamicArray() public pure {
        uint[] memory input = new uint[](2);
        input[0] = 0x11;
        input[1] = 0x22;
        uint r = input.itemAt(1);
        assert(r == 0x22);
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_fixed_array.sol
    function attachedToFixedArray() public pure {
        uint[2] memory input;
        input[0] = 0x11;
        input[1] = 0x22;
        uint r = input.itemAt(1);
        assert(r == 0x22);
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_mapping.sol
    function attachedToMapping() public {
        map[42] = 0x24;
        map[66] = 0x66;
        uint r = map.itemAt(42);
        assert(r == 0x24);
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_enum.sol
    /// @custom:key box
    function attachedToEnum(uint choice) public pure {
        require(choice >= 0 && choice < 2);
        L.E e = L.E.A;
        L.E other = choice == 0 ? L.E.A : L.E.B;
        bool r = e.equals(other);
        assert(r == (choice == 0));
    }

    /// solc: semanticTests/libraries/internal_library_function_attached_to_struct.sol
    function attachedToStruct() public {
        L.S memory sm;
        sm.data = new uint256[](7);
        sm.data[3] = 8;
        sm.setField();
        assert(sm.data[3] == 2);
    }

    /// solc: semanticTests/libraries/internal_call_unattached_with_parentheses.sol
    function unattachedWithParentheses() public {
        uint r = (L.three)();
        assert(r == 3);
    }

    /// solc: semanticTests/libraries/internal_library_function.sol
    function internalLibraryFunction() public {
        uint256[] memory arr = new uint256[](7);
        arr[3] = 8;
        L.setThird(arr);
        assert(arr[3] == 2);
    }

    /// solc: semanticTests/libraries/internal_library_function_calling_private.sol
    function internalLibraryCallingPrivate() public {
        uint256[] memory arr = new uint256[](7);
        arr[3] = 8;
        L.setThirdViaPrivate(arr);
        assert(arr[3] == 2);
    }

    /// solc: semanticTests/libraries/internal_library_function_return_var_size.sol
    function internalLibraryReturnVarSize() public {
        L.S memory sm;
        sm.data = new uint256[](7);
        sm.data[3] = 8;
        uint256[] memory returned = sm.setFieldAndReturn();
        uint r = returned[3];
        assert(r == 2);
    }

    /// solc: semanticTests/libraries/attached_internal_library_function_accepting_calldata_dynamic_array_or_slice_v2.sol
    function attachedAcceptingDynamicArray() public pure {
        uint[] memory arr = new uint[](2);
        arr[0] = 66;
        arr[1] = 77;
        (uint p, uint q) = testArray(arr);
        assert(p == 77);
        assert(q == 66);
    }

    function testArray(uint[] memory arr) internal pure returns (uint, uint) {
        return arr.reverse();
    }

    /// solc: semanticTests/libraries/attached_internal_library_function_accepting_calldata_static_array_v2.sol
    function attachedAcceptingStaticArray() public pure {
        uint[2] memory arr;
        arr[0] = 66;
        arr[1] = 77;
        (uint p, uint q) = testStaticArray(arr);
        assert(p == 77);
        assert(q == 66);
    }

    function testStaticArray(uint[2] memory arr) internal pure returns (uint, uint) {
        return arr.reverse();
    }

    /// solc: semanticTests/libraries/attached_internal_library_function_accepting_calldata_struct_v2.sol
    function attachedAcceptingStruct() public pure {
        Pair memory sp;
        sp.x = 66;
        sp.y = 77;
        (uint p, uint q) = testStruct(sp);
        assert(p == 77);
        assert(q == 66);
    }

    function testStruct(Pair memory sp) internal pure returns (uint, uint) {
        return sp.reverse();
    }

    /// solc: semanticTests/functionCall/calldata_argument_internal_library_static_struct_v2.sol
    function libraryStaticStructArgument() public pure {
        Pair memory sp;
        sp.x = 66;
        sp.y = 77;
        (uint p, uint q) = testUnattachedStruct(sp);
        assert(p == 77);
        assert(q == 66);
    }

    function testUnattachedStruct(Pair memory sp) internal pure returns (uint, uint) {
        return L.reverse(sp);
    }

    /// solc: semanticTests/libraries/stub_internal.sol
    /// @custom:key box
    function stubInternal(uint p) public {
        require(p >= 0 && p < 5);
        uint r = L.square(p);
        assert(r == p * p);
    }

    /// solc: semanticTests/libraries/library_function_named_parameters.sol
    function libraryNamedParameters() public {
        uint ordered = L.fi({p: 1, q: 2, r: 3});
        uint unordered = L.fi({r: 3, p: 1, q: 2});
        assert(ordered == 14);
        assert(unordered == 14);
    }

    /// solc: semanticTests/libraries/mapping_arguments_in_library.sol
    /// @custom:key box
    function mappingArgumentsInLibrary() public {
        require(m[0] == 0 && m[1] == 0 && m[2] == 0 && m[21] == 0);
        uint old1 = Lib.get(m, 1);
        Lib.set(m, 1, 42);
        uint old2 = Lib.get(m, 2);
        Lib.set(m, 2, 84);
        uint old21 = Lib.get(m, 21);
        Lib.set(m, 21, 7);
        assert(old1 == 0 && old2 == 0 && old21 == 0);
        assert(Lib.get(m, 0) == 0);
        assert(Lib.get(m, 1) == 0x2a);
        assert(Lib.get(m, 2) == 0x54);
        assert(Lib.get(m, 21) == 7);
        old1 = Lib.get(m, 1);
        Lib.set(m, 1, 21);
        assert(old1 == 0x2a);
        assert(Lib.get(m, 1) == 0x15);
    }

    /// solc: semanticTests/libraries/mapping_returns_in_library.sol
    /// @custom:key box
    function mappingReturnsInLibrary() public {
        require(ma[1] == 0 && mb[1] == 0 && ma[0] == 0);
        mapping(uint => uint) storage chosenA = Lib.chooseMapping(ma, mb, true);
        uint oldA = chosenA[1];
        chosenA[1] = 42;
        mapping(uint => uint) storage chosenB = Lib.chooseMapping(ma, mb, false);
        uint oldB = chosenB[1];
        chosenB[1] = 10;
        assert(oldA == 0 && oldB == 0);
        assert(Lib.chooseMapping(ma, mb, true)[1] == 0x2a);
        assert(Lib.chooseMapping(ma, mb, false)[1] == 10);
        assert(ma[1] == 0x2a);
        assert(mb[1] == 10);
        assert(ma[0] == 0);
    }

    /// solc: semanticTests/libraries/mapping_returns_in_library_named.sol
    /// @custom:key box
    function mappingReturnsInLibraryNamed() public {
        require(ma[0] == 0 && ma[2] == 0 && mb[0] == 0);
        Lib.setBoth(ma, mb)[2] = 84;
        assert(ma[0] == 0 && ma[1] == 0x2a && ma[2] == 0);
        assert(mb[0] == 0 && mb[1] == 0x15 && mb[2] == 0x54);
        mapping(uint => uint) storage mr = Lib.setBoth(ma, mb);
        mr[2] = 17;
        assert(ma[1] == 0x2a && ma[2] == 0);
        assert(mb[1] == 0x15 && mb[2] == 0x11);
    }

    /// solc: semanticTests/libraries/using_for_storage_structs.sol
    function usingForStorageStructs() public {
        st.x = 7;
        uint p = st.field();
        uint q = fieldViaPointer(st);
        assert(p == 7);
        assert(q == 7);
    }

    function fieldViaPointer(Struct storage sp) internal view returns (uint) {
        return sp.field();
    }

    /// solc: semanticTests/using/free_function_braces.sol
    /// @custom:key box
    function freeFunctionBraces(uint z) public pure {
        require(z >= 0 && z < 300);
        uint r = z.id();
        uint q = z.zero();
        assert(r == z);
        assert(q == 0);
    }

    /// solc: semanticTests/using/free_function_multi.sol
    function freeFunctionMulti() public pure {
        uint z = 256;
        uint r = z.id();
        uint q = z.zero();
        assert(r == 0x0100);
        assert(q == 0);
    }

    /// solc: semanticTests/using/free_functions_individual.sol
    function freeFunctionsIndividual() public pure {
        uint z = 10;
        uint r = z.id();
        uint q = z.zero();
        assert(r == 10);
        assert(q == 0);
    }

    /// solc: semanticTests/using/calldata_memory_copy.sol
    function usingSumMemoryCopy() public pure {
        uint[] memory arr = new uint[](3);
        arr[0] = 1;
        arr[1] = 2;
        arr[2] = 8;
        uint r = arr.sum();
        assert(r == 11);
    }

    /// solc: semanticTests/using/library_functions_inside_contract.sol
    function libraryFunctionInsideContract() public pure {
        uint p = 1;
        uint r = p.internalFunction();
        assert(r == 3);
    }

    /// solc: smtCheckerTests/file_level/free_namesake_contract_function.sol
    function freeNamesakeContractFunction() public pure {
        uint r = namesake();
        assert(r == 42);
    }

    /// solc: semanticTests/functionTypes/ternary_contract_library_internal_function.sol
    /// @custom:key box
    function ternaryLibraryInternal(uint flag) public {
        require(flag <= 1);
        bool c = flag == 1;
        uint r = (c ? L.one : two)();
        assert(r == (c ? 1 : 2));
    }

    function two() internal pure returns (uint256) {
        return 2;
    }

    /// solc: smtCheckerTests/functions/functions_attached_1.sol
    /// @custom:key box
    function functionsAttached(uint p) public pure {
        uint q = p.addBounded(999);
        assert(q < 10000);
    }

    /// solc: smtCheckerTests/functions/library_after_contract.sol
    /// @custom:key box
    function libraryAfterContract(uint p) public {
        require(p >= 0 && p < 100);
        uint z = LAfter.identity(p);
        assert(z == p);
    }

    /// solc: smtCheckerTests/functions/library_constant.sol
    /// @custom:key box
    function libraryConstant(uint p) public pure {
        require(p >= 0 && p < 100);
        uint z = l1.f2(p, 1);
        assert(z == p + 1);
    }

    /// solc: semanticTests/functionCall/inheritance/call_base_base.sol
    function callBaseBase() public {
        uint g = f(4);
        uint h = s(4);
        assert(g == 12);
        assert(h == 16);
    }

    /// solc: semanticTests/functionCall/external_public_override.sol
    function externalPublicOverride() public {
        uint r = ext();
        assert(r == 2);
    }

    /// solc: smtCheckerTests/functions/virtual_function_called_by_constructor.sol
    function virtualFunctionCalledByConstructor() public {
        initV();
        assert(x == 10);
    }
}

library LAfter {
    function identity(uint p) internal returns (uint) {
        return p;
    }
}
