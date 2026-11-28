// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

/// @title NOTCH ($NTCH) — Fixed-supply community token on Base for early indie GitHub builders.
/// @notice Hard-capped at 10,000,000 NTCH minted once at deployment.
///         Zero mint function, zero transfer tax (100% Uniswap v3 safe), ERC20Burnable for fee burns.
contract NotchToken is ERC20, ERC20Permit, ERC20Burnable {
    uint256 public constant TOTAL_SUPPLY = 10_000_000 ether;

    uint256 public constant BUILDER_GIFT_ALLOCATION = 3_000_000 ether; // 30%
    uint256 public constant GENESIS_LP_ALLOCATION = 500_000 ether; // 5%
    uint256 public constant LIQUIDITY_TRANCHE_ALLOCATION = 5_500_000 ether; // 55%
    uint256 public constant FOUNDER_VESTING_ALLOCATION = 1_000_000 ether; // 10%

    error ZeroAddress();

    /// @param builderGiftVault 3,000,000 NTCH locked for 5–100 star indie builder gifts (1 Star = 1 NTCH).
    /// @param genesisLpWallet 500,000 NTCH for opening the initial Uniswap v3 (1% fee tier) pool.
    /// @param liquidityTrancheVault 5,500,000 NTCH released in 30-day / 48h-timelocked 500k LP tranches.
    /// @param founderVesting 1,000,000 NTCH locked in a 12-month linear OpenZeppelin VestingWallet.
    constructor(
        address builderGiftVault,
        address genesisLpWallet,
        address liquidityTrancheVault,
        address founderVesting
    ) ERC20("NOTCH", "NTCH") ERC20Permit("NOTCH") {
        if (
            builderGiftVault == address(0) ||
            genesisLpWallet == address(0) ||
            liquidityTrancheVault == address(0) ||
            founderVesting == address(0)
        ) {
            revert ZeroAddress();
        }

        _mint(builderGiftVault, BUILDER_GIFT_ALLOCATION);
        _mint(genesisLpWallet, GENESIS_LP_ALLOCATION);
        _mint(liquidityTrancheVault, LIQUIDITY_TRANCHE_ALLOCATION);
        _mint(founderVesting, FOUNDER_VESTING_ALLOCATION);

        assert(totalSupply() == TOTAL_SUPPLY);
    }
}
