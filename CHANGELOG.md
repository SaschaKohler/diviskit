# Changelog

## v1.7.11 — diviskit-agent 1.7.11

### Skills

- `diviskit-builder` module references regenerated from the Divi **5.19.1**
  schema dump (schema `adba199f…`, 87 → 88 modules): SKILL.md
  `divi-version` 5.14.0 → 5.19.1, `references/module-formats.md` and
  `references/modules/*` updated, new `divi/global-slot` reference
  (`references/modules/divi_global-slot.md`).
- `claude/diviskit-agent` marketplace bundle re-synced; its
  `plugin.json` version now tracks the diviskit-agent release (1.7.11),
  so `claude plugin update diviskit-agent@diviskit` picks it up.

### Release tooling

- `bin/release.sh --prod` attaches the zip to the production store product
  (namespace `wordpress-diviskit`), analogous to `--staging`.
- Store `requires_php` / `requires` meta are now taken from the plugin
  header (`Requires PHP:` / `Requires at least:`) on dev, staging and prod.
- `release.sh` bumps the Claude bundle `plugin.json` version alongside the
  plugin header for diviskit-agent.
- Release zips are built under `<site>/.diviskit/tmp/release-zips/`
  (previously `.devin/tmp/release-zips/`).

## v1.7.10 — diviskit-agent 1.7.10 (2026-10-12)

### Validation hardening

- `diviskit_validate_blocks` now flags Divi 4 `[et_pb_*]` shortcode markup
  with a dedicated `legacy_shortcode` error code — detected in freeform
  blocks and embedded inside a named block's inner content. LLM output
  pulled from the legacy-corpus fails loudly at validate time instead of
  landing as literal shortcode text in `post_content`. Covered by new
  `ValidateTest` unit tests.
- `diviskit-builder` skill and the AGENTS.md template gain an explicit
  rule: never emit `[et_pb_*]` — authoring targets `<!-- divi/... -->`
  block comments with JSON attrs.

## v1.7.9 — diviskit-agent 1.7.9 (2026-10-12)

### Client support

- Adds DeepSeek Harness (`dsh`) as a supported client:
  `install-skills.sh --client dsh` targets `.dsh/skills/` (project) and
  `$DSH_HOME/skills` (`~/.dsh/skills`, user) — dsh also auto-discovers
  `.agents/skills/` at both levels. Credentials resolve from a
  `dsh-mcp-client` row's `config.env` in `cordis.patch.yml`
  (`!!js process.env.NAME` supported), searched upward from the project
  plus `$DSH_HOME/cordis.patch.yml` and `$DSH_HOME/profiles/*/`.
- New `templates/dsh/cordis.patch.yml` registers `@diviskit/mcp-server`
  through dsh's shipped `dsh-mcp-client` plugin — tools reach the model
  as `mcp__diviskit__diviskit_*`. dsh reads `AGENTS.md` natively, so the
  project-rules template works unchanged.
- Setup docs, README and the AGENTS.md Grundtemplate now cover dsh
  alongside Claude Code, Codex, Devin, opencode and Cursor.

### Tests

- Playwright e2e suite (`tests/e2e`: fresh instance, plugin install,
  skills bundles, MCP, admin UI) plus a wp-phpunit scaffold for
  diviskit-agent. `bin/release.sh` runs the e2e gate by default for
  diviskit-agent (`--tests` / `--skip-tests`).

## v1.7.8 — diviskit-agent 1.7.8 (2026-10-11)

### Client support

- Adds opencode as a supported skill-install client:
  `install-skills.sh --client opencode` targets `.opencode/skills/`
  (project) and `~/.config/opencode/skills/` (user) and resolves
  credentials from `opencode.json[c]` (`mcp.<name>.environment`, v2
  `mcp.servers.<name>.environment`, `{env:NAME}` references, JSONC).
- New `templates/opencode/opencode.json`; setup docs updated.

### MCP Server

- `@diviskit/mcp-server` **1.7.0** published to npm (D4→D5 migrate tools,
  license `support_*` tools).

## v1.7.0 – v1.7.7

Per-release notes for diviskit-agent 1.1 – 1.7.7 live in
`plugins/diviskit-agent/changelog.txt`.

## v1.0.0 — First public Diviskit distribution (2026-09-24)

First public release of the Diviskit stack — the GPL-licensed fork line of
the DiviOps suite, rebranded end-to-end (`diviskit/v1` canonical REST
namespace, `diviops/v1` kept as a compat alias).

### WordPress Plugins

- `diviskit-agent` **1.6.0** — REST bridge (104 routes on `diviskit/v1`,
  identical tree on `diviops/v1`), schema-dump endpoint
  (`schema/module/dump-all`), admin overview with MCP-config snippet +
  schema-dump card.
- `diviskit-design-library` **1.0.0** — GPL fork of diviops-design-library;
  `dsk-*` CSS classes, `_diviskit_design_*` post meta, `diviskit-design-fx` /
  `threejs` script handles.

### MCP Server

- `@diviskit/mcp-server` — source included in `diviskit-server/` (npm
  publication pending). 93 `diviskit_*` tools on the free surface;
  the 18 `diviskit_vk_*` Vendokit tools are Pro and handshake-gated.
  `DIVISKIT_*` env vars canonical, `DIVIOPS_*` accepted as fallbacks.

### Skills (Claude plugin bundle)

- `claude/diviskit-agent` — `diviskit` (harness primer), `diviskit-builder`
  (Divi 5 authoring incl. generated per-module maps, Divi 5.13 schema),
  `diviskit-scf` (SCF/ACF automation).
- `.claude-plugin/marketplace.json` exposes the bundle as the
  `diviskit-agent` plugin: `claude plugin marketplace add SaschaKohler/diviskit`.
- `bin/install-skills.sh` — installer for clients without a plugin
  marketplace (Devin, Codex): `--client devin|codex`, `--scope user|project`.
- `templates/` — project `AGENTS.md` Grundtemplate + Devin
  `mcp_config.local.json` example.

### Pro (separate distribution)

`diviskit-pro` (Vendokit coverage slice), the `diviskit-vendokit` +
`diviskit-mega-menu` skills, and `diviskit-consent` ship in the Pro distribution —
see <https://diviskit.com>.
