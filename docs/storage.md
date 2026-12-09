# Storage and Events

The registry is intentionally small. The only persistent state is one mapping,
one owner address, one batch limit, and one pause flag.

## Layout

| Data | Type | Notes |
| --- | --- | --- |
| `_counters` | mapping | One `uint256` per `bytes32` key. |
| `owner` | address | Can pause writes and change settings. |
| `maxBatchSize` | uint256 | Upper bound for `setBatch`. |
| `paused` | bool | Blocks writes while true. |

Solidity packs the owner, batch limit, and pause flag into nearby slots when
possible, but the mapping entries are stored separately.

## Counter rules

- Missing keys read as `0`.
- `set` increments by exactly `1`.
- A counter cannot move past `type(uint256).max`.
- `setBatch` applies the same rule to every entry.
- Duplicate keys are allowed and count as separate increments.

## Event log

Every write emits `CounterSet` with the caller, key, old value, and new value.
Batch writes also emit `CounterBatchSet` once at the end. This makes the
history easy to replay from logs without storing an array of keys on-chain.

## Limits

`maxBatchSize` starts at deployment time and can be changed by the owner.
The contract accepts limits from `1` to `500`. Reads are not capped by this
limit because `getBatch` is a view function.
