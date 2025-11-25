# Transit fare passes and eligibility

## Overview

This pull request introduces two self-contained Clarity contracts to model transit fare equity for low-income riders.

- `fare-pass-manager` handles issuance, revocation, and usage of time-bound fare passes per rider.
- `id-income-oracle` stores identity-linked income eligibility flags and basic demographic fields.

Both contracts are designed without cross-contract calls or trait dependencies so they can be reasoned about and tested in isolation.

## Implementation details

### fare-pass-manager

- Tracks passes in a `passes` map keyed by rider principal, storing `valid-until` and `remaining-rides`.
- Provides `issue-pass` to create a new pass when a rider does not already have one and the provided limits are valid.
- Provides `consume-ride` to decrement remaining rides if the pass is active and unexpired, returning the new balance.
- Provides `revoke-pass` to explicitly remove a rider's pass.
- Adds read-only helpers for retrieving the full pass record, checking if a pass is currently active, and querying remaining rides.

### id-income-oracle

- Maintains an `admin` variable that controls write access to the registry.
- Stores income records in `income-registry`, including `verified`, `household-size`, and `annual-income` for each rider.
- Provides `set-admin` so the current admin can delegate control.
- Exposes `upsert-income-record` and `clear-income-record` for managing registry entries.
- Offers read-only accessors for the current admin, specific income records, and a boolean `is-verified-low-income` convenience check.

## Validation

- The contracts are written using only core Clarity primitives and standard data types.
- `clarinet check` has been executed to ensure the contracts parse and analyze successfully.
- No cross-contract calls or trait implementations are used; each contract has a narrow and explicit responsibility.
