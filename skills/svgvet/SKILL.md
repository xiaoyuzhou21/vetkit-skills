---
name: svgvet
description: Vet AI-generated or untrusted SVG before it enters a repo, asset library or page. Two-axis (security + quality) report-only check via CLI or MCP. Use whenever an SVG was produced by a model, downloaded, or pasted from chat and is about to be committed, inlined or shipped.
---

# svgvet — SVG 入库前双轴审查

svgvet 只报不改：它不清洗、不修复、不保证安全。清洗用 DOMPurify / svg-hush，
洗完再跑 svgvet 复核。报告干净 ≠ 安全，只能说“未发现已知问题模式”。

## 何时用

- 模型刚生成一个 SVG，准备写进仓库 / 素材库 / 页面之前。
- 从网上下载、从聊天记录粘贴的 SVG 入库前。
- 批量审计仓库里已有的 SVG：`svgvet check assets/**/*.svg --json`。

## 怎么用

```console
svgvet check candidate.svg                 # 人读报告
svgvet check candidate.svg --json          # 机器读，agent 首选
svgvet check a.svg b.svg --fail-on security  # 安全轴硬门禁，质量警告先放行
cat candidate.svg | svgvet check - --json  # stdin
svgvet mcp                                  # MCP stdio，工具 check_svg
```

退出码：`0` 通过 · `1` 所选轴（`--fail-on`，默认 any，warn 也算）有发现 ·
`2` 用法/I/O 错误。按退出码分支，不要只看输出文本。

MCP 工具 `check_svg` 参数：`svg`（内联文本）或 `path` / `paths`，
可选 `fail_on`（`security`|`quality`|`any`）。返回与 CLI `--json` 相同的
报告（structuredContent）。

## 报告怎么读

- 每条发现：`[axis/severity] CODE line N: message`。分级
  `critical > high > warn`；`SEC…` 安全轴，`QUA…` 质量轴，代码稳定。
- 安全轴 critical（SEC001 script、SEC002 foreignObject、SEC003 on* 事件、
  SEC004 javascript:、SEC007 SMIL 改 href、SEC009 ENTITY 等）：
  **不要入库，不要内联**。要么让生成方重做，要么用 DOMPurify/svg-hush
  清洗后复跑，并人工确认清洗结果。
- 安全轴 high（外部 href/use/image 引用、CSS @import/url()、data: 文档等）：
  默认拦截；确属有意（例如外链 `<a>`）要在提交说明里写明理由。
- 质量轴（缺 xmlns/viewBox、NaN 坐标、空 path、全 fill:none 空白迹象、
  活 text、内嵌 base64 位图、裸 &、标签未闭合、散文/代码围栏混入等）：
  把发现逐条回喂给生成模型修改，改完复跑，直到 `--fail-on any` 退出 0
  或剩余 warn 有明确接受理由。

## 工作流（agent 入库）

1. 拿到候选 SVG，先存临时文件，不要直接写进正式路径。
2. `svgvet check <tmp>.svg --json`，看退出码与 findings。
3. 有安全发现 → 拒绝或清洗（DOMPurify/svg-hush）后复跑；绝不手工“删掉
   script 就当干净”。
4. 只有质量发现 → 回喂模型逐条修，复跑。
5. 退出 0（或剩余 warn 已记录接受理由）→ 才写入正式路径，并把审查结论
   写进提交说明。

## 边界

- 粗检扫描器，不是解析器级安全边界；新型混淆可能漏检。注释/CDATA 内的
  内容不触发检查；标签配平、空白判定是粗检，消息里会明说。
- 不渲染、不执行、不联网；外部引用只报告不抓取。
- 每个代码最多报 20 条；文件 >1 MB 会报体积警告。

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `svgvet` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install svgvet   # crates.io
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/svgvet/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `svgvet --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/svgvet>.

## 中文速览

AI 生成或来历不明的 SVG 入库/内联/上线前双轴审查：安全轴（script、事件处理、外部引用等）+ 质量轴。命令 `svgvet check <文件> --json`；退出码 0 通过、1 有发现、2 用法/IO 错误。只报不改，清洗用 DOMPurify 等工具后复跑；报告干净只能说未发现已知问题模式。
