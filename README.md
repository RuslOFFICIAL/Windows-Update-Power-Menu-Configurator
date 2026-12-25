# Windows-Update-Power-Menu Configurator (WUPMC)

Small utility to adjust Windows power-menu update flyout behavior on Windows 10 and 11.
It only modifies registry values related to the power menu—it does not disable or remove Windows Update.

## Releases

- **Standalone `.EXE`**: Run **Manual** (one-shot apply) or **Background** (periodic re-apply) as Administrator.
- **Source / `.ZIP` bundle**: Run `WUPMC.bat` or `WUPMC-Background.bat` from the repository root, or invoke the script/binary in `Program/`.
- **Packaging**: Includes build scripts to compile `.ps1` to `.exe` and package release `.zip` archives.

## Versioning

- `Program` changes track `N1` and `N2`.
- `Setup` (packaging, installers, launchers) changes track `N3` and `N4`.

### Version format (`N1.N2-N3.N4-N5`)

- `N1`: Major/noticeable change in `Program` (resets `N2`, `N5`).
- `N2`: Minor/code-level change in `Program` (resets `N5`).
- `N3`: Major/noticeable change in `Setup` (resets `N4`, `N5`).
- `N4`: Minor/code-level change in `Setup` (resets `N5`).
- `N5`: Trivial/patch change such as docs, typos, or formatting.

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
