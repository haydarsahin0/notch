// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title BuilderGiftVault — Locked 3,000,000 NTCH vault exclusively for 5–100 star indie GitHub repos.
/// @notice Supports two clean flows:
///         1) Developer self-claim via EIP-712 GitHub OAuth voucher (`claim`).
///         2) Direct founder gift from the tracking panel (`giftToBuilder`), strictly bounded by
///            5–100 NTCH per repo, one gift per immutable repoId, daily global cap, and no self-withdrawals.
contract BuilderGiftVault is EIP712, Ownable2Step, Pausable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant MIN_STARS = 5;
    uint256 public constant MAX_STARS = 100;
    uint256 public constant TOKENS_PER_STAR = 1 ether;
    uint256 public constant MAX_REPOS_PER_USER = 3;
    uint256 public constant DAILY_DISTRIBUTION_CAP = 5_000 ether;

    bytes32 public constant CLAIM_TYPEHASH = keccak256(
        "ClaimVoucher(address recipient,uint256 githubUserId,uint256 repoId,uint256 stars,uint256 deadline)"
    );

    IERC20 public token;
    address public immutable deployer;
    address public verifier;

    uint256 public totalReposNotched;
    uint256 public totalTokensGifted;

    mapping(uint256 repoId => bool claimed) public repoNotched;
    mapping(uint256 repoId => uint256 stars) public repoNotchedStars;
    mapping(uint256 githubUserId => uint256 count) public userClaimCount;
    mapping(uint256 dayIndex => uint256 amount) public dailyDistributed;

    event TokenSet(address indexed token);
    event VerifierUpdated(address indexed oldVerifier, address indexed newVerifier);
    event RepoNotched(
        address indexed recipient,
        uint256 indexed githubUserId,
        uint256 indexed repoId,
        uint256 stars,
        uint256 amount,
        bool directGift
    );

    error ZeroAddress();
    error Unauthorized();
    error TokenAlreadySet();
    error TokenNotSet();
    error SelfTransferForbidden();
    error StarsOutOfRange(uint256 stars);
    error RepoAlreadyNotched(uint256 repoId);
    error UserClaimLimitReached(uint256 githubUserId);
    error DailyCapExceeded(uint256 requested, uint256 remainingToday);
    error VoucherExpired(uint256 deadline);
    error InvalidSignature();
    error InsufficientVaultBalance();

    constructor(address initialOwner, address initialVerifier)
        EIP712("NOTCH BuilderGiftVault", "1")
        Ownable(initialOwner)
    {
        if (initialVerifier == address(0)) revert ZeroAddress();
        deployer = msg.sender;
        verifier = initialVerifier;
    }

    function setToken(address tokenAddress) external {
        if (msg.sender != owner() && msg.sender != deployer) revert Unauthorized();
        if (address(token) != address(0)) revert TokenAlreadySet();
        if (tokenAddress == address(0)) revert ZeroAddress();
        token = IERC20(tokenAddress);
        emit TokenSet(tokenAddress);
    }

    function setVerifier(address newVerifier) external onlyOwner {
        if (newVerifier == address(0)) revert ZeroAddress();
        emit VerifierUpdated(verifier, newVerifier);
        verifier = newVerifier;
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    /// @notice Developer self-claim using an EIP-712 signed GitHub OAuth voucher.
    function claim(
        uint256 githubUserId,
        uint256 repoId,
        uint256 stars,
        uint256 deadline,
        bytes calldata signature
    ) external nonReentrant whenNotPaused {
        if (block.timestamp > deadline) revert VoucherExpired(deadline);

        bytes32 structHash = keccak256(
            abi.encode(CLAIM_TYPEHASH, msg.sender, githubUserId, repoId, stars, deadline)
        );
        address recovered = ECDSA.recover(_hashTypedDataV4(structHash), signature);
        if (recovered != verifier) revert InvalidSignature();

        _distribute(msg.sender, githubUserId, repoId, stars, false);
    }

    /// @notice Founder direct gift from the panel (enforces exact same 5–100 star & daily cap rules).
    function giftToBuilder(
        address recipient,
        uint256 githubUserId,
        uint256 repoId,
        uint256 stars
    ) external onlyOwner nonReentrant whenNotPaused {
        _distribute(recipient, githubUserId, repoId, stars, true);
    }

    function _distribute(
        address recipient,
        uint256 githubUserId,
        uint256 repoId,
        uint256 stars,
        bool directGift
    ) internal {
        if (address(token) == address(0)) revert TokenNotSet();
        if (recipient == address(0)) revert ZeroAddress();
        if (recipient == owner() || recipient == verifier) revert SelfTransferForbidden();
        if (stars < MIN_STARS || stars > MAX_STARS) revert StarsOutOfRange(stars);
        if (repoNotched[repoId]) revert RepoAlreadyNotched(repoId);
        if (userClaimCount[githubUserId] >= MAX_REPOS_PER_USER) {
            revert UserClaimLimitReached(githubUserId);
        }

        uint256 amount = stars * TOKENS_PER_STAR;
        uint256 today = block.timestamp / 1 days;
        uint256 usedToday = dailyDistributed[today];
        if (usedToday + amount > DAILY_DISTRIBUTION_CAP) {
            revert DailyCapExceeded(amount, DAILY_DISTRIBUTION_CAP - usedToday);
        }
        if (token.balanceOf(address(this)) < amount) revert InsufficientVaultBalance();

        repoNotched[repoId] = true;
        repoNotchedStars[repoId] = stars;
        userClaimCount[githubUserId] += 1;
        dailyDistributed[today] = usedToday + amount;
        totalReposNotched += 1;
        totalTokensGifted += amount;

        token.safeTransfer(recipient, amount);
        emit RepoNotched(recipient, githubUserId, repoId, stars, amount, directGift);
    }

    function remainingDailyAllowance() external view returns (uint256) {
        uint256 used = dailyDistributed[block.timestamp / 1 days];
        return used >= DAILY_DISTRIBUTION_CAP ? 0 : DAILY_DISTRIBUTION_CAP - used;
    }

    function domainSeparator() external view returns (bytes32) {
        return _domainSeparatorV4();
    }
}
