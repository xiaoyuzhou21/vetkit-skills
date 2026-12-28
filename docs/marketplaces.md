# Distribution channels / 分发渠道清单

Status as of 2026-12-28. Nothing here was registered on anyone's behalf;
channels needing an account/login are listed for the maintainer to do
personally.

## Works today, no registration

- **skills CLI** (`npx skills add xiaoyuzhou21/vetkit-skills`) — reads
  this GitHub repo directly; also surfaces on skills.sh once people
  install from it (listing is driven by install telemetry, no signup).
- **Manual copy** into `~/.claude/skills/`, `~/.agents/skills/`, etc.
- **GitHub Release** of this repo (zip of `skills/`) for offline use.

## Needs maintainer login / account (not done for you)

| Channel | What it takes | Notes |
| --- | --- | --- |
| skills.sh / Vercel skills directory | GitHub account; listing appears via `npx skills` installs | No separate submission form found; drive installs first |
| Anthropic / Claude plugin marketplace | Anthropic account + plugin submission/review | Skills would need repackaging as a Claude Code plugin (`.claude-plugin/plugin.json`) |
| Cursor marketplace / rules directory | Cursor account | Cursor consumes skills/rules via its own directory submission |
| Smithery / MCP registries (for the tools' `mcp` modes) | Account + server listing per tool | Applies to mojivet/svgvet/allowvet/pipefit MCP modes (descfit merged into pipefit describe, repo archived), not the skills themselves |
| awesome-claude-skills and similar lists | GitHub PR from maintainer account | A PR is a public act under your name; left for you to approve/send |

中文：上面“需要登录”的渠道都没有替你注册；要上哪个你点头，
我们再准备材料，你本人登录提交。
