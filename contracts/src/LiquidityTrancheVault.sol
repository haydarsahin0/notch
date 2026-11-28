// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title LiquidityTrancheVault — Democratic, anti-manipulation liquidity drip for Uniswap v3.
/// @notice Holds 5,500,000 NTCH (11 tranches of 500,000 NTCH).
///         Hard on-chain protections against surprise dumps:
///           1) Max 500,000 NTCH (5% supply) per tranche.
///           2) Minimum 30-day cooldown between releases.
///           3) Mandatory 48-hour public queue (timelock) before execution.
///           4) Can ONLY transfer to the whitelisted `lpDestination` (liquidity manager / locker).
contract LiquidityTrancheVault is Ownable2Step, ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant MAX_TRANCHE_AMOUNT = 500_000 ether;
    uint256 public constant MIN_RELEASE_INTERVAL = 30 days;
    uint256 public constant QUEUE_TIMELOCK = 48 hours;

    IERC20 public token;
    address public immutable deployer;
    address public lpDestination;

    uint256 public lastReleaseTime;
    uint256 public totalReleased;
    uint256 public tranchesExecuted;

    // Pending 48h queued release
    uint256 public queuedAmount;
    uint256 public queuedUnlockTime;
    string public queuedNote;

    // Pending 48h destination change
    address public pendingLpDestination;
    uint256 public lpDestUnlockTime;

    event TokenSet(address indexed token);
    event TrancheQueued(uint256 amount, uint256 unlockTime, string note);
    event TrancheCancelled(uint256 amount);
    event TrancheExecuted(address indexed destination, uint256 amount, uint256 trancheNumber);
    event LpDestinationQueued(address indexed newDestination, uint256 unlockTime);
    event LpDestinationUpdated(address indexed oldDestination, address indexed newDestination);

    error ZeroAddress();
    error Unauthorized();
    error TokenAlreadySet();
    error TokenNotSet();
    error AmountExceedsTrancheCap(uint256 amount);
    error ZeroAmount();
    error CooldownActive(uint256 nextAllowedTime);
    error TrancheAlreadyQueued();
    error NoTrancheQueued();
    error TimelockNotExpired(uint256 unlockTime);
    error InsufficientBalance();

    constructor(address initialOwner, address initialLpDestination) Ownable(initialOwner) {
        if (initialLpDestination == address(0)) revert ZeroAddress();
        deployer = msg.sender;
        lpDestination = initialLpDestination;
    }

    function setToken(address tokenAddress) external {
        if (msg.sender != owner() && msg.sender != deployer) revert Unauthorized();
        if (address(token) != address(0)) revert TokenAlreadySet();
        if (tokenAddress == address(0)) revert ZeroAddress();
        token = IERC20(tokenAddress);
        emit TokenSet(tokenAddress);
    }

    /// @notice Publicly announce a liquidity top-up 48 hours in advance.
    function queueTranche(uint256 amount, string calldata note) external onlyOwner {
        if (address(token) == address(0)) revert TokenNotSet();
        if (amount == 0) revert ZeroAmount();
        if (amount > MAX_TRANCHE_AMOUNT) revert AmountExceedsTrancheCap(amount);
        if (queuedAmount != 0) revert TrancheAlreadyQueued();
        if (lastReleaseTime != 0 && block.timestamp < lastReleaseTime + MIN_RELEASE_INTERVAL) {
            revert CooldownActive(lastReleaseTime + MIN_RELEASE_INTERVAL);
        }
        if (token.balanceOf(address(this)) < amount) revert InsufficientBalance();

        queuedAmount = amount;
        queuedUnlockTime = block.timestamp + QUEUE_TIMELOCK;
        queuedNote = note;

        emit TrancheQueued(amount, queuedUnlockTime, note);
    }

    /// @notice Cancel a queued tranche before execution if market conditions change.
    function cancelQueuedTranche() external onlyOwner {
        if (queuedAmount == 0) revert NoTrancheQueued();
        uint256 cancelled = queuedAmount;
        queuedAmount = 0;
        queuedUnlockTime = 0;
        queuedNote = "";
        emit TrancheCancelled(cancelled);
    }

    /// @notice Execute the queued liquidity tranche after the 48-hour public notice passes.
    function executeTranche() external nonReentrant {
        if (queuedAmount == 0) revert NoTrancheQueued();
        if (block.timestamp < queuedUnlockTime) revert TimelockNotExpired(queuedUnlockTime);
        if (lastReleaseTime != 0 && block.timestamp < lastReleaseTime + MIN_RELEASE_INTERVAL) {
            revert CooldownActive(lastReleaseTime + MIN_RELEASE_INTERVAL);
        }

        uint256 amount = queuedAmount;
        queuedAmount = 0;
        queuedUnlockTime = 0;
        queuedNote = "";

        lastReleaseTime = block.timestamp;
        totalReleased += amount;
        tranchesExecuted += 1;

        token.safeTransfer(lpDestination, amount);
        emit TrancheExecuted(lpDestination, amount, tranchesExecuted);
    }

    /// @notice Queue a new LP destination with a mandatory 48-hour public timelock.
    function queueLpDestination(address newDestination) external onlyOwner {
        if (newDestination == address(0)) revert ZeroAddress();
        pendingLpDestination = newDestination;
        lpDestUnlockTime = block.timestamp + QUEUE_TIMELOCK;
        emit LpDestinationQueued(newDestination, lpDestUnlockTime);
    }

    function executeLpDestination() external onlyOwner {
        if (pendingLpDestination == address(0)) revert ZeroAddress();
        if (block.timestamp < lpDestUnlockTime) revert TimelockNotExpired(lpDestUnlockTime);
        address old = lpDestination;
        lpDestination = pendingLpDestination;
        pendingLpDestination = address(0);
        lpDestUnlockTime = 0;
        emit LpDestinationUpdated(old, lpDestination);
    }
}
