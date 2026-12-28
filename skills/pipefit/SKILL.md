---
name: pipefit
description: Check whether a CLI is agent-friendly and validate/pack agent skill folders. Use when the user asks to audit a CLI for agent or CI use, add a CI quality gate for a CLI, generate a score badge, or validate, pack, or verify a skill folder before sharing it.
---

# pipefit

`pipefit` probes a CLI the way an agent experiences it (no TTY, stdin
closed, piped output) and scores it 0-100 with concrete fixes. It also
validates and deterministically packs agent skill folders.

## Probe a CLI

```sh
pipefit probe <command>            # human-readable report (ruleset v2)
pipefit probe <command> --json     # machine-readable; parse .score / .checks[]
pipefit probe git curl ls          # leaderboard for several CLIs
pipefit probe <command> --fail-under 80   # CI gate: exit 1 below threshold
pipefit probe <command> --baseline last.json --fail-on-regression
pipefit probe <command> --fix --lang zh   # copy-pasteable fixes, Chinese
pipefit badge <command> --out badge.svg
pipefit badge <command> --endpoint ep.json  # shields.io endpoint JSON
pipefit mcp                        # MCP server over stdio (probe_cli tool)
```

- Only safe probes run: `--help`/`-h`, `--version`/`-V`, one invalid flag.
  Each has a 3s timeout and capped output. Probing still executes the
  target binary — only probe tools the user trusts.
- Exit codes: 0 ok/gate passed, 1 check or gate failed, 2 usage error.
- A low score means "designed for humans first", not "bad tool". Report
  the per-check `fix` fields; do not disparage the tool or its author.
- Scores are only comparable within one ruleset: v2 (0.2.0+) runs
  5-15 points lower than v1 for mature tools. JSON carries `ruleset`
  and `score_v1`; `--ruleset v1` reproduces the old score.
- Do not publish scores for tools whose maintainers did not opt in.

## Validate / pack / verify a skill folder

```sh
pipefit skill validate <dir> [--json]
pipefit skill pack <dir> --out <name>.zip   # deterministic, embedded SHA-256 manifest
pipefit skill verify <name>.zip
```

- `validate` checks SKILL.md frontmatter (`name`, `description`),
  referenced files exist, and scans for dangerous instructions
  (e.g. pipe-to-shell, recursive delete). Findings are a lint, not a
  safety proof: "no findings" means no known patterns matched.
- `pack` refuses folders with validation errors. Same input produces a
  byte-identical ZIP; it prints the archive SHA-256.
- `verify` re-checks CRCs and manifest hashes and rejects
  path-traversal entries. Hash match proves integrity, not trust.

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `pipefit` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install pipefit   # crates.io
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/pipefit/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `pipefit --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/pipefit>.

## 中文速览

检查一个 CLI 对 agent/CI 是否友好（无 TTY、stdin 关闭、管道输出下探测打分 0-100 并给修复建议），也能校验/确定性打包/验证技能文件夹。命令 `pipefit probe <命令> --json`、`pipefit skill validate <目录>`；退出码 0 通过、1 检查或门禁失败、2 用法错误。低分只代表为人优先设计，不要贬低工具或作者。
