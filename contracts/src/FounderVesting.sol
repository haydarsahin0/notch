// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {VestingWallet} from "@openzeppelin/contracts/finance/VestingWallet.sol";

/// @title FounderVesting — 12-month linear vesting wallet for the 1,000,000 STMP founder allocation.
/// @notice Uses OpenZeppelin's audited VestingWallet so any developer can verify on BaseScan
///         that the team allocation unlocks linearly over 365 days.
contract FounderVesting is VestingWallet {
    uint64 public constant VESTING_DURATION = 365 days;

    constructor(address beneficiary, uint64 startTimestamp)
        VestingWallet(beneficiary, startTimestamp, VESTING_DURATION)
    {}
}
