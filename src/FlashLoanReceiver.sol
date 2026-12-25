// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

interface IPool {
    function flashLoanSimple(
        address receiverAddress,
        address asset,
        uint256 amount,
        bytes calldata params,
        uint16 referralCode
    ) external;
}

contract FlashLoanReceiver {
    address public immutable POOL;
    address public immutable owner;

    event FlashLoanExecuted(address asset, uint256 amount, uint256 premium);

    error NotPool();
    error NotOwner();

    constructor(address _pool) {
        POOL = _pool;
        owner = msg.sender;
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    /// @notice Initiate a flash loan
    function executeFlashLoan(address asset, uint256 amount, bytes calldata params) external onlyOwner {
        IPool(POOL)
            .flashLoanSimple(
                address(this),
                asset,
                amount,
                params,
                0 // referral code
            );
    }

    /// @notice Aave calls this back after sending funds
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address, // initiator
        bytes calldata // params
    )
        external
        returns (bool)
    {
        if (msg.sender != POOL) revert NotPool();

        // === YOUR LOGIC HERE ===
        // For this minimal demo, we just hold the borrowed funds momentarily
        // and immediately approve repayment.
        //
        // In a real strategy, this is where you'd:
        // - Execute arbitrage swaps
        // - Refinance debt
        // - Perform any atomic operation
        //
        // The contract must end up with enough of `asset` to repay
        // `amount + premium` by the time this function returns.
        // =======================

        emit FlashLoanExecuted(asset, amount, premium);

        // Approve Pool to pull repayment
        IERC20(asset).approve(POOL, amount + premium);

        return true;
    }

    /// @notice Withdraw any tokens stuck in this contract (after a successful flash loan)
    function withdraw(address asset, address to) external onlyOwner {
        uint256 balance = IERC20(asset).balanceOf(address(this));
        if (balance > 0) {
            IERC20(asset).transfer(to, balance);
        }
    }

    /// @notice Receive ETH if anyone sends it (Aave V3 does not, but just in case)
    receive() external payable {}
}
