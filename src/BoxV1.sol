// SPDX-License-Identifier:MIT
pragma solidity ^0.8.30;

import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract BoxV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    uint256 internal number;

    // ============================================== Constructor ======================================
    /// @custom:oz-upgrades-unsafe-allow constructor.
    constructor() {
        _disableInitializers();
    }

    // =============================================== Initializer ======================================
    /**
     * @notice Initializes the contract.
     * @dev Assigns caller as the contract owner via ownableupgradeable.
     */
    function initialize() public initializer {
        __Ownable_init(); // Sets the caller as the contract owner.
        __UUPSUpgradeable_init(); // Does nothing but its best practice, simply says this is a UUPS contract.
    }

    // ============================================== External Read Functions ==============================

    /// @notice Returns number.
    function getNumber() external view returns (uint256) {
        return number;
    }

    /// @notice Returns the contract's version.
    function version() external pure returns (uint256) {
        return 1;
    }

    // ================================================ Internal Write Function ============================
    /**
     * @notice Authorizes the upgrader.
     * @dev Note Anyone can upgrade. This is intentional for demonstration purposes. In production, restrict upgrade authorization
     * to a  trusted multisig or governance contract.
     * @param newImplementation The new address with the implemented logic.
     */
    function _authorizeUpgrade(address newImplementation) internal override {}
}
