// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

/// @title STAMP ($STMP) — Fixed-supply community token for early indie GitHub builders.
/// @notice Hard-capped at 10,000,000 STMP minted once at deployment. No mint function exists.
contract StampToken is ERC20, ERC20Permit, ERC20Burnable {
    uint256 public constant TOTAL_SUPPLY = 10_000_000 ether;

    uint256 public constant STAR_CLAIM_ALLOCATION = 5_000_000 ether; // 50%
    uint256 public constant STAKING_REWARD_ALLOCATION = 2_500_000 ether; // 25%
    uint256 public constant TREASURY_ALLOCATION = 1_500_000 ether; // 15%
    uint256 public constant FOUNDER_VESTING_ALLOCATION = 1_000_000 ether; // 10%

    error ZeroAddress();

    /// @param starClaimVault Address receiving the 5,000,000 STMP pool for 5–100 star repo claims.
    /// @param stakingPool Address receiving the 2,500,000 STMP pool for staking & spotlight rewards.
    /// @param communityTreasury Address receiving the 1,500,000 STMP community treasury.
    /// @param founderVesting Address of the 12-month linear vesting contract receiving 1,000,000 STMP.
    constructor(
        address starClaimVault,
        address stakingPool,
        address communityTreasury,
        address founderVesting
    ) ERC20("STAMP", "STMP") ERC20Permit("STAMP") {
        if (
            starClaimVault == address(0) ||
            stakingPool == address(0) ||
            communityTreasury == address(0) ||
            founderVesting == address(0)
        ) {
            revert ZeroAddress();
        }

        _mint(starClaimVault, STAR_CLAIM_ALLOCATION);
        _mint(stakingPool, STAKING_REWARD_ALLOCATION);
        _mint(communityTreasury, TREASURY_ALLOCATION);
        _mint(founderVesting, FOUNDER_VESTING_ALLOCATION);

        assert(totalSupply() == TOTAL_SUPPLY);
    }
}
