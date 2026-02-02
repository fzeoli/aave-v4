# Hardhat 3 Compatibility

This document describes the Hardhat 3 integration for Aave V4, including all adaptations made and compatibility gaps discovered.

## Overview

Aave V4 uses Foundry as its primary build and test tool. Hardhat 3 support has been added for contract compilation and Solidity tests. Both toolchains can coexist and share the same source and test files.

## Test Results Summary

| Runner    | Passing | Failing | Pass Rate |
| --------- | ------- | ------- | --------- |
| Hardhat 3 | 1138    | 22      | 98.1%     |
| Foundry   | All     | 0       | 100%      |

---

## Adaptations Made

### 1. Package Configuration

#### 1.1 ESM Module Type

Hardhat 3 requires ECMAScript Modules (ESM).

**File:** `package.json`

```json
{
  "type": "module"
}
```

#### 1.2 Dependencies Added

**File:** `package.json`

```json
{
  "devDependencies": {
    "hardhat": "^3.0.0",
    "forge-std": "github:foundry-rs/forge-std#v1.9.7"
  }
}
```

Note: The `forge-std` npm package on registry only has versions up to 1.1.2. Version 1.9.7+ must be installed from GitHub.

#### 1.3 NPM Scripts Added

**File:** `package.json`

```json
{
  "scripts": {
    "hardhat:compile": "hardhat compile",
    "hardhat:test": "hardhat test solidity"
  }
}
```

### 2. Hardhat Configuration

**File:** `hardhat.config.ts`

```typescript
import { HardhatUserConfig } from "hardhat/config";

const config: HardhatUserConfig = {
  solidity: {
    version: "0.8.28",
    settings: {
      optimizer: {
        enabled: true,
        runs: 100,
      },
      evmVersion: "cancun",
      metadata: {
        bytecodeHash: "none",
      },
    },
  },
  paths: {
    sources: "./src",
    tests: {
      solidity: "./tests",
    },
    artifacts: "./artifacts",
    cache: "./cache",
  },
};

export default config;
```

Settings match `foundry.toml` for consistency.

### 3. Import Remappings

Hardhat 3 uses `remappings.txt` files (same format as Foundry) instead of configuration-based remappings.

**File:** `remappings.txt`

```
src/=src/
tests/=tests/
forge-std/=node_modules/forge-std/src/
```

**Key difference:** Foundry uses `lib/forge-std` (git submodule), Hardhat uses `node_modules/forge-std` (npm).

### 4. Gitignore Updates

**File:** `.gitignore`

```
artifacts/
```

Added Hardhat's artifact output directory.

### 5. EIP-712 Cheat Code Replacement

Hardhat 3's EDR does not support `vm.eip712HashStruct` and `vm.eip712HashType` cheat codes.

**Solution:** Created `tests/utils/EIP712HashLib.sol` with pure Solidity implementations.

#### 5.1 Type Hash Constants

```solidity
bytes32 public constant PERMIT_TYPEHASH =
  keccak256('Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)');

bytes32 public constant SET_USER_POSITION_MANAGER_TYPEHASH =
  keccak256('SetUserPositionManager(address positionManager,address user,bool approve,uint256 nonce,uint256 deadline)');

bytes32 public constant SUPPLY_TYPEHASH =
  keccak256('Supply(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)');

bytes32 public constant WITHDRAW_TYPEHASH =
  keccak256('Withdraw(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)');

bytes32 public constant BORROW_TYPEHASH =
  keccak256('Borrow(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)');

bytes32 public constant REPAY_TYPEHASH =
  keccak256('Repay(address spoke,uint256 reserveId,uint256 amount,address onBehalfOf,uint256 nonce,uint256 deadline)');

bytes32 public constant SET_USING_AS_COLLATERAL_TYPEHASH =
  keccak256('SetUsingAsCollateral(address spoke,uint256 reserveId,bool useAsCollateral,address onBehalfOf,uint256 nonce,uint256 deadline)');

bytes32 public constant UPDATE_USER_RISK_PREMIUM_TYPEHASH =
  keccak256('UpdateUserRiskPremium(address spoke,address user,uint256 nonce,uint256 deadline)');

bytes32 public constant UPDATE_USER_DYNAMIC_CONFIG_TYPEHASH =
  keccak256('UpdateUserDynamicConfig(address spoke,address user,uint256 nonce,uint256 deadline)');
```

#### 5.2 Struct Hash Functions

```solidity
function hashStruct(EIP712Types.Permit memory permit) internal pure returns (bytes32) {
  return keccak256(abi.encode(
    PERMIT_TYPEHASH,
    permit.owner,
    permit.spender,
    permit.value,
    permit.nonce,
    permit.deadline
  ));
}
// ... similar functions for all other types
```

#### 5.3 Files Modified

| File                                                                | Change                                                   |
| ------------------------------------------------------------------- | -------------------------------------------------------- |
| `tests/Base.t.sol`                                                  | Added import, replaced 2 usages of `vm.eip712HashStruct` |
| `tests/unit/misc/SignatureGateway/SignatureGateway.Base.t.sol`      | Added import, replaced 7 usages of `vm.eip712HashStruct` |
| `tests/unit/misc/SignatureGateway/SignatureGateway.Constants.t.sol` | Added import, replaced 7 usages of `vm.eip712HashType`   |
| `tests/unit/Spoke/Spoke.SetUserPositionManagerWithSig.t.sol`        | Added import, replaced 1 usage of `vm.eip712HashType`    |

#### 5.4 Code Transformation Examples

**Before:**

```solidity
vm.eip712HashStruct('Permit', abi.encode(permit))
```

**After:**

```solidity
EIP712HashLib.hashStruct(permit)
```

**Before:**

```solidity
vm.eip712HashType('SetUserPositionManager')
```

**After:**

```solidity
EIP712HashLib.SET_USER_POSITION_MANAGER_TYPEHASH
```

### 6. Prank Nesting Fix

Hardhat's EDR is stricter about nested pranks than Foundry.

**Error encountered:**

```
vm.prank: cannot override an ongoing prank with a single vm.prank; use vm.startPrank to override the current prank
```

**File:** `tests/Base.t.sol`

**Before:**

```solidity
function _proxify(
  address deployer,
  address impl,
  address proxyAdminOwner,
  bytes memory initData
) internal returns (address) {
  vm.prank(deployer);
  TransparentUpgradeableProxy proxy = new TransparentUpgradeableProxy(
    impl,
    proxyAdminOwner,
    initData
  );
  return address(proxy);
}
```

**After:**

```solidity
function _proxify(
  address deployer,
  address impl,
  address proxyAdminOwner,
  bytes memory initData
) internal returns (address) {
  vm.startPrank(deployer);
  TransparentUpgradeableProxy proxy = new TransparentUpgradeableProxy(
    impl,
    proxyAdminOwner,
    initData
  );
  vm.stopPrank();
  return address(proxy);
}
```

**Root cause:** The `_proxify` function is called from `_deploySpokeWithOracle`, which has a `pausePrank` modifier. When an outer `vm.startPrank` is paused and the inner function tries to use `vm.prank`, Hardhat's EDR rejects it. Using explicit `vm.startPrank`/`vm.stopPrank` boundaries resolves this.

---

## Compatibility Gaps (Unfixed)

These are behavioral differences that cause test failures on Hardhat 3 but pass on Foundry.

### Gap 1: `vm.expectRevert` Call Depth Handling

**Error:**

```
Error: call didn't revert at a lower depth than cheatcode call depth
```

**Affected tests (4):**

- `MathUtilsTest#test_mulDivUp_RevertOnOverflow`
- `MathUtilsTest#test_mulDivUp_RevertOnDivByZero`
- `MathUtilsTest#test_mulDivDown_RevertOnOverflow`
- `MathUtilsTest#test_mulDivDown_RevertOnDivByZero`

**Description:** Hardhat's EDR has different semantics for tracking call depth when `vm.expectRevert` is used. The revert occurs but at a different call depth than EDR expects.

**Example test:**

```solidity
function test_mulDivUp_RevertOnOverflow() public {
  vm.expectRevert();
  MathUtils.mulDivUp(type(uint256).max, type(uint256).max, 1);
}
```

### Gap 2: `vm.expectRevert` with Internal Library Calls

**Error:**

```
Error: call didn't revert at a lower depth than cheatcode call depth
```

**Affected tests (6):**

- `MathUtilsTest#test_fuzz_mulDivUp`
- `MathUtilsTest#test_fuzz_mulDivDown`
- `MathUtilsTest#test_calculateLinearInterest_reverts_on_past_timestamp`
- `MathUtilsTest#test_add_positive_operand`
- `MathUtilsTest#test_add_negative_operand`
- `MathUtilsTest#test_add_edge_cases`

**Description:** Similar to Gap 1, but occurs in fuzz tests and tests with internal library calls.

### Gap 3: Arithmetic Overflow in Fuzz Tests

**Error:**

```
Error: panic: arithmetic underflow or overflow (0x11)
```

**Affected tests (3):**

- `PositionStatusMapTest#test_nextCollateral(uint256)`
- `PositionStatusMapTest#test_nextBorrowing(uint256)`
- `PositionStatusMapTest#test_next(uint256)`

**Description:** These fuzz tests use `vm.randomUint` to generate test inputs. Hardhat's EDR generates different random sequences that trigger overflow conditions not encountered in Foundry's sequences.

**Note:** The warning indicates "The test is not safe to replay because it uses impure cheatcodes: randomUint"

### Gap 4: Event Log Matching in Complex Scenarios

**Error:**

```
Error: log != expected log
```

**Affected tests (7):**

- `SpokeLiquidationCallPremiumTest#test_liquidationCall_fuzz_OneCollateral_ManyDebts_UserSolvent`
- `SpokeLiquidationCallPremiumTest#test_liquidationCall_fuzz_ManyCollaterals_OneDebt_UserSolvent`
- `SpokeLiquidationCallPremiumTest#test_liquidationCall_fuzz_ManyCollaterals_ManyDebts_UserSolvent`
- `SpokeLiquidationCallPremiumTest#test_liquidationCall_fuzz_ManyCollaterals_ManyDebts_UserInsolvent`
- `SpokeLiquidationCallTest_NoLiquidationBonus_SmallPosition#test_liquidationCall_fuzz_OneCollateral_ManyDebts_UserSolvent`
- `SpokeDynamicConfigTest#test_fuzz_addDynamicReserveConfig_trailing_order`
- `HubConfigTest#test_updateAssetConfig_fuzz_UseExistingSpokeAsFeeReceiver_revertsWith_SpokeAlreadyListed`

**Description:** Event logs emitted during test execution don't match expected logs. This may be due to:

- Different random seed generation affecting test state
- Subtle differences in event ordering or encoding
- Precision differences in intermediate calculations

### Gap 5: Gas Test Behavioral Differences

**Affected tests (2):**

- `SpokeOperations_Gas_Tests#test_updateUserDynamicConfig`
- `SpokeOperations_ZeroRiskPremium_Gas_Tests#test_updateUserDynamicConfig`

**Description:** Gas measurement tests may have different behavior due to EDR's gas accounting differing from Foundry's EVM implementation.

### Gap 6: Insufficient Liquidity Edge Case

**Affected tests (1):**

- `HubSweepTest#test_sweep_revertsWith_InsufficientLiquidity`

**Description:** Edge case handling for insufficient liquidity reverts differently.

### Gap 7: Premium Refresh with Accrual

**Affected tests (1):**

- `HubRefreshPremiumTest#test_refreshPremium_fuzz_withAccrual`

**Description:** Fuzz test with premium calculations and interest accrual has different behavior.

### Gap 8: ERC20 Allowance Error Handling

**Affected tests (1):**

- `SignatureGateway_InsufficientAllowance_Test#test_supplyWithSig_revertsWith_ERC20InsufficientAllowance`

**Description:** ERC20 insufficient allowance revert detection differs.

---

## Summary of All Failing Tests (22)

| Category           | Test                                                                      | Error Type          |
| ------------------ | ------------------------------------------------------------------------- | ------------------- |
| expectRevert depth | `MathUtilsTest#test_mulDivUp_RevertOnOverflow`                            | call depth          |
| expectRevert depth | `MathUtilsTest#test_mulDivUp_RevertOnDivByZero`                           | call depth          |
| expectRevert depth | `MathUtilsTest#test_mulDivDown_RevertOnOverflow`                          | call depth          |
| expectRevert depth | `MathUtilsTest#test_mulDivDown_RevertOnDivByZero`                         | call depth          |
| expectRevert depth | `MathUtilsTest#test_fuzz_mulDivUp`                                        | call depth          |
| expectRevert depth | `MathUtilsTest#test_fuzz_mulDivDown`                                      | call depth          |
| expectRevert depth | `MathUtilsTest#test_calculateLinearInterest_reverts_on_past_timestamp`    | call depth          |
| expectRevert depth | `MathUtilsTest#test_add_positive_operand`                                 | call depth          |
| expectRevert depth | `MathUtilsTest#test_add_negative_operand`                                 | call depth          |
| expectRevert depth | `MathUtilsTest#test_add_edge_cases`                                       | call depth          |
| Fuzz overflow      | `PositionStatusMapTest#test_nextCollateral`                               | arithmetic overflow |
| Fuzz overflow      | `PositionStatusMapTest#test_nextBorrowing`                                | arithmetic overflow |
| Fuzz overflow      | `PositionStatusMapTest#test_next`                                         | arithmetic overflow |
| Log mismatch       | `SpokeLiquidationCallPremiumTest#...UserSolvent` (3 tests)                | log != expected     |
| Log mismatch       | `SpokeLiquidationCallPremiumTest#...UserInsolvent`                        | log != expected     |
| Log mismatch       | `SpokeLiquidationCallTest_NoLiquidationBonus_SmallPosition#...`           | log != expected     |
| Log mismatch       | `SpokeDynamicConfigTest#test_fuzz_addDynamicReserveConfig_trailing_order` | log != expected     |
| Log mismatch       | `HubConfigTest#test_updateAssetConfig_fuzz_...`                           | log != expected     |
| Gas test           | `SpokeOperations_Gas_Tests#test_updateUserDynamicConfig`                  | unknown             |
| Gas test           | `SpokeOperations_ZeroRiskPremium_Gas_Tests#test_updateUserDynamicConfig`  | unknown             |
| Edge case          | `HubSweepTest#test_sweep_revertsWith_InsufficientLiquidity`               | unknown             |
| Edge case          | `HubRefreshPremiumTest#test_refreshPremium_fuzz_withAccrual`              | unknown             |
| Edge case          | `SignatureGateway_InsufficientAllowance_Test#...`                         | unknown             |

---

## Unsupported Cheat Codes

The following forge-std cheat codes are not supported by Hardhat 3's EDR:

| Cheat Code            | Status        | Workaround                               |
| --------------------- | ------------- | ---------------------------------------- |
| `vm.eip712HashStruct` | Not supported | Use `EIP712HashLib.hashStruct()`         |
| `vm.eip712HashType`   | Not supported | Use `EIP712HashLib.*_TYPEHASH` constants |

For the full list of supported cheat codes, see: https://hardhat.org/docs/reference/cheatcodes/cheatcodes-overview

---

## Recommendations

1. **Use Foundry for CI/CD**: All tests pass on Foundry
2. **Use Hardhat for deployment scripts**: Better integration with deployment tooling
3. **Track EDR updates**: Behavioral differences may be resolved in future versions
4. **Keep both tools in sync**: Ensure compiler settings match between `foundry.toml` and `hardhat.config.ts`

---

## File Change Summary

### New Files Created

| File                             | Purpose                     |
| -------------------------------- | --------------------------- |
| `hardhat.config.ts`              | Hardhat 3 configuration     |
| `remappings.txt`                 | Solidity import remappings  |
| `tests/utils/EIP712HashLib.sol`  | EIP-712 hash helper library |
| `docs/HARDHAT3_COMPATIBILITY.md` | This documentation          |

### Files Modified

| File                                                                | Changes                                                      |
| ------------------------------------------------------------------- | ------------------------------------------------------------ |
| `package.json`                                                      | Added `type: module`, Hardhat + forge-std deps, npm scripts  |
| `.gitignore`                                                        | Added `artifacts/`                                           |
| `tests/Base.t.sol`                                                  | Import EIP712HashLib, replace cheat codes, fix prank nesting |
| `tests/unit/misc/SignatureGateway/SignatureGateway.Base.t.sol`      | Import EIP712HashLib, replace cheat codes                    |
| `tests/unit/misc/SignatureGateway/SignatureGateway.Constants.t.sol` | Import EIP712HashLib, replace cheat codes                    |
| `tests/unit/Spoke/Spoke.SetUserPositionManagerWithSig.t.sol`        | Import EIP712HashLib, replace cheat codes                    |

---

## References

- [Hardhat 3 Documentation](https://hardhat.org/docs)
- [Hardhat 3 Cheatcodes Reference](https://hardhat.org/docs/reference/cheatcodes/cheatcodes-overview)
- [EDR GitHub Repository](https://github.com/NomicFoundation/edr)
- [Forge Standard Library](https://github.com/foundry-rs/forge-std)
