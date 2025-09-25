// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import { Error } from "./libs/Error.sol";
import { Event } from "./libs/Events.sol";
import { console } from "forge-std/console.sol";


contract CustomERC20 {
    string private _name;
    string private _symbol;
    uint8 private _decimals;
    uint256 private _totalSupply;

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    constructor(string memory name_, string memory symbol_, uint8 decimals_, address deployer_) {
        _name = name_;
        _symbol = symbol_;
        _decimals = decimals_;

        _mint(deployer_, 1000 * decimals_);
    }

    // Public view functions
    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        address sender = msg.sender;
        _transfer(sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        address owner = msg.sender;
        _approve(owner, spender, amount);
        return true;
    }

    // Transfer from function that uses the allowance mechanism
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        address spender = msg.sender;
        _spendAllowance(from, spender, amount);
        _transfer(from, to, amount);
        return true;
    }

    // // Internal transfer logic
    function _transfer(address from, address to, uint256 amount) internal {
        if (from == address(0)) {
            revert Error.InvalidSender(address(0));
        }
        if (to == address(0)) {
            revert Error.InvalidReceiver(address(0));
        }

        uint256 fromBalance = _balances[from];
        if (fromBalance < amount) {
            revert Error.InsufficientBalance(from, fromBalance, amount);
        }

        unchecked {
            _balances[from] = fromBalance - amount;
            _balances[to] += amount;
        }

        emit Event.Transfer(from, to, amount);
    }

    // // Internal mint function to create tokens
    function _mint(address account, uint256 amount) internal {
        if (account == address(0)) {
            revert Error.InvalidReceiver(address(0));
        }

        if (amount <= 0) {
            revert Error.InvalidAmount();
        }

        _totalSupply += amount;
        _balances[account] += amount;

        emit Event.Transfer(address(this), account, amount);
    }

    // // Internal burn function to destroy tokens
    function _burn(address account, uint256 amount) internal {
        if (account == address(0)) {
            revert Error.InvalidSender(address(0));
        }

        uint256 accountBalance = _balances[account];
        if (accountBalance < amount) {
            revert Error.InsufficientBalance(account, accountBalance, amount);
        }

        unchecked {
            _balances[account] = accountBalance - amount;
            _totalSupply -= amount;
        }

        emit Event.Transfer(account, address(0), amount);
    }

    // // Internal approve function
    function _approve(address owner, address spender, uint256 amount) internal {
        if (owner == address(0)) {
            revert Error.InvalidApprover(address(0));
        }
        if (spender == address(0)) {
            revert Error.InvalidSpender(address(0));
        }

        _allowances[owner][spender] = amount;
        console.log("approved: ", _allowances[owner][spender]);

        emit Event.Approval(owner, spender, amount);
    }

    // // Internal function to spend allowance
    function _spendAllowance(address owner, address spender, uint256 amount) internal {
        uint256 currentAllowance = _allowances[owner][spender];
        console.log("current allowance", currentAllowance);
        if (currentAllowance < amount) {
            revert Error.InsufficientAllowance(spender, currentAllowance, amount);
        }

        unchecked {
            _approve(owner, spender, currentAllowance - amount);
        }
    }


    // test internal functions
    // External function to test _mint
    function testMint(address account, uint256 amount) external {
        _mint(account, amount);
    }

    function testInternalTransfer(address to, uint256 amount) external {
        transfer(to, amount);
    }

    // External function to test _burn
    function testBurn(address account, uint256 amount) external {
        _burn(account, amount);
    }

    // External function to spend allowance
    function testSpendAllowance(address owner, address spender, uint256 amount) external {
        _spendAllowance(owner, spender, amount);
    }

    function test_approve(address owner, address spender, uint256 amount) external {
        _approve(owner, spender, amount);
    }

    function test_transfer(address from, address to, uint256 amount) external {
        _transfer(from, to, amount);
    }
}