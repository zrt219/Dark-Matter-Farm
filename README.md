# ☠ DARK MATTER YIELD FARM

> Singularity staking protocol built on the **XRPL EVM Sidechain testnet**.  
> Stake DARK tokens across three orbit tiers and earn yield proportional to lock period and multiplier.

![XRPL EVM](https://img.shields.io/badge/XRPL%20EVM-Testnet-FF6B1A?style=flat-square)
![Solidity](https://img.shields.io/badge/Solidity-0.8.24-C084FC?style=flat-square)
![Foundry](https://img.shields.io/badge/Foundry-latest-orange?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-blue?style=flat-square)

---

## Project Structure

```
dark-matter-farm/
├── src/
│   └── DarkMatterFarm.sol     <- staking contract
├── test/
│   └── DarkMatterFarm.t.sol   <- 35+ Foundry unit + fuzz tests
├── script/
│   └── Deploy.s.sol           <- Foundry deploy script
├── lib/                       <- forge-std (after make install)
├── index.html                 <- live dashboard
├── foundry.toml
├── Makefile
├── .env.example
└── README.md
```

---

## Tier Table

| Tier | Name | Lock | Multiplier |
|------|------|------|-----------|
| 0 | Kuiper Belt | 30 days | 1.0x |
| 1 | Asteroid Belt | 90 days | 2.5x |
| 2 | Accretion Disk | 180 days | 5.0x |

Yield formula: `yield/sec = amount x baseYieldRateBps x multiplierBps / 10,000^2`

---

## Quickstart

```bash
# 1. Install Foundry
curl -L https://foundry.paradigm.xyz | bash && foundryup

# 2. Install forge-std
make install

# 3. Configure
cp .env.example .env   # fill in PRIVATE_KEY

# 4. Build + test
make build
make test

# 5. Deploy to XRPL EVM Testnet
make deploy-xrpl

# 6. Paste printed address into index.html line ~778
# var CONTRACT = "0xYOUR_ADDRESS";
```

---

## XRPL EVM Requirements

XRPL EVM does not support eth_estimateGas, eth_gasPrice, or EIP-1559.
All three flags below are required and pre-set in `make deploy-xrpl`:

```bash
forge script ... --legacy --gas-price 100000000000 --gas-limit 3000000
```

---

## MetaMask Config

| Field | Value |
|-------|-------|
| RPC URL | https://rpc.testnet.xrplevm.org |
| Chain ID | 1449000 |
| Symbol | XRP |
| Explorer | https://explorer.testnet.xrplevm.org |

---

## License

MIT
