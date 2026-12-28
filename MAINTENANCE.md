# Maintenance / 维护

## Source of truth

Each tool repo owns its procedure text
(`skills/<tool>/SKILL.md`, unpackvet at repo root `SKILL.md`).
This repo never hand-edits `skills/*/SKILL.md`: `scripts/sync.py`
fetches upstream `main`, applies the documented scanner-safe wording
tweaks in `REPLACEMENTS`, and appends a generated footer
(CLI install + 中文速览） from `scripts/manifest.json`.

中文：每个工具仓拥有自己的规程文本，本仓不手工改 `skills/*/SKILL.md`；
改规程去上游仓改，然后在这里跑同步。中文速览和安装段在
`scripts/manifest.json` 里维护。

Exception: `skills/descfit/SKILL.md` is a hand-maintained redirect shim —
descfit was merged into pipefit (`pipefit describe`) and its repo
archived, so it is no longer in the sync manifest. 例外：descfit 已并入
pipefit、原仓归档，该技能是手工维护的跳转页，不在同步清单里。

## Routine

```sh
python3 scripts/sync.py        # pull upstream, rewrite skills/
python3 scripts/validate.py    # frontmatter/spec gate
for d in skills/*/; do pipefit skill validate "$d"; done
```

If sync changed anything: eyeball the diff (upstream wording is the
product), bump `CHANGELOG.md`, commit, tag a release when the set of
skills or their procedures materially change.

## Cadence / cron suggestion

- CI (`.github/workflows/validate.yml`) validates every push/PR and,
  weekly (Mon 03:17 UTC), checks upstream drift with
  `sync.py --check` — a red scheduled run means an upstream SKILL.md
  changed and this collection needs a sync commit.
- Suggested local/agent cron (not installed by this repo): every
  2–5 days, run `python3 scripts/sync.py --check`; if it reports
  drift, sync + validate + commit with a changelog entry. Rotate this
  repo into the same maintenance rotation as the tool repos so it
  never looks develop-only.
- When a tool is added/renamed or gains a crates.io release, update
  `scripts/manifest.json` (name, repo, skill_path, crates, zh) and
  both READMEs' tables in the same commit.

## Known scanner false positives

- pipefit ≤0.2.16 warns "description is very short" on YAML folded
  (`>-`) descriptions (allowvet/mojivet/sendvet) — the descriptions are
  535–696 chars; warning only, exit 0.
- Prose describing dangerous commands (allowvet's probe corpus,
  unpackvet's "| Show" table cell) trips naive pipe-to-shell patterns;
  `REPLACEMENTS` in sync.py rewords those two spots. Fixing the
  upstream texts (and pipefit's patterns) would let us drop this.
