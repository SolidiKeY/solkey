// SPDX-License-Identifier: GPL-2.0-only
pragma solidity ^0.8.0;

contract SolcConstructors {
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

    function value() internal view returns (uint) {
        return msg.value;
    }

    /// solc: semanticTests/immutable/uninitialized.sol
    // open: an immutable is plain storage, so outside the constructor a never-assigned one is unconstrained instead of zero
    function immutableUninitialized() public view {
        uint ru = u;
        bool rb = b;
        address ra = a;
        assert(ru == 0);
        assert(rb == false);
        assert(ra == address(0));
    }

    /// solc: semanticTests/state/msg_value.sol
    // open: a non-payable function does not assume msg.value == 0
    function msgValueZero() public view {
        uint v = value();
        assert(v == 0);
    }

    /// solc: semanticTests/immutable/multiple_initializations.sol
    // open: no rule for a compound assignment used as an expression
    /// @custom:key box
    function multipleInitializationsAssignExpr() public {
        require(ix == 0);
        ix = ix + 1;
        iy = ix += 2;
        uint r = ix;
        uint s = iy;
        assert(r == 3);
        assert(s == 3);
    }

    /// solc: semanticTests/variables/mapping_local_compound_assignment.sol
    // open: a parenthesized assignment as index base, (m = m2)[2] = 21, gets stuck
    /// @custom:key box
    function mappingLocalCompoundAssignment() public {
        require(m1[2] == 0 && m2[1] == 0);
        mapping(uint => uint) storage m = m1;
        m[1] = 42;
        (m = m2)[2] = 21;
        uint ra = m1[1];
        uint rb = m1[2];
        uint rc = m2[1];
        uint rd = m2[2];
        assert(ra == 42);
        assert(rb == 0);
        assert(rc == 0);
        assert(rd == 21);
    }

    /// solc: semanticTests/constants/constant_exponentiation_checked_unchecked.sol
    // open: design-limitation: unbounded integers, the checked uint8 constant 16 ** 2 = 256 does not revert
    /// @custom:key box
    function constantExpChecked() public pure {
        uint8 r = CEXP;
        assert(false);
    }

    /// solc: semanticTests/constants/constant_exponentiation_checked_unchecked.sol
    // open: design-limitation: unbounded integers, the uint8 constant 16 ** 2 read in unchecked does not wrap to 0
    function constantExpUnchecked() public pure {
        uint8 r;
        unchecked {
            r = CEXP;
        }
        assert(r == 0);
    }

    /// solc: semanticTests/constants/constant_public_getter_checked_unchecked.sol
    // open: design-limitation: unbounded integers, the uint8 constant 200 + 200 read in unchecked does not wrap to 0x90
    function constantPublicUnchecked() public pure {
        uint8 r;
        unchecked {
            r = CPUB;
        }
        assert(r == 0x90);
    }

    /// solc: semanticTests/constants/constant_read_checked_then_unchecked.sol
    // open: design-limitation: unbounded integers, the checked uint8 constant 200 + 200 does not revert
    /// @custom:key box
    function constantReadChecked() public pure {
        uint8 r = COVF;
        assert(false);
    }

    /// solc: semanticTests/constants/constant_read_checked_then_unchecked.sol
    // open: design-limitation: unbounded integers, the uint8 constant 200 + 200 read in unchecked does not wrap to 0x90
    function constantReadUnchecked() public pure {
        uint8 r;
        unchecked {
            r = COVF;
        }
        assert(r == 0x90);
    }

    /// solc: semanticTests/constants/constant_referencing_constant_checked_unchecked.sol
    // open: design-limitation: unbounded integers, the uint8 constant 200 + 200 read through another constant in unchecked does not wrap to 0x90
    function constantReferencingUnchecked() public pure {
        uint8 r;
        unchecked {
            r = CREFA;
        }
        assert(r == 0x90);
    }

    /// solc: semanticTests/constants/constant_referencing_constant_checked_unchecked.sol
    // open: design-limitation: unbounded integers, the checked uint8 constant 200 + 200 does not revert
    /// @custom:key box
    function constantReferencingChecked() public pure {
        uint8 r = CREFB;
        assert(false);
    }

    /// solc: semanticTests/constants/constant_unary_minus_checked_unchecked.sol
    // open: design-limitation: unbounded integers, the checked int8 constant -(-128) does not revert
    /// @custom:key box
    function constantUnaryMinusChecked() public pure {
        int8 r = CNEG;
        assert(false);
    }

    /// solc: semanticTests/constants/constant_unary_minus_checked_unchecked.sol
    // open: design-limitation: unbounded integers, the int8 constant -(-128) read in unchecked does not wrap to -128
    function constantUnaryMinusUnchecked() public pure {
        int8 r;
        unchecked {
            r = CNEG;
        }
        int8 expected = -128;
        assert(r == expected);
    }
}
