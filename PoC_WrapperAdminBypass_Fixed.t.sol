// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test} from "forge-std/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {LXONWrapperSecureFixed} from "../src/LXONWrapperSecureFixed.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/IAccessControl.sol";

contract MockLXONFixed is ERC20 {
    constructor() ERC20("LXON", "LXON") {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract MockTimelockFixed {
    fallback() external payable {}
}

contract PoC_WrapperAdminBypass_Fixed is Test {
    function test_PoC_adminCannotBypassEscrowTimelock() public {
        address admin = makeAddr("admin");
        

        MockLXONFixed lxon = new MockLXONFixed();
        address tl = address(new MockTimelockFixed());

        vm.prank(admin);
        LXONWrapperSecureFixed w =
            new LXONWrapperSecureFixed(address(lxon), tl, 0);

        bytes32 esc = w.ESCROW_ROLE();
        bytes32 mnt = w.MINTER_ROLE();

        assertFalse(w.hasRole(esc, admin));

        vm.startPrank(admin);

	vm.expectRevert(
    abi.encodeWithSelector(
        IAccessControl.AccessControlUnauthorizedAccount.selector,
        admin,
        esc
    )
);
w.grantRole(esc, admin);

vm.expectRevert(
    abi.encodeWithSelector(
        IAccessControl.AccessControlUnauthorizedAccount.selector,
        admin,
        esc
    )
);
w.grantRole(mnt, admin);
        vm.stopPrank();
    }
}
