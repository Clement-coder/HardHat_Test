// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

library Error {
    // Invalid actions
    error InvalidSender(address sender);
    error InvalidReceiver(address receiver);
    error InvalidApprover(address approver);
    error InvalidSpender(address spender);

    // Token-specific errors
    error InsufficientBalance(address account, uint256 balance, uint256 amount);
    error InsufficientAllowance(address spender, uint256 allowance, uint256 amount);
    error InvalidAmount();
}
