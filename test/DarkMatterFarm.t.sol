// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/DarkMatterFarm.sol";

/**
 * @title  DarkMatterFarmTest
 * @notice Full test suite for DarkMatterFarm — 35+ tests.
 *
 * Run:
 *   forge test -vvvv
 *   forge test --match-test test_stake -vvvv
 *   forge test --gas-report
 */
contract DarkMatterFarmTest is Test {

    DarkMatterFarm public farm;
    address public owner;
    address public notOwner;

    // ── CONSTANTS ──────────────────────────────────────────
    uint256 constant AMOUNT_1    = 1_000 ether;
    uint256 constant AMOUNT_BIG  = 1_000_000 ether;
    uint8   constant KUIPER      = 0;
    uint8   constant ASTEROID    = 1;
    uint8   constant ACCRETION   = 2;
    uint8   constant BAD_TIER    = 99;

    // ── SETUP ──────────────────────────────────────────────
    function setUp() public {
        owner    = address(this);
        notOwner = makeAddr("notOwner");
        farm     = new DarkMatterFarm();
    }

    // ── DEPLOYMENT ─────────────────────────────────────────

    function test_deployment_owner() public view {
        assertEq(farm.owner(), owner);
    }

    function test_deployment_baseYieldRate() public view {
        assertEq(farm.baseYieldRateBps(), 1);
    }

    function test_deployment_stakeCountZero() public view {
        assertEq(farm.stakeCount(), 0);
    }

    function test_deployment_totalYieldPaidZero() public view {
        assertEq(farm.getTotalYieldPaid(), 0);
    }

    function test_deployment_tier_kuiper() public view {
        (string memory name, uint256 lockDays, uint256 mult, uint256 staked, uint256 cnt, bool active) = farm.getTier(KUIPER);
        assertEq(name,     "Kuiper Belt");
        assertEq(lockDays, 30);
        assertEq(mult,     100);
        assertEq(staked,   0);
        assertEq(cnt,      0);
        assertTrue(active);
    }

    function test_deployment_tier_asteroid() public view {
        (string memory name, uint256 lockDays, uint256 mult,,,) = farm.getTier(ASTEROID);
        assertEq(name,     "Asteroid Belt");
        assertEq(lockDays, 90);
        assertEq(mult,     250);
    }

    function test_deployment_tier_accretion() public view {
        (string memory name, uint256 lockDays, uint256 mult,,,) = farm.getTier(ACCRETION);
        assertEq(name,     "Accretion Disk");
        assertEq(lockDays, 180);
        assertEq(mult,     500);
    }

    // ── STAKE ──────────────────────────────────────────────

    function test_stake_kuiper_succeeds() public {
        vm.expectEmit(true, true, false, true);
        emit DarkMatterFarm.Staked(0, owner, AMOUNT_1, KUIPER, block.timestamp + 30 days);
        farm.stake(AMOUNT_1, KUIPER);

        assertEq(farm.stakeCount(), 1);

        (uint256 id, uint256 amount, uint8 tier, uint256 stakedAt, uint256 lockEndsAt,, bool complete) =
            farm.getStake(0);

        assertEq(id,         0);
        assertEq(amount,     AMOUNT_1);
        assertEq(tier,       KUIPER);
        assertEq(stakedAt,   block.timestamp);
        assertEq(lockEndsAt, block.timestamp + 30 days);
        assertFalse(complete);
    }

    function test_stake_asteroid_succeeds() public {
        farm.stake(AMOUNT_1, ASTEROID);
        (,,,, uint256 lockEndsAt,,) = farm.getStake(0);
        assertEq(lockEndsAt, block.timestamp + 90 days);
    }

    function test_stake_accretion_succeeds() public {
        farm.stake(AMOUNT_1, ACCRETION);
        (,,,, uint256 lockEndsAt,,) = farm.getStake(0);
        assertEq(lockEndsAt, block.timestamp + 180 days);
    }

    function test_stake_updates_tier_totalStaked() public {
        farm.stake(AMOUNT_1, KUIPER);
        (,,, uint256 staked, uint256 cnt,) = farm.getTier(KUIPER);
        assertEq(staked, AMOUNT_1);
        assertEq(cnt,    1);
    }

    function test_stake_multiple_increments_stakeCount() public {
        farm.stake(AMOUNT_1, KUIPER);
        farm.stake(AMOUNT_1, ASTEROID);
        farm.stake(AMOUNT_1, ACCRETION);
        assertEq(farm.stakeCount(), 3);
    }

    function test_stake_reverts_zeroAmount() public {
        vm.expectRevert(DarkMatterFarm.ZeroAmount.selector);
        farm.stake(0, KUIPER);
    }

    function test_stake_reverts_invalidTier() public {
        vm.expectRevert(abi.encodeWithSelector(DarkMatterFarm.InvalidTier.selector, BAD_TIER));
        farm.stake(AMOUNT_1, BAD_TIER);
    }

    function test_stake_reverts_notOwner() public {
        vm.prank(notOwner);
        vm.expectRevert(DarkMatterFarm.NotOwner.selector);
        farm.stake(AMOUNT_1, KUIPER);
    }

    function test_stake_getTotalStaked() public {
        farm.stake(AMOUNT_1,   KUIPER);
        farm.stake(AMOUNT_BIG, ACCRETION);
        assertEq(farm.getTotalStaked(), AMOUNT_1 + AMOUNT_BIG);
    }

    // ── YIELD ──────────────────────────────────────────────

    function test_yield_accrues_over_time() public {
        farm.stake(AMOUNT_1, KUIPER);
        vm.warp(block.timestamp + 1 days);
        uint256 pending = farm.getPendingYield(0);
        assertGt(pending, 0);
    }

    function test_yield_kuiper_vs_accretion_ratio() public {
        farm.stake(AMOUNT_1, KUIPER);
        farm.stake(AMOUNT_1, ACCRETION);
        vm.warp(block.timestamp + 1 days);
        uint256 kuiperYield    = farm.getPendingYield(0);
        uint256 accretionYield = farm.getPendingYield(1);
        // Accretion multiplier = 500, Kuiper = 100 → ratio should be 5:1
        assertApproxEqRel(accretionYield, kuiperYield * 5, 1e15); // within 0.1%
    }

    function test_yield_zero_for_complete_stake() public {
        farm.stake(AMOUNT_1, KUIPER);
        farm.unstake(0);
        assertEq(farm.getPendingYield(0), 0);
    }

    function test_yield_formula_exact() public {
        // yield = amount * elapsed * baseRate * multiplier / BPS_DENOM^2
        // At 1 bps base, kuiper 100 bps mult:
        // yield = 1000e18 * 1 * 1 * 100 / (10000 * 10000) = 1000e18 / 1e6 = 1e15
        farm.stake(1_000 ether, KUIPER);
        vm.warp(block.timestamp + 1); // 1 second
        uint256 yield = farm.getPendingYield(0);
        assertEq(yield, 1e15); // 1000e18 * 1 * 1 * 100 / 1e8
    }

    // ── CLAIM YIELD ─────────────────────────────────────────

    function test_claimYield_emits_event() public {
        farm.stake(AMOUNT_1, KUIPER);
        vm.warp(block.timestamp + 1 days);
        uint256 expected = farm.getPendingYield(0);

        vm.expectEmit(true, true, false, true);
        emit DarkMatterFarm.YieldClaimed(0, owner, expected, block.timestamp);
        farm.claimYield(0);
    }

    function test_claimYield_resets_pending() public {
        farm.stake(AMOUNT_1, KUIPER);
        vm.warp(block.timestamp + 1 days);
        farm.claimYield(0);
        // 0 seconds elapsed since claim so yield is now 0
        assertEq(farm.getPendingYield(0), 0);
    }

    function test_claimYield_updates_totalYieldPaid() public {
        farm.stake(AMOUNT_1, KUIPER);
        vm.warp(block.timestamp + 1 days);
        uint256 expected = farm.getPendingYield(0);
        farm.claimYield(0);
        assertEq(farm.getTotalYieldPaid(), expected);
    }

    function test_claimYield_reverts_zeroYield() public {
        farm.stake(AMOUNT_1, KUIPER);
        // No time has passed, yield = 0
        vm.expectRevert(abi.encodeWithSelector(DarkMatterFarm.ZeroYield.selector, 0));
        farm.claimYield(0);
    }

    function test_claimYield_reverts_complete() public {
        farm.stake(AMOUNT_1, KUIPER);
        farm.unstake(0);
        vm.expectRevert(abi.encodeWithSelector(DarkMatterFarm.StakeAlreadyComplete.selector, 0));
        farm.claimYield(0);
    }

    function test_claimYield_reverts_notOwner() public {
        farm.stake(AMOUNT_1, KUIPER);
        vm.warp(block.timestamp + 1 days);
        vm.prank(notOwner);
        vm.expectRevert(DarkMatterFarm.NotOwner.selector);
        farm.claimYield(0);
    }

    // ── UNSTAKE ────────────────────────────────────────────

    function test_unstake_marks_complete() public {
        farm.stake(AMOUNT_1, KUIPER);
        farm.unstake(0);
        (,,,,,, bool complete) = farm.getStake(0);
        assertTrue(complete);
    }

    function test_unstake_reduces_tier_totalStaked() public {
        farm.stake(AMOUNT_1, KUIPER);
        farm.unstake(0);
        (,,, uint256 staked,,) = farm.getTier(KUIPER);
        assertEq(staked, 0);
    }

    function test_unstake_emits_event() public {
        farm.stake(AMOUNT_1, KUIPER);
        vm.warp(block.timestamp + 30 days);
        uint256 expectedYield = farm.getPendingYield(0);

        vm.expectEmit(true, false, false, true);
        emit DarkMatterFarm.Unstaked(0, AMOUNT_1, expectedYield, block.timestamp);
        farm.unstake(0);
    }

    function test_unstake_reverts_alreadyComplete() public {
        farm.stake(AMOUNT_1, KUIPER);
        farm.unstake(0);
        vm.expectRevert(abi.encodeWithSelector(DarkMatterFarm.StakeAlreadyComplete.selector, 0));
        farm.unstake(0);
    }

    function test_unstake_reverts_invalidStake() public {
        vm.expectRevert(abi.encodeWithSelector(DarkMatterFarm.InvalidStake.selector, 999));
        farm.unstake(999);
    }

    function test_unstake_reverts_notOwner() public {
        farm.stake(AMOUNT_1, KUIPER);
        vm.prank(notOwner);
        vm.expectRevert(DarkMatterFarm.NotOwner.selector);
        farm.unstake(0);
    }

    // ── ADMIN ──────────────────────────────────────────────

    function test_setTierMultiplier_succeeds() public {
        vm.expectEmit(true, false, false, true);
        emit DarkMatterFarm.TierMultiplierSet(KUIPER, 100, 300);
        farm.setTierMultiplier(KUIPER, 300);
        (,, uint256 mult,,,) = farm.getTier(KUIPER);
        assertEq(mult, 300);
    }

    function test_setTierMultiplier_reverts_zero() public {
        vm.expectRevert(DarkMatterFarm.ZeroAmount.selector);
        farm.setTierMultiplier(KUIPER, 0);
    }

    function test_setTierMultiplier_reverts_notOwner() public {
        vm.prank(notOwner);
        vm.expectRevert(DarkMatterFarm.NotOwner.selector);
        farm.setTierMultiplier(KUIPER, 300);
    }

    function test_setBaseYieldRate_succeeds() public {
        vm.expectEmit(false, false, false, true);
        emit DarkMatterFarm.BaseYieldRateSet(1, 5);
        farm.setBaseYieldRate(5);
        assertEq(farm.baseYieldRateBps(), 5);
    }

    function test_setBaseYieldRate_reverts_zero() public {
        vm.expectRevert(DarkMatterFarm.ZeroAmount.selector);
        farm.setBaseYieldRate(0);
    }

    function test_transferOwnership_succeeds() public {
        vm.expectEmit(true, true, false, false);
        emit DarkMatterFarm.OwnershipTransferred(owner, notOwner);
        farm.transferOwnership(notOwner);
        assertEq(farm.owner(), notOwner);
    }

    function test_transferOwnership_reverts_zeroAddress() public {
        vm.expectRevert(DarkMatterFarm.ZeroAddress.selector);
        farm.transferOwnership(address(0));
    }

    function test_transferOwnership_reverts_notOwner() public {
        vm.prank(notOwner);
        vm.expectRevert(DarkMatterFarm.NotOwner.selector);
        farm.transferOwnership(notOwner);
    }

    // ── FUZZ ───────────────────────────────────────────────

    function testFuzz_stake_anyAmount(uint256 amount) public {
        vm.assume(amount > 0 && amount < type(uint128).max);
        farm.stake(amount, KUIPER);
        (,uint256 staked,,,,,) = farm.getStake(0);
        assertEq(staked, amount);
    }

    function testFuzz_yield_proportional_to_elapsed(uint256 elapsed) public {
        vm.assume(elapsed > 0 && elapsed < 365 days * 10);
        farm.stake(AMOUNT_1, KUIPER);
        vm.warp(block.timestamp + elapsed);
        uint256 yield = farm.getPendingYield(0);
        // yield should be > 0 for any positive elapsed time with non-zero amount
        assertGt(yield, 0);
    }

    // ── INTEGRATION ─────────────────────────────────────────

    function test_integration_fullLifecycle() public {
        // Stake
        farm.stake(AMOUNT_1, ACCRETION);
        assertEq(farm.stakeCount(), 1);
        assertEq(farm.getTotalStaked(), AMOUNT_1);

        // Warp 90 days and claim intermediate yield
        vm.warp(block.timestamp + 90 days);
        uint256 midYield = farm.getPendingYield(0);
        assertGt(midYield, 0);
        farm.claimYield(0);
        assertEq(farm.getTotalYieldPaid(), midYield);

        // Warp another 90 days and unstake
        vm.warp(block.timestamp + 90 days);
        uint256 finalYield = farm.getPendingYield(0);
        farm.unstake(0);
        assertEq(farm.getTotalYieldPaid(), midYield + finalYield);
        assertEq(farm.getTotalStaked(), 0);

        // Verify stake marked complete
        (,,,,,, bool complete) = farm.getStake(0);
        assertTrue(complete);
    }

    function test_integration_multiTier_totalStaked() public {
        farm.stake(100 ether, KUIPER);
        farm.stake(200 ether, ASTEROID);
        farm.stake(300 ether, ACCRETION);
        assertEq(farm.getTotalStaked(), 600 ether);

        farm.unstake(0);
        assertEq(farm.getTotalStaked(), 500 ether);

        farm.unstake(1);
        assertEq(farm.getTotalStaked(), 300 ether);
    }
}
