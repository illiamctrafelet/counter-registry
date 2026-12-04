// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title CounterRegistry
/// @notice Stores one increasing counter per bytes32 key.
contract CounterRegistry {
    mapping(bytes32 => uint256) private _counters;

    event CounterSet(
        address indexed caller,
        bytes32 indexed key,
        uint256 previousValue,
        uint256 newValue
    );

    error CounterOverflow(bytes32 key, uint256 currentValue);

    /// @notice Increment the counter for key by one.
    function set(bytes32 key) external returns (uint256 newValue) {
        uint256 previousValue = _counters[key];
        if (previousValue == type(uint256).max) {
            revert CounterOverflow(key, previousValue);
        }
        newValue = previousValue + 1;
        _counters[key] = newValue;
        emit CounterSet(msg.sender, key, previousValue, newValue);
    }

    /// @notice Read the current counter for key.
    function get(bytes32 key) external view returns (uint256) {
        return _counters[key];
    }
}
