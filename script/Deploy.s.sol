// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Script.sol";
import "../src/DarkMatterFarm.sol";

/**
 * @title  DeployDarkMatterFarm
 * @notice Foundry deploy script for DarkMatterFarm.
 *
 * Usage — XRPL EVM Testnet:
 *   forge script script/Deploy.s.sol:DeployDarkMatterFarm \
 *     --rpc-url $XRPL_RPC_URL \
 *     --private-key $PRIVATE_KEY \
 *     --broadcast \
 *     --legacy \
 *     -vvvv
 *
 * Usage — local anvil:
 *   forge script script/Deploy.s.sol:DeployDarkMatterFarm \
 *     --rpc-url localhost \
 *     --private-key $PRIVATE_KEY \
 *     --broadcast \
 *     -vvvv
 *
 * @dev  --legacy is REQUIRED for XRPL EVM (no EIP-1559 support).
 *       Gas override is handled via environment or Foundry defaults.
 *       After deploy, paste the printed address into index.html at:
 *           var CONTRACT = "0xYOUR_ADDRESS";
 */
contract DeployDarkMatterFarm is Script {

    function run() external {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer    = vm.addr(deployerKey);

        console.log("=== DARK MATTER FARM DEPLOY ===");
        console.log("Deployer:  ", deployer);
        console.log("Chain ID:  ", block.chainid);
        console.log("Balance:   ", deployer.balance / 1e18, "XRP");

        vm.startBroadcast(deployerKey);

        DarkMatterFarm farm = new DarkMatterFarm();

        vm.stopBroadcast();

        console.log("==============================");
        console.log("Contract:  ", address(farm));
        console.log("Owner:     ", farm.owner());
        console.log("Base yield:", farm.baseYieldRateBps(), "bps/sec");
        console.log("==============================");
        console.log("Next step: paste contract address into index.html");
        console.log("  var CONTRACT = \"%s\";", address(farm));
    }
}
