// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {NotchToken} from "../src/NotchToken.sol";
import {BuilderGiftVault} from "../src/BuilderGiftVault.sol";
import {LiquidityTrancheVault} from "../src/LiquidityTrancheVault.sol";
import {NotchFeeSplitter} from "../src/NotchFeeSplitter.sol";
import {FounderVesting} from "../src/FounderVesting.sol";

/// @notice Deploy the complete NOTCH ($NTCH) protocol to Base Mainnet or Base Sepolia.
/// Required env vars:
///   DEPLOYER_PRIVATE_KEY — EOA with ~$5 of ETH on Base
///   VERIFIER_ADDRESS     — Backend EIP-712 signer address (GitHub OAuth verifier)
///   GENESIS_LP_WALLET    — Wallet receiving 500,000 NTCH (5%) to create the initial Uniswap v3 1% pool
///   LP_DESTINATION       — Whitelisted LP manager / locker receiving future 500k liquidity tranches
///   FEE_RECIPIENT        — Your wallet receiving 85% of Uniswap v3 pool fees
///   BUYBACK_RESERVE      — Wallet receiving 15% of ETH/WETH fees for buyback-and-burn
///   FOUNDER_BENEFICIARY  — Beneficiary address for 12-month linear FounderVesting (1,000,000 NTCH)
contract DeployBase is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        address verifier = vm.envAddress("VERIFIER_ADDRESS");
        address genesisLpWallet = vm.envAddress("GENESIS_LP_WALLET");
        address lpDestination = vm.envAddress("LP_DESTINATION");
        address feeRecipient = vm.envAddress("FEE_RECIPIENT");
        address buybackReserve = vm.envAddress("BUYBACK_RESERVE");
        address founderBeneficiary = vm.envAddress("FOUNDER_BENEFICIARY");

        vm.startBroadcast(deployerKey);

        BuilderGiftVault giftVault = new BuilderGiftVault(deployer, verifier);
        LiquidityTrancheVault lpVault = new LiquidityTrancheVault(deployer, lpDestination);
        FounderVesting founderVesting = new FounderVesting(
            founderBeneficiary,
            uint64(block.timestamp)
        );

        NotchToken token = new NotchToken(
            address(giftVault),
            genesisLpWallet,
            address(lpVault),
            address(founderVesting)
        );

        giftVault.setToken(address(token));
        lpVault.setToken(address(token));

        NotchFeeSplitter feeSplitter = new NotchFeeSplitter(
            deployer,
            address(token),
            feeRecipient,
            buybackReserve
        );

        vm.stopBroadcast();

        console2.log("=== NOTCH ($NTCH) Deployment Complete ===");
        console2.log("Chain ID:              ", block.chainid);
        console2.log("NotchToken:            ", address(token));
        console2.log("BuilderGiftVault (3M): ", address(giftVault));
        console2.log("LiquidityVault (5.5M): ", address(lpVault));
        console2.log("FounderVesting (1M):   ", address(founderVesting));
        console2.log("NotchFeeSplitter:      ", address(feeSplitter));
        console2.log("Genesis LP (500k):     ", genesisLpWallet);
        console2.log("Fee Recipient (85%):   ", feeRecipient);
    }
}
