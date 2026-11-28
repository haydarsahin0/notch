// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title StarClaim — 1 Star = 1 STMP genesis claim contract for indie GitHub repos (5–100 stars).
/// @notice Verifies EIP-712 vouchers signed by the GitHub OAuth verifier backend and enforces
///         star bounds, one-claim-per-repo, and per-user anti-sybil caps directly on-chain.
contract StarClaim is EIP712, Ownable2Step, Pausable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant MIN_STARS = 5;
    uint256 public constant MAX_STARS = 100;
    uint256 public constant TOKENS_PER_STAR = 1 ether;
    uint256 public constant MAX_REPOS_PER_USER = 3;

    bytes32 public constant CLAIM_TYPEHASH = keccak256(
        "ClaimVoucher(address recipient,uint256 githubUserId,uint256 repoId,uint256 stars,uint256 deadline)"
    );

    IERC20 public token;
    address public verifier;

    uint256 public totalReposStamped;
    uint256 public totalTokensClaimed;

    mapping(uint256 repoId => bool claimed) public repoClaimed;
    mapping(uint256 githubUserId => uint256 count) public userClaimCount;

    event TokenSet(address indexed token);
    event VerifierUpdated(address indexed oldVerifier, address indexed newVerifier);
    event RepoStamped(
        address indexed recipient,
        uint256 indexed githubUserId,
        uint256 indexed repoId,
        uint256 stars,
        uint256 amount
    );

    error ZeroAddress();
    error TokenAlreadySet();
    error TokenNotSet();
    error StarsOutOfRange(uint256 stars);
    error RepoAlreadyClaimed(uint256 repoId);
    error UserClaimLimitReached(uint256 githubUserId);
    error VoucherExpired(uint256 deadline);
    error InvalidSignature();
    error InsufficientVaultBalance();

    constructor(address initialOwner, address initialVerifier)
        EIP712("STAMP StarClaim", "1")
        Ownable(initialOwner)
    {
        if (initialVerifier == address(0)) revert ZeroAddress();
        verifier = initialVerifier;
    }

    /// @notice One-time binding to the deployed StampToken contract.
    function setToken(address tokenAddress) external onlyOwner {
        if (address(token) != address(0)) revert TokenAlreadySet();
        if (tokenAddress == address(0)) revert ZeroAddress();
        token = IERC20(tokenAddress);
        emit TokenSet(tokenAddress);
    }

    /// @notice Rotate the backend EIP-712 verifier key if needed.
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

    /// @notice Claim 1 STMP per star for an eligible 5–100 star GitHub repository.
    function claim(
        uint256 githubUserId,
        uint256 repoId,
        uint256 stars,
        uint256 deadline,
        bytes calldata signature
    ) external nonReentrant whenNotPaused {
        if (address(token) == address(0)) revert TokenNotSet();
        if (block.timestamp > deadline) revert VoucherExpired(deadline);
        if (stars < MIN_STARS || stars > MAX_STARS) revert StarsOutOfRange(stars);
        if (repoClaimed[repoId]) revert RepoAlreadyClaimed(repoId);
        if (userClaimCount[githubUserId] >= MAX_REPOS_PER_USER) {
            revert UserClaimLimitReached(githubUserId);
        }

        bytes32 structHash = keccak256(
            abi.encode(CLAIM_TYPEHASH, msg.sender, githubUserId, repoId, stars, deadline)
        );
        address recovered = ECDSA.recover(_hashTypedDataV4(structHash), signature);
        if (recovered != verifier) revert InvalidSignature();

        uint256 amount = stars * TOKENS_PER_STAR;
        if (token.balanceOf(address(this)) < amount) revert InsufficientVaultBalance();

        repoClaimed[repoId] = true;
        userClaimCount[githubUserId] += 1;
        totalReposStamped += 1;
        totalTokensClaimed += amount;

        token.safeTransfer(msg.sender, amount);
        emit RepoStamped(msg.sender, githubUserId, repoId, stars, amount);
    }

    function domainSeparator() external view returns (bytes32) {
        return _domainSeparatorV4();
    }
}
