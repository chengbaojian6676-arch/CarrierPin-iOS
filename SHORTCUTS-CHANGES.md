# CarrierSelector Shortcuts and live installation verification

## Added App Intents

- `ReadLastSelectedSIMIntent`: connects through the existing LocalDevVPN/Remote Pairing transport and reports the SIM restored from `InstallationDraftStore`.
- `SelectCMCCConfigIntent`: selects `com.apple.CMCC_cn`, version `73.0`, for the saved SIM and current device.
- `SelectCarrierLab73Intent`: automatically installs `com.apple.CarrierLab`, version `73.0`, for the saved SIM and current device.

The CMCC intent selects the best device variant from the same Profiles search results, downloads the package catalog when needed, skips the in-app confirmation alert, and calls the existing installation pipeline. It returns only after the send operation finishes. The CarrierLab intent follows the same automatic download and installation path as CMCC. A later live SIM read is still required to verify the active bundle and version.

## Installation verification change

The previous flow treated a user-confirmed reboot as a prerequisite for verification. That gate has been removed. A pending install receipt is now verified against the live SIM data returned by the device:

- device identity must match the device that received the install;
- exactly one matching SIM must be found;
- the active bundle identifier must match the target profile;
- for ordinary profile installs, the active version must match the requested version;
- for stock restore, the OS-selected version remains accepted as before.

The pending receipt is cleared only when the live state matches. A second profile selection/install is therefore allowed after the first profile is actually reported active, without a hard-coded reboot requirement. If the device still reports the previous profile after the wait, the second selection is blocked and the app asks for another live check. This preserves the no-blind-retry protection for uncertain installs.

## Validation performed

- Swift syntax parse across all Swift files: passed.
- Python unit tests in `Tests`: 5 passed.
- Full Xcode/iOS build and device runtime test: not run in this environment (Xcode/macOS unavailable).


## Catalog parity

- Shortcut selection uses the same device-filtered `CatalogStore.available(for:)` result as the Profiles page, retaining one highest-scoring HardwareModel variant per bundle ID and version (with the same tie behavior).
- It applies `ProfileSearch.matches` to the exact query (`CMCC_cn` or `CarrierLab`) and exact version (`73.0`) before calling `choose(profile)`.
- The existing receipt gate still requires the prior install to be verified against live SIM data before another profile can be selected. The native installation screen and its confirmation remain in control of installation.


## Automatic CMCC installation

- `connectAndInstallProfile` restores the saved SIM, verifies there is no unreadable or unverified prior receipt, selects the exact `CMCC_cn` 73.0 variant by the Profiles search matcher, downloads packages if needed, checks the same installation blockers, then awaits the existing `install` operation.
- The existing installer still revalidates device identity, SIM identity, HardwareModel compatibility, package integrity, active version/downgrade restrictions, and persists an install receipt before the send. A second install remains blocked until a live read confirms the previous target.
- The Shortcut skips the app's confirmation alert only. It reports that the profile was sent; it does not claim the carrier profile became active. Live SIM verification remains a separate step.


## Automatic CarrierLab installation

- The CarrierLab shortcut uses the same `connectAndInstallProfile` path with the `CarrierLab` search query. It downloads the package catalog if needed, applies device and receipt gates, then waits for the existing installer to return.
- In a combined Shortcut, place `Wait 30 seconds` between CMCC and CarrierLab. The CarrierLab action reconnects and verifies the CMCC receipt first; if the device does not yet report CMCC 73.0 active, the second send is blocked for safety.
