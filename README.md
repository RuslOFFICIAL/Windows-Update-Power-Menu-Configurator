# Windows-Update-Power-Menu Configurator (WUPMC)

Small utility to adjust Windows power-menu update flyout behavior on Windows 10 and 11.
It only modifies registry values related to the power menu—it does not disable or remove Windows Update.

## Releases

- **Standalone `.EXE`**: Run **Manual** (one-shot apply) or **Background** (re-apply every 60 seconds) as Administrator. Background asks before installing anything: the startup task runs a copy in `C:\Program Files\R&C\WUPMC`, and option 3 uninstalls it. After changing `Variables.conf`, choose option 2 again to update the installed copy (for the `.EXE`, rebuild it first).
- **Source / `.ZIP` bundle**: Run `WUPMC.bat` or `WUPMC-Background.bat` from the repository root, or invoke the script/binary in `Program/`.
- **Packaging**: Includes build scripts to compile `.ps1` to `.exe` and package release `.zip` archives.

## Versioning

WUPMC uses [Semantic Versioning](https://semver.org/) with a single version for `Program`.

### Version format (`vMAJOR.MINOR.PATCH`)

- `MAJOR`: Breaking change, such as an incompatible change to `Variables.conf`, file locations or launch behavior (resets `MINOR` and `PATCH`).
- `MINOR`: New backward-compatible feature or noticeable improvement (resets `PATCH`).
- `PATCH`: Bug fix, docs, typos, formatting or other small change.

Versions up to `9.8-7.8-0` used the earlier `N1.N2-N3.N4-N5` format. `v10.0.0` is the first release in the new format.

## `Variables.conf`

- **`Version`**: Current WUPMC version. See [Versioning](#versioning).
- **`TargetValue`**: Decimal `0`–`15` written to `ShutdownFlyoutOptions` (`HKLM\SOFTWARE\Microsoft\WindowsUpdate\Orchestrator`).
- **`enhTargetValue`**: `0` or `1` written to `EnhancedShutdownEnabled` (`HKLM\SOFTWARE\Microsoft\WindowsUpdate\Orchestrator`).

### `TargetValue` reference

| Decimal | Hex | Binary (`B1 B2 B3 B4`) |
| :---: | :---: | :---: |
| 0 | 0 | 0000 |
| 1 | 1 | 0001 |
| 2 | 2 | 0010 |
| 3 | 3 | 0011 |
| 4 | 4 | 0100 |
| 5 | 5 | 0101 |
| 6 | 6 | 0110 |
| 7 | 7 | 0111 |
| 8 | 8 | 1000 |
| 9 | 9 | 1001 |
| 10 | a | 1010 |
| 11 | b | 1011 |
| 12 | c | 1100 |
| 13 | d | 1101 |
| 14 | e | 1110 |
| 15 | f | 1111 |

`1` = enabled, `0` = disabled (verify behavior on your target Windows build, as Microsoft does not document all bits publicly):
- `B1`: Update and Shutdown
- `B2`: Shutdown
- `B3`: Update and Restart
- `B4`: Restart

## More

- [Changelog](CHANGELOG.md)
- [Contributing guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [License](LICENSE.md). By contributing, you agree that your contributions will be licensed under the project's [license](LICENSE.md).
