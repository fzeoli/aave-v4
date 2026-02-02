// SPDX-License-Identifier: UNLICENSED
// Copyright (c) 2025 Aave Labs
pragma solidity ^0.8.0;

import {EIP712Types} from 'src/libraries/types/EIP712Types.sol';

/// @title EIP712HashLib
/// @notice Helper library for computing EIP-712 struct and type hashes
/// @dev Replaces vm.eip712HashStruct and vm.eip712HashType cheat codes for Hardhat 3 compatibility
library EIP712HashLib {
  // Type hashes for each EIP-712 struct type
  bytes32 public constant PERMIT_TYPEHASH =
    keccak256('Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)');

  bytes32 public constant SET_USER_POSITION_MANAGER_TYPEHASH =
    keccak256(
      'SetUserPositionManager(address positionManager,address user,bool approve,uint256 nonce,uint256 deadline)'
    );

  bytes32 public constant SUPPLY_TYPEHASH =
    keccak256(
      'Supply(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)'
    );

  bytes32 public constant WITHDRAW_TYPEHASH =
    keccak256(
      'Withdraw(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)'
    );

  bytes32 public constant BORROW_TYPEHASH =
    keccak256(
      'Borrow(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)'
    );

  bytes32 public constant REPAY_TYPEHASH =
    keccak256(
      'Repay(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)'
    );

  bytes32 public constant SET_USING_AS_COLLATERAL_TYPEHASH =
    keccak256(
      'SetUsingAsCollateral(address spoke,uint256 reserveId,bool useAsCollateral,address onBehalfOf,uint256 nonce,uint256 deadline)'
    );

  bytes32 public constant UPDATE_USER_RISK_PREMIUM_TYPEHASH =
    keccak256('UpdateUserRiskPremium(address spoke,address user,uint256 nonce,uint256 deadline)');

  bytes32 public constant UPDATE_USER_DYNAMIC_CONFIG_TYPEHASH =
    keccak256('UpdateUserDynamicConfig(address spoke,address user,uint256 nonce,uint256 deadline)');

  /// @notice Computes the EIP-712 struct hash for Permit
  function hashStruct(EIP712Types.Permit memory permit) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          PERMIT_TYPEHASH,
          permit.owner,
          permit.spender,
          permit.value,
          permit.nonce,
          permit.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for SetUserPositionManager
  function hashStruct(
    EIP712Types.SetUserPositionManager memory params
  ) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          SET_USER_POSITION_MANAGER_TYPEHASH,
          params.positionManager,
          params.user,
          params.approve,
          params.nonce,
          params.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for Supply
  function hashStruct(EIP712Types.Supply memory params) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          SUPPLY_TYPEHASH,
          params.spoke,
          params.reserveId,
          params.amount,
          params.onBehalfOf,
          params.nonce,
          params.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for Withdraw
  function hashStruct(EIP712Types.Withdraw memory params) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          WITHDRAW_TYPEHASH,
          params.spoke,
          params.reserveId,
          params.amount,
          params.onBehalfOf,
          params.nonce,
          params.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for Borrow
  function hashStruct(EIP712Types.Borrow memory params) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          BORROW_TYPEHASH,
          params.spoke,
          params.reserveId,
          params.amount,
          params.onBehalfOf,
          params.nonce,
          params.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for Repay
  function hashStruct(EIP712Types.Repay memory params) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          REPAY_TYPEHASH,
          params.spoke,
          params.reserveId,
          params.amount,
          params.onBehalfOf,
          params.nonce,
          params.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for SetUsingAsCollateral
  function hashStruct(
    EIP712Types.SetUsingAsCollateral memory params
  ) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          SET_USING_AS_COLLATERAL_TYPEHASH,
          params.spoke,
          params.reserveId,
          params.useAsCollateral,
          params.onBehalfOf,
          params.nonce,
          params.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for UpdateUserRiskPremium
  function hashStruct(
    EIP712Types.UpdateUserRiskPremium memory params
  ) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          UPDATE_USER_RISK_PREMIUM_TYPEHASH,
          params.spoke,
          params.user,
          params.nonce,
          params.deadline
        )
      );
  }

  /// @notice Computes the EIP-712 struct hash for UpdateUserDynamicConfig
  function hashStruct(
    EIP712Types.UpdateUserDynamicConfig memory params
  ) internal pure returns (bytes32) {
    return
      keccak256(
        abi.encode(
          UPDATE_USER_DYNAMIC_CONFIG_TYPEHASH,
          params.spoke,
          params.user,
          params.nonce,
          params.deadline
        )
      );
  }
}
