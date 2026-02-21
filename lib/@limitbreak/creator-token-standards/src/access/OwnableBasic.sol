// SPDX-License-Identifier: MIT

pragma solidity ^0.8.4;

import "./OwnablePermissions.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

abstract contract OwnableBasic is OwnablePermissions, Ownable {
    constructor(address initialOwner) Ownable(initialOwner) {}
    function _requireCallerIsContractOwner() internal view virtual override {
        _checkOwner();
    }
}
