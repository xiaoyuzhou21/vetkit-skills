---
name: descfit
description: Audit why an installed skill or MCP server never triggers, via pipefit describe (descfit was merged into pipefit and its repo archived). Use when a skill does not trigger, when checking skill description truncation, listing budget, name-only or omitted skills, lost trigger words, duplicate skill/MCP names, or MCP tool-definition token cost per turn.
---

# descfit → pipefit describe

`descfit` has been merged into
[pipefit](https://github.com/xiaoyuzhou21/pipefit) as the `describe`
subcommand, and the standalone descfit repo is archived. This skill is
kept as a redirect so existing installs keep triggering; run the
`pipefit describe` commands below instead of any `descfit` binary.

Simulate the skill listing the agent actually sees, offline, before
blaming the description wording.

## Run

```bash
pipefit describe check                 # one-screen bill, Claude Code + Codex
pipefit describe check --path <dir>    # scan a specific skills/config directory
pipefit describe simulate --agent codex --context 200k
pipefit describe mcp                   # MCP bill (estimate from config)
pipefit describe stress <skill-dir> --installed 15,30,60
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
commands without explicit user approval. Config secrets are always
redacted (presence/counts only).

<!-- vetkit-skills: redirect shim, descfit merged into pipefit describe; not synced from the archived descfit repo -->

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
the procedure now lives in pipefit's `describe` subcommand
(<https://github.com/xiaoyuzhou21/pipefit>), which absorbed descfit.

## 中文速览

descfit 已合并进 pipefit（原仓归档），本技能保留为跳转：装了技能/MCP
却不触发时，用 `pipefit describe check` 离线模拟 agent 实际看到的技能
清单：描述被截断、只剩名字、被整体省略、触发词丢失、MCP 工具定义
每轮的 token 账单。退出码 0 无发现、1 有发现、2 用法错误。默认只读
离线；--probe 会真的启动已配置的 MCP 服务器，必须先经用户同意。
