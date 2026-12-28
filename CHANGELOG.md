# Changelog

## Unreleased — 2026-12-28

- descfit 已合并进 pipefit（`pipefit describe`，v0.2.22），原仓归档：
  `skills/descfit/SKILL.md` 改为跳转技能（命令全部指向
  `pipefit describe …`，安装段改装 pipefit），从 `scripts/manifest.json`
  同步清单移除，不再从归档仓同步；pipefit 技能同步上游 describe 版，
  README 中英表格与安装段同步更新。

## 0.1.1 — 2026-12-28

- 一键安装器 `install.sh` / `install.ps1`：下载 Release zip、校验
  SHA256、装进 `~/.claude/skills` 与 `~/.agents/skills`（可指定目录/
  只装某几个）；README 中英加手动下载表与「为什么没有桌面 App」说明。
  Release 资产：zip + 两个安装脚本 + SHA256SUMS.txt。
## 0.1.0 — 2026-12-28

- Initial collection: 8 skills (sendvet, unpackvet, ingestvet, mojivet,
  svgvet, allowvet, descfit, pipefit), synced from each tool repo's
  SKILL.md with a generated install + 中文速览 footer.
- `scripts/sync.py` / `scripts/validate.py`, CI with pipefit validation
  and a weekly upstream-drift check.
- Bilingual README (English + 中文）, MIT license.
