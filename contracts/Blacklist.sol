// SPDX-License-Identifier: MIT
pragma solidity ^0.5.11;

import { System } from "./System.sol";

/**
 * @title Blacklist Contract
 * @notice System contract to manage blacklisted addresses on Ramestta Network
 * @dev Only system address (0xffffFFFfFFffffffffffffffFfFFFfffFFFfFFfE) can add/remove addresses
 *      This contract is deployed at a system address and queried by validators
 */
contract Blacklist is System {
    
    // Mapping of blacklisted addresses
    mapping(address => bool) public isBlacklisted;
    
    // Array to track all blacklisted addresses
    address[] public blacklistedAddresses;
    
    // Mapping for quick lookup of index in array
    mapping(address => uint256) private addressIndex;
    
    // Events
    event AddressBlacklisted(address indexed account, uint256 timestamp);
    event AddressUnblacklisted(address indexed account, uint256 timestamp);
    
    constructor() public {}
    
    /**
     * @notice Add an address to the blacklist
     * @param account The address to blacklist
     * @dev Can only be called by system address (validators via Heimdall state sync)
     */
    function addToBlacklist(address account) external onlySystem {
        require(account != address(0), "Cannot blacklist zero address");
        require(!isBlacklisted[account], "Address already blacklisted");
        
        isBlacklisted[account] = true;
        addressIndex[account] = blacklistedAddresses.length;
        blacklistedAddresses.push(account);
        
        emit AddressBlacklisted(account, block.timestamp);
    }
    
    /**
     * @notice Remove an address from the blacklist
     * @param account The address to remove from blacklist
     * @dev Can only be called by system address
     */
    function removeFromBlacklist(address account) external onlySystem {
        require(isBlacklisted[account], "Address not blacklisted");
        
        isBlacklisted[account] = false;
        
        // Remove from array by swapping with last element
        uint256 index = addressIndex[account];
        uint256 lastIndex = blacklistedAddresses.length - 1;
        
        if (index != lastIndex) {
            address lastAddress = blacklistedAddresses[lastIndex];
            blacklistedAddresses[index] = lastAddress;
            addressIndex[lastAddress] = index;
        }
        
        blacklistedAddresses.length--;
        delete addressIndex[account];
        
        emit AddressUnblacklisted(account, block.timestamp);
    }
    
    /**
     * @notice Check if an address is blacklisted
     * @param account The address to check
     * @return bool True if blacklisted
     */
    function checkBlacklist(address account) external view returns (bool) {
        return isBlacklisted[account];
    }
    
    /**
     * @notice Get the count of blacklisted addresses
     * @return uint256 Number of blacklisted addresses
     */
    function getBlacklistCount() external view returns (uint256) {
        return blacklistedAddresses.length;
    }
    
    /**
     * @notice Get all blacklisted addresses
     * @return address[] Array of blacklisted addresses
     */
    function getAllBlacklistedAddresses() external view returns (address[] memory) {
        return blacklistedAddresses;
    }
}
