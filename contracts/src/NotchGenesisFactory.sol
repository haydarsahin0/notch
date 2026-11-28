// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {NotchToken} from "./NotchToken.sol";
import {BuilderGiftVault} from "./BuilderGiftVault.sol";
import {LiquidityTrancheVault} from "./LiquidityTrancheVault.sol";
import {NotchFeeSplitter} from "./NotchFeeSplitter.sol";
import {FounderVesting} from "./FounderVesting.sol";

/// @title NotchGenesisFactory — One-click MetaMask / Remix IDE deployer for the entire NOTCH ($NTCH) suite.
/// @notice Deploy this single contract from Remix IDE with MetaMask on Base Mainnet (Chain ID 8453).
///         In ONE transaction (~$1–2 gas), it deploys and wires all 5 contracts with `msg.sender` as owner:
///           - NotchToken (10,000,000 fixed supply)
///           - BuilderGiftVault (3,000,000 NTCH — 30%)
///           - LiquidityTrancheVault (5,500,000 NTCH — 55%, 48h timelock + 30d cooldown)
///           - FounderVesting (1,000,000 NTCH — 10%, 12-month linear vesting)
///           - NotchFeeSplitter (15% permanent NTCH burn / 85% fee wallet)
///           - Plus sends 500,000 NTCH (5%) directly to `genesisLpWallet` to open the initial Uniswap pool.
contract NotchGenesisFactory {
    NotchToken public immutable token;
    BuilderGiftVault public immutable giftVault;
    LiquidityTrancheVault public immutable lpVault;
    FounderVesting public immutable founderVesting;
    NotchFeeSplitter public immutable feeSplitter;

    event NotchProtocolDeployed(
        address token,
        address giftVault,
        address lpVault,
        address founderVesting,
        address feeSplitter
    );

    /// @notice Pass `address(0)` for any optional wallet to default it to `msg.sender` (your MetaMask address).
    /// @param verifierAddress Backend EIP-712 signer address (pass your MetaMask for now and update later via `setVerifier`).
    /// @param genesisLpWallet Receives 500,000 NTCH (5%) to open the initial Uniswap 1% pool (defaults to msg.sender).
    /// @param feeRecipient Receives 85% of collected Uniswap fees (defaults to msg.sender).
    /// @param buybackReserve Receives 15% of collected ETH/WETH fees for buyback-and-burn (defaults to msg.sender).
    constructor(
        address verifierAddress,
        address genesisLpWallet,
        address feeRecipient,
        address buybackReserve
    ) {
        address owner = msg.sender;
        address verifier = verifierAddress == address(0) ? owner : verifierAddress;
        address lpWallet = genesisLpWallet == address(0) ? owner : genesisLpWallet;
        address feeWallet = feeRecipient == address(0) ? owner : feeRecipient;
        address buybackWallet = buybackReserve == address(0) ? owner : buybackReserve;

        BuilderGiftVault _giftVault = new BuilderGiftVault(owner, verifier);
        LiquidityTrancheVault _lpVault = new LiquidityTrancheVault(owner, lpWallet);
        FounderVesting _founderVesting = new FounderVesting(owner, uint64(block.timestamp));

        NotchToken _token = new NotchToken(
            address(_giftVault),
            lpWallet,
            address(_lpVault),
            address(_founderVesting)
        );

        _giftVault.setToken(address(_token));
        _lpVault.setToken(address(_token));

        NotchFeeSplitter _feeSplitter = new NotchFeeSplitter(
            owner,
            address(_token),
            feeWallet,
            buybackWallet
        );

        giftVault = _giftVault;
        lpVault = _lpVault;
        founderVesting = _founderVesting;
        token = _token;
        feeSplitter = _feeSplitter;

        emit NotchProtocolDeployed(
            address(_token),
            address(_giftVault),
            address(_lpVault),
            address(_founderVesting),
            address(_feeSplitter)
        );
    }
}
