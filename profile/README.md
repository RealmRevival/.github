# Realm Revival

*Bringing forgotten worlds back to life.*

We build open-source Rust servers and launchers for online games whose official servers have closed. Run a server on your own PC or play over a local network.

## Play locally

| Game | Supported client | Downloads |
| --- | --- | --- |
| [TERA Online](https://github.com/RealmRevival/tera-server-emulator) | Gameforge EU 115.02, Windows x64 | [Latest alpha](https://github.com/RealmRevival/tera-server-emulator/releases/latest) |
| [Dark Blood Online](https://github.com/RealmRevival/darkblood-server-emulator) | Steam 1.6.5 | [Latest alpha](https://github.com/RealmRevival/darkblood-server-emulator/releases/latest) |

Both projects are in alpha. Start with the game README for setup instructions and known limitations. Bring your own compatible game client. We do not distribute game clients or extracted client data.

## Shared Rust libraries

- [emu-launcher](https://github.com/RealmRevival/emu-launcher) provides the GPUI launcher interface, settings and updates.
- [emu-runtime](https://github.com/RealmRevival/emu-runtime) manages server listeners and session shutdown.
- [emu-assets](https://github.com/RealmRevival/emu-assets) reads and validates TSV data.
- [emu-testkit](https://github.com/RealmRevival/emu-testkit) supports headless integration tests.
- [emu-telemetry](https://github.com/RealmRevival/emu-telemetry) measures server performance and exports timing reports.

## Contribute

Report problems in the affected project with your client version, emulator version and steps to reproduce. Remove personal information from logs. Keep game binaries, raw captures and private data out of issues and pull requests.

Realm Revival is an independent community project. Game names and trademarks belong to their respective owners.
