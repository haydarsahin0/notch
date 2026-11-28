// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

/// @title NOTCH ($NTCH) — Fixed-supply community token for early indie GitHub builders.
/// @notice Hard-capped at 10,000,000 NTCH minted once at deployment. No mint function exists.
contract NotchToken is ERC20, ERC20Permit, ERC20Burnable {
    uint256 public constant TOTAL_SUPPLY = 10_000_000 ether;

    uint256 public constant STAR_CLAIM_ALLOCATION = 6_500_000 ether; // 65%
    uint256 public constant COMMUNITY_WALLET_ALLOCATION = 2_500_000 ether; // 25%
    uint256 public constant FOUNDER_VESTING_ALLOCATION = 1_000_000 ether; // 10%

    error ZeroAddress();

    /// @param starClaimVault Address receiving the 6,500,000 NTCH pool for 5–100 star repo claims.
    /// @param communityWallet Address receiving the 2,500,000 NTCH pool for direct builder gifts & community treasury.
    /// @param founderVesting Address of the 12-month linear vesting contract receiving 1,000,000 NTCH.
    constructor(
        address starClaimVault,
        address communityWallet,
        address founderVesting
    ) ERC20("NOTCH", "NTCH") ERC20Permit("NOTCH") {
        if (
            starClaimVault == address(0) ||
            communityWallet == address(0) ||
            founderVesting == address(0)
        ) {
            revert ZeroAddress();
        }

        _mint(starClaimVault, STAR_CLAIM_ALLOCATION);
        _mint(communityWallet, COMMUNITY_WALLET_ALLOCATION);
        _mint(founderVesting, FOUNDER_VESTING_ALLOCATION);

        assert(totalSupply() == TOTAL_SUPPLY);
    }
}
