// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/**
 * @title  DarkMatterFarm
 * @author Dark Matter Protocol
 * @notice Singularity staking contract — stake DARK tokens across three
 *         orbit tiers and earn yield proportional to lock period and multiplier.
 *
 * @dev    Tier IDs:
 *           0 = Kuiper Belt    (30  days, 1.0× multiplier)
 *           1 = Asteroid Belt  (90  days, 2.5× multiplier)
 *           2 = Accretion Disk (180 days, 5.0× multiplier)
 *
 *         Yield formula (per second):
 *           pendingYield += amount * baseYieldRateBps * multiplierBps / 1e8
 *
 *         Deployed on XRPL EVM Sidechain Testnet (Chain ID: 1449000)
 */
contract DarkMatterFarm {

    /* ─────────────────────────────────────────────
       CONSTANTS
    ───────────────────────────────────────────── */

    uint8  public constant TIER_COUNT        = 3;
    uint8  public constant TIER_KUIPER       = 0;
    uint8  public constant TIER_ASTEROID     = 1;
    uint8  public constant TIER_ACCRETION    = 2;

    uint256 public constant BPS_DENOMINATOR  = 10_000;

    /* ─────────────────────────────────────────────
       CUSTOM ERRORS
    ───────────────────────────────────────────── */

    error NotOwner();
    error ZeroAddress();
    error ZeroAmount();
    error InvalidTier(uint8 tier);
    error InvalidStake(uint256 stakeId);
    error StakeAlreadyComplete(uint256 stakeId);
    error TierNotActive(uint8 tier);
    error ZeroYield(uint256 stakeId);

    /* ─────────────────────────────────────────────
       STRUCTS
    ───────────────────────────────────────────── */

    struct Tier {
        string  name;
        uint256 lockDays;           // lock period in days
        uint256 multiplierBps;      // yield multiplier in basis points (100 = 1×, 500 = 5×)
        uint256 totalStaked;        // cumulative amount staked in this tier
        uint256 stakeCount;         // number of active stakes in this tier
        bool    active;
    }

    struct Stake {
        uint256 id;
        uint256 amount;             // DARK tokens staked (18-decimal units)
        uint8   tier;
        uint256 stakedAt;           // block.timestamp at stake creation
        uint256 lockEndsAt;         // block.timestamp when lock expires
        uint256 lastClaimed;        // block.timestamp of last yield claim
        bool    complete;           // true after unstake
    }

    /* ─────────────────────────────────────────────
       STATE
    ───────────────────────────────────────────── */

    address public owner;

    /// @dev  baseYieldRateBps: yield accrued per second per unit staked, in bps
    ///       e.g. 1 = 0.0001% per second ≈ 3.15% APY at 1× multiplier
    uint256 public baseYieldRateBps;

    uint256 public totalYieldPaid;

    mapping(uint8   => Tier)  private _tiers;
    mapping(uint256 => Stake) private _stakes;

    uint256 public stakeCount;

    /* ─────────────────────────────────────────────
       EVENTS
    ───────────────────────────────────────────── */

    event Staked(
        uint256 indexed stakeId,
        address indexed staker,
        uint256         amount,
        uint8           tier,
        uint256         lockEndsAt
    );

    event Unstaked(
        uint256 indexed stakeId,
        uint256         amount,
        uint256         yieldEarned,
        uint256         timestamp
    );

    event YieldClaimed(
        uint256 indexed stakeId,
        address indexed staker,
        uint256         amount,
        uint256         timestamp
    );

    event TierMultiplierSet(
        uint8   indexed tier,
        uint256         oldBps,
        uint256         newBps
    );

    event BaseYieldRateSet(
        uint256 oldRate,
        uint256 newRate
    );

    event OwnershipTransferred(
        address indexed previousOwner,
        address indexed newOwner
    );

    /* ─────────────────────────────────────────────
       MODIFIERS
    ───────────────────────────────────────────── */

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier validTier(uint8 tier) {
        if (tier >= TIER_COUNT) revert InvalidTier(tier);
        _;
    }

    modifier validStake(uint256 stakeId) {
        if (stakeId >= stakeCount) revert InvalidStake(stakeId);
        _;
    }

    /* ─────────────────────────────────────────────
       CONSTRUCTOR
    ───────────────────────────────────────────── */

    constructor() {
        owner = msg.sender;
        baseYieldRateBps = 1; // 0.0001% per second ≈ ~3% APY base rate
        _initTiers();
    }

    /* ─────────────────────────────────────────────
       INTERNAL INIT
    ───────────────────────────────────────────── */

    function _initTiers() internal {
        _tiers[TIER_KUIPER]    = Tier("Kuiper Belt",    30,  100,  0, 0, true);
        _tiers[TIER_ASTEROID]  = Tier("Asteroid Belt",  90,  250,  0, 0, true);
        _tiers[TIER_ACCRETION] = Tier("Accretion Disk", 180, 500,  0, 0, true);
    }

    /* ─────────────────────────────────────────────
       WRITE FUNCTIONS — onlyOwner
    ───────────────────────────────────────────── */

    /**
     * @notice Stake DARK tokens into an orbit tier.
     * @param  amount  Token amount in wei (18 decimals).
     * @param  tier    Tier ID: 0 = Kuiper, 1 = Asteroid, 2 = Accretion.
     */
    function stake(uint256 amount, uint8 tier)
        external
        onlyOwner
        validTier(tier)
    {
        if (amount == 0) revert ZeroAmount();
        if (!_tiers[tier].active) revert TierNotActive(tier);

        uint256 id       = stakeCount++;
        uint256 lockEnd  = block.timestamp + _tiers[tier].lockDays * 1 days;

        _stakes[id] = Stake({
            id:          id,
            amount:      amount,
            tier:        tier,
            stakedAt:    block.timestamp,
            lockEndsAt:  lockEnd,
            lastClaimed: block.timestamp,
            complete:    false
        });

        _tiers[tier].totalStaked += amount;
        _tiers[tier].stakeCount++;

        emit Staked(id, msg.sender, amount, tier, lockEnd);
    }

    /**
     * @notice Unstake a position and collect all pending yield.
     * @param  stakeId  The stake ID to close.
     */
    function unstake(uint256 stakeId)
        external
        onlyOwner
        validStake(stakeId)
    {
        Stake storage s = _stakes[stakeId];
        if (s.complete) revert StakeAlreadyComplete(stakeId);

        uint256 yield = _calculateYield(s);

        /* checks-effects-interactions */
        s.complete    = true;
        s.lastClaimed = block.timestamp;

        _tiers[s.tier].totalStaked -= s.amount;
        if (_tiers[s.tier].stakeCount > 0) _tiers[s.tier].stakeCount--;

        totalYieldPaid += yield;

        emit Unstaked(stakeId, s.amount, yield, block.timestamp);
    }

    /**
     * @notice Claim accrued yield on an active stake without closing it.
     * @param  stakeId  The stake ID to claim from.
     */
    function claimYield(uint256 stakeId)
        external
        onlyOwner
        validStake(stakeId)
    {
        Stake storage s = _stakes[stakeId];
        if (s.complete) revert StakeAlreadyComplete(stakeId);

        uint256 yield = _calculateYield(s);
        if (yield == 0) revert ZeroYield(stakeId);

        /* effects */
        s.lastClaimed = block.timestamp;
        totalYieldPaid += yield;

        emit YieldClaimed(stakeId, msg.sender, yield, block.timestamp);
    }

    /**
     * @notice Update the yield multiplier for a tier.
     * @param  tier           Tier ID (0–2).
     * @param  multiplierBps  New multiplier in basis points (100 = 1×).
     */
    function setTierMultiplier(uint8 tier, uint256 multiplierBps)
        external
        onlyOwner
        validTier(tier)
    {
        if (multiplierBps == 0) revert ZeroAmount();
        uint256 old = _tiers[tier].multiplierBps;
        _tiers[tier].multiplierBps = multiplierBps;
        emit TierMultiplierSet(tier, old, multiplierBps);
    }

    /**
     * @notice Update the base yield rate (bps per second per unit staked).
     * @param  ratePerSecondBps  New base rate in basis points.
     */
    function setBaseYieldRate(uint256 ratePerSecondBps)
        external
        onlyOwner
    {
        if (ratePerSecondBps == 0) revert ZeroAmount();
        uint256 old = baseYieldRateBps;
        baseYieldRateBps = ratePerSecondBps;
        emit BaseYieldRateSet(old, ratePerSecondBps);
    }

    /**
     * @notice Transfer contract ownership.
     * @param  newOwner  New owner address (cannot be zero).
     */
    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /* ─────────────────────────────────────────────
       VIEW FUNCTIONS
    ───────────────────────────────────────────── */

    /**
     * @notice Get full details of a stake.
     */
    function getStake(uint256 stakeId)
        external
        view
        validStake(stakeId)
        returns (
            uint256 id,
            uint256 amount,
            uint8   tier,
            uint256 stakedAt,
            uint256 lockEndsAt,
            uint256 lastClaimed,
            bool    complete
        )
    {
        Stake memory s = _stakes[stakeId];
        return (s.id, s.amount, s.tier, s.stakedAt, s.lockEndsAt, s.lastClaimed, s.complete);
    }

    /**
     * @notice Get pending yield for a stake since last claim.
     */
    function getPendingYield(uint256 stakeId)
        external
        view
        validStake(stakeId)
        returns (uint256)
    {
        Stake memory s = _stakes[stakeId];
        if (s.complete) return 0;
        return _calculateYield(s);
    }

    /**
     * @notice Get full details of an orbit tier.
     */
    function getTier(uint8 tier)
        external
        view
        validTier(tier)
        returns (
            string memory name,
            uint256       lockDays,
            uint256       multiplierBps,
            uint256       totalStaked,
            uint256       stakeCountInTier,
            bool          active
        )
    {
        Tier memory t = _tiers[tier];
        return (t.name, t.lockDays, t.multiplierBps, t.totalStaked, t.stakeCount, t.active);
    }

    /**
     * @notice Get total DARK currently staked across all tiers.
     */
    function getTotalStaked() external view returns (uint256 total) {
        for (uint8 i = 0; i < TIER_COUNT; i++) {
            total += _tiers[i].totalStaked;
        }
    }

    /**
     * @notice Get total yield paid out since deployment.
     */
    function getTotalYieldPaid() external view returns (uint256) {
        return totalYieldPaid;
    }

    /* ─────────────────────────────────────────────
       INTERNAL HELPERS
    ───────────────────────────────────────────── */

    /**
     * @dev  yield = amount * elapsed * baseYieldRateBps * multiplierBps / BPS_DENOMINATOR^2
     *       Both bps values are divided out so the result is in the same token units as amount.
     */
    function _calculateYield(Stake memory s) internal view returns (uint256) {
        uint256 elapsed     = block.timestamp - s.lastClaimed;
        uint256 multiplier  = _tiers[s.tier].multiplierBps;
        return (s.amount * elapsed * baseYieldRateBps * multiplier)
            / (BPS_DENOMINATOR * BPS_DENOMINATOR);
    }
}
