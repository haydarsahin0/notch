// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {StampToken} from "../src/StampToken.sol";
import {StarClaim} from "../src/StarClaim.sol";
import {FounderVesting} from "../src/FounderVesting.sol";

/// @notice Deploy the STAMP ($STMP) protocol (no staking) to Base Mainnet or Base Sepolia.
/// Required env vars:
///   DEPLOYER_PRIVATE_KEY — EOA with ~$2 of ETH on Base
///   VERIFIER_ADDRESS     — Backend EIP-712 signer address (GitHub OAuth verifier)
///   TREASURY_ADDRESS     — Community / direct-gift wallet address (receives 2,500,000 STMP)
///   FOUNDER_BENEFICIARY  — Beneficiary address for 12-month linear FounderVesting (1,000,000 STMP)
contract DeployBase is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        address verifier = vm.envAddress("VERIFIER_ADDRESS");
        address treasury = vm.envAddress("TREASURY_ADDRESS");
        address founderBeneficiary = vm.envAddress("FOUNDER_BENEFICIARY");

        vm.startBroadcast(deployerKey);

        StarClaim starClaim = new StarClaim(deployer, verifier);
        FounderVesting founderVesting = new FounderVesting(
            founderBeneficiary,
            uint64(block.timestamp)
        );

        StampToken token = new StampToken(
            address(starClaim),
            treasury,
            address(founderVesting)
        );

        starClaim.setToken(address(token));

        vm.stopBroadcast();

        console2.log("=== STAMP ($STMP) Deployment Complete ===");
        console2.log("Chain ID:         ", block.chainid);
        console2.log("StampToken:       ", address(token));
        console2.log("StarClaim:        ", address(starClaim));
        console2.log("FounderVesting:   ", address(founderVesting));
        console2.log("Community Wallet: ", treasury);
        console2.log("Verifier:         ", verifier);
    }
}
