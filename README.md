# Transit-Fare-Equity-Passes

Transit-Fare-Equity-Passes is a Clarity smart-contract project that models discounted or free transit passes for low-income commuters.

The project is organized as a Clarinet workspace, with contracts implementing:
- A fare pass manager that issues and tracks time-bound passes per rider.
- An identity and income oracle that verifies eligibility for discounted passes.

## Project layout

- `Clarinet.toml` – Clarinet project configuration.
- `contracts/` – Clarity smart contracts (to be added on the development branch).
- `settings/` – Network configuration files for Devnet, Testnet, and Mainnet.
- `tests/` – Vitest-based tests for the Clarity contracts.
- `package.json` – Test tooling and Clarinet SDK dependencies.

## Branching strategy

- `main` – Contains the initial Clarinet project scaffold and documentation (this README).
- `development` – Active development branch where contracts and changes to logic are introduced.

## Getting started

1. Install Clarinet and its dependencies.
2. Clone this repository and change into the project directory.
3. Install JavaScript dependencies:
   ```bash
   npm install
   ```
4. Run Clarity checks:
   ```bash
   clarinet check
   ```

## Contracts overview

On the `development` branch, the following contracts will be created:

- `fare-pass-manager` – Issues time-bound transit passes, enforces usage caps per rider, and tracks remaining rides.
- `id-income-oracle` – Stores identity and income eligibility data and allows read-only verification by other components or off-chain services.

Each contract is designed to be self-contained, without cross-contract calls or trait usage.
