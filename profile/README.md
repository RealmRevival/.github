<p align="center">
  <img src="https://raw.githubusercontent.com/RealmRevival/.github/main/profile/banner.png" alt="Realm Revival — Bringing forgotten worlds back to life." width="100%">
</p>

<p align="center">
  <strong>Open-source servers for online games whose official servers have closed.</strong><br>
  Play on your own PC or host a game for friends on your local network.
</p>

## Choose a game

<table>
<tr>
<td width="50%" valign="top">

### [TERA Online](https://github.com/RealmRevival/tera-server-emulator)

**Gameforge EU · 115.02 · Windows x64**

Create a character, explore the world and follow quests. The launcher builds a local game catalog from your client on first start.

[Download alpha](https://github.com/RealmRevival/tera-server-emulator/releases/latest) · [Setup guide](https://github.com/RealmRevival/tera-server-emulator#readme)

</td>
<td width="50%" valign="top">

### [Dark Blood Online](https://github.com/RealmRevival/darkblood-server-emulator)

**Steam · 1.6.5 · Windows**

Visit towns, take on dungeons and manage your inventory. The launcher can start a local server and up to four clients.

[Download alpha](https://github.com/RealmRevival/darkblood-server-emulator/releases/latest) · [Setup guide](https://github.com/RealmRevival/darkblood-server-emulator#readme)

</td>
</tr>
</table>

> Bring your own compatible game client. Both projects are in alpha. Check the game README for supported features and known limitations before installing.

## Build with us

Both servers are written in Rust. Each project implements its own protocol and game rules, built on three shared repositories.

| Repository | What it does |
| --- | --- |
| [emu-kit](https://github.com/RealmRevival/emu-kit) | Shared Rust server libraries (`emu-runtime`, `emu-assets`, `emu-testkit`, `emu-telemetry`, `emu-reporting`, `emu-gm-bridge`) |
| [emu-launcher](https://github.com/RealmRevival/emu-launcher) | GPUI interface, settings, server controls, GM console and updates |
| [emu-research](https://github.com/RealmRevival/emu-research) | Offline data inventories, comparisons, Ghidra scripts and evidence tracking |

See [STANDARDS.md](https://github.com/RealmRevival/.github/blob/main/STANDARDS.md) for the shared architecture, SQLite persistence, CI, and release conventions used across Realm Revival emulators.

**Found a bug?** Open an issue in the affected project with your client build, emulator version and steps to reproduce. Remove personal information from logs. Keep game binaries, raw captures and private data out of issues and pull requests.

---

Realm Revival is an independent community project. Game names and trademarks belong to their respective owners. · [SVG logo](https://raw.githubusercontent.com/RealmRevival/.github/main/profile/realm-revival.svg)
