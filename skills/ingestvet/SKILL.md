---
name: ingestvet
description: 文件喂给 agent 之前先确定性打包 + 出回执体检（--lang zh 中文报告）。Pack a data file (xlsx/xlsm/csv/tsv/sqlite/json/jsonl/txt; pdf triage only; macros registered, never executed)
  into deterministic JSONL + RECEIPT.json before feeding it to an agent.
  Use when a user hands you a spreadsheet/database/export to analyze.
---

# ingestvet

Before analyzing a data file someone handed you, pack it and read the
receipt. The receipt says what is included, excluded, lost or
transformed — the data files alone don't.

1. Triage first: `ingestvet check <file> --json` (human report: `--lang zh`)
   (hidden sheets? GBK encoding? WAL sidecar? scanned PDF?)
2. Pack: `ingestvet pack <file> --out <dir> --json`
   Exit code 1 = checks at/above the fail threshold. That is not a
   crash; it means "read the receipt before using the data".
3. Read `<dir>/RECEIPT.json` before reading any data:
   - `status`: only `complete` / `complete_with_warnings` mean the
     packed data may be analyzed (the latter only after reading
     `checks` and `losses`).
   - Excluded tables (e.g. hidden sheets), truncated rows, bad lines.
   - Column hints: percent columns are fractions (0.125 = 12.5%),
     long-digit columns are strings on purpose.
4. If `status` is `incomplete` or `triaged_not_extracted` (PDFs are
   always triage-only), do NOT claim to have read the content.
   Follow `next_steps` (OCR / dedicated extractor / re-run flags).
5. Cite `bundle_digest` in your analysis so it can be reproduced.
   `ingestvet verify <dir>` re-checks hashes and row counts.

Via MCP instead of CLI: `ingest_check` → `ingest_pack` →
`ingest_receipt` / `ingest_verify` (paths must be absolute).

Never:
- bypass the receipt and read the original file directly;
- treat cached formula values as freshly calculated;
- multiply/divide percent columns by 100;
- convert long-digit string columns back to numbers;
- claim a PDF was read when only triage ran.

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `ingestvet` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install ingestvet   # crates.io
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/ingestvet/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `ingestvet --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/ingestvet>.

## 中文速览

把数据文件（xlsx/csv/sqlite/json 等）喂给 agent 分析前，先确定性打包成 JSONL 并出回执：什么被包含、排除、截断都登记。命令 `ingestvet check <文件> --json` 后 `ingestvet pack <文件> --out <目录>`，先读 RECEIPT.json 再读数据；PDF 只分诊不提取，不能声称读过。
