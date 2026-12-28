# vetkit-skills（中文说明）

**让 agent 在发送、解压、喂数据、信任配置之前，先跑一遍体检。**
这里是 8 个 [Agent Skills](https://agentskills.io)（其中 descfit 已合并进 pipefit、原仓归档，保留为指向 `pipefit describe` 的跳转技能），教 Claude Code、Codex、
Cursor 等支持技能的 agent：什么时候该跑 `*vet` / `pipefit` 这组 Rust
命令行工具、具体命令是什么、JSON 报告怎么读、每个退出码是什么意思、
什么情况下必须停下来问你。

English: [README.md](README.md)。

## 安装技能（一键 / 一句话 / 手动下载）

**一键安装**（不用 Node，自动校验 SHA256，装进已有的
`~/.claude/skills` 与 `~/.agents/skills`）：

```sh
# macOS / Linux
curl -fsSL https://raw.githubusercontent.com/xiaoyuzhou21/vetkit-skills/main/install.sh | sh
```

```powershell
# Windows PowerShell
irm https://raw.githubusercontent.com/xiaoyuzhou21/vetkit-skills/main/install.ps1 | iex
```

> 不放心 `curl | sh` 很正常：脚本很短，先打开 [install.sh](install.sh)
> 看完再跑；或按下面手动下载表来。只装某几个：
> `./install.sh ~/.claude/skills sendvet unpackvet`。

**手动下载**（到 [Releases](https://github.com/xiaoyuzhou21/vetkit-skills/releases)
找最新版，对照 `SHA256SUMS.txt` 校验）：

| 下载这个 | 适合谁 | 怎么装 |
|---|---|---|
| `vetkit-skills-v*.zip` | 所有人（技能包本体） | 解压后运行包里的 `install.sh`，或把 `skills/<名字>` 拷进技能目录 |
| `install.sh` | macOS / Linux | `sh install.sh`（自动下载+校验+安装） |
| `install.ps1` | Windows | PowerShell 里运行（同上） |

**为什么没有桌面 App？** 技能是给 agent 读的指令文件（每个技能一个
`SKILL.md`），装进 agent 的 skills 目录即生效，没有需要人盯着操作的
界面；做个桌面 App 壳最终还是往 skills 目录写文件，多一层没有收益。
一键安装脚本就是这个包的安装器。

用 Node 的选择器装（一句话）：

```sh
npx skills add xiaoyuzhou21/vetkit-skills
```

会弹出选择器，勾选你想要的技能即可。也可以指定技能、免交互安装：

```sh
npx skills add xiaoyuzhou21/vetkit-skills --skill sendvet --skill unpackvet -y
npx skills add xiaoyuzhou21/vetkit-skills --list   # 只看清单不安装
```

没有 Node 也行：把技能文件夹手动拷贝到 agent 的技能目录，例如
`cp -r skills/sendvet ~/.claude/skills/`（Claude Code）或
`cp -r skills/sendvet ~/.agents/skills/`（Codex / 通用约定）。
每个技能就是一个自包含的 `SKILL.md`。

> 让你的 AI 安装时可以这样说：「用 `npx skills add xiaoyuzhou21/vetkit-skills`
> 从 github.com/xiaoyuzhou21/vetkit-skills 安装 vetkit 技能，
> 然后把我选的技能对应的 CLI 也装上。」

## Claude Code 插件市场

本仓同时是自托管的 Claude Code 插件市场（`.claude-plugin/marketplace.json` + `plugin.json`，插件名 `vetkit`）：

```sh
claude plugin marketplace add xiaoyuzhou21/vetkit-skills
claude plugin install vetkit@vetkit
```

一条命令装齐八个技能。CLI 本体仍需单独安装（每个技能里写了装法；CLI 缺失时技能会停下说明，不会假装检查过）。

## 技能清单

| 技能 | 什么时候跑 | 工具仓 |
| --- | --- | --- |
| [sendvet](skills/sendvet/SKILL.md) | 发送/分享 docx/xlsx/pptx 前查隐藏内容：隐藏表、批注、修订、演讲者备注、外部连接 | [sendvet](https://github.com/xiaoyuzhou21/sendvet) |
| [unpackvet](skills/unpackvet/SKILL.md) | 解压别人给的 ZIP/TAR 前体检：路径穿越、链接逃逸、解压炸弹、伪装文件名 | [unpackvet](https://github.com/xiaoyuzhou21/unpackvet) |
| [ingestvet](skills/ingestvet/SKILL.md) | 把表格/数据库/导出文件喂给 agent 前：确定性打包 JSONL + 回执，什么被包含/排除/丢失都登记 | [ingestvet](https://github.com/xiaoyuzhou21/ingestvet) |
| [mojivet](skills/mojivet/SKILL.md) | 中文 CSV 进 Excel/WPS 或发给别人前：GBK 乱码、长数字截断、公式注入 | [mojivet](https://github.com/xiaoyuzhou21/mojivet) |
| [svgvet](skills/svgvet/SKILL.md) | AI 生成或来历不明的 SVG 入库/内联前：安全 + 质量双轴审查 | [svgvet](https://github.com/xiaoyuzhou21/svgvet) |
| [allowvet](skills/allowvet/SKILL.md) | 信任编码 agent 的权限放行规则前：28 条危险命令模拟 Claude Code / Codex / Cursor 规则 | [allowvet](https://github.com/xiaoyuzhou21/allowvet) |
| [descfit → pipefit describe](skills/descfit/SKILL.md) | 已合并归档：技能/MCP 装了却不触发时，用 `pipefit describe check` 离线模拟 agent 实际看到的技能清单（截断/省略/token 账单） | [pipefit](https://github.com/xiaoyuzhou21/pipefit) |
| [pipefit](skills/pipefit/SKILL.md) | 主线：Claude Code / Codex 技能包 lint（校验/打包技能文件夹 + describe 清单可见性）；也能给 CLI 打 agent 友好分 0–100 | [pipefit](https://github.com/xiaoyuzhou21/pipefit) |

所有技能同一套约定：**优先 `--json`，按退出码分支**
（`0` 可继续 · `1` 有发现，停下报告 · `2` 检查根本没跑成，
绝不能当“安全”），报告时不回显工具刻意扣下的敏感值，
干净的报告也不等于保证安全。

## 安装 CLI 本体

技能是指令，真正的检查是几个小 Rust 二进制。每个 `SKILL.md` 末尾都有
自己的安装段。简版：

```sh
cargo install sendvet unpackvet ingestvet mojivet svgvet allowvet pipefit
# descfit 已并入 pipefit（pipefit describe），不用再单独装
```

没有 Rust 工具链？每个工具仓的 GitHub Releases 页都有预编译的
Linux/macOS/Windows 二进制，附 `SHA256SUMS.txt` 可校验哈希。
工具只读（mojivet 的 `fix` 写新文件、从不覆盖原文件）、不联网，
人读报告支持中英双语（见各技能说明）。

## 这个仓怎么维护

每个工具仓拥有自己的 `SKILL.md`；本集合仓同步它们并追加生成的页脚
（CLI 安装 + 中文速览）。`scripts/sync.py` 负责同步，
`scripts/validate.py` 校验 frontmatter 与规范合规，
CI 还会对每个技能跑 `pipefit skill validate`。详见
[MAINTENANCE.md](MAINTENANCE.md)。

另有两个工具的技能在各自仓里、未打包进本集合（偏基础设施，
需要时单独装）：[probevet](https://github.com/xiaoyuzhou21/probevet)
（有界探针执行）、[receiptvet](https://github.com/xiaoyuzhou21/receiptvet)
（确定性回执账本），例如 `npx skills add xiaoyuzhou21/probevet`。

## 许可证

MIT。各 CLI 本体也是 MIT，见各自工具仓。
