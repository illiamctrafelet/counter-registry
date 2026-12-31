# counter-registry

A small Solidity registry that keeps one increasing counter per `bytes32` key.
It is meant for learning how mappings, events, and overflow guards fit together
in a single self-contained contract.

## What it does

- `set(key)` adds one to the stored value and emits `CounterSet`.
- `get(key)` returns the current value; unknown keys read as zero.
- `setBatch(keys)` increments several keys and emits one event per key.
- `getBatch(keys)` reads several keys in a single call.
- The owner can pause writes, change the batch limit, or transfer ownership.

## Edge cases

- A counter at `type(uint256).max` cannot be incremented.
- Empty batches and batches above `maxBatchSize` are rejected.
- Duplicate keys in one batch are incremented once per entry.
- Paused contracts reject `set` and `setBatch`, but reads still work.

## Usage

```bash
git clone https://github.com/illiamctrafelet/counter-registry.git
cd counter-registry
solc --bin --abi CounterRegistry.sol
```

Deploy with an owner address and a batch limit:

```solidity
CounterRegistry registry = new CounterRegistry(msg.sender, 50);
registry.set(bytes32("alpha"));
uint256 value = registry.get(bytes32("alpha"));
```

## Tests and checks

Run the local compile check before opening a pull request:

```bash
./scripts/compile.sh
```

The contract has no imports, so `solc --bin --abi CounterRegistry.sol`
is enough to check the syntax and produce artifacts.

## Notes

The batch loop uses `unchecked` only for the array index. Counter arithmetic
stays checked so overflow protection is explicit and easy to follow.
If you need a different increment step, wrap this registry in a caller contract.
