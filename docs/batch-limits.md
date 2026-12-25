# Batch Limits

`setBatch` accepts between `1` and `maxBatchSize` keys.

## Guard behaviour

- An empty array reverts with `InvalidBatchSize(0, limit)`.
- An oversized array reverts with `InvalidBatchSize(size, limit)`.
- The default limit is chosen in the constructor.
- The owner can update the limit with `setMaxBatchSize`.

## Choosing a size

Start with batches of `10` to `25` keys when estimating gas. Duplicate keys
are valid and each entry still performs its own counter update and event emit.
