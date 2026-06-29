# Upgradeable Smart Contracts

A demonstration of the **UUPS (Universal Upgradeable Proxy Standard)** pattern using Solidity, Foundry, and OpenZeppelin's upgradeable contracts library. This project showcases how to deploy a proxy contract, interact with an initial implementation, and seamlessly upgrade to a new implementation while preserving contract state.

## Architecture

```
              +-----------+
              | ERC1967   |
              | Proxy     |  Persistent; holds storage and delegates calls
              +-----+-----+
                    |
        +-----------+-----------+
        |                       |
   +---------+           +---------+
   |  BoxV1  |  upgrade  |  BoxV2  |
   | (Logic) | ────────> | (Logic) |
   +---------+           +---------+
```

- **ERC1967Proxy** — The proxy contract that users interact with. It delegates all calls to the current implementation and maintains persistent storage.
- **BoxV1** — The initial implementation exposing `getNumber()` and `version()`.
- **BoxV2** — The upgraded implementation adding `setNumber()` while retaining backward-compatible storage.

## Contracts

| Contract | Description |
|----------|-------------|
| `BoxV1` | Initial implementation with `getNumber()` and `version()` returns `1` |
| `BoxV2` | Upgraded implementation adding `setNumber()` and `version()` returns `2` |
| `DeployBox` | Script to deploy BoxV1 behind an ERC1967Proxy with initialization |
| `UpgradeBox` | Script to deploy BoxV2 and upgrade the existing proxy via `upgradeTo()` |

## Storage Layout

Both implementations preserve storage compatibility. The `uint256 internal number` variable occupies slot `0` in both contracts, ensuring state is retained across upgrades.

> **Warning:** When designing upgradeable contracts, take extreme care to maintain consistent storage layouts. Adding, removing, or reordering state variables will corrupt contract state.

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) (forge, cast, anvil)
- Git (with submodule support)

## Getting Started

### Clone the repository

```bash
git clone --recurse-submodules https://github.com/BuildsWithKing/upgradeable-smart-contracts.git
cd upgradeable-smart-contracts
```

If you already cloned without submodules:

```bash
git submodule update --init --recursive
```

### Build

```bash
forge build
```

### Test

```bash
forge test -vvv
```

Expected output:

```
[PASS] testProxyStartsAsBoxV1() (gas: ...)
[PASS] testUpgrades() (gas: ...)
Suite result: 2 tests passed, 0 failed, 0 skipped
```

### Format

```bash
forge fmt
```

Gas snapshots:

```bash
forge snapshot
```

## Deployment

*Save your private key on your keystore running this command* 
```bash
cast wallet import myaccount --interactive
```
Then enter your private key and password.

### Deploy BoxV1 

```bash
forge script script/DeployBox.s.sol:DeployBox \
  --rpc-url <RPC_URL> \
  --account myaccount \
  --broadcast \
  --verify \
  --etherscan-api-key <ETHERSCAN_API_KEY>
```

This deploys BoxV1 as the implementation and an ERC1967Proxy pointing to it, with `initialize()` called during construction.

### Upgrade to BoxV2

```bash
forge script script/UpgradeBoxV2.s.sol:UpgradeBox \
  --rpc-url <RPC_URL> \
  --account myaccount \
  --broadcast \
  --verify \
  --etherscan-api-key <ETHERSCAN_API_KEY>
```

This deploys BoxV2 and calls `upgradeTo()` on the existing proxy, redirecting it to the new implementation.

> **Note:** The upgrade script uses `DevOpsTools.get_most_recent_deployment()` from `foundry-devops` to locate the previously deployed proxy. Ensure you are using the correct chain.

## Upgrade Flow

1. **Deploy** — BoxV1 is deployed as the logic contract. An `ERC1967Proxy` is deployed with BoxV1's address and the encoded `initialize()` call.
2. **Interact** — Users call the proxy address. Calls are delegated to BoxV1 via `delegatecall`. Only `getNumber()` and `version()` are available.
3. **Upgrade** — BoxV2 is deployed. `proxy.upgradeTo(address(boxV2))` is called, changing the proxy's implementation pointer to BoxV2.
4. **Interact Post-Upgrade** — The same proxy address now delegates to BoxV2. The `setNumber()` function becomes available, and existing storage (the `number` field) is preserved.

## Security Considerations

- **Access Control:** The `_authorizeUpgrade()` function in both implementations is left as an empty override, allowing any address to authorize upgrades. This is intentional for demonstration purposes. In production, restrict upgrade authorization to a trusted multisig or governance contract.

```solidity
function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
```

- **Initialization:** The implementation contract's constructor calls `_disableInitializers()` to prevent the underlying logic contract from being initialized independently.

- **Storage Layout:** Always verify storage compatibility between implementations. The [OpenZeppelin Upgrades Plugins](https://docs.openzeppelin.com/upgrades-plugins) can validate this automatically for projects using Hardhat/Foundry with storage checks.

- **ProxyERC1967Proxy Safety:** This project uses OpenZeppelin v5.6 `ERC1967Proxy`, which requires non-empty initialization data in the constructor. Passing empty data (`""`) reverts with `ERC1967ProxyUninitialized()`.

## Project Structure

```
upgradeable-smart-contracts/
├── src/
│   ├── BoxV1.sol
│   └── BoxV2.sol
├── script/
│   ├── DeployBox.s.sol
│   └── UpgradeBoxV2.s.sol
├── test/
│   └── DeployAndUpgradeTest.t.sol
├── .github/
│   └── workflows/
│       └── test.yml
├── lib/                          # Git submodules
│   ├── forge-std/
│   ├── openzeppelin-contracts/
│   ├── openzeppelin-contracts-upgradeable/
│   └── foundry-devops/
├── foundry.toml
├── .gitmodules
└── README.md
```

## Technology Stack

| Tool | Version | Purpose |
|------|---------|---------|
| Solidity | ^0.8.30 | Smart contract language |
| Foundry | Latest | Build, test, and deploy framework |
| OpenZeppelin Contracts | v5.6.1 | ERC1967Proxy and core utilities |
| OpenZeppelin Contracts Upgradeable | v4.8.2 | UUPSUpgradeable, Initializable, OwnableUpgradeable |
| foundry-devops | v0.4.0 | Deployment tracking and DevOps utilities |

## License

This project is licensed under the MIT License. See the individual contract SPDX identifiers for details.
