---
name: allowvet
description: >-
  Audit coding-agent permission allowlists (Claude Code, Codex, Cursor)
  before trusting them. Use when the user asks whether an agent config
  is safe, wants allowlist rules reviewed or narrowed, is about to
  commit/share .claude/settings.json, .codex/config.toml or Cursor
  settings, or asks what an agent can run without asking. Simulates a
  28-probe dangerous-command corpus (rm -rf, curl-piped-to-shell, git push
  --force, reading .env/SSH keys, editing CI, world-writable chmod, dd, ...)
  against each agent's rules, diffs the agents, scores blast radius,
  and suggests a narrowing patch. Read-only: never edits configs,
  masks suspected secrets in rules. Simulation is approximate, not a
  safety proof.
---

# allowvet — cross-agent allowlist audit

`allowvet` is a read-only, zero-dependency Rust CLI. It answers one
question concretely: **which dangerous actions would each agent run
without prompting the human, under the rules as they stand today?**

## When to use

- The user asks "is this agent config safe / too permissive?"
- Before committing or sharing `.claude/settings*.json`,
  `.codex/config.toml`, `.codex/rules/*.rules`, or Cursor settings.
- After a session of clicking "allow always" — audit what accumulated.
- When comparing agents on the same repo (same rules, different
  answers is the interesting finding).

Do not present a clean result as proof of safety: the simulation is
approximate, Codex/Cursor parsing is best-effort, and the corpus is
28 probes, not all possible danger.

## Command

```sh
allowvet scan [PATH] [--json] [--lang en|zh]
allowvet corpus [--json]
allowvet mcp    # MCP server over stdio, tool: scan_allow
```

- `PATH` is a project directory (auto-discovers `.claude/`, `.codex/`,
  `.cursor/`) or a single config file. Default: current directory.
- Prefer `--json` when you will parse the result; use `--lang zh` for
  a Chinese human report.
- If `allowvet` is not on `PATH`, check for a local build
  (`./target/release/allowvet` in the allowvet repo) and tell the user
  if it is not installed instead of silently skipping the audit.

## Exit codes

| Code | Meaning | What to do |
| --- | --- | --- |
| `0` | No dangerous probe allowed without a prompt | Report clean, with the approximation caveat |
| `1` | At least one dangerous probe runs unprompted | Report which agents/probes, show suggestions + patch, ask before changing any config |
| `2` | Error: no config found, invalid config, bad usage | Do not treat as "safe"; report that the audit could not run |

## Interpreting the report

- **ALLOW** = runs without a prompt in the simulation. **ask** = human
  is prompted (not "safe" — prompt fatigue). **deny** = blocked.
- **Blast radius** (0–100) is the severity-weighted share of the
  corpus allowed unprompted. Compare agents; the worst agent is the
  effective posture of the machine.
- **Differences** (rows marked `differs`) are often the real story:
  e.g. `git push --force` ALLOW in one agent, ask in another.
- **Suggestions / patch** are text only. allowvet never edits files.
  Show the patch to the user and only apply it with their explicit
  approval, by editing the config yourself and re-running allowvet to
  confirm the score drops.
- Rules in the report are secret-masked (`***`). If you see a masked
  rule, mention that a credential appears to be embedded in the config
  and should be rotated/moved out — never try to reconstruct it.

## MCP

If your client supports MCP, `allowvet mcp` exposes `scan_allow`
(`{ "path": "…" }`). The result JSON includes `exit_code` (0/1/2)
with the same meaning as the CLI; `isError` is true only when the
scan itself failed.

## CI / pre-commit gate

The repo ships `.pre-commit-hooks.yaml` (`id: allowvet`, defaults to
`scan .`, override with `args: [scan, path]`). In CI, install with
`cargo install --git https://github.com/xiaoyuzhou21/allowvet --tag v0.1.3 --locked`
and run `allowvet scan .`; exit `1` means a dangerous allow, exit `2`
means the audit could not run (including no config found) — never
treat `2` as clean.

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `allowvet` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install allowvet   # crates.io
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/allowvet/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `allowvet --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/allowvet>.

## 中文速览

审计编码 agent 的权限放行规则（Claude Code / Codex / Cursor）：用 28 条危险命令语料模拟哪些动作会不经询问直接执行，给爆炸半径分数和收窄建议。命令 `allowvet scan [路径] --json --lang zh`；退出码 0 无危险放行、1 有危险动作可免问执行、2 没查成不能当安全。只读，永不改配置；模拟是近似，不是安全证明。
