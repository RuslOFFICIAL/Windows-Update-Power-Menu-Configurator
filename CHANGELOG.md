# Changelog

All notable changes to **Windows-Update-Power-Menu-Configurator** are listed here, newest first.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project follows [Semantic Versioning](https://semver.org/).

Each version's date is the date of its last commit.

## [Unreleased]

## [11.0.1] - 2026-12-31

### Fixed
- Changed `&` to `&&` in batch where needed.

### Security
- Restricted reading configuration files to only needed variables.

## [11.0.0] - 2026-12-28

### Added
- Install and uninstall options in `WUPMC-Background`.

### Changed
- The startup task is only installed on request and runs from `C:\Program Files\R&C\WUPMC`.
- Re-check interval from 5 to 60 seconds.
- Only WUPMC's own processes are stopped.
- Building asks before installing `ps2exe`.

### Removed
- Self-unblocking (`Unblock-File`).

### Fixed
- `WUPMC-Background.bat` started the manual version when no EXE was present.

### Security
- The SYSTEM task could run a user-writable file.
- `Variables.conf` could override internal variables.
- Take ownership of the `ProgramData` folder before use.

## [10.0.0] - 2026-12-26

### Added
- `v` before version.

### Changed
- Versioning format from `N1.N2-N3.N4-N5` to `MAJOR.MINOR.PATCH`.
- Code comments.
- `[]` names in `.md` files.

## [9.8-7.8-0] - 2026-12-21

### Added
- `CONTRIBUTORS.md`.
- `Write-Host` before `pause; exit`.
- `{}` to `$` variables in `.PS1` files.

### Changed
- `README.md`.

### Fixed
- Bugs.

## [9.7-7.7-0] - 2026-12-17

### Added
- `CHANGELOG.md`, `SECURITY.md` and `.gitattributes`.
- `Get-Timestamp` function to get UTC timestamp in 'YYYY.MM.DD HH:mm:ss' format.
- Changing `EnhancedShutdownEnabled` to 0.

### Changed
- Updated `.gitignore`.
- CRLF to LF in WUPMC files and log.
- Logging texts.

### Removed
- Unused variables from `WUPMC.ps1` and `WUPMC-Background.ps1`.

## [9.6-7.6-2] - 2026-11-07

### Changed
- Updated `LICENSE.md` from MIT to GPL and updated `CONTRIBUTING.md`.
- Removed `you` phrasing across scripts, build tools, and `README.md`.
- Minor `& ` formatting cleanup in `.bat` launchers and setup scripts.

## [9.6-7.6-1] - 2026-10-20

### Added
- `LICENSE.md` (MIT), `CONTRIBUTING.md`, and `CODE_OF_CONDUCT.md`.

## [9.6-7.6-0] - 2026-10-02

### Added
- Automatic termination of running WUPMC processes before applying updates to prevent conflicts.

## [9.5-7.6-0] - 2026-09-26

### Added
- Version metadata to compiled executable and updated `ProgramData` variable.

## [9.5-7.5-2] - 2026-09-10

### Changed
- Cosmetic update in `WUPMC-Background.ps1` and `Variables.conf`.

## [9.5-7.5-1] - 2026-09-08

### Fixed
- Fixed WUPMC base directory path to `$env:ProgramData\R&C\WUPMC`.

## [9.5-7.5-0] - 2026-09-07

### Changed
- Changed WUPMC base directory to `ProgramData\R&C\WUPMC`.

## [9.4-7.4-0] - 2026-09-05

### Added
- Hexadecimal and decimal value support for variables, plus DWORD validation.

## [9.3-7.3-1] - 2026-09-02

### Changed
- Cosmetic updates across scripts.

## [9.3-7.3-0] - 2026-08-27

### Changed
- Updated `Variables.conf` file reading method.

### Fixed
- Bugs in `WUPMC.ps1`, `WUPMC-Background.ps1`, and `Compile-EXE-File.ps1`.

## [9.2-7.2-0] - 2026-08-15

### Added
- Option in `WUPMC-Background` to choose between running in a window or in the background.

## [9.1-7.2-1] - 2026-08-07

### Changed
- Added `Bytes` unit note to `maxFileSize` in scripts and `Variables.conf`.

## [9.1-7.2-0] - 2026-08-04

### Removed
- 1-second pause during compilation in `Compile-EXE-File.ps1`.

## [9.1-7.1-1] - 2026-08-04

### Changed
- Cosmetic update in `Setup.bat`.

## [9.1-7.1-0] - 2026-08-04

### Fixed
- Compilation issue in `Compile-EXE-File.ps1`.

## [9.1-7.0-0] - 2026-08-04

### Fixed
- Log file bug in `WUPMC-Background.ps1`.

## [9.0-7.0-0] - 2026-08-04

### Added
- `WUPMC-Background` (`WUPMC-Background.ps1` and launcher) and a 500 KB (512,000 bytes) log file size limit.

## [8.0-6.3-0] - 2026-07-31

### Changed
- Updated `Setup` packaging scripts.

## [8.0-6.2-0] - 2026-07-31

### Changed
- Updated `Setup` folder structure.

## [8.0-6.1-0] - 2026-07-31

### Changed
- Updated `Setup` compilation and compression scripts.

## [8.0-6.0-0] - 2026-07-31

### Added
- `Configs/` folder with `Variables.conf`.

## [7.3-5.0-1] - 2026-07-27

### Changed
- Cosmetic update in `WUPMC.ps1`.

## [7.3-5.0-0] - 2026-07-27

### Added
- Self-unblocking (`Unblock-File`) across all scripts.

## [7.2-5.0-0] - 2026-07-27

### Added
- Self-unblocking in `WUPMC.ps1`.

## [7.1-5.0-5] - 2026-07-17

### Changed
- Updated `README.md`.

## [7.1-5.0-4] - 2026-07-15

### Changed
- Updated `README.md` and `Info.conf`.

## [7.1-5.0-3] - 2026-07-15

### Changed
- Cosmetic update in `WUPMC.bat`.

## [7.1-5.0-2] - 2026-07-15

### Changed
- Updated `README.md`.

## [7.1-5.0-1] - 2026-07-15

### Changed
- Updated `README.md`.

## [7.1-5.0-0] - 2026-07-15

### Added
- `targetValue` setting in `Info.conf` and documentation in `README.md`.

## [7.0-5.0-1] - 2026-07-12

### Changed
- Cosmetic update in compilation and compression scripts.

## [7.0-5.0-0] - 2026-07-11

### Added
- Release packaging producing both a standalone `.exe` and a full `.zip` archive.

## [6.0-4.0-0] - 2026-07-08

### Changed
- Adopted three-segment version format (`6.0-4.0-0`).

## [6.0-4.1] - 2026-07-08

### Changed
- Expanded version documentation in `README.md`.

## [6.0-4.0] - 2026-07-07

### Changed
- Replaced `WUPMC.lnk` shortcut with `WUPMC.bat` launcher.

## [5.2-4.0] - 2026-07-04

### Changed
- Slight cosmetic update in `WUPMC.ps1` and `WUPMC_Launcher.bat`.

## [5.1-4.0] - 2026-07-04

### Added
- `Setup.bat` and improved compilation workflow.

## [5.1-3.1] - 2026-07-04

### Changed
- Cosmetic code updates across scripts.

## [5.0-3.0] - 2026-07-01

### Added
- `Setup/` folder and `.zip` release archive creation.

### Fixed
- `Info.conf` path resolution when running via `WUPMC_Launcher.bat`.

## [4.1-2.0] - 2026-06-27

### Changed
- Updated `README.md`.

## [4.0-2.0] - 2026-06-27

### Changed
- Renamed project and main scripts to `WUPMC` and improved code.

## [3.0-2.0] - 2026-06-26

### Added
- `Info.conf` configuration file for version tracking during runtime and compilation.

## [3.0-1.1] - 2026-06-26

### Added
- `.bat` launcher, version display, and Administrator privilege check.

## [2.2.0] - 2026-06-16

### Changed
- Separated compilation and program files into `Compile/` and `Program/` folders and added `pause`.

## [2.1.0] - 2026-06-16

### Added
- Version output and log file path display.

## [2.0.0] - 2026-06-16

### Added
- User confirmation prompt before modifying settings.

## [1.0.0] - 2026-06-16

### Added
- Initial Git release with `Windows-Update-Power-Options.ps1`, `.exe` compilation scripts, `README.md`, and `.gitignore`.
