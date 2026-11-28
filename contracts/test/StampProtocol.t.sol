// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {StampToken} from "../src/StampToken.sol";
import {StarClaim} from "../src/StarClaim.sol";
import {RepoStaking} from "../src/RepoStaking.sol";
import {FounderVesting} from "../src/FounderVesting.sol";

contract StampProtocolTest is Test {
    StampToken public token;
    StarClaim public claim;
    RepoStaking public staking;
    FounderVesting public vesting;

    address public owner = makeAddr("owner");
    address public treasury = makeAddr("treasury");
    address public founder = makeAddr("founder");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    uint256 internal verifierKey = 0xA11CE;
    address public verifier;

    function setUp() public {
        verifier = vm.addr(verifierKey);

        vm.startPrank(owner);
        claim = new StarClaim(owner, verifier);
        staking = new RepoStaking(owner);
        vesting = new FounderVesting(founder, uint64(block.timestamp));

        token = new StampToken(
            address(claim),
            address(staking),
            treasury,
            address(vesting)
        );

        claim.setToken(address(token));
        staking.setToken(address(token));
        staking.startRewardEpoch(625_000 ether, 90 days);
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
                claim.CLAIM_TYPEHASH(),
                recipient,
                githubUserId,
                repoId,
                stars,
                deadline
            )
        );
        bytes32 digest = keccak256(
            abi.encodePacked("\x19\x01", claim.domainSeparator(), structHash)
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(verifierKey, digest);
        return abi.encodePacked(r, s, v);
    }

    function test_FixedSupplyAndGenesisSplit() public view {
        assertEq(token.totalSupply(), 10_000_000 ether);
        assertEq(token.balanceOf(address(claim)), 5_000_000 ether);
        assertEq(token.balanceOf(address(staking)), 2_500_000 ether);
        assertEq(token.balanceOf(treasury), 1_500_000 ether);
        assertEq(token.balanceOf(address(vesting)), 1_000_000 ether);
    }

    function test_ClaimOneTokenPerStar() public {
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _signVoucher(alice, 1001, 55001, 42, deadline);

        vm.prank(alice);
        claim.claim(1001, 55001, 42, deadline, sig);

        assertEq(token.balanceOf(alice), 42 ether);
        assertTrue(claim.repoClaimed(55001));
        assertEq(claim.userClaimCount(1001), 1);
        assertEq(claim.totalReposStamped(), 1);
        assertEq(claim.totalTokensClaimed(), 42 ether);
    }

    function test_RejectsStarsBelowFiveOrAboveHundred() public {
        uint256 deadline = block.timestamp + 1 hours;

        bytes memory sigLow = _signVoucher(alice, 1001, 55002, 4, deadline);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(StarClaim.StarsOutOfRange.selector, 4));
        claim.claim(1001, 55002, 4, deadline, sigLow);

        bytes memory sigHigh = _signVoucher(alice, 1001, 55003, 101, deadline);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(StarClaim.StarsOutOfRange.selector, 101));
        claim.claim(1001, 55003, 101, deadline, sigHigh);
    }

    function test_RejectsDuplicateRepoAndEnforcesUserCap() public {
        uint256 deadline = block.timestamp + 1 hours;

        for (uint256 i = 1; i <= 3; i++) {
            bytes memory sig = _signVoucher(alice, 1001, 60000 + i, 10, deadline);
            vm.prank(alice);
            claim.claim(1001, 60000 + i, 10, deadline, sig);
        }
        assertEq(token.balanceOf(alice), 30 ether);

        // Duplicate repoId reverts
        bytes memory dupSig = _signVoucher(bob, 2002, 60001, 10, deadline);
        vm.prank(bob);
        vm.expectRevert(abi.encodeWithSelector(StarClaim.RepoAlreadyClaimed.selector, 60001));
        claim.claim(2002, 60001, 10, deadline, dupSig);

        // 4th repo by same GitHub user reverts
        bytes memory fourthSig = _signVoucher(alice, 1001, 60004, 10, deadline);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(StarClaim.UserClaimLimitReached.selector, 1001));
        claim.claim(1001, 60004, 10, deadline, fourthSig);
    }

    function test_StakeSpotlightSwitchAndEarnRewards() public {
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory sig = _signVoucher(alice, 1001, 70001, 100, deadline);
        vm.prank(alice);
        claim.claim(1001, 70001, 100, deadline, sig);

        // Alice stakes 100 STMP spotlighting Bob's indie repo (70002)
        vm.startPrank(alice);
        token.approve(address(staking), 100 ether);
        staking.stake(100 ether, 70002);
        assertEq(staking.repoSpotlightStake(70002), 100 ether);

        // Switch spotlight to repo 70003
        staking.switchSpotlight(70003);
        assertEq(staking.repoSpotlightStake(70002), 0);
        assertEq(staking.repoSpotlightStake(70003), 100 ether);

        // Advance 1 day and claim staking rewards
        vm.warp(block.timestamp + 1 days);
        uint256 pending = staking.earned(alice);
        assertGt(pending, 0);

        staking.claimRewards();
        assertEq(token.balanceOf(alice), pending);

        // Instant unstake (zero lockup)
        staking.unstake(100 ether);
        assertEq(staking.repoSpotlightStake(70003), 0);
        assertEq(token.balanceOf(alice), pending + 100 ether);
        vm.stopPrank();
    }

    function test_FounderVestingUnlocksLinearlyOverOneYear() public {
        assertEq(vesting.releasable(address(token)), 0);

        vm.warp(block.timestamp + 182.5 days);
        uint256 halfVested = vesting.releasable(address(token));
        assertApproxEqRel(halfVested, 500_000 ether, 0.01e18);

        vm.warp(block.timestamp + 183 days);
        vesting.release(address(token));
        assertEq(token.balanceOf(founder), 1_000_000 ether);
    }
}
