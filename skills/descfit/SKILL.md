---
name: descfit
description: Audit why an installed skill or MCP server never triggers. Use when a skill does not trigger, when checking skill description truncation, listing budget, name-only or omitted skills, lost trigger words, duplicate skill/MCP names, or MCP tool-definition token cost per turn.
---

# descfit

Simulate the skill listing the agent actually sees, offline, before blaming
the description wording.

## Run

```bash
descfit check                 # one-screen bill, Claude Code + Codex
descfit check --path <dir>    # scan a specific skills/config directory
descfit simulate --agent codex --context 200k
descfit mcp                   # MCP bill (estimate from config)
descfit stress <skill-dir> --installed 15,30,60
```

Add `--json` for machine-readable output. Exit 1 means findings
(name-only / omitted / duplicates), 0 clean, 2 usage error.

## Interpret

- `truncated`: description+when_to_use passed the per-skill cap
  (Claude Code 1536 chars, Codex 1024). Move trigger words to the front.
- `name-only` / `omitted`: the listing budget (~1% Claude Code, ~2% Codex
  of context) ran out. Shorten descriptions or uninstall unused skills.
- `lost:` lists trigger words that fell past the cut — front-load those.
- MCP bill without `--probe` is an estimate; only suggest `--probe` with
  the user's explicit OK, since it spawns configured servers.

## Boundaries

Visibility simulation under 2026-12 public rules, not a trigger-rate
guarantee. Read-only and offline by default; never run configured MCP
commands without explicit user approval.

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `descfit` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install --git https://github.com/xiaoyuzhou21/descfit --locked
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/descfit/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `descfit --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/descfit>.

## 中文速览

装了技能/MCP 却不触发时，先离线模拟 agent 实际看到的技能清单：描述被截断、只剩名字、被整体省略、触发词丢失、MCP 工具定义每轮的 token 账单。命令 `descfit check --json`；退出码 0 无发现、1 有发现、2 用法错误。默认只读离线；--probe 会真的启动已配置的 MCP 服务器，必须先经用户同意。
