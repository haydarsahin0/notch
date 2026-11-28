// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

/// @title NOTCH ($NTCH) — Fixed-supply community token on Base for early indie GitHub builders.
/// @notice Hard-capped at 10,000,000 NTCH minted once at deployment.
///         Zero mint function, zero transfer tax (100% Uniswap v3/v4 safe), ERC20Burnable.
contract NotchToken is ERC20, ERC20Permit, ERC20Burnable {
    uint256 public constant TOTAL_SUPPLY = 10_000_000 ether;

    uint256 public constant BUILDER_GIFT_ALLOCATION = 3_000_000 ether; // 30%
    uint256 public constant GENESIS_LP_ALLOCATION = 500_000 ether; // 5%
    uint256 public constant DEV_WALLET_ALLOCATION = 500_000 ether; // 5% (immediate builder/dev share)
    uint256 public constant LIQUIDITY_TRANCHE_ALLOCATION = 5_000_000 ether; // 50% (10 x 500k tranches)
    uint256 public constant FOUNDER_VESTING_ALLOCATION = 1_000_000 ether; // 10% (12-month linear vesting)

    error ZeroAddress();

    constructor(
        address builderGiftVault,
        address genesisLpWallet,
        address devWallet,
        address liquidityTrancheVault,
        address founderVesting
    ) ERC20("NOTCH", "NTCH") ERC20Permit("NOTCH") {
        if (
            builderGiftVault == address(0) ||
            genesisLpWallet == address(0) ||
            devWallet == address(0) ||
            liquidityTrancheVault == address(0) ||
            founderVesting == address(0)
        ) {
            revert ZeroAddress();
        }

        _mint(builderGiftVault, BUILDER_GIFT_ALLOCATION);
        _mint(genesisLpWallet, GENESIS_LP_ALLOCATION);
        _mint(devWallet, DEV_WALLET_ALLOCATION);
        _mint(liquidityTrancheVault, LIQUIDITY_TRANCHE_ALLOCATION);
        _mint(founderVesting, FOUNDER_VESTING_ALLOCATION);

        assert(totalSupply() == TOTAL_SUPPLY);
    }
}
