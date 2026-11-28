// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title RepoStaking — Stake STMP to earn non-inflationary pool rewards AND spotlight indie repos.
/// @notice Zero lockup: builders can unstake anytime. Rewards come exclusively from the
///         2,500,000 STMP genesis staking pool distributed over scheduled epochs.
contract RepoStaking is Ownable2Step, ReentrancyGuard {
    using SafeERC20 for IERC20;

    IERC20 public token;

    uint256 public rewardRate; // STMP per second
    uint256 public periodFinish;
    uint256 public lastUpdateTime;
    uint256 public rewardPerTokenStored;
    uint256 public totalStaked;
    uint256 public unallocatedRewards;

    mapping(address user => uint256 balance) public stakedBalance;
    mapping(address user => uint256 repoId) public userSpotlightRepo;
    mapping(uint256 repoId => uint256 totalStake) public repoSpotlightStake;

    mapping(address user => uint256) public userRewardPerTokenPaid;
    mapping(address user => uint256) public rewards;

    event TokenSet(address indexed token);
    event EpochStarted(uint256 reward, uint256 duration, uint256 rewardRate);
    event Staked(address indexed user, uint256 amount, uint256 indexed spotlightRepoId);
    event Unstaked(address indexed user, uint256 amount, uint256 indexed spotlightRepoId);
    event SpotlightSwitched(address indexed user, uint256 indexed oldRepoId, uint256 indexed newRepoId, uint256 stakeWeight);
    event RewardClaimed(address indexed user, uint256 reward);

    error ZeroAddress();
    error TokenAlreadySet();
    error TokenNotSet();
    error ZeroAmount();
    error InsufficientStake();
    error InvalidDuration();
    error InsufficientRewardPool();

    constructor(address initialOwner) Ownable(initialOwner) {}

    /// @notice One-time binding to StampToken after genesis mint.
    function setToken(address tokenAddress) external onlyOwner {
        if (address(token) != address(0)) revert TokenAlreadySet();
        if (tokenAddress == address(0)) revert ZeroAddress();
        token = IERC20(tokenAddress);
        unallocatedRewards = token.balanceOf(address(this));
        emit TokenSet(tokenAddress);
    }

    /// @notice Activate a reward epoch from the pre-funded 2.5M STMP pool (e.g. 90 or 365 days).
    function startRewardEpoch(uint256 rewardAmount, uint256 durationSeconds) external onlyOwner {
        if (address(token) == address(0)) revert TokenNotSet();
        if (durationSeconds == 0) revert InvalidDuration();
        if (rewardAmount == 0) revert ZeroAmount();

        _updateReward(address(0));

        uint256 leftover = 0;
        if (block.timestamp < periodFinish) {
            leftover = (periodFinish - block.timestamp) * rewardRate;
        }

        // Sync available non-staked balance in case extra rewards were sent in
        uint256 contractRewardBalance = token.balanceOf(address(this)) - totalStaked;
        if (rewardAmount + leftover > contractRewardBalance) revert InsufficientRewardPool();

        rewardRate = (rewardAmount + leftover) / durationSeconds;
        if (rewardRate == 0) revert ZeroAmount();

        unallocatedRewards = contractRewardBalance - (rewardAmount + leftover);
        lastUpdateTime = block.timestamp;
        periodFinish = block.timestamp + durationSeconds;

        emit EpochStarted(rewardAmount, durationSeconds, rewardRate);
    }

    /// @notice Stake STMP and optionally direct spotlight weight to an indie GitHub repoId.
    function stake(uint256 amount, uint256 spotlightRepoId) external nonReentrant {
        if (address(token) == address(0)) revert TokenNotSet();
        if (amount == 0) revert ZeroAmount();
        _updateReward(msg.sender);

        uint256 prevRepo = userSpotlightRepo[msg.sender];
        uint256 prevBal = stakedBalance[msg.sender];

        if (prevBal > 0 && prevRepo != spotlightRepoId) {
            if (prevRepo != 0) repoSpotlightStake[prevRepo] -= prevBal;
            if (spotlightRepoId != 0) repoSpotlightStake[spotlightRepoId] += prevBal;
            emit SpotlightSwitched(msg.sender, prevRepo, spotlightRepoId, prevBal);
        }

        userSpotlightRepo[msg.sender] = spotlightRepoId;
        stakedBalance[msg.sender] = prevBal + amount;
        totalStaked += amount;
        if (spotlightRepoId != 0) {
            repoSpotlightStake[spotlightRepoId] += amount;
        }

        token.safeTransferFrom(msg.sender, address(this), amount);
        emit Staked(msg.sender, amount, spotlightRepoId);
    }

    /// @notice Switch which indie GitHub repo your staked STMP spotlights without unstaking.
    function switchSpotlight(uint256 newRepoId) external nonReentrant {
        uint256 bal = stakedBalance[msg.sender];
        if (bal == 0) revert InsufficientStake();
        uint256 oldRepo = userSpotlightRepo[msg.sender];
        if (oldRepo == newRepoId) return;

        if (oldRepo != 0) repoSpotlightStake[oldRepo] -= bal;
        if (newRepoId != 0) repoSpotlightStake[newRepoId] += bal;
        userSpotlightRepo[msg.sender] = newRepoId;

        emit SpotlightSwitched(msg.sender, oldRepo, newRepoId, bal);
    }

    /// @notice Unstake STMP anytime with zero lockup.
    function unstake(uint256 amount) external nonReentrant {
        if (amount == 0) revert ZeroAmount();
        uint256 bal = stakedBalance[msg.sender];
        if (bal < amount) revert InsufficientStake();
        _updateReward(msg.sender);

        stakedBalance[msg.sender] = bal - amount;
        totalStaked -= amount;

        uint256 repoId = userSpotlightRepo[msg.sender];
        if (repoId != 0) {
            repoSpotlightStake[repoId] -= amount;
        }
        if (stakedBalance[msg.sender] == 0) {
            userSpotlightRepo[msg.sender] = 0;
        }

        token.safeTransfer(msg.sender, amount);
        emit Unstaked(msg.sender, amount, repoId);
    }

    /// @notice Claim accrued staking rewards.
    function claimRewards() external nonReentrant {
        _updateReward(msg.sender);
        uint256 reward = rewards[msg.sender];
        if (reward == 0) return;

        rewards[msg.sender] = 0;
        token.safeTransfer(msg.sender, reward);
        emit RewardClaimed(msg.sender, reward);
    }

    function lastTimeRewardApplicable() public view returns (uint256) {
        return block.timestamp < periodFinish ? block.timestamp : periodFinish;
    }

    function rewardPerToken() public view returns (uint256) {
        if (totalStaked == 0) return rewardPerTokenStored;
        return rewardPerTokenStored + (
            (lastTimeRewardApplicable() - lastUpdateTime) * rewardRate * 1e18
        ) / totalStaked;
    }

    function earned(address account) public view returns (uint256) {
        return (
            (stakedBalance[account] * (rewardPerToken() - userRewardPerTokenPaid[account])) / 1e18
        ) + rewards[account];
    }

    function _updateReward(address account) internal {
        rewardPerTokenStored = rewardPerToken();
        lastUpdateTime = lastTimeRewardApplicable();
        if (account != address(0)) {
            rewards[account] = earned(account);
            userRewardPerTokenPaid[account] = rewardPerTokenStored;
        }
    }
}
