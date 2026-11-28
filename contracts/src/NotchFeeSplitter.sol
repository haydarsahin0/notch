// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

interface IBurnableERC20 is IERC20 {
    function burn(uint256 value) external;
}

/// @title NotchFeeSplitter — Transparent 15% Burn / 85% Founder Fee Splitter for Uniswap v3 fees.
/// @notice Receives collected 1% Uniswap v3 pool fees (NTCH + WETH/ETH):
///           - For NTCH fees: permanently burns 15% on-chain via `burn()`, sends 85% to `feeRecipient`.
///           - For ETH / other ERC-20 fees (e.g. WETH): sends 85% to `feeRecipient` and 15% to `buybackReserve`
///             (which can be swapped for NTCH and burned).
///         Calling `distributeNtch()` / `distributeEth()` is permissionless so anyone can trigger burns.
contract NotchFeeSplitter is Ownable2Step, ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant BPS_DENOMINATOR = 10_000;
    uint256 public constant BURN_BPS = 1_500; // 15%
    uint256 public constant RECIPIENT_BPS = 8_500; // 85%

    IBurnableERC20 public immutable ntchToken;
    address public feeRecipient;
    address public buybackReserve;

    uint256 public totalNtchBurned;
    uint256 public totalNtchSentToRecipient;
    uint256 public totalEthSentToRecipient;
    uint256 public totalEthSentToBuyback;

    event NtchFeesDistributed(uint256 burnedAmount, uint256 recipientAmount);
    event EthFeesDistributed(uint256 buybackAmount, uint256 recipientAmount);
    event TokenFeesDistributed(address indexed token, uint256 buybackAmount, uint256 recipientAmount);
    event FeeRecipientUpdated(address indexed oldRecipient, address indexed newRecipient);
    event BuybackReserveUpdated(address indexed oldReserve, address indexed newReserve);

    error ZeroAddress();
    error NothingToDistribute();
    error EthTransferFailed();

    constructor(
        address initialOwner,
        address ntchTokenAddress,
        address initialFeeRecipient,
        address initialBuybackReserve
    ) Ownable(initialOwner) {
        if (
            ntchTokenAddress == address(0) ||
            initialFeeRecipient == address(0) ||
            initialBuybackReserve == address(0)
        ) {
            revert ZeroAddress();
        }
        ntchToken = IBurnableERC20(ntchTokenAddress);
        feeRecipient = initialFeeRecipient;
        buybackReserve = initialBuybackReserve;
    }

    receive() external payable {}

    /// @notice Update the wallet receiving 85% of collected pool fees.
    function setFeeRecipient(address newRecipient) external onlyOwner {
        if (newRecipient == address(0)) revert ZeroAddress();
        emit FeeRecipientUpdated(feeRecipient, newRecipient);
        feeRecipient = newRecipient;
    }

    /// @notice Update the wallet holding the 15% ETH/WETH buyback-and-burn reserve.
    function setBuybackReserve(address newReserve) external onlyOwner {
        if (newReserve == address(0)) revert ZeroAddress();
        emit BuybackReserveUpdated(buybackReserve, newReserve);
        buybackReserve = newReserve;
    }

    /// @notice Permanently burns 15% of accumulated NTCH fees and sends 85% to `feeRecipient`.
    function distributeNtch() external nonReentrant {
        uint256 bal = ntchToken.balanceOf(address(this));
        if (bal == 0) revert NothingToDistribute();

        uint256 burnAmt = (bal * BURN_BPS) / BPS_DENOMINATOR;
        uint256 recipientAmt = bal - burnAmt;

        totalNtchBurned += burnAmt;
        totalNtchSentToRecipient += recipientAmt;

        if (burnAmt > 0) {
            ntchToken.burn(burnAmt);
        }
        if (recipientAmt > 0) {
            IERC20(address(ntchToken)).safeTransfer(feeRecipient, recipientAmt);
        }

        emit NtchFeesDistributed(burnAmt, recipientAmt);
    }

    /// @notice Sends 85% of accumulated ETH fees to `feeRecipient` and 15% to `buybackReserve`.
    function distributeEth() external nonReentrant {
        uint256 bal = address(this).balance;
        if (bal == 0) revert NothingToDistribute();

        uint256 buybackAmt = (bal * BURN_BPS) / BPS_DENOMINATOR;
        uint256 recipientAmt = bal - buybackAmt;

        totalEthSentToBuyback += buybackAmt;
        totalEthSentToRecipient += recipientAmt;

        (bool ok1, ) = payable(feeRecipient).call{value: recipientAmt}("");
        if (!ok1) revert EthTransferFailed();

        (bool ok2, ) = payable(buybackReserve).call{value: buybackAmt}("");
        if (!ok2) revert EthTransferFailed();

        emit EthFeesDistributed(buybackAmt, recipientAmt);
    }

    /// @notice Split any other ERC-20 fee token (e.g. Base WETH / USDC) 85% to `feeRecipient`, 15% to `buybackReserve`.
    function distributeOtherToken(address tokenAddress) external nonReentrant {
        if (tokenAddress == address(0)) revert ZeroAddress();
        if (tokenAddress == address(ntchToken)) {
            revert ZeroAddress(); // Use distributeNtch() so 15% is burned directly
        }
        IERC20 other = IERC20(tokenAddress);
        uint256 bal = other.balanceOf(address(this));
        if (bal == 0) revert NothingToDistribute();

        uint256 buybackAmt = (bal * BURN_BPS) / BPS_DENOMINATOR;
        uint256 recipientAmt = bal - buybackAmt;

        other.safeTransfer(feeRecipient, recipientAmt);
        other.safeTransfer(buybackReserve, buybackAmt);

        emit TokenFeesDistributed(tokenAddress, buybackAmt, recipientAmt);
    }
}
