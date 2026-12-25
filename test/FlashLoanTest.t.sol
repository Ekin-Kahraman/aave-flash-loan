// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {FlashLoanReceiver} from "../src/FlashLoanReceiver.sol";

interface IERC20 {
    function balanceOf(address) external view returns (uint256);
    function transfer(address, uint256) external returns (bool);
}

contract FlashLoanTest is Test {
    address constant POOL = 0x87870Bca3F3fD6335C3F4ce8392D69350B4fA4E2; // Aave V3 Pool on Mainnet
    address constant USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
    address constant USDC_WHALE = 0x55FE002aefF02F77364de339a1292923A15844B8;

    FlashLoanReceiver receiver;

    function setUp() public {
        string memory rpcUrl = vm.envString("MAINNET_RPC_URL");
        if (vm.envExists("MAINNET_FORK_BLOCK")) {
            vm.createSelectFork(rpcUrl, vm.envUint("MAINNET_FORK_BLOCK"));
        } else {
            vm.createSelectFork(rpcUrl);
        }
        receiver = new FlashLoanReceiver(POOL);
    }

    function test_FlashLoanUSDC() public {
        uint256 borrowAmount = 1_000_000 * 10 ** 6; // 1,000,000 USDC

        // Pre-fund the contract with a small amount to cover the premium
        // Aave V3 flash loan premium is typically 0.05% — for 1M USDC, that's 500 USDC
        uint256 premiumBuffer = 1_000 * 10 ** 6; // 1,000 USDC, plenty for the premium

        vm.prank(USDC_WHALE);
        IERC20(USDC).transfer(address(receiver), premiumBuffer);

        console2.log("Receiver USDC balance before:", IERC20(USDC).balanceOf(address(receiver)));

        // Execute the flash loan
        receiver.executeFlashLoan(USDC, borrowAmount, "");

        console2.log("Receiver USDC balance after:", IERC20(USDC).balanceOf(address(receiver)));

        // The receiver should have premiumBuffer minus the actual premium charged
        uint256 finalBalance = IERC20(USDC).balanceOf(address(receiver));
        assertLt(finalBalance, premiumBuffer);
        assertGt(finalBalance, 0);

        console2.log("Premium paid:", premiumBuffer - finalBalance);
    }
}
