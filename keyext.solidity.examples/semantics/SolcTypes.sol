// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;
type MyUInt8 is uint8;
type MyInt8 is int8;
type MyUInt16 is uint16;
type MyInt is int;
type T224 is int224;
type T1 is uint;
type T2 is uint;
type TB is bool;


/// Ports of semanticTests/{enums,literals,types} and smtCheckerTests/{types,typecast}.
contract SolcTypes {
    enum ActionChoices { GoLeft, GoRight, GoStraight, Sit }
    enum Direction { A, B, Left, Right }
    enum E3 { A, B, C }
    enum Choice { A, B, C }
    enum D { Left, Right }
    enum E { Left, Right }
    enum E256 {
        E000, E001, E002, E003, E004, E005, E006, E007, E008, E009,
        E010, E011, E012, E013, E014, E015, E016, E017, E018, E019,
        E020, E021, E022, E023, E024, E025, E026, E027, E028, E029,
        E030, E031, E032, E033, E034, E035, E036, E037, E038, E039,
        E040, E041, E042, E043, E044, E045, E046, E047, E048, E049,
        E050, E051, E052, E053, E054, E055, E056, E057, E058, E059,
        E060, E061, E062, E063, E064, E065, E066, E067, E068, E069,
        E070, E071, E072, E073, E074, E075, E076, E077, E078, E079,
        E080, E081, E082, E083, E084, E085, E086, E087, E088, E089,
        E090, E091, E092, E093, E094, E095, E096, E097, E098, E099,
        E100, E101, E102, E103, E104, E105, E106, E107, E108, E109,
        E110, E111, E112, E113, E114, E115, E116, E117, E118, E119,
        E120, E121, E122, E123, E124, E125, E126, E127, E128, E129,
        E130, E131, E132, E133, E134, E135, E136, E137, E138, E139,
        E140, E141, E142, E143, E144, E145, E146, E147, E148, E149,
        E150, E151, E152, E153, E154, E155, E156, E157, E158, E159,
        E160, E161, E162, E163, E164, E165, E166, E167, E168, E169,
        E170, E171, E172, E173, E174, E175, E176, E177, E178, E179,
        E180, E181, E182, E183, E184, E185, E186, E187, E188, E189,
        E190, E191, E192, E193, E194, E195, E196, E197, E198, E199,
        E200, E201, E202, E203, E204, E205, E206, E207, E208, E209,
        E210, E211, E212, E213, E214, E215, E216, E217, E218, E219,
        E220, E221, E222, E223, E224, E225, E226, E227, E228, E229,
        E230, E231, E232, E233, E234, E235, E236, E237, E238, E239,
        E240, E241, E242, E243, E244, E245, E246, E247, E248, E249,
        E250, E251, E252, E253, E254, E255
    }
    struct SD { uint x; D d; }
    enum MinMax { A, B, C, D }
    type CT is uint;
    type TBool is bool;
    type TAddr is address;

    T224 constant udvtS = T224.wrap(int224(165521356710917456517261742455526507355687727119203895813322792776));
    T224 constant udvtT = udvtS;
    int224 constant udvtU = T224.unwrap(udvtT);
    TB constant libC = TB.wrap(true);
    uint constant libZ = 42;
    TB constant fileG = TB.wrap(true);
    TB constant tbB = TB.wrap(true);
    uint constant X42 = 42;

    mapping(MyInt => int) udvtMap;
    int udvtX;
    int elemX;
    uint[] aliasArr;
    uint[][] aliasArr2d;
    uint[][] br2;
    uint[][][] br3;
    uint[] dyn1;
    uint[][] dyn2;
    uint[][][] dyn3;
    uint[10] st1;
    uint[10][20] st2;
    uint[10][20][30] st3;
    address[10] addrs10;
    address payable[10] addrsPay10;
    uint[2] b1s;
    uint[2] b2s;
    uint[2] fixedA2;
    mapping(uint => uint) singleMap;
    mapping(uint => uint)[] severalMaps;
    mapping(uint => uint8)[] severalMaps8;
    mapping(uint => uint)[][] severalMaps3d;
    mapping(uint => uint)[2] fixedMaps;
    mapping(uint => uint8)[2] fixedMaps8;
    mapping(uint => uint)[2][2] fixedMaps3d;
    uint[] tupArr;
    mapping(TBool => uint) boolKeyed;
    mapping(TAddr => uint) addrKeyed;

    modifier sameUnwrapped(T1 p, T2 q) {
        require(T1.unwrap(p) == T2.unwrap(q));
        _;
    }

    uint constant X = 1 ether + 1 gwei + 1 wei;

    ActionChoices choices;
    mapping(E3 => uint8) table;
    uint g;
    uint e;
    uint m;
    uint h;
    uint dd;
    uint w;
    D d;
    address a;
    bool b;

    function dirRight() internal pure returns (Direction) {
        return Direction.Right;
    }

    function tripleOf() internal pure returns (uint, bool, uint) {
        uint x = 3;
        bool bb = true;
        uint y = 999;
        return (x, bb, y);
    }

    function pairOf() internal pure returns (uint, uint) {
        return (2, 3);
    }

    /// solc: semanticTests/enums/using_enums.sol
    function usingEnums() public {
        choices = ActionChoices.GoStraight;
        uint r = uint256(choices);
        assert(r == 2);
    }

    /// solc: semanticTests/enums/enum_referencing.sol
    function enumReferencing() public pure {
        Direction dr = dirRight();
        uint r = uint(dr);
        assert(r == 3);
    }

    /// solc: semanticTests/enums/enum_with_256_members.sol
    function enumWith256Members() public pure {
        uint lo = uint(E256.E000);
        uint hi = uint8(E256.E255);
        assert(lo == 0);
        assert(hi == 255);
    }

    /// solc: semanticTests/types/mapping_enum_key_v2.sol
    /// @custom:key box
    function mappingEnumKey() public {
        require(table[E3.C] == 0);
        table[E3.B] = 0xa1;
        table[E3.A] = 0xef;
        table[E3.B] = 0x05;
        uint8 ra = table[E3.A];
        uint8 rb = table[E3.B];
        uint8 rc = table[E3.C];
        assert(ra == 0xef);
        assert(rb == 0x05);
        assert(rc == 0);
    }

    /// solc: semanticTests/types/nested_tuples.sol
    function nestedTuplesTrailingWildcard() public pure {
        int x;
        (x, ) = (4, (8, 16, 32));
        assert(x == 4);
    }

    /// solc: semanticTests/literals/denominations.sol
    function denominations() public pure {
        uint r = 1 ether + 1 gwei + 1 wei;
        assert(r == 1000000001000000001);
    }

    /// solc: semanticTests/literals/ether.sol
    function etherDenomination() public pure {
        uint r = 1 ether;
        assert(r == 1000000000000000000);
    }

    /// solc: semanticTests/literals/gwei.sol
    function gweiDenomination() public pure {
        uint r = 1 gwei;
        assert(r == 1000000000);
    }

    /// solc: semanticTests/literals/wei.sol
    function weiDenomination() public pure {
        uint r = 1 wei;
        assert(r == 1);
    }

    /// solc: semanticTests/literals/fractional_denominations.sol
    function fractionalDenominations() public {
        g = 1.5 gwei;
        e = 1.5 ether;
        m = 1.5 minutes;
        h = 1.5 hours;
        dd = 1.5 days;
        w = 1.5 weeks;
        uint rg = g;
        uint re = e;
        uint rm = m;
        uint rh = h;
        uint rd = dd;
        uint rw = w;
        assert(rg == 1500000000);
        assert(re == 1500000000000000000);
        assert(rm == 90);
        assert(rh == 5400);
        assert(rd == 129600);
        assert(rw == 907200);
    }

    /// solc: semanticTests/literals/scientific_notation.sol
    function scientificNotation() public pure {
        uint f = 2e10 wei;
        uint gg = 200e-2 wei;
        uint hh = 2.5e1;
        int i = -2e10;
        int j = -200e-2;
        int k = -2.5e1;
        int ei = -20000000000;
        int ej = -2;
        int ek = -25;
        assert(f == 20000000000);
        assert(gg == 2);
        assert(hh == 25);
        assert(i == ei);
        assert(j == ej);
        assert(k == ek);
    }

    /// solc: smtCheckerTests/types/bool_int_mixed_1.sol
    /// @custom:key box
    function boolIntMixed1(uint px) public pure {
        require(px <= 1);
        bool x = px == 1;
        uint v;
        if (x) v = 1;
        assert(!x || v > 0);
    }

    /// solc: smtCheckerTests/types/bool_int_mixed_2.sol
    /// @custom:key box
    function boolIntMixed2(uint px, uint v) public pure {
        require(px <= 1 && v <= 1000);
        bool x = px == 1;
        require(!x || v > 0);
        uint u = v;
        assert(!x || u > 0);
    }

    /// solc: smtCheckerTests/types/bool_int_mixed_3.sol
    /// @custom:key box
    function boolIntMixed3(uint px, uint py) public pure {
        require(px <= 1 && py <= 1);
        bool x = px == 1;
        bool y = py == 1;
        uint v;
        if (x) {
            if (y) {
                v = 0;
            } else {
                v = 1;
            }
        } else {
            if (y) {
                v = 1;
            } else {
                v = 0;
            }
        }
        bool xorXY = (x && !y) || (!x && y);
        assert(!xorXY || v > 0);
    }

    /// solc: smtCheckerTests/types/bool_simple_3.sol
    /// @custom:key box
    function boolSimple3(uint px, uint py) public pure {
        require(px <= 1 && py <= 1);
        bool x = px == 1;
        bool y = py == 1;
        bool z = x || y;
        assert(!(x && y) || z);
    }

    /// solc: smtCheckerTests/types/bool_simple_4.sol
    /// @custom:key box
    function boolSimple4(uint px) public pure {
        require(px <= 1);
        bool x = px == 1;
        if (x) {
            assert(x);
        } else {
            assert(!x);
        }
    }

    /// solc: smtCheckerTests/types/bool_simple_5.sol
    /// @custom:key box
    function boolSimple5(uint px) public pure {
        require(px <= 1);
        bool x = px == 1;
        bool y = x;
        assert(x == y);
    }

    /// solc: smtCheckerTests/types/bool_simple_6.sol
    /// @custom:key box
    function boolSimple6(uint px) public pure {
        require(px <= 1);
        bool x = px == 1;
        require(x);
        bool y;
        y = false;
        assert(x || y);
    }

    /// solc: smtCheckerTests/types/enum_explicit_values.sol
    /// @custom:key box
    function enumExplicitValues(D p) public {
        require(p == D.Left);
        d = D.Right;
        assert(d != p);
    }

    /// solc: smtCheckerTests/types/enum_in_struct.sol
    function enumInStruct() public pure {
        SD memory s;
        s.d = D.Left;
        D r = s.d;
        assert(r == D.Left);
    }

    /// solc: smtCheckerTests/types/enum_transitivity.sol
    /// @custom:key box
    function enumTransitivity(D p, D q) public view {
        require(p == q && d == p);
        assert(d == q);
    }

    /// solc: smtCheckerTests/types/enum_in_library.sol
    function enumParamReassigned(E p) public pure {
        p = E.Left;
        assert(p == E.Left);
    }

    /// solc: smtCheckerTests/types/storage_value_vars_3.sol
    /// @custom:key box
    function storageValueVars3(uint x) public {
        require(x <= 1);
        if (x == 0) {
            a = 0x0000000000000000000000000000000000000100;
            b = true;
        } else {
            a = 0x0000000000000000000000000000000000000200;
            b = false;
        }
        assert(b == (a < 0x0000000000000000000000000000000000000200));
    }

    /// solc: smtCheckerTests/types/rational_large_1.sol
    function rationalLarge() public pure {
        uint x = 8e130 % 9;
        assert(x == 8);
    }

    /// solc: smtCheckerTests/types/tuple_assignment.sol
    function tupleAssignment() public pure {
        uint x;
        uint y;
        (x, y) = (2, 4);
        assert(x == 2);
        assert(y == 4);
    }

    /// solc: smtCheckerTests/types/tuple_assignment_compound.sol
    function tupleAssignmentCompound() public pure {
        uint p = 1;
        uint q = 3;
        p += ((((q))));
        assert(p != 3);
    }

    /// solc: smtCheckerTests/types/tuple_declarations.sol
    function tupleDeclarations() public pure {
        (uint x, uint y) = (2, 4);
        assert(x == 2);
        assert(y == 4);
    }

    /// solc: smtCheckerTests/types/tuple_declarations_function.sol
    function tupleDeclarationsFunction() public pure {
        (uint x, bool bb, uint y) = tripleOf();
        assert(x == 3);
        assert(bb);
        assert(y == 999);
    }

    /// solc: smtCheckerTests/types/tuple_function_2.sol
    function tupleFunctionWildcard() public pure {
        uint x;
        (x, ) = pairOf();
        assert(x == 2);
    }

    /// solc: smtCheckerTests/types/tuple_1_chain_1.sol
    function tupleSingleElementChain() public pure {
        uint r;
        if (0 == 0)
            (r) = 13;
        assert(r == 13);
    }

    /// solc: smtCheckerTests/typecast/address_literal.sol
    function addressLiteral() public pure {
        address p = address(0);
        address c = address(0);
        address q = p;
        address r = address(0x12345678);
        assert(c == q);
        assert(p == c);
        assert(r == address(305419896));
    }

    /// solc: smtCheckerTests/typecast/cast_address_1.sol
    /// @custom:key box
    function castAddress(uint160 v) public pure {
        require(v >= 1);
        address p = address(v);
        require(p != address(0));
        assert(p != address(0));
    }

    /// solc: smtCheckerTests/typecast/cast_larger_2.sol
    function castLarger() public pure {
        uint16 p = 0x1234;
        uint32 q = uint32(p);
        assert(p == q);
    }

    /// solc: smtCheckerTests/typecast/downcast.sol
    function downcastSignedPreserving() public pure {
        int8 z = int8(-1);
        int8 m1 = -1;
        int8 m2 = -2;
        assert(z == m1);
        z = int8(int(0) - 1);
        assert(z == m1);
        z = int8(int(0) - 2);
        assert(z == m2);
    }

    /// solc: smtCheckerTests/typecast/number_literal.sol
    function numberLiteral() public pure {
        uint x = 1234;
        uint y = 0;
        assert(x != y);
        assert(x == uint(1234));
        assert(y == uint(0));
    }

    /// solc: smtCheckerTests/typecast/same_size.sol
    function sameSizePreserving() public pure {
        int8 p = -10;
        int8 y = int8(p);
        int8 ten = -10;
        assert(y == ten);
        uint8 x = uint8(int8(100));
        uint16 v = uint16(int16(200));
        assert(x == 100);
        assert(v == 200);
        address c = address(0);
        uint160 cv = uint160(c);
        assert(cv == 0);
        assert(c == address(uint160(0)));
    }

    /// solc: smtCheckerTests/typecast/upcast.sol
    function upcastPreserving() public pure {
        int z = int(int8(-1));
        int m1 = -1;
        assert(z == m1);
        z = int(int16(5000));
        assert(z == 5000);
        uint x = uint(uint16(5000));
        assert(x == 5000);
        address p = address(uint160(uint8(0)));
        assert(p == address(0));
    }

    /// solc: semanticTests/enums/using_contract_enums_with_explicit_contract_name.sol
    function enumExplicitContractName() public pure {
        SolcTypes.Choice r = SolcTypes.Choice.B;
        uint v = uint(r);
        assert(v == 1);
    }

    /// solc: semanticTests/literals/denominations.sol
    function denominationsConstant() public pure {
        uint r = X;
        assert(r == 1000000001000000001);
    }

    /// solc: smtCheckerTests/types/enum_range.sol
    function enumRange(D p) public pure {
        assert(p == D.Left || p == D.Right);
    }

    /// solc: smtCheckerTests/typecast/enum_to_uint_max_value.sol
    function enumToUintMaxValue(D p) public pure {
        uint x = uint(p);
        assert(x < 10);
    }

    function toMyUInt8(uint x) internal pure returns (MyUInt8) {
        return MyUInt8.wrap(uint8(x));
    }

    function toMyInt8(uint x) internal pure returns (MyInt8) {
        return MyInt8.wrap(int8(int(x)));
    }

    function u8ToI8(MyUInt8 x) internal pure returns (MyInt8) {
        return MyInt8.wrap(int8(MyUInt8.unwrap(x)));
    }

    function u8ToU16(MyUInt8 x) internal pure returns (MyUInt16) {
        return MyUInt16.wrap(MyUInt8.unwrap(x));
    }

    function u8Unwrap(MyUInt8 x) internal pure returns (uint) {
        return MyUInt8.unwrap(x);
    }

    function u16ToU8(MyUInt16 x) internal pure returns (MyUInt8) {
        return MyUInt8.wrap(uint8(MyUInt16.unwrap(x)));
    }

    function myIntFive() internal pure returns (MyInt r) {
        r = MyInt.wrap(5);
        assert(MyInt.unwrap(r) == 5);
    }

    function setMyInt(MyInt key, int value) internal {
        udvtMap[key] = value;
    }

    function setUnwrapped(int key, int value) internal {
        udvtMap[MyInt.wrap(key)] = value;
    }

    function myIntDefault() internal pure returns (MyInt r) {
    }

    function myIntPair() internal pure returns (MyInt p, MyInt q) {
        p = MyInt.wrap(int(1));
        q = MyInt.wrap(1);
    }

    function ctUnwrap(SolcTypes.CT x) internal pure returns (uint) {
        return SolcTypes.CT.unwrap(x);
    }

    function ctWrap(uint x) internal pure returns (SolcTypes.CT) {
        return SolcTypes.CT.wrap(x);
    }

    function ctRound(uint x) internal pure returns (uint) {
        return ctUnwrap(ctWrap(x));
    }

    function ctRoundWrapped(SolcTypes.CT x) internal pure returns (SolcTypes.CT) {
        return ctWrap(ctUnwrap(x));
    }

    function setMyIntX(MyInt v) internal {
        udvtX = MyInt.unwrap(v);
    }

    function getMyIntX() internal view returns (MyInt) {
        return MyInt.wrap(udvtX);
    }

    function addMyInt(MyInt p, MyInt q) internal pure returns (MyInt) {
        return MyInt.wrap(MyInt.unwrap(p) + MyInt.unwrap(q));
    }

    function setElemX(int v) internal {
        elemX = v;
    }

    function getElemX() internal view returns (int) {
        return elemX;
    }

    function addElem(int p, int q) internal pure returns (int) {
        return p + q;
    }

    function aliasStorage2(uint[] storage p, uint[] storage q, uint[] memory c) internal {
        require(p.length > 0);
        require(q.length > 0);
        require(c.length > 0);
        c[0] = 42;
        p[0] = 2;
        q[0] = 1;
        assert(c[0] == 42);
        assert(q[0] == 1);
    }

    function aliasStorage3(uint[] storage p, uint[] storage q, uint[] memory c) internal {
        require(p.length > 0);
        require(q.length > 0);
        require(c.length > 0);
        c[0] = 42;
        p[0] = 2;
        q[0] = 1;
        assert(q[0] == 1);
    }

    function staticAliasStore(uint[2] storage p, uint[2] memory c) internal {
        c[0] = 42;
        p[0] = 2;
        b1s[0] = 1;
        assert(c[0] == 42);
        assert(b1s[0] == 1);
    }

    function mapAliasDynamic(mapping(uint => uint) storage map) internal {
        map[0] = 42;
        severalMaps[0][0] = 42;
        severalMaps8[0][0] = 42;
        severalMaps3d[0][0][0] = 42;
        singleMap[0] = 2;
        assert(severalMaps[0][0] == 42);
        assert(severalMaps8[0][0] == 42);
        assert(severalMaps3d[0][0][0] == 42);
    }

    function mapAliasFixed1(mapping(uint => uint) storage map) internal {
        fixedMaps[0][0] = 42;
        fixedMaps8[0][0] = 42;
        fixedMaps3d[0][0][0] = 42;
        map[0] = 2;
        assert(fixedMaps8[0][0] == 42);
    }

    function mapAliasFixed2(mapping(uint => uint) storage map) internal {
        map[0] = 42;
        fixedMaps[0][0] = 42;
        fixedMaps8[0][0] = 42;
        fixedMaps3d[0][0][0] = 42;
        singleMap[0] = 2;
        assert(fixedMaps[0][0] == 42);
        assert(fixedMaps8[0][0] == 42);
        assert(fixedMaps3d[0][0][0] == 42);
    }

    function fixedLen() internal view returns (uint) {
        assert(fixedA2.length == 2);
        return fixedA2.length;
    }

    function returnedFixed() internal pure returns (address[2] memory r) {
        assert(r.length == 2);
    }

    function pairSame(uint x) internal pure returns (uint, uint) {
        return (x, x);
    }

    function tripleTimesTwo(uint x) internal pure returns (uint, bool, uint) {
        bool t = true;
        uint y = 999;
        return (x * 2, t, y);
    }

    function twoFalseThree() internal pure returns (uint, bool, uint) {
        return (2, false, 3);
    }

    /// solc: semanticTests/enums/minmax.sol
    function enumMinMax() public pure {
        uint lo = uint(type(MinMax).min);
        uint hi = uint(type(MinMax).max);
        assert(lo == 0);
        assert(hi == 3);
    }

    /// solc: semanticTests/enums/using_inherited_enum.sol
    function inheritedEnumAnswer() public pure {
        Choice r = Choice.B;
        assert(uint(r) == 1);
    }

    /// solc: semanticTests/enums/using_inherited_enum_excplicitly.sol
    function inheritedEnumQualified() public pure {
        SolcTypes.Choice r = SolcTypes.Choice.B;
        assert(uint(r) == 1);
    }

    /// solc: smtCheckerTests/userTypes/constant.sol
    /// solc: semanticTests/userDefinedValueType/constant.sol
    function udvtConstant() public pure {
        assert(T224.unwrap(udvtS) == 165521356710917456517261742455526507355687727119203895813322792776);
        assert(T224.unwrap(udvtT) == 165521356710917456517261742455526507355687727119203895813322792776);
        assert(udvtU == 165521356710917456517261742455526507355687727119203895813322792776);
    }

    /// solc: semanticTests/userDefinedValueType/conversion.sol
    function udvtConversionPreserving() public pure {
        uint8 f1 = MyUInt8.unwrap(toMyUInt8(1));
        uint8 f2 = MyUInt8.unwrap(toMyUInt8(2));
        int8 g1 = MyInt8.unwrap(toMyInt8(1));
        int8 g2 = MyInt8.unwrap(toMyInt8(2));
        int8 h1 = MyInt8.unwrap(u8ToI8(MyUInt8.wrap(1)));
        int8 h2 = MyInt8.unwrap(u8ToI8(MyUInt8.wrap(2)));
        uint16 i250 = MyUInt16.unwrap(u8ToU16(MyUInt8.wrap(250)));
        uint j255 = u8Unwrap(MyUInt8.wrap(255));
        uint16 k255 = MyUInt16.unwrap(u8ToU16(MyUInt8.wrap(255)));
        uint8 m255 = MyUInt8.unwrap(u16ToU8(MyUInt16.wrap(255)));
        assert(f1 == 1);
        assert(f2 == 2);
        assert(g1 == 1);
        assert(g2 == 2);
        assert(h1 == 1);
        assert(h2 == 2);
        assert(i250 == 250);
        assert(j255 == 0xff);
        assert(k255 == 0xff);
        assert(m255 == 0xff);
    }

    /// solc: smtCheckerTests/userTypes/in_parenthesis.sol
    function udvtNamedReturn() public pure {
        MyInt x = myIntFive();
        assert(MyInt.unwrap(x) == 5);
    }

    /// solc: semanticTests/userDefinedValueType/mapping_key.sol
    /// @custom:key box
    function udvtMappingKey() public {
        require(udvtMap[MyInt.wrap(2)] == 0);
        setMyInt(MyInt.wrap(1), 1);
        int r1 = udvtMap[MyInt.wrap(1)];
        assert(r1 == 1);
        setUnwrapped(1, 2);
        int r2 = udvtMap[MyInt.wrap(1)];
        int r3 = udvtMap[MyInt.wrap(2)];
        assert(r2 == 2);
        assert(r3 == 0);
    }

    /// solc: smtCheckerTests/userTypes/mapping_1.sol
    /// @custom:key box
    function udvtMappingUnwritten(int k) public view {
        require(k >= 0 && k < 10);
        require(udvtMap[MyInt.wrap(k)] == 0);
        int r = udvtMap[MyInt.wrap(k)];
        assert(r == 0);
    }

    /// solc: smtCheckerTests/userTypes/simple.sol
    /// solc: semanticTests/userDefinedValueType/simple.sol
    function udvtSimple() public pure {
        int r0 = MyInt.unwrap(myIntDefault());
        assert(r0 == 0);
        (MyInt x, MyInt y) = myIntPair();
        assert(MyInt.unwrap(x) == 1);
        assert(MyInt.unwrap(y) == 1);
    }

    /// solc: smtCheckerTests/userTypes/wrap_unwrap_via_contract_name.sol
    /// solc: semanticTests/userDefinedValueType/wrap_unwrap_via_contract_name.sol
    function udvtViaContractName() public pure {
        uint r1 = ctUnwrap(SolcTypes.CT.wrap(0x42));
        uint r2 = SolcTypes.CT.unwrap(ctWrap(0x42));
        uint r3 = ctRound(0x42);
        uint r4 = SolcTypes.CT.unwrap(ctRoundWrapped(SolcTypes.CT.wrap(0x42)));
        assert(r1 == 0x42);
        assert(r2 == 0x42);
        assert(r3 == 0x42);
        assert(r4 == 0x42);
    }

    /// solc: semanticTests/userDefinedValueType/zero_cost_abstraction_comparison_userdefined.sol
    /// @custom:key box
    function zeroCostUserDefined() public {
        require(udvtX == 0);
        int r0 = MyInt.unwrap(getMyIntX());
        assert(r0 == 0);
        setMyIntX(MyInt.wrap(5));
        int r1 = MyInt.unwrap(getMyIntX());
        assert(r1 == 5);
        int r2 = MyInt.unwrap(addMyInt(MyInt.wrap(200), MyInt.wrap(99)));
        assert(r2 == 299);
    }

    /// solc: semanticTests/userDefinedValueType/zero_cost_abstraction_comparison_elementary.sol
    /// @custom:key box
    function zeroCostElementary() public {
        require(elemX == 0);
        int r0 = getElemX();
        assert(r0 == 0);
        setElemX(5);
        int r1 = getElemX();
        assert(r1 == 5);
        int r2 = addElem(200, 99);
        assert(r2 == 299);
    }

    /// solc: smtCheckerTests/types/array_aliasing_memory_3.sol
    /// @custom:key box
    function aliasingMemoryKeepsStorage() public {
        require(aliasArr.length == 1);
        uint[] memory ma = new uint[](1);
        aliasArr[0] = 42;
        uint[] storage c = aliasArr;
        ma[0] = 2;
        uint[] memory mb = new uint[](1);
        mb[0] = 1;
        assert(aliasArr[0] == 42);
        assert(c[0] == 42);
    }

    /// solc: smtCheckerTests/types/array_aliasing_storage_2.sol
    /// @custom:key box
    function aliasingStorage2(uint x, uint y) public {
        require(x >= 0 && x < 1);
        require(y >= 0 && y < 1);
        require(x < aliasArr2d.length);
        require(y < aliasArr2d.length);
        uint[] memory c = new uint[](1);
        aliasStorage2(aliasArr2d[x], aliasArr2d[y], c);
    }

    /// solc: smtCheckerTests/types/array_aliasing_storage_3.sol
    /// @custom:key box
    function aliasingStorage3(uint x, uint y) public {
        require(x >= 0 && x < 1);
        require(y >= 0 && y < 1);
        require(x < aliasArr2d.length);
        require(y < aliasArr2d.length);
        uint[] memory c = new uint[](1);
        aliasStorage3(aliasArr2d[x], aliasArr2d[y], c);
    }

    /// solc: smtCheckerTests/types/array_branches_1d.sol
    /// @custom:key box
    function arrayBranches1d(uint flag) public pure {
        require(flag <= 1);
        bool t = flag == 1;
        uint[] memory c = new uint[](1);
        c[0] = 0;
        if (t)
            c[0] = 1;
        else
            c[0] = 2;
        assert(c[0] > 0);
    }

    /// solc: smtCheckerTests/types/array_branches_2d.sol
    /// @custom:key box
    function arrayBranches2d(uint flag) public {
        require(flag <= 1);
        bool t = flag == 1;
        require(br2.length > 0);
        require(br2[0].length > 0);
        br2[0][0] = 0;
        if (t)
            br2[0][0] = 1;
        else
            br2[0][0] = 2;
        assert(br2[0][0] > 0);
    }

    /// solc: smtCheckerTests/types/array_branches_3d.sol
    /// @custom:key box
    function arrayBranches3d(uint flag) public {
        require(flag <= 1);
        bool t = flag == 1;
        require(br3.length == 1);
        require(br3[0].length == 1);
        require(br3[0][0].length == 1);
        br3[0][0][0] = 0;
        if (t)
            br3[0][0][0] = 1;
        assert(br3[0][0][0] < 2);
    }

    /// solc: smtCheckerTests/types/array_dynamic_1.sol
    /// @custom:key box
    function arrayDynamic1(uint x, uint y) public {
        require(x >= 0 && x < 4);
        require(y >= 0 && y < 4);
        require(dyn1.length == 4);
        require(x < dyn1.length);
        dyn1[x] = 200;
        require(x == y);
        assert(dyn1[y] > 100);
    }

    /// solc: smtCheckerTests/types/array_dynamic_2.sol
    /// @custom:key box
    function arrayDynamic2(uint x, uint y, uint z, uint t) public view {
        require(x >= 0 && x < 2);
        require(y >= 0 && y < 2);
        require(z >= 0 && z < 2);
        require(t >= 0 && t < 2);
        require(dyn2[x][y] == 200);
        require(x == z && y == t);
        assert(dyn2[z][t] > 100);
    }

    /// solc: smtCheckerTests/types/array_dynamic_3.sol
    /// @custom:key box
    function arrayDynamic3(uint x, uint y, uint z, uint t, uint u, uint v) public view {
        require(x >= 0 && x < 2);
        require(y >= 0 && y < 2);
        require(z >= 0 && z < 2);
        require(t >= 0 && t < 2);
        require(u >= 0 && u < 2);
        require(v >= 0 && v < 2);
        require(x < dyn3.length);
        require(y < dyn3[x].length);
        require(z < dyn3[x][y].length);
        require(dyn3[x][y][z] == 200);
        require(x == t && y == u && z == v);
        assert(dyn3[t][u][v] > 100);
    }

    /// solc: smtCheckerTests/types/array_dynamic_parameter_1.sol
    /// @custom:key box
    function arrayDynamicParameter(uint n, uint x, uint y) public pure {
        require(n >= 1 && n < 4);
        require(x >= 0 && x < 4);
        require(y >= 0 && y < 4);
        uint[] memory arr = new uint[](n);
        require(x < arr.length);
        arr[x] = 200;
        require(x == y);
        assert(arr[y] > 100);
    }

    /// solc: smtCheckerTests/types/array_mapping_aliasing_2.sol
    /// @custom:key box
    function arrayMappingAliasing2(uint x) public {
        require(x >= 0 && x < 1);
        require(severalMaps.length == 1);
        require(severalMaps8.length == 1);
        require(severalMaps3d.length == 1);
        require(severalMaps3d[0].length == 1);
        require(x < severalMaps.length);
        mapAliasDynamic(severalMaps[x]);
    }

    /// solc: smtCheckerTests/types/array_of_addresses.sol
    function arrayOfAddresses() public {
        addrs10 = addrsPay10;
        assert(addrs10[0] == addrsPay10[0]);
    }

    /// solc: smtCheckerTests/types/array_static_1.sol
    /// @custom:key box
    function arrayStatic1(uint x, uint y) public {
        require(x >= 0 && x < 10);
        require(y >= 0 && y < 10);
        require(x < st1.length);
        st1[x] = 200;
        require(x == y);
        assert(st1[y] > 100);
    }

    /// solc: smtCheckerTests/types/array_static_2.sol
    /// @custom:key box
    function arrayStatic2(uint x, uint y, uint z, uint t) public view {
        require(x >= 0 && x < 20);
        require(y >= 0 && y < 10);
        require(z >= 0 && z < 20);
        require(t >= 0 && t < 10);
        require(x < st2.length);
        require(y < st2[x].length);
        require(st2[x][y] == 200);
        require(x == z && y == t);
        assert(st2[z][t] > 100);
    }

    /// solc: smtCheckerTests/types/array_static_3.sol
    /// @custom:key box
    function arrayStatic3(uint x, uint y, uint z, uint t, uint u, uint v) public view {
        require(x >= 0 && x < 30);
        require(y >= 0 && y < 20);
        require(z >= 0 && z < 10);
        require(t >= 0 && t < 30);
        require(u >= 0 && u < 20);
        require(v >= 0 && v < 10);
        require(x < st3.length);
        require(y < st3[x].length);
        require(z < st3[x][y].length);
        require(st3[x][y][z] == 200);
        require(x == t && y == u && z == v);
        assert(st3[t][u][v] > 100);
    }

    /// solc: smtCheckerTests/types/array_static_aliasing_storage_5.sol
    /// @custom:key box
    function arrayStaticAliasingStorage5(uint flag) public {
        require(flag <= 1);
        bool t = flag == 1;
        uint[2] memory c;
        if (t)
            staticAliasStore(b1s, c);
        else
            staticAliasStore(b2s, c);
    }

    /// solc: smtCheckerTests/types/array_static_mapping_aliasing_1.sol
    /// @custom:key box
    function arrayStaticMappingAliasing1(uint x) public {
        require(x >= 0 && x < 2);
        require(x < fixedMaps.length);
        mapAliasFixed1(fixedMaps[x]);
    }

    /// solc: smtCheckerTests/types/array_static_mapping_aliasing_2.sol
    /// @custom:key box
    function arrayStaticMappingAliasing2(uint x) public {
        require(x >= 0 && x < 2);
        mapAliasFixed2(fixedMaps3d[x][0]);
    }

    /// solc: smtCheckerTests/types/static_array_length_2.sol
    function staticArrayLengthReturned() public pure {
        address[2] memory r = returnedFixed();
        assert(r.length == 2);
    }

    /// solc: smtCheckerTests/types/static_array_length_3.sol
    function staticArrayLengthLocal() public pure {
        address[2] memory arr;
        assert(arr.length == 2);
    }

    /// solc: smtCheckerTests/types/static_array_length_4.sol
    function staticArrayLengthInitializer() public view {
        uint r = fixedLen();
        assert(fixedA2.length == 2);
        assert(r == 2);
    }

    /// solc: smtCheckerTests/types/static_array_length_5.sol
    function staticArrayLengthState() public view {
        assert(fixedA2.length == 2);
    }

    /// solc: smtCheckerTests/types/tuple_1_chain_2.sol
    function tupleDoubleParenChain() public pure {
        uint r;
        if (0 == 0)
            ((r)) = 13;
        assert(r == 13);
    }

    /// solc: smtCheckerTests/types/tuple_1_chain_n.sol
    function tupleManyParenChain() public pure {
        uint r;
        if (0 == 0)
            (((((r))))) = 13;
        assert(r == 13);
    }

    /// solc: smtCheckerTests/types/tuple_assignment_array_empty.sol
    /// @custom:key box
    function tupleAssignmentArrayWildcard(uint x, uint y) public {
        require(x >= 0 && x < 2);
        require(y >= 0 && y < 2);
        require(x < tupArr.length);
        require(y < tupArr.length);
        require(x != y);
        (, tupArr[y]) = (2, 4);
        assert(tupArr[y] == 4);
    }

    /// solc: smtCheckerTests/types/tuple_assignment_empty.sol
    function tupleAssignmentWildcard() public pure {
        uint x;
        uint y;
        (x, ) = (2, 4);
        assert(x == 2);
        assert(y == 0);
    }

    /// solc: smtCheckerTests/types/tuple_assignment_multiple_calls.sol
    function tupleAssignmentMultipleCalls() public pure {
        (uint p, uint q) = pairSame(0);
        (uint r, uint s) = pairSame(0);
        assert(p == r && q == s);
    }

    /// solc: smtCheckerTests/types/tuple_declarations_empty.sol
    function tupleDeclarationWildcard() public pure {
        (uint x, ) = (2, 4);
        assert(x == 2);
    }

    /// solc: smtCheckerTests/types/tuple_declarations_function_2.sol
    function tupleDeclarationsFunctionArg() public pure {
        (uint x, bool t, uint y) = tripleTimesTwo(7);
        assert(x == 14);
        assert(t);
        assert(y == 999);
    }

    /// solc: smtCheckerTests/types/tuple_function_3.sol
    function tupleFunctionMiddle() public pure {
        uint x;
        uint y;
        bool t;
        (, t, ) = twoFalseThree();
        assert(x == 0);
        assert(y == 0);
        assert(!t);
    }

    /// solc: smtCheckerTests/types/type_minmax.sol
    function typeMinSigned() public pure {
        int8 int8_min = type(int8).min;
        assert(int8_min == -2**7);
        int16 int16_min = type(int16).min;
        assert(int16_min == -2**15);
        int24 int24_min = type(int24).min;
        assert(int24_min == -2**23);
        int32 int32_min = type(int32).min;
        assert(int32_min == -2**31);
        int64 int64_min = type(int64).min;
        assert(int64_min == -2**63);
        int256 int256_min = type(int256).min;
        assert(int256_min == -2**255);
    }

    /// solc: smtCheckerTests/types/type_minmax.sol
    function typeMaxSigned() public pure {
        int8 int8_max = type(int8).max;
        assert(int8_max == 2**7-1);
        int16 int16_max = type(int16).max;
        assert(int16_max == 2**15-1);
        int24 int24_max = type(int24).max;
        assert(int24_max == 2**23-1);
        int32 int32_max = type(int32).max;
        assert(int32_max == 2**31-1);
        int256 int256_max = type(int256).max;
        assert(int256_max == 2**255-1);
    }

    /// solc: smtCheckerTests/types/type_minmax.sol
    function typeMinUnsigned() public pure {
        uint8 uint8_min = type(uint8).min;
        assert(uint8_min == 0);
        uint16 uint16_min = type(uint16).min;
        assert(uint16_min == 0);
        uint24 uint24_min = type(uint24).min;
        assert(uint24_min == 0);
        uint32 uint32_min = type(uint32).min;
        assert(uint32_min == 0);
        uint256 uint256_min = type(uint256).min;
        assert(uint256_min == 0);
    }

    /// solc: smtCheckerTests/types/type_minmax.sol
    function typeMaxUnsigned() public pure {
        uint8 uint8_max = type(uint8).max;
        assert(uint8_max == 2**8-1);
        uint16 uint16_max = type(uint16).max;
        assert(uint16_max == 2**16-1);
        uint24 uint24_max = type(uint24).max;
        assert(uint24_max == 2**24-1);
        uint32 uint32_max = type(uint32).max;
        assert(uint32_max == 2**32-1);
        uint256 uint256_max = type(uint256).max;
        assert(uint256_max == 2**256-1);
    }

    /// solc: smtCheckerTests/userTypes/modifier_1.sol
    /// @custom:key box
    function udvtModifierArgs(uint x, uint y) public pure sameUnwrapped(T1.wrap(x), T2.wrap(y)) {
        require(x >= 0 && x < 4);
        require(y >= 0 && y < 4);
        assert(x == y);
    }

    /// solc: smtCheckerTests/userTypes/user_type_as_library_constant_1.sol
    function udvtBoolConstants() public pure {
        TB x = TB.wrap(true);
        assert(TB.unwrap(x));
        assert(libZ == 42);
        assert(TB.unwrap(libC));
        assert(TB.unwrap(fileG));
        assert(SolcTypes.X42 == 42);
        assert(TB.unwrap(tbB));
        assert(TB.unwrap(SolcTypes.tbB));
    }

    /// solc: smtCheckerTests/userTypes/user_type_as_mapping_index_1.sol
    /// @custom:key box
    function udvtBoolMappingIndex(uint flag) public {
        require(flag <= 1);
        bool t = flag == 1;
        boolKeyed[SolcTypes.TBool.wrap(true)] = 42;
        boolKeyed[SolcTypes.TBool.wrap(false)] = 2;
        assert(boolKeyed[SolcTypes.TBool.wrap(t)] > 0);
    }

    /// solc: smtCheckerTests/userTypes/user_type_as_mapping_index_2.sol
    /// @custom:key box
    function udvtAddressMappingIndex(uint160 v) public {
        require(v >= 1 && v < 10);
        address p = address(v);
        require(addrKeyed[TAddr.wrap(p)] == 0);
        addrKeyed[TAddr.wrap(address(0))] = 42;
        require(p != address(0));
        assert(addrKeyed[SolcTypes.TAddr.wrap(p)] == 0);
    }
}
