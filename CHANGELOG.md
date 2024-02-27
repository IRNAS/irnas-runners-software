# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)

## [Unreleased]

### Added

-   Automatic creation of systemctl service for the server.
-   Automatic udev rules creation so that the connected device is always available under `/dev/DUT`.

## [0.1.1] - 2024-01-31

### Changed

-   Number of GitHub runners in docker-compose from 2 to 8.

### Fix

-   Instruction in the docker compose readme.
-   Cleanup Dockerfile.

## [0.1.0] - 2023-12-20

### Added

-   Documentation describing `kubernoodles` research for `self-hosted` runner purposes.
-   Documentation and on how to run a `self-hosted` runner locally.
-   Scripts to start a for `self-hosted` runner.
-   Software and docs on how to setup and configure remote `Raspberry Pi`.

[Unreleased]: https://github.com/IRNAS/irnas-runners-software/compare/v0.1.1...HEAD

[0.1.1]: https://github.com/IRNAS/irnas-runners-software/compare/v0.1.0...v0.1.1

[0.1.0]: https://github.com/IRNAS/irnas-runners-software/compare/35b1602a55312371d7350b802b3209c021e9c56e...v0.1.0
