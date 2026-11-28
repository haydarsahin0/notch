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
    address public devWallet = makeAddr("devWallet");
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
            devWallet,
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

    function test_FixedSupplyAndAllocationSplit() public view {
        assertEq(token.name(), "NOTCH");
        assertEq(token.symbol(), "NTCH");
        assertEq(token.totalSupply(), 10_000_000 ether);
        assertEq(token.balanceOf(address(giftVault)), 3_000_000 ether);
        assertEq(token.balanceOf(genesisLp), 500_000 ether);
        assertEq(token.balanceOf(devWallet), 500_000 ether);
        assertEq(token.balanceOf(address(lpVault)), 5_000_000 ether);
        assertEq(token.balanceOf(address(vesting)), 1_000_000 ether);
    }

    function test_BuilderSelfClaimAndDirectFounderGift() public {
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _signVoucher(alice, 1001, 55001, 38, deadline);

        vm.prank(alice);
        giftVault.claim(1001, 55001, 38, deadline, sig);
        assertEq(token.balanceOf(alice), 38 ether);
        assertEq(giftVault.repoNotchedStars(55001), 38);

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
        vm.prank(owner);
        vm.expectRevert(
            abi.encodeWithSelector(LiquidityTrancheVault.AmountExceedsTrancheCap.selector, 600_000 ether)
        );
        lpVault.queueTranche(600_000 ether, "too big");

        vm.prank(owner);
        lpVault.queueTranche(500_000 ether, "Upper band 1% Uniswap liquidity");

        vm.expectRevert();
        lpVault.executeTranche();

        vm.warp(block.timestamp + 48 hours);
        lpVault.executeTranche();

        assertEq(token.balanceOf(lpManager), 500_000 ether);
        assertEq(token.balanceOf(address(lpVault)), 4_500_000 ether);
        assertEq(lpVault.tranchesExecuted(), 1);

        vm.prank(owner);
        vm.expectRevert();
        lpVault.queueTranche(500_000 ether, "too early");

        vm.warp(block.timestamp + 30 days);
        vm.prank(owner);
        lpVault.queueTranche(500_000 ether, "Month 2 liquidity");
    }

    function test_FeeSplitterBurns15PercentAndSends85PercentToWallet() public {
        vm.prank(genesisLp);
        token.transfer(address(feeSplitter), 10_000 ether);

        feeSplitter.distributeNtch();

        assertEq(feeSplitter.totalNtchBurned(), 1_500 ether);
        assertEq(token.balanceOf(feeRecipient), 8_500 ether);
        assertEq(token.totalSupply(), 10_000_000 ether - 1_500 ether);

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
        address coinbaseUser = makeAddr("coinbaseUser");
        vm.prank(coinbaseUser);
        NotchGenesisFactory factory = new NotchGenesisFactory(
            coinbaseUser,
            address(0),
            address(0),
            address(0),
            address(0)
        );

        // User receives 500k (5% Genesis LP) + 500k (5% Dev Wallet) = 1,000,000 NTCH immediately
        assertEq(factory.token().totalSupply(), 10_000_000 ether);
        assertEq(factory.token().balanceOf(address(factory.giftVault())), 3_000_000 ether);
        assertEq(factory.token().balanceOf(coinbaseUser), 1_000_000 ether);
        assertEq(factory.token().balanceOf(address(factory.lpVault())), 5_000_000 ether);
        assertEq(factory.token().balanceOf(address(factory.founderVesting())), 1_000_000 ether);

        BuilderGiftVault gv = factory.giftVault();
        vm.prank(coinbaseUser);
        gv.giftToBuilder(bob, 3003, 99001, 25);
        assertEq(factory.token().balanceOf(bob), 25 ether);
    }

    function test_SmartWalletCreate2ProxyDeploy() public {
        address smartWallet = makeAddr("coinbaseSmartWallet");
        address create2Proxy = 0x4e59b44847b379578588920cA78FbF26c0B4956C;

        bytes32 salt = keccak256("notch-test-salt-1");
        bytes memory initcode = abi.encodePacked(
            type(NotchGenesisFactory).creationCode,
            abi.encode(smartWallet, address(0), address(0), address(0), address(0))
        );

        vm.prank(smartWallet);
        (bool ok, bytes memory ret) = create2Proxy.call(abi.encodePacked(salt, initcode));
        assertTrue(ok);
        assertEq(ret.length, 20);

        address deployedFactoryAddr;
        assembly {
            deployedFactoryAddr := shr(96, mload(add(ret, 32)))
        }
        NotchGenesisFactory factory = NotchGenesisFactory(deployedFactoryAddr);

        assertEq(factory.token().balanceOf(smartWallet), 1_000_000 ether);
        assertEq(factory.giftVault().owner(), smartWallet);
        assertEq(factory.lpVault().owner(), smartWallet);
        assertEq(factory.feeSplitter().owner(), smartWallet);
    }
}
