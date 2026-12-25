# Aave V3 flash loan

A [Solidity receiver](src/FlashLoanReceiver.sol) borrows USDC from Aave V3 and
approves repayment of the loan plus the premium in the same transaction.

The [Foundry test](test/FlashLoanTest.t.sol) borrows 1,000,000 USDC on a local
fork of Ethereum mainnet. In one run, the receiver started with 1,000 USDC
and had 500 USDC left after paying the premium.

## Run the fork test

Install Foundry and set `MAINNET_RPC_URL` to an Ethereum mainnet RPC endpoint.

```sh
git submodule update --init --recursive
forge test --match-test test_FlashLoanUSDC -vv
```

The test prints the balances and premium paid. It broadcasts no transactions.
