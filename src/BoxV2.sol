// SPDX-License-Identifier:MIT
pragma solidity ^0.8.30;

import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract BoxV2 is UUPSUpgradeable {
    uint256 internal number;

    /**
     * @dev Sets the number.
     * @param _number The new number.
     */
    function setNumber(uint256 _number) external {
        number = _number;
    }

    // ============================================== External Read Functions ==============================

    /// @notice Returns number.
    function getNumber() external view returns (uint256) {
        return number;
    }

    /// @notice Returns the contract's version.
    function version() external pure returns (uint256) {
        return 2;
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
