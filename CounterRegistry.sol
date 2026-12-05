// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title CounterRegistry
/// @notice Stores a monotonically increasing counter per bytes32 key.
/// @dev Self-contained contract with no imports. Every write emits an event.
contract CounterRegistry {
    /// @notice Counter value for each key.
    mapping(bytes32 => uint256) private _counters;

    /// @notice Owner allowed to update registry settings.
    address public owner;

    /// @notice Maximum number of keys accepted by setBatch.
    uint256 public maxBatchSize;

    /// @notice When true, set and setBatch revert.
    bool public paused;

    /// @notice Emitted when a single counter is incremented.
    event CounterSet(
        address indexed caller,
        bytes32 indexed key,
        uint256 previousValue,
        uint256 newValue
    );

    /// @notice Emitted when a batch of counters is incremented.
    event CounterBatchSet(address indexed caller, uint256 indexed count);

    /// @notice Emitted when ownership changes.
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /// @notice Emitted when pause state changes.
    event PausedSet(address indexed caller, bool paused);

    /// @notice Emitted when maxBatchSize changes.
    event MaxBatchSizeSet(address indexed caller, uint256 previousLimit, uint256 newLimit);

    /// @notice Thrown when a counter would exceed uint256 max.
    error CounterOverflow(bytes32 key, uint256 currentValue);

    /// @notice Thrown when caller is not the owner.
    error NotOwner(address caller);

    /// @notice Thrown when the contract is paused.
    error ContractPaused();

    /// @notice Thrown when a batch is empty or too large.
    error InvalidBatchSize(uint256 size, uint256 limit);

    /// @notice Thrown when a new batch limit is zero or unreasonable.
    error InvalidBatchLimit(uint256 limit);

    /// @notice Thrown when transferring ownership to zero address.
    error InvalidOwner(address owner);

    /// @notice Deploy the registry.
    /// @param initialOwner Address that can pause and configure the registry.
    /// @param initialMaxBatchSize Maximum keys per setBatch call.
    constructor(address initialOwner, uint256 initialMaxBatchSize) {
        if (initialOwner == address(0)) revert InvalidOwner(initialOwner);
        if (initialMaxBatchSize == 0 || initialMaxBatchSize > 500) {
            revert InvalidBatchLimit(initialMaxBatchSize);
        }
        owner = initialOwner;
        maxBatchSize = initialMaxBatchSize;
        emit OwnershipTransferred(address(0), initialOwner);
        emit MaxBatchSizeSet(initialOwner, 0, initialMaxBatchSize);
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert ContractPaused();
        _;
    }

    /// @notice Increment the counter for key by one.
    /// @param key Registry key to increment.
    /// @return newValue Counter value after increment.
    function set(bytes32 key) external whenNotPaused returns (uint256 newValue) {
        uint256 previousValue = _counters[key];
        if (previousValue == type(uint256).max) {
            revert CounterOverflow(key, previousValue);
        }
        newValue = previousValue + 1;
        _counters[key] = newValue;
        emit CounterSet(msg.sender, key, previousValue, newValue);
    }

    /// @notice Increment many counters by one each.
    /// @dev Duplicate keys in the same batch increment multiple times.
    /// @param keys Keys to increment.
    /// @return values Counter values after each increment.
    function setBatch(bytes32[] calldata keys)
        external
        whenNotPaused
        returns (uint256[] memory values)
    {
        uint256 size = keys.length;
        if (size == 0 || size > maxBatchSize) {
            revert InvalidBatchSize(size, maxBatchSize);
        }
        values = new uint256[](size);
        for (uint256 i = 0; i < size; ) {
            bytes32 key = keys[i];
            uint256 previousValue = _counters[key];
            if (previousValue == type(uint256).max) {
                revert CounterOverflow(key, previousValue);
            }
            uint256 newValue = previousValue + 1;
            _counters[key] = newValue;
            values[i] = newValue;
            emit CounterSet(msg.sender, key, previousValue, newValue);
            unchecked {
                ++i;
            }
        }
        emit CounterBatchSet(msg.sender, size);
    }

    /// @notice Read the current counter for key.
    /// @param key Registry key to read.
    /// @return Current counter value.
    function get(bytes32 key) external view returns (uint256) {
        return _counters[key];
    }

    /// @notice Read many counters in one call.
    /// @param keys Keys to read.
    /// @return values Counter values in the same order as keys.
    function getBatch(bytes32[] calldata keys) external view returns (uint256[] memory values) {
        uint256 size = keys.length;
        values = new uint256[](size);
        for (uint256 i = 0; i < size; ) {
            values[i] = _counters[keys[i]];
            unchecked {
                ++i;
            }
        }
    }

    /// @notice Pause or resume counter writes.
    /// @param newPaused New pause state.
    function setPaused(bool newPaused) external onlyOwner {
        paused = newPaused;
        emit PausedSet(msg.sender, newPaused);
    }

    /// @notice Update the maximum batch size.
    /// @param newLimit New maximum, between 1 and 500.
    function setMaxBatchSize(uint256 newLimit) external onlyOwner {
        if (newLimit == 0 || newLimit > 500) revert InvalidBatchLimit(newLimit);
        uint256 previousLimit = maxBatchSize;
        maxBatchSize = newLimit;
        emit MaxBatchSizeSet(msg.sender, previousLimit, newLimit);
    }

    /// @notice Transfer registry ownership.
    /// @param newOwner New owner address.
    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert InvalidOwner(newOwner);
        address previousOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    /// @notice Returns whether a key has ever been incremented.
    /// @param key Registry key to check.
    /// @return True when the counter is non-zero.
    function isKnown(bytes32 key) external view returns (bool) {
        return _counters[key] != 0;
    }
}
