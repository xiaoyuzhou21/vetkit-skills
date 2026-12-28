# vetkit-skills

**Preflight checks your agent runs before it sends, extracts, ingests, or
trusts something.** Eight [Agent Skills](https://agentskills.io) (descfit has been merged into pipefit and its repo archived; it remains as a redirect skill pointing at `pipefit describe`) that teach
Claude Code, Codex, Cursor and other skill-aware agents when and how to run
the `*vet` / `pipefit` Rust CLIs: the exact command, how to read the JSON,
what each exit code means, and when to stop and ask you instead.

中文说明见 [README.zh-CN.md](README.zh-CN.md)。

## Install the skills / 安装技能

**One-click install** (no Node needed; verifies SHA256, installs into
existing `~/.claude/skills` and `~/.agents/skills`):

```sh
# macOS / Linux
curl -fsSL https://raw.githubusercontent.com/xiaoyuzhou21/vetkit-skills/main/install.sh | sh
```

```powershell
# Windows PowerShell
irm https://raw.githubusercontent.com/xiaoyuzhou21/vetkit-skills/main/install.ps1 | iex
```

**Manual download** (latest [Release](https://github.com/xiaoyuzhou21/vetkit-skills/releases),
verify against `SHA256SUMS.txt`): `vetkit-skills-v*.zip` is the skill
pack (unzip, run the bundled `install.sh`, or copy `skills/<name>` into
your skills directory); `install.sh` / `install.ps1` are the standalone
installers above.

**Why no desktop app?** Skills are instruction files for agents (one
`SKILL.md` each); they take effect by living in the agent's skills
directory, and there is no human-facing UI to operate. A desktop shell
would only write those same files with extra steps, so the one-click
installer is this package's installer.

Or use the Node picker — one line, pick the skills you want:

```sh
npx skills add xiaoyuzhou21/vetkit-skills
```

Or install specific skills non-interactively:

```sh
npx skills add xiaoyuzhou21/vetkit-skills --skill sendvet --skill unpackvet -y
npx skills add xiaoyuzhou21/vetkit-skills --list   # just list what's here
```

No Node? Copy a folder by hand into your agent's skills directory, e.g.
`cp -r skills/sendvet ~/.claude/skills/` (Claude Code) or
`cp -r skills/sendvet ~/.agents/skills/` (Codex / shared convention).
Each skill is a single self-contained `SKILL.md`.

> Tell your AI: “Install the vetkit skills from
> github.com/xiaoyuzhou21/vetkit-skills with `npx skills add
> xiaoyuzhou21/vetkit-skills`, then install the CLIs for the skills I picked.”

## Claude Code plugin marketplace

This repo is also a self-hosted Claude Code plugin marketplace (`.claude-plugin/marketplace.json` + `plugin.json`, plugin name `vetkit`):

```sh
claude plugin marketplace add xiaoyuzhou21/vetkit-skills
claude plugin install vetkit@vetkit
```

That installs all eight skills as one plugin. The CLIs themselves still install separately (each skill says how, and stops instead of faking a check when its CLI is missing).

## The skills

| Skill | Run it before… | CLI |
| --- | --- | --- |
| [sendvet](skills/sendvet/SKILL.md) | sending/sharing a `.docx`/`.xlsx`/`.pptx` — hidden sheets, comments, revisions, speaker notes, external connections | [sendvet](https://github.com/xiaoyuzhou21/sendvet) |
| [unpackvet](skills/unpackvet/SKILL.md) | extracting a ZIP/TAR you didn't create — path traversal, escaping links, zip bombs, disguised names | [unpackvet](https://github.com/xiaoyuzhou21/unpackvet) |
| [ingestvet](skills/ingestvet/SKILL.md) | feeding a spreadsheet/database/export to an agent — deterministic JSONL pack + receipt of what's included/excluded/lost | [ingestvet](https://github.com/xiaoyuzhou21/ingestvet) |
| [mojivet](skills/mojivet/SKILL.md) | opening a Chinese CSV in Excel/WPS or sending it — GBK mojibake, long-number truncation, formula injection | [mojivet](https://github.com/xiaoyuzhou21/mojivet) |
| [svgvet](skills/svgvet/SKILL.md) | committing/inlining an AI-generated or untrusted SVG — security + quality two-axis report | [svgvet](https://github.com/xiaoyuzhou21/svgvet) |
| [allowvet](skills/allowvet/SKILL.md) | trusting a coding-agent allowlist — simulate 28 dangerous commands against Claude Code / Codex / Cursor rules | [allowvet](https://github.com/xiaoyuzhou21/allowvet) |
| [descfit → pipefit describe](skills/descfit/SKILL.md) | merged & archived: blaming a skill/MCP that never triggers — run `pipefit describe check` to simulate the listing the agent actually sees (truncation, omission, token bill) | [pipefit](https://github.com/xiaoyuzhou21/pipefit) |
| [pipefit](skills/pipefit/SKILL.md) | the main line: lint Claude Code / Codex skill packs (validate/pack skill folders + describe listing visibility); also scores CLI agent-friendliness 0–100 | [pipefit](https://github.com/xiaoyuzhou21/pipefit) |

Every skill follows the same contract: **prefer `--json`, branch on the
exit code** (`0` proceed · `1` findings, stop and report · `2` the check
did not run, which is never “safe”), report findings without echoing the
sensitive values the tools deliberately withhold, and never treat a clean
report as a guarantee.

## Install the CLIs

Skills are instructions; the checks themselves are small Rust binaries.
Each `SKILL.md` ends with its own install section. In short:

```sh
cargo install sendvet unpackvet ingestvet mojivet svgvet allowvet pipefit
# descfit is merged into pipefit (pipefit describe); no separate install
```

No Rust toolchain? Every tool repo publishes prebuilt Linux/macOS/Windows
binaries on its GitHub Releases page, with `SHA256SUMS.txt` to verify
against. The tools are read-only (mojivet's `fix` writes a new file, never
overwrites), make no network requests, and print bilingual (中文/English)
human reports where noted.

## How this repo is maintained

Each tool repo owns its `SKILL.md`; this collection syncs them and appends
a generated footer (CLI install + 中文速览）. `scripts/sync.py` does the
sync, `scripts/validate.py` checks frontmatter/spec compliance, and CI
also runs `pipefit skill validate` on every skill. See
[MAINTENANCE.md](MAINTENANCE.md).

Two more tools ship their skill in their own repo and are not bundled here
(niche infrastructure; install individually if you need them):
[probevet](https://github.com/xiaoyuzhou21/probevet) (bounded probe
execution) and [receiptvet](https://github.com/xiaoyuzhou21/receiptvet)
(deterministic receipt ledger) — e.g. `npx skills add xiaoyuzhou21/probevet`.

## License

MIT. The CLIs are MIT too; see each tool repo.
