// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcConstructorsDeploy {
    enum Choice { GoLeft, GoRight, GoStraight, Sit }

    struct D {
        uint p;
        bool q;
    }

    uint constant X = 56;
    uint8 constant CEXP = uint8(16) ** 2;
    uint8 public constant CPUB = uint8(200) + 200;
    uint8 constant COVF = uint8(200) + 200;
    uint8 constant CREFB = uint8(200) + 200;
    uint8 constant CREFA = CREFB;
    int8 constant CNEG = -int8(-128);
    Choice constant CHOICES = Choice.GoLeft;
    uint immutable atDecl = 2;
    int immutable immX = 1;
    int immutable immY = 3;
    uint immutable delA;
    uint immutable delB = 0x42;
    uint delC;
    uint ci = 1;
    uint ck = 2;
    uint dw;
    int ds;
    bool dflag;
    address dad;
    uint[] darr;
    mapping(uint => uint) dm;
    Choice dchoice;
    D dst;
    uint immutable u;
    bool immutable b;
    address immutable a;
    uint ix;
    uint iy;
    mapping(uint => uint) m1;
    mapping(uint => uint) m2;
    uint public pi;
    uint public pk;

    /// solc: semanticTests/constructor/state_variable_initialization.sol, semanticTests/immutable/{assign_at_declaration,increment_decrement,delete}.sol, semanticTests/constants/{simple_constant_variables_test,constant_variables}.sol, smtCheckerTests/deployment/deploy_trusted_keep_storage_constraints.sol, semanticTests/inheritance/constructor_with_params.sol
    /// @custom:key box
    constructor(uint newI, uint newK) {
        require(newI >= 3 && newI < 100 && newK >= 4 && newK < 100);
        pi = newI;
        pk = newK;
        {
            uint rpi = pi;
            uint rpk = pk;
            assert(rpi == newI);
            assert(rpk == newK);
        }
        ci = ci + ci;
        ck = ck - ci;
        immX--;
        --immX;
        immY++;
        ++immY;
        --immY;
        delete delA;
        delete delB;
        delC = delB * 2 + delA;
        uint ri = ci;
        uint rk = ck;
        assert(ri == 2);
        assert(rk == 0);
        uint ra = atDecl;
        assert(ra == 2);
        int rx = immX;
        int ry = immY;
        int expected = -1;
        assert(rx == expected);
        assert(ry == 4);
        uint da = delA;
        uint db = delB;
        uint dc = delC;
        assert(da == 0);
        assert(db == 0);
        assert(dc == 0);
        uint cx = X;
        Choice cc = CHOICES;
        assert(cx == 56);
        assert(cc == Choice.GoLeft);
        uint rw = dw;
        int rs = ds;
        bool rf = dflag;
        address rad = dad;
        uint rl = darr.length;
        uint rm = dm[5];
        Choice rch = dchoice;
        uint rp = dst.p;
        bool rq = dst.q;
        assert(rw == 0);
        assert(rs == 0);
        assert(rf == false);
        assert(rad == address(0));
        assert(rl == 0);
        assert(rm == 0);
        assert(rch == Choice.GoLeft);
        assert(rp == 0);
        assert(rq == false);
    }

}
