// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {NotchToken} from "../src/NotchToken.sol";
import {StarClaim} from "../src/StarClaim.sol";
import {FounderVesting} from "../src/FounderVesting.sol";

contract NotchProtocolTest is Test {
    NotchToken public token;
    StarClaim public claim;
    FounderVesting public vesting;

    address public owner = makeAddr("owner");
    address public communityWallet = makeAddr("communityWallet");
    address public founder = makeAddr("founder");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    uint256 internal verifierKey = 0xA11CE;
    address public verifier;

    function setUp() public {
        verifier = vm.addr(verifierKey);

        vm.startPrank(owner);
        claim = new StarClaim(owner, verifier);
        vesting = new FounderVesting(founder, uint64(block.timestamp));

        token = new NotchToken(
            address(claim),
            communityWallet,
            address(vesting)
        );

        claim.setToken(address(token));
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
        assertEq(token.name(), "NOTCH");
        assertEq(token.symbol(), "NTCH");
        assertEq(token.totalSupply(), 10_000_000 ether);
        assertEq(token.balanceOf(address(claim)), 6_500_000 ether);
        assertEq(token.balanceOf(communityWallet), 2_500_000 ether);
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
        assertEq(claim.totalReposNotched(), 1);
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

        bytes memory dupSig = _signVoucher(bob, 2002, 60001, 10, deadline);
        vm.prank(bob);
        vm.expectRevert(abi.encodeWithSelector(StarClaim.RepoAlreadyClaimed.selector, 60001));
        claim.claim(2002, 60001, 10, deadline, dupSig);

        bytes memory fourthSig = _signVoucher(alice, 1001, 60004, 10, deadline);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(StarClaim.UserClaimLimitReached.selector, 1001));
        claim.claim(1001, 60004, 10, deadline, fourthSig);
    }

    function test_DirectGiftTransferFromCommunityWallet() public {
        vm.prank(communityWallet);
        token.transfer(bob, 38 ether);

        assertEq(token.balanceOf(bob), 38 ether);
        assertEq(token.balanceOf(communityWallet), 2_500_000 ether - 38 ether);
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
