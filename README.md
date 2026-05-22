# ☠ DARK MATTER YIELD FARM

<img width="1536" height="437" alt="ChatGPT Image Apr 1, 2026, 04_30_57 AM" src="https://github.com/user-attachments/assets/deaed529-9141-498f-9303-05713c356f6f" />

> Deterministic on-chain staking protocol — three-tier singularity pipeline with immutable lifecycle tracking, event-driven state transitions, and real-time Three.js accretion visualization on XRPL EVM Sidechain.

![XRPL EVM](https://img.shields.io/badge/XRPL%20EVM-Testnet%201449000-FF6B1A?style=flat-square)
![Solidity](https://img.shields.io/badge/Solidity-0.8.24-C084FC?style=flat-square)
![Contract](https://img.shields.io/badge/Contract-DarkMatterFarm-00D4FF?style=flat-square)
![Foundry](https://img.shields.io/badge/Foundry-forge%20create-FF6B1A?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-white?style=flat-square)

---

## 🔴 Live

| | |
|---|---|
| **Dashboard** | https://dark-matter-farm.vercel.app/
| **Contract on Explorer →** | [`0x5268A28d...185046Af`](https://explorer.testnet.xrplevm.org/address/0x5268A28d3ceEB367756b88e97001ff38185046Af) · XRPL EVM Testnet |

Experimental high-convexity yield system with on-chain state-driven emissions, deployed on XRPL EVM Testnet (Chain ID 1449000).

![ScreenRecorderProject51](https://github.com/user-attachments/assets/435a6380-ff60-40d3-8a7b-5d83ded14844)

---

## What This Is

DARK MATTER FARM is a production-grade staking protocol deployed on the XRPL EVM Sidechain. DARK tokens are committed to one of three orbit tiers — Kuiper Belt, Asteroid Belt, or Accretion Disk — each with a deterministic lock period and yield multiplier encoded directly in contract storage at deployment. Yield accrues every second using integer basis-point arithmetic with no floating-point operations, no rounding errors, and no off-chain computation.

**No backend. No API. No framework.**

Every state transition — stake creation, yield accrual, claim, unstake — is executed as an on-chain write through a six-event lifecycle. The frontend reads directly from contract storage via `eth_call` and streams live state changes via `contract.on()` event listeners. There is no server, no database, no intermediary layer between the user's wallet and the contract. The blockchain is the state machine. The event log is the audit trail.

The architecture mirrors real-world financial protocol design: per-position ownership enforcement, checks-effects-interactions pattern on every write, custom errors for gas-efficient reverts, and immutable tier parameters that cannot be altered mid-position without explicit owner action. Yield formula:
```
yield = amount × elapsed(seconds) × baseYieldRateBps × multiplierBps / 10,000²
```



https://github.com/user-attachments/assets/89f593ea-2b1e-43e2-b209-9db4f52cf5d2


---

## Features

### ✅ Blockchain
- ✅ Deterministic state machine — `stake → claimYield → unstake` lifecycle enforced on-chain
- ✅ Three orbit tiers with independent lock periods and basis-point multipliers
- ✅ Per-position ownership model — `msg.sender == batch.owner` enforced on every write
- ✅ Custom errors (`NotOwner`, `ZeroAmount`, `InvalidTier`, `StakeAlreadyComplete`, `ZeroYield`) — no string revert waste
- ✅ Six indexed events — full on-chain audit trail replayable from genesis
- ✅ Integer-only yield math — `amount × elapsed × baseRate × multiplier / BPS_DENOM²`
- ✅ Configurable base yield rate and per-tier multipliers via `onlyOwner` functions
- ✅ Checks-effects-interactions pattern on all state-mutating functions
- ✅ `totalYieldPaid` accounting — cumulative protocol yield tracked on-chain
- ✅ Deployed on XRPL EVM Testnet with `--legacy` flag (no EIP-1559 support)

### ✅ Dashboard
- ✅ Three.js black hole — pure void event horizon, four-lane neon accretion disk, relativistic jets, Hawking radiation
- ✅ Live stake orbit arcs — each position rendered as a glowing arc sized by amount, racing its tier ring
- ✅ Spiral-in injection animation — neon trail coils inward on stake creation
- ✅ 3,000-star parallax field — mouse-tracked depth simulation
- ✅ LIGO-style gravitational wave monitor — waveform spikes on yield events
- ✅ Per-stake yield ticker — updates every 250ms, live lock progress bar, individual claim buttons
- ✅ Hawking burst FX — full radial flash + radiation bloom on yield claim
- ✅ Full simulation sandbox — runs without wallet, isolated from on-chain state
- ✅ 4-step tx lifecycle — Gas → Broadcast → Mine → Confirm with XRPL explorer links
- ✅ On-chain event feed — `contract.on()` streaming all six contract events live
- ✅ Hardcoded XRPL EVM overrides — `type: 0`, `gasLimit: 300000`, `gasPrice: 100 gwei` on every write

---

## ⚡ Live Execution

![ScreenRecorderProject53](https://github.com/user-attachments/assets/5dd6a482-1c99-4bba-b06a-b9b8462d69af)

![ScreenRecorderProject56 (1)](https://github.com/user-attachments/assets/e2f5c380-9e1b-4638-888d-44d8c8a07f0e)

<img width="1518" height="1264" alt="chrome_gYNLaEynjz" src="https://github.com/user-attachments/assets/74452b67-34b3-40aa-af39-c596e642f468" />

https://github.com/user-attachments/assets/78979226-bcd2-4af0-bdcd-f206d21be6e3



## Contract

**`DarkMatterFarm.sol`** · `0x5268A28d3ceEB367756b88e97001ff38185046Af` · XRPL EVM Testnet · `solc 0.8.24`

### Orbit Tier Pipeline

| ID | Tier | Lock Period | Multiplier | Visual Ring |
|----|------|-------------|-----------|-------------|
| `0` | Kuiper Belt | 30 days | 1.0× (`100 bps`) | Outer · orange |
| `1` | Asteroid Belt | 90 days | 2.5× (`250 bps`) | Mid · red |
| `2` | Accretion Disk | 180 days | 5.0× (`500 bps`) | Inner · white-hot |

### Write Functions
```solidity
// Commits `amount` tokens (18-decimal wei) to `tier` (0–2).
// Initialises Stake struct: id, amount, tier, stakedAt, lockEndsAt, lastClaimed, complete=false.
// Increments stakeCount. Updates tier.totalStaked and tier.stakeCount.
// Reverts: ZeroAmount | InvalidTier | TierNotActive | NotOwner
// Emits: Staked(stakeId, staker, amount, tier, lockEndsAt)
function stake(uint256 amount, uint8 tier) external onlyOwner

// Closes an active position. Calculates pending yield via _calculateYield().
// Sets complete=true (terminal — no re-activation). Decrements tier.totalStaked.
// Yield is recorded in totalYieldPaid but not transferred (no ERC-20 in this version).
// Reverts: InvalidStake | StakeAlreadyComplete | NotOwner
// Emits: Unstaked(stakeId, amount, yieldEarned, timestamp)
function unstake(uint256 stakeId) external onlyOwner

// Harvests all accrued yield since lastClaimed without closing the position.
// Resets lastClaimed = block.timestamp. Accumulation restarts from zero.
// Reverts: InvalidStake | StakeAlreadyComplete | ZeroYield | NotOwner
// Emits: YieldClaimed(stakeId, staker, amount, timestamp)
function claimYield(uint256 stakeId) external onlyOwner

// Updates yield multiplier for a tier in basis points (100 = 1×, 500 = 5×).
// Affects all existing stakes in that tier from next claim forward.
// Reverts: InvalidTier | ZeroAmount | NotOwner
// Emits: TierMultiplierSet(tier, oldBps, newBps)
function setTierMultiplier(uint8 tier, uint256 multiplierBps) external onlyOwner

// Updates the protocol base yield rate (bps per second per unit staked).
// Default: 1 bps/sec ≈ 3.15% APY at 1× multiplier.
// Reverts: ZeroAmount | NotOwner
// Emits: BaseYieldRateSet(oldRate, newRate)
function setBaseYieldRate(uint256 ratePerSecondBps) external onlyOwner

// Transfers the owner role to newOwner. Immediately effective.
// IRREVERSIBLE if wrong address — no recovery mechanism.
// Reverts: ZeroAddress | NotOwner
// Emits: OwnershipTransferred(previousOwner, newOwner)
function transferOwnership(address newOwner) external onlyOwner
```

### Read Functions
```solidity
// Returns full Stake struct for stakeId.
// Reverts with InvalidStake if stakeId >= stakeCount.
function getStake(uint256 stakeId) external view
    returns (uint256 id, uint256 amount, uint8 tier, uint256 stakedAt,
             uint256 lockEndsAt, uint256 lastClaimed, bool complete)

// Returns accrued yield in wei since lastClaimed.
// Returns 0 for complete stakes. Calculated as:
// amount × (block.timestamp - lastClaimed) × baseYieldRateBps × multiplierBps / 1e8
function getPendingYield(uint256 stakeId) external view returns (uint256)

// Returns full Tier struct: name, lockDays, multiplierBps, totalStaked, stakeCount, active.
function getTier(uint8 tier) external view
    returns (string memory name, uint256 lockDays, uint256 multiplierBps,
             uint256 totalStaked, uint256 stakeCountInTier, bool active)

// Sums totalStaked across all three tiers. Principal only — excludes yield.
function getTotalStaked() external view returns (uint256 total)

// Returns cumulative yield recorded since deployment via claimYield() and unstake().
function getTotalYieldPaid() external view returns (uint256)

// Total stake positions created (including completed). Next stakeId = stakeCount().
function stakeCount() external view returns (uint256)

// Current contract owner address. Only this address can call onlyOwner functions.
function owner() external view returns (address)
```

### Solidity Patterns

| Pattern | Implementation |
|---------|---------------|
| Custom errors | `NotOwner` · `ZeroAmount` · `InvalidTier` · `InvalidStake` · `StakeAlreadyComplete` · `ZeroYield` · `TierNotActive` · `ZeroAddress` |
| Indexed events | `stakeId indexed` + `staker indexed` on all position events — efficient off-chain filtering |
| Basis points | `multiplierBps / BPS_DENOMINATOR` (10,000) — all yield math in integer bps, zero floats |
| `onlyOwner` | Custom modifier — `if (msg.sender != owner) revert NotOwner()` — no OpenZeppelin dependency |
| Terminal states | `complete = true` on unstake — no re-activation, append-only position history |
| CEI pattern | Checks-Effects-Interactions on all write functions — state updated before any external logic |
| NatSpec | Full `@notice` / `@param` / `@dev` coverage on all public functions |

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Blockchain | XRPL EVM Sidechain — Chain ID 1449000 |
| Smart Contract | Solidity 0.8.24 — zero external dependencies |
| Dev & Deploy | Foundry (`forge create` · `forge test` · `cast`) |
| Frontend | Vanilla HTML · CSS · JS — no build step, no framework |
| 3D Visualization | Three.js r128 (CDN) |
| Charts | Chart.js 4.4.1 (CDN) |
| Web3 Client | ethers.js v5.7.2 (UMD CDN) |
| Hosting | Vercel |
| Fonts | Orbitron · Share Tech Mono · Rajdhani |

---

## Project Structure
```
dark-matter-farm/
├── src/
│   └── DarkMatterFarm.sol        ← staking contract — state machine + yield engine
├── test/
│   └── DarkMatterFarm.t.sol      ← 35+ unit, integration, and fuzz tests (forge-std)
├── script/
│   └── Deploy.s.sol              ← Foundry deploy script (reference only — use forge create)
├── lib/
│   └── forge-std/                ← test harness (git clone, not committed)
├── index.html                    ← full dashboard — Three.js + ethers.js, no build step
├── foundry.toml                  ← src=src · solc=0.8.24 · optimizer=true
├── Makefile                      ← build · test · gas · deploy-xrpl shortcuts
├── .env.example                  ← PRIVATE_KEY · XRPL_RPC_URL template
├── .gitignore                    ← excludes .env · out/ · cache/ · lib/
└── README.md
```

---

## Running Locally

No install required. Open `index.html` directly in a browser or serve it statically:
```bash
# Option 1 — open directly
open index.html

# Option 2 — local server (avoids CORS on some browsers)
npx serve .
# or
python3 -m http.server 8080
```

The simulation sandbox runs fully without a wallet. Connect MetaMask for on-chain interaction.

---

## Build & Test
```bash
# Install forge-std (once per project)
git clone https://github.com/foundry-rs/forge-std lib/forge-std

# Compile
forge build

# Run full test suite
forge test -vvvv

# Run a single test
forge test --match-test test_stake_kuiper_succeeds -vvvv

# Gas report
forge test --gas-report

# Fuzz tests (runs 256 fuzz cases per fuzz test)
forge test --match-test testFuzz -vvvv

# Gas snapshot (baseline for regression tracking)
forge snapshot
```

---

## Deploy

### 1. Clean stale artifacts (always run before redeploy)
```bash
rm -rf out/ cache/ broadcast/
```

### 2. Set private key
```bash
export PRIVATE_KEY=your_private_key_here
```

### 3. Deploy with `forge create`
```bash
forge create src/DarkMatterFarm.sol:DarkMatterFarm \
  --rpc-url https://rpc.testnet.xrplevm.org \
  --private-key $PRIVATE_KEY \
  --legacy \
  --gas-price 100000000000 \
  --gas-limit 3000000
```

Expected output:
```
Deployer: 0xYOUR_WALLET
Deployed to: 0xCONTRACT_ADDRESS   ← copy this
Transaction hash: 0xTX_HASH
```

### 4. Wire the frontend

Open `index.html` and update line ~778:
```js
var CONTRACT = "0xYOUR_DEPLOYED_ADDRESS";
```

### 5. Deploy frontend
```bash
surge . https://dark-matter-farm.surge.sh
```

---

## MetaMask Config

| Field | Value |
|-------|-------|
| Network Name | XRPL EVM Testnet |
| RPC URL | `https://rpc.testnet.xrplevm.org` |
| Chain ID | `1449000` |
| Currency Symbol | `XRP` |
| Block Explorer | `https://explorer.testnet.xrplevm.org` |

---

## XRPL EVM Known Issues

| # | Issue | Symptom | Fix |
|---|-------|---------|-----|
| 1 | `eth_estimateGas` not supported | `opts.fn.estimateGas is not a function` — all writes fail | Remove `estimateGas` call entirely. Hardcode `gasLimit: 300000` in every tx override |
| 2 | `eth_gasPrice` not supported | `Promise.all` with `getGasPrice()` fails silently — block number stops updating too | Isolate `getGasPrice()` in its own `try/catch`, separate from `getBlockNumber()`. Show `"100 gwei"` on failure |
| 3 | No EIP-1559 (type-2 tx) | `UNSUPPORTED_TX_TYPE` revert | Always pass `type: 0` in tx overrides. Use `--legacy` on every `forge create` / `cast send` |
| 4 | Stale bytecode on redeploy | Old contract logic executes even after redeployment | Always `rm -rf out/ cache/ broadcast/` before recompiling and redeploying |
| 5 | JS falsy `tier == 0` bug | Tier 0 (Kuiper Belt) blocked by `if (!tier)` guard | Use `tier === "" \|\| tier === null` check. `!0` evaluates `true` in JavaScript |
| 6 | Insufficient fee | TX rejected with `insufficient fee` | Set `gasPrice` to at minimum `100000000000` (100 gwei). Never rely on provider auto-detection |

---

## Cast Commands
```bash
export CONTRACT=0x5268A28d3ceEB367756b88e97001ff38185046Af
export RPC=https://rpc.testnet.xrplevm.org

# Read owner
cast call $CONTRACT "owner()" --rpc-url $RPC

# Read total stake count
cast call $CONTRACT "stakeCount()" --rpc-url $RPC

# Read tier info (0=Kuiper, 1=Asteroid, 2=Accretion)
cast call $CONTRACT "getTier(uint8)" 2 --rpc-url $RPC

# Read stake by ID
cast call $CONTRACT "getStake(uint256)" 0 --rpc-url $RPC

# Read pending yield for stake ID 0
cast call $CONTRACT "getPendingYield(uint256)" 0 --rpc-url $RPC

# Read total staked across all tiers
cast call $CONTRACT "getTotalStaked()" --rpc-url $RPC

# Write — stake 1000 DARK into Accretion Disk (tier 2)
cast send $CONTRACT "stake(uint256,uint8)" \
  1000000000000000000000 2 \
  --rpc-url $RPC \
  --private-key $PRIVATE_KEY \
  --legacy \
  --gas-price 100000000000 \
  --gas-limit 300000

# Write — claim yield on stake ID 0
cast send $CONTRACT "claimYield(uint256)" 0 \
  --rpc-url $RPC \
  --private-key $PRIVATE_KEY \
  --legacy \
  --gas-price 100000000000 \
  --gas-limit 300000

# Write — unstake position ID 0
cast send $CONTRACT "unstake(uint256)" 0 \
  --rpc-url $RPC \
  --private-key $PRIVATE_KEY \
  --legacy \
  --gas-price 100000000000 \
  --gas-limit 300000

# Write — update base yield rate to 5 bps/sec
cast send $CONTRACT "setBaseYieldRate(uint256)" 5 \
  --rpc-url $RPC \
  --private-key $PRIVATE_KEY \
  --legacy \
  --gas-price 100000000000 \
  --gas-limit 300000
```

---

## On-Chain Systems Portfolio

Core XRPL EVM systems plus related public product and AI repositories from the same portfolio.

<table>
  <thead>
    <tr>
      <th>Project</th>
      <th>Description</th>
      <th>Status</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><a href="https://github.com/zrt219/Zuc-Mine-Command-Center">ZUC Mine Command Center</a></td>
      <td>On-chain uranium mining operations dashboard with real-time reserve tracking, miner registry, and direct contract interaction through a frontend-only control surface.</td>
      <td><a href="https://zuc-mine-command-center.vercel.app/">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/-U235-Fuel-Cycle-">U235 Fuel Cycle</a></td>
      <td>Deterministic XRPL EVM fuel-cycle pipeline that tracks uranium batches from ore to enriched fuel rod with full on-chain traceability.</td>
      <td><a href="https://u235-fuel-cycle.vercel.app/">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/ISR-Network">ISR Network</a></td>
      <td>In-situ recovery control system with on-chain asset tracking, lifecycle state transitions, and operator-facing industrial simulation.</td>
      <td><a href="https://isr-network.vercel.app/">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/Dark-Matter-Farm">Dark Matter Farm</a></td>
      <td>XRPL EVM staking protocol with three orbit tiers, lock-period yield mechanics, and event-driven reward emissions.</td>
      <td><a href="https://dark-matter-farm.vercel.app/">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/Cohr-Lab">Cohr Lab</a></td>
      <td>Semiconductor laser fabrication lifecycle modeled as an immutable on-chain state machine from crystal growth to final pigtail.</td>
      <td><a href="https://cohr-lab.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/ForgeX">ForgeX</a></td>
      <td>Foundry-powered XRPL EVM deployment console that combines a natural-language UI, Node CLI orchestration, and realtime shader-based visuals.</td>
      <td><a href="https://forgex-theta.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/DatumX">DatumX</a></td>
      <td>Verification protocol for AI-transformed industrial data with deterministic lineage, validator review, and XRPL EVM finalization.</td>
      <td><a href="https://datumx.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/Ethex-Lottery-Game">Ethex Lottery Game</a></td>
      <td>Foundry plus Next.js betting workflow that modernizes the EthexLoto lifecycle for XRPL EVM reviewer-facing execution.</td>
      <td>Public Repo</td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/3DMoonX">3DMoonX</a></td>
      <td>Cinematic lunar industrial-base experience that combines Blender source assets with a React Three Fiber web runtime.</td>
      <td><a href="https://3dmoonx.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/Unknown002">Unknown002</a></td>
      <td>Browser-based 3D engineering viewer for a nuclear-electric propulsion spacecraft concept with staged prompt-pack support.</td>
      <td>Public Repo</td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/AI-Engineering-Evidence-Engine">AI Engineering Evidence Engine</a></td>
      <td>Interactive evidence dashboard that turns local engineering proof into a reviewer-facing systems narrative.</td>
      <td><a href="https://zhane-grey-evidence-dashboard.vercel.app/">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/Build-Doctor">Build Doctor</a></td>
      <td>Codex-style build diagnosis harness for failed Next.js and Vercel builds with deterministic failure analysis.</td>
      <td><a href="https://vercel-build-doctor-agent.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/ai-gateway-failover-playground">AI Gateway Failover Playground</a></td>
      <td>Public-facing sandbox for request routing, provider fallback, and resilient AI gateway behavior.</td>
      <td><a href="https://ai-gateway-failover-playground.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/enterprise-agent-workflow-studio">Enterprise Agent Workflow Studio</a></td>
      <td>Public-facing studio for approval-gated enterprise agent workflows, risk scoring, and audit-oriented design.</td>
      <td><a href="https://enterprise-agent-workflow-studio.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/resume-evidence-rag-auditor">Resume Evidence RAG Auditor</a></td>
      <td>Public-facing proof surface for claim verification, evidence retrieval, and grounded resume bullet generation.</td>
      <td><a href="https://resume-evidence-rag-auditor.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/AI-resume-tailor-service-">AI Resume Tailor Service</a></td>
      <td>Static Vercel-ready application for evidence-backed resume, cover-letter, and job-packet tailoring.</td>
      <td><a href="https://ai-resume-tailor-service.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/Fuji">Fuji</a></td>
      <td>Cinematic Next.js Fuji gallery atlas for portfolio storytelling and visual system design.</td>
      <td><a href="https://fuji-byzrt.vercel.app">Live</a></td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/ld-2-0-website">LD 2.0 Website</a></td>
      <td>Next.js speaker website for Lornette Daye.</td>
      <td>Public Repo</td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/ai-agents-for-beginners">AI Agents for Beginners</a></td>
      <td>Lesson repository for getting started building AI agents.</td>
      <td>Public Repo</td>
    </tr>
    <tr>
      <td><a href="https://github.com/zrt219/agentic-rag-memory-digital-twin-edge-system">Agentic RAG Memory Digital Twin Edge System</a></td>
      <td>Public-facing landing page for an agentic RAG, memory, and digital-twin edge-system portfolio project.</td>
      <td><a href="https://agentic-rag-memory-digital-twin-edg.vercel.app">Live</a></td>
    </tr>
  </tbody>
</table>


## License

MIT — see [LICENSE](LICENSE)
