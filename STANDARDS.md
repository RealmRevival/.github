# Realm Revival Emulator Standards

Shared engineering conventions for all current and future Rust game server emulators under [RealmRevival](https://github.com/RealmRevival).

## 1. Repository & workspace layout

- One Cargo workspace per game (`edition = "2024"`, `resolver = "3"`, `AGPL-3.0-only`), typically split into:
  `crates/{assets, codegen, crypto, database, protocol, server, launcher}` (plus game-specific tools such as `datacenter` or `tools`).
- Enforce `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, and `cargo test --workspace --locked` in CI.

## 2. Shared organization repositories

Keep game-specific protocols, schemas, and gameplay inside each game repository. Push generic infrastructure upstream first:

| Repository | Scope |
| --- | --- |
| [`RealmRevival/emu-kit`](https://github.com/RealmRevival/emu-kit) | Server libraries pinned by a single Git `rev`: `emu-runtime` (`bind_all`, `drain`, `shutdown(managed)`), `emu-assets` (TSV contracts), `emu-testkit` (loopback port reservations, bounded assertions), `emu-telemetry` (opt-in timing CSV), `emu-reporting` (playtest/datasheet coverage), `emu-gm-bridge` (HTTP JSON status & GM wire types). |
| [`RealmRevival/emu-launcher`](https://github.com/RealmRevival/emu-launcher) | Published on crates.io (`emu-launcher-core`, `emu-launcher-ui`): GPUI shell, options panel, GM console, `load_changelog`, `changelog_card`, updater, managed process lifecycle. |
| [`RealmRevival/emu-research`](https://github.com/RealmRevival/emu-research) | Offline reverse-engineering toolkit: data inventories/diffs, evidence verification, data-only Lua reader (`emu_research.luadata`), and Ghidra scripts. Do not duplicate these scripts inside game repos. |
| [`RealmRevival/.github`](https://github.com/RealmRevival/.github) | Org profile, reusable CI workflow (`rust-ci.yml`), shared release-notes renderer (`scripts/render-release-notes.ps1`), and these standards. |

## 3. SQLite persistence standard

- Keep all DDL in a single **`crates/database/schema.sql`** file loaded via `include_str!("../schema.sql")`. Do not scatter `CREATE TABLE` strings across Rust modules.
- Configure every opened store with `PRAGMA foreign_keys = ON;`, `PRAGMA journal_mode = WAL;`, and `busy_timeout = 5000` (enable `foreign_keys = ON` on in-memory test stores as well).
- Use **relational tables** with foreign keys (`ON DELETE CASCADE` / `ON DELETE SET NULL`) and indexes for entities, collections, and cross-player state (`accounts`, `characters`, items, skills, quests, pets, contacts, guilds, broker listings, mailbox).
- Reserve compact JSON/BLOB columns strictly for **private per-character state** that is always loaded and saved whole (client settings, appearance, hotbars, miscellaneous flags). Never store cross-player or queryable collections solely inside opaque JSON blobs.
- Wrap multi-entity or cross-player mutations (trades, mail claims, guild transfers, account-to-character transfers) in a single SQLite transaction.

## 4. Runtime, launcher & GM bridge

- Server binaries accept `--managed` and wait on `emu_runtime::shutdown(managed)` so launcher-owned servers shut down cleanly when the launcher closes or stops.
- Expose `GET /api/status` and `POST /api/gm/command` using `emu_gm_bridge` wire types so `emu-launcher` works out of the box across every game.
- Use `emu_launcher_core::changelog::load_changelog` and `emu_launcher_ui::changelog_card` for launcher changelogs.

## 5. CI & releases

- Call `RealmRevival/.github/.github/workflows/rust-ci.yml@main` from `.github/workflows/ci.yml` for `fmt`, `clippy`, and `test`, add any game-specific codegen/asset job, and aggregate into a top-level `CI result` job.
- Delegate GitHub release notes rendering to `RealmRevival/.github/scripts/render-release-notes.ps1` (checked out to `.github-shared` in `release.yml`).

## 6. Protocol & evidence discipline

- Define packet schemas and generate wire types; **never** match hardcoded integer opcodes in server handlers.
- Verify protocol, persistence, and lifecycle changes with headless integration tests (`emu-testkit`, ephemeral ports, isolated databases) before live client testing.
- Keep game binaries, extracted client assets, packet captures, SQLite databases, local paths, and proprietary binary addresses (VAs/RVAs/decompiled labels) out of Git.
