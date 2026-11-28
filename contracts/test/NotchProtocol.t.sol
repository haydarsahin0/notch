// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {NotchToken} from "../src/NotchToken.sol";
import {BuilderGiftVault} from "../src/BuilderGiftVault.sol";
import {LiquidityTrancheVault} from "../src/LiquidityTrancheVault.sol";
import {NotchFeeSplitter} from "../src/NotchFeeSplitter.sol";
import {FounderVesting} from "../src/FounderVesting.sol";
import {NotchGenesisFactory} from "../src/NotchGenesisFactory.sol";

contract NotchProtocolTest is Test {
    NotchToken public token;
    BuilderGiftVault public giftVault;
    LiquidityTrancheVault public lpVault;
    NotchFeeSplitter public feeSplitter;
    FounderVesting public vesting;

    address public owner = makeAddr("owner");
    address public genesisLp = makeAddr("genesisLp");
    address public lpManager = makeAddr("lpManager");
    address public feeRecipient = makeAddr("feeRecipient");
    address public buybackReserve = makeAddr("buybackReserve");
    address public founder = makeAddr("founder");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    uint256 internal verifierKey = 0xA11CE;
    address public verifier;

    function setUp() public {
        verifier = vm.addr(verifierKey);

        vm.startPrank(owner);
        giftVault = new BuilderGiftVault(owner, verifier);
        lpVault = new LiquidityTrancheVault(owner, lpManager);
        vesting = new FounderVesting(founder, uint64(block.timestamp));

        token = new NotchToken(
            address(giftVault),
            genesisLp,
            address(lpVault),
            address(vesting)
        );

        giftVault.setToken(address(token));
        lpVault.setToken(address(token));

        feeSplitter = new NotchFeeSplitter(
            owner,
            address(token),
            feeRecipient,
            buybackReserve
        );
        vm.stopPrank();
    }

    function _signVoucher(
        address recipient,
        uint256 githubUserId,
        uint256 repoId,
        uint256 stars,
        uint256 deadline
    ) internal view returns (bytes memory) {
        bytes32 structHash = keccak256(
            abi.encode(
                giftVault.CLAIM_TYPEHASH(),
                recipient,
                githubUserId,
                repoId,
                stars,
                deadline
            )
        );
        bytes32 digest = keccak256(
            abi.encodePacked("\x19\x01", giftVault.domainSeparator(), structHash)
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(verifierKey, digest);
        return abi.encodePacked(r, s, v);
    }

    function test_FixedSupplyAnd30_60_10Split() public view {
        assertEq(token.name(), "NOTCH");
        assertEq(token.symbol(), "NTCH");
        assertEq(token.totalSupply(), 10_000_000 ether);
        assertEq(token.balanceOf(address(giftVault)), 3_000_000 ether);
        assertEq(token.balanceOf(genesisLp), 500_000 ether);
        assertEq(token.balanceOf(address(lpVault)), 5_500_000 ether);
        assertEq(token.balanceOf(address(vesting)), 1_000_000 ether);
    }

    function test_BuilderSelfClaimAndDirectFounderGift() public {
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _signVoucher(alice, 1001, 55001, 38, deadline);

        vm.prank(alice);
        giftVault.claim(1001, 55001, 38, deadline, sig);
        assertEq(token.balanceOf(alice), 38 ether);
        assertEq(giftVault.repoNotchedStars(55001), 38);

        // Founder direct gift from panel to Bob (46 stars)
        vm.prank(owner);
        giftVault.giftToBuilder(bob, 2002, 55002, 46);
        assertEq(token.balanceOf(bob), 46 ether);
        assertEq(giftVault.totalReposNotched(), 2);
        assertEq(giftVault.totalTokensGifted(), 84 ether);
    }

    function test_GiftVaultPreventsFounderSelfWithdrawalAndBounds() public {
        vm.startPrank(owner);
        vm.expectRevert(BuilderGiftVault.SelfTransferForbidden.selector);
        giftVault.giftToBuilder(owner, 999, 77001, 50);

        vm.expectRevert(abi.encodeWithSelector(BuilderGiftVault.StarsOutOfRange.selector, 4));
        giftVault.giftToBuilder(alice, 1001, 77002, 4);

        vm.expectRevert(abi.encodeWithSelector(BuilderGiftVault.StarsOutOfRange.selector, 101));
        giftVault.giftToBuilder(alice, 1001, 77003, 101);
        vm.stopPrank();
    }

    function test_LiquidityTrancheTimelockAndCooldown() public {
        // Cannot exceed 500k per tranche
        vm.prank(owner);
        vm.expectRevert(
            abi.encodeWithSelector(LiquidityTrancheVault.AmountExceedsTrancheCap.selector, 600_000 ether)
        );
        lpVault.queueTranche(600_000 ether, "too big");

        // Queue valid 500k tranche -> must wait 48 hours
        vm.prank(owner);
        lpVault.queueTranche(500_000 ether, "Upper band 1% Uniswap v3 liquidity");

        vm.expectRevert();
        lpVault.executeTranche();

        vm.warp(block.timestamp + 48 hours);
        lpVault.executeTranche();

        assertEq(token.balanceOf(lpManager), 500_000 ether);
        assertEq(token.balanceOf(address(lpVault)), 5_000_000 ether);
        assertEq(lpVault.tranchesExecuted(), 1);

        // Cannot queue next tranche before 30 days pass
        vm.prank(owner);
        vm.expectRevert();
        lpVault.queueTranche(500_000 ether, "too early");

        vm.warp(block.timestamp + 30 days);
        vm.prank(owner);
        lpVault.queueTranche(500_000 ether, "Month 2 liquidity");
    }

    function test_FeeSplitterBurns15PercentAndSends85PercentToWallet() public {
        // Simulate 10,000 NTCH in collected Uniswap v3 fees arriving at NotchFeeSplitter
        vm.prank(genesisLp);
        token.transfer(address(feeSplitter), 10_000 ether);

        // Permissionless trigger
        feeSplitter.distributeNtch();

        // 15% (1,500 NTCH) permanently burned, 85% (8,500 NTCH) sent to feeRecipient
        assertEq(feeSplitter.totalNtchBurned(), 1_500 ether);
        assertEq(token.balanceOf(feeRecipient), 8_500 ether);
        assertEq(token.totalSupply(), 10_000_000 ether - 1_500 ether);

        // Simulate 1 ETH in collected Uniswap v3 fees -> 85% to feeRecipient, 15% to buybackReserve
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        (bool ok, ) = address(feeSplitter).call{value: 1 ether}("");
        assertTrue(ok);

        feeSplitter.distributeEth();
        assertEq(feeRecipient.balance, 0.85 ether);
        assertEq(buybackReserve.balance, 0.15 ether);
    }

    function test_FounderVestingUnlocksLinearlyOverOneYear() public {
        assertEq(vesting.releasable(address(token)), 0);
        vm.warp(block.timestamp + 365 days);
        vesting.release(address(token));
        assertEq(token.balanceOf(founder), 1_000_000 ether);
    }

    function test_OneClickGenesisFactoryDeploy() public {
        address metamaskUser = makeAddr("metamaskUser");
        vm.prank(metamaskUser);
        NotchGenesisFactory factory = new NotchGenesisFactory(
            address(0),
            address(0),
            address(0),
            address(0)
        );

        assertEq(factory.token().totalSupply(), 10_000_000 ether);
        assertEq(factory.token().balanceOf(address(factory.giftVault())), 3_000_000 ether);
        assertEq(factory.token().balanceOf(metamaskUser), 500_000 ether);
        assertEq(factory.token().balanceOf(address(factory.lpVault())), 5_500_000 ether);
        assertEq(factory.token().balanceOf(address(factory.founderVesting())), 1_000_000 ether);
        assertEq(factory.giftVault().owner(), metamaskUser);
        assertEq(factory.lpVault().owner(), metamaskUser);
        assertEq(factory.feeSplitter().owner(), metamaskUser);

        // User can immediately gift from BuilderGiftVault to a real builder
        BuilderGiftVault gv = factory.giftVault();
        vm.prank(metamaskUser);
        gv.giftToBuilder(bob, 3003, 99001, 25);
        assertEq(factory.token().balanceOf(bob), 25 ether);
    }
}
