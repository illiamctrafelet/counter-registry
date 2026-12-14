# Deployment Checklist

Use a fresh compiler and keep the deployment inputs explicit.

## Before deploying

- Pick an owner address that can pause writes and change limits.
- Choose `maxBatchSize` between `1` and `500`.
- Compile with `./scripts/compile.sh`.
- Confirm the ABI contains `set`, `get`, and `setBatch`.

## Deploy

```bash
solc --bin --abi CounterRegistry.sol
```

Deploy the bytecode with the constructor arguments:

```text
initialOwner = 0x...
initialMaxBatchSize = 50
```

## After deploying

- Call `get` for a few keys and confirm they read as zero.
- Call `set` once and check the `CounterSet` event.
- Pause writes, confirm `set` reverts, then unpause.
- Record the deployed address and compiler version in your notes.

## Operational limits

The contract does not include upgrade hooks. Treat the deployed address as
final and test batch sizes against the expected gas budget.
