// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {NotchToken} from "./NotchToken.sol";
import {BuilderGiftVault} from "./BuilderGiftVault.sol";
import {LiquidityTrancheVault} from "./LiquidityTrancheVault.sol";
import {NotchFeeSplitter} from "./NotchFeeSplitter.sol";
import {FounderVesting} from "./FounderVesting.sol";

/// @title NotchGenesisFactory — One-click EOA + Smart Wallet (CREATE2) deployer for NOTCH ($NTCH).
/// @notice Compatible with BOTH standard EOA wallets AND ERC-4337 Smart Wallets (Coinbase Smart Wallet)
///         via Base's canonical CREATE2 deployer (0x4e59b44847b379578588920cA78FbF26c0B4956C).
///         Pass `initialOwner` explicitly when deploying via CREATE2 so ownership and the 1,000,000 NTCH
///         initial allocation (5% Genesis LP + 5% Dev Wallet) go straight to your wallet.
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

    /// @notice Pass `initialOwner` (required when deploying via CREATE2 proxy; defaults to msg.sender if 0).
    ///         Pass `address(0)` for any other role to default it to `owner`.
    constructor(
        address initialOwner,
        address verifierAddress,
        address genesisLpWallet,
        address feeRecipient,
        address buybackReserve
    ) {
        address owner = initialOwner == address(0) ? msg.sender : initialOwner;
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
            owner,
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
