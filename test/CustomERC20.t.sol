// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import { Test } from "forge-std/Test.sol";
import { console } from "forge-std/console.sol";
import { CustomERC20 } from "../contracts/CustomERC20.sol";
import { Error } from "../contracts/libs/Error.sol";
import { Event } from "../contracts/libs/Events.sol";

contract CustomERC20Test is Test {
    // Arrange (as state var)
    CustomERC20 erc20;

    address deployer = address(0x1);
    address account1 = address(0x2);
    address account2 = address(0x3);

    string tokenName = "SPARK";
    string tokenSymbol = "SPK";
    uint8 decimals = 18;

    function setUp() public {
        erc20 = new CustomERC20(tokenName, tokenSymbol, decimals, deployer);
    }

    function testDeployementSetup() public view{
        // setUp()
        assertEq(erc20.name(), tokenName);
        assertEq(erc20.symbol(), tokenSymbol);
        assertEq(erc20.decimals(), decimals);
        assertEq(erc20.totalSupply(), 18000);
        assertEq(erc20.balanceOf(deployer), 18000);
    }

    function testMintShouldRevertIfAddressZero() public {
        // setUp()
        // Arrange
        uint256 amountToMint = 1000 ether;
        address addrZero = address(0x0);
        uint256 totalSupplyBeforeMint = erc20.totalSupply();

        assertEq(erc20.balanceOf(addrZero), 0);

        vm.expectRevert(
            abi.encodeWithSelector(
                Error.InvalidReceiver.selector,
                addrZero
            )
        );

        // ACT
        erc20.testMint(addrZero, amountToMint);

        // Assert
        assertEq(erc20.totalSupply(), totalSupplyBeforeMint);
        assertEq(erc20.balanceOf(addrZero), 0);
    }

    function testMintShouldRevertIfAmountIsLessThanOrEqualToZero() public {
        // Arrange
        uint256 amountToMint = 0;
        uint256 totalSupplyBeforeMint = erc20.totalSupply();

        assertEq(erc20.balanceOf(account1), 0);

        vm.expectRevert(Error.InvalidAmount.selector);

        // ACT
        erc20.testMint(account1, amountToMint);

        // Assert
        assertEq(erc20.totalSupply(), totalSupplyBeforeMint);
        assertEq(erc20.balanceOf(account1), 0);
    }

    function testMintShouldWorkAndBalancesAndTotalSupplyShoulIncrease() public {
        uint256 amountToMint = 0.0000001 ether;
        uint256 totalSupplyBeforeMint = erc20.totalSupply();
        uint256 balanceBeforeMint = erc20.balanceOf(deployer);

        // ACT
        erc20.testMint(deployer, amountToMint);

        // Assert
        assertEq(erc20.totalSupply(), totalSupplyBeforeMint + amountToMint);
        assertEq(erc20.balanceOf(deployer), balanceBeforeMint + amountToMint);
    }

    function testTransferFromShouldWorkWithAvailableBalanceAndAllowance() public {
        uint256 amountToSend = 1 ether;

        // mint
        vm.expectEmit(true, true, false, true);
        emit Event.Transfer(address(erc20), account1, amountToSend);
        
        erc20.testMint(account1, amountToSend);

        uint256 balanceOfSenderBeforeTransfer = erc20.balanceOf(account1);
        uint256 balanceOfReceiverBeforeTransfer = erc20.balanceOf(account2);

        // check if account 1 has sufficient balance
        assertEq(balanceOfSenderBeforeTransfer, amountToSend);
        assertEq(balanceOfReceiverBeforeTransfer, 0);

        vm.startPrank(account2); // setting account2(spender) as msg.sender

        // if indexed = true else false
        //   topic[1], topic[2], value, topic[0]
        vm.expectEmit(true, true, false, true);
        emit Event.Approval(account1, account2, amountToSend);
        // topic[0] = Keccack256(Approval(account1, account2, amountToSend))

        erc20.test_approve(account1, account2, amountToSend);

        vm.expectEmit(true, true, false, true);
        emit Event.Transfer(account1, account2, amountToSend);
        
        erc20.transferFrom(account1, account2, amountToSend);

        vm.stopPrank();

        // Assertions
        assertEq(erc20.balanceOf(account1), balanceOfSenderBeforeTransfer - amountToSend);
        assertEq(erc20.balanceOf(account2), balanceOfReceiverBeforeTransfer + amountToSend);
    } 






function testTransferShouldWork() public {
    uint256 amount = 10 ether;
    vm.prank(deployer);
    erc20.testMint(deployer, amount);

    vm.expectEmit(true, true, false, true);
    emit Event.Transfer(deployer, account1, amount);
    erc20.transfer(deployer, account1, amount);
    assertEq(erc20.balanceOf(account1), amount);
}

function testTransferRevertIfLowBalance() public {
    uint256 amount = 5 ether;
    vm.prank(account1);
    vm.expectRevert(
        abi.encodeWithSelector(Error.InsufficientBalance.selector, account1, 0, amount)
    );
    erc20.transfer(deployer, amount);
}

function testApproveShouldWork() public {
    uint256 amount = 100 ether;
    vm.prank(deployer);
    vm.expectEmit(true, true, false, true);
    emit Event.Approval(deployer, account1, amount);
    erc20.approve(account1, amount);
    assertEq(erc20.allowance(deployer, account1), amount);
}


    
    
}

// TakeHome task
// 1. Transfer
// 2. more Tesct cases for TransferFrom
// 3. burn
// 4. approve
// 5. spendAllowance

// Testing

// pattern (AAA)
// - Arrange
// - Act
// - Assert

// Test fixtures: is a resuable setup code that prepares configuration and data for our testing environment

// vm: representation of the EVM in test suite: 
// is a special interface injected by the testing framework (forge-std/Test.sol) that exposes cheatcodes.

// cheatcodes: are functions you can use in testing to manipulate the EVM state. e.g. creating callers, wraping time and expecting Errors


// setup() // test fixture

// vm.prank(address) == msg.sender
// erc20.transfer()

// vm.prank(address)
// erc20.Allowance()

// vm.prank(address)
// erc20.Approval()

//dead prank

// vm.startPrank(address) == msg.sender
// erc20.Allowance()
// erc20.Approval()
// erc20.Transfer()
// vm.stopPrank()

//dead prank
