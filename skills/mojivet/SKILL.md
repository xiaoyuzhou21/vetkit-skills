---
name: mojivet
description: >-
  Check and fix Chinese CSV files before they are opened in Excel or sent
  to someone: encoding/mojibake risk (UTF-8, BOM, GBK/GB18030, Big5),
  long numbers that Excel truncates (ID cards, bank cards, leading
  zeros, scientific-notation damage), formula-injection cells
  (= + - @), and date-shaped text Excel silently converts. Use when the
  user has a .csv that shows mojibake, lost digits, or will be opened in
  Excel / WPS, or asks to audit a CSV before sending or importing it.
  Runs the mojivet CLI (or its MCP check_csv tool), interprets the JSON
  report and exit codes, and never echoes full long numbers.
---

# mojivet — Chinese CSV check & fix

`mojivet` is a small Rust CLI that inspects a CSV for the three classic
Chinese-CSV accidents — mojibake, long-number damage, formula
injection — and can write a repaired copy. Reports carry row, column,
type and a masked preview only; a full ID/bank-card number is never
echoed. `check` is read-only and makes no network requests.

## When to use

- A CSV shows mojibake （乱码 / 锟斤拷） in Excel, WPS, or another tool.
- ID numbers, bank cards, or codes with leading zeros must survive
  being opened in Excel.
- A CSV from an untrusted source will be opened in a spreadsheet
  (formula injection audit).
- Before sending/importing a CSV where encoding matters.

Do not use it as an antivirus, to recover digits already lost to
scientific notation (impossible — say so), or for `.xlsx` files.

## Commands

```sh
mojivet check <file|-> [--json] [--lang zh|en]  # inspect; - reads stdin
mojivet fix <file|-> --out <file> [--json] [--lang zh|en]
mojivet mcp [--lang zh|en]                      # MCP stdio, tool check_csv
```

Interface language: `--lang zh|en` wins anywhere; without it the locale
decides (LC_ALL > LC_MESSAGES > LANG containing `zh` = Chinese). JSON
field names stay English either way. Prefer `--json`. Exit codes: `0` clean (or fix written, nothing
unfixable), `1` risks found (or fix written but unfixable items
remain), `2` usage/I/O error or fix refused empty/ragged input
(nothing written; JSON reports `"written":false` + `blocked`).

MCP: `check_csv` takes exactly one of `path`, `content` (UTF-8 text),
`content_base64` (raw bytes — required for GBK/Big5 files) and returns
the same JSON report as `check --json`.

## Interpreting the report

- `encoding` + `encoding_confidence`: GB18030 (GBK family) vs Big5 is
  heuristic. On `low` confidence, warn the user the label may be wrong
  before transcoding.
- `long-number` / `leading-zero` / `date-shape-*`: `fix` protects
  these as `="..."` text. An 11-digit phone number is not flagged
  (fits Excel's 15 significant digits); 13 digits with country code is.
- `formula-injection`: `fix` prefixes `'`. Plain signed numbers
  (`-42`) are not flagged. Only a cell that is exactly one `="..."`
  string literal counts as protected; `="x"&SUM(1+2)&"y"` is flagged.
- `scientific-notation-damaged` / `mojibake-suspected`: already
  damaged. `fix` lists them under `unfixable` and passes them through;
  tell the user the lost digits/text cannot be recovered from this
  file — they need the original source.
- Findings give `row`/`col` (1-based) and `masked` previews. Do not
  try to reconstruct or repeat full sensitive values.

## Fixing

`fix` writes UTF-8 BOM + comma + CRLF, never overwrites the input
(`--out` equal to input exits 2), and reports each changed cell. After
fixing, re-run `check` on the output to confirm it is clean (exit 0),
unless `unfixable` items remain (fix exits 1 then).

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `mojivet` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install mojivet   # crates.io
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/mojivet/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `mojivet --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/mojivet>.

## 中文速览

中文 CSV 进 Excel/WPS 或发给别人前先过一遍：GBK 乱码、长数字（身份证/银行卡）被截断、公式注入、日期被自动转换。命令 `mojivet check <文件> --json --lang zh`，修复用 `mojivet fix <文件> --out <新文件>`；退出码 0 干净、1 有风险、2 用法/IO 错误。已损坏的数字救不回来，要明说。
