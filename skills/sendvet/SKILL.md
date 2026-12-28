---
name: sendvet
description: >-
  Vet an Office file (.docx/.xlsx/.pptx) for hidden content before sending,
  sharing, uploading, or attaching it. Use when the user asks to send, share,
  publish, or hand over an Office document, or asks whether a document
  contains hidden sheets, comments, revisions, speaker notes, or other
  content they might not mean to share. Runs the read-only `sendvet` CLI,
  interprets its JSON report and exit codes, and stops the send when
  high-severity findings appear. Does not clean or modify files, is not an
  antivirus, and does not check PDFs.
---

# sendvet — Office pre-send leak check

`sendvet` is a read-only Rust CLI that inspects `.docx`, `.xlsx`, and `.pptx`
files for content the sender may not mean to share. It never modifies the
file, makes no network requests, and by default never echoes sensitive values
— findings carry type, count, and structural location only.

## When to use

- The user asks you to send, attach, upload, share, or publish an Office file.
- The user asks "is there anything hidden in this document?" or wants a
  document checked before it leaves their hands.
- You are about to hand an Office file to a third party, a public channel, or
  another system as part of a larger task.

Do not use it as an antivirus (it does not judge malware), to clean a file
(it never modifies anything), or on PDFs / legacy `.doc`/`.xls`/`.ppt`
files (unsupported — exit code `2`).

## Command

```sh
sendvet check <file.docx|file.xlsx|file.pptx> [--json] [--fail-on warn|high|critical]
```

- Prefer `--json` so you can parse findings reliably.
- `--fail-on` sets the lowest severity that fails the check (exit `1`).
  Default is `high`. Use `--fail-on warn` when the user wants a strict gate
  (e.g. anything leaving the company), and only use `--fail-on critical`
  when the user explicitly accepts high-severity findings.

If `sendvet` is not on `PATH`, check for a local build
(`./target/release/sendvet` in the sendvet repo) before giving up, and tell
the user if it is not installed rather than silently skipping the check.

## Exit codes

| Code | Meaning | What to do |
| --- | --- | --- |
| `0` | No finding at or above the threshold | Proceed; mention the check passed |
| `1` | Finding(s) at or above the threshold | **Stop. Do not send.** Report findings and ask the user |
| `2` | Usage error or unsupported file | Do not treat as "clear"; report that the file could not be checked |

## What it checks

`veryHidden`/hidden worksheets, hidden rows/columns, defined names pointing
at hidden sheets, hidden defined names, external data connections
(`xl/connections.xml`, incl. embedded passwords and local paths), unaccepted revisions,
comments (incl. threaded), comment-author identities, hidden slides, speaker notes, pivot caches (cached source data),
external links to local paths, macro projects (`vbaProject`), embedded
objects, ActiveX controls, custom XML parts, custom document properties,
slicer/timeline caches, Word document variables, Excel revision logs,
Word glossary/building blocks, printer settings, digital signatures,
PowerPoint custom tags, Word mail-merge data sources (incl. embedded
passwords), chart data caches, embedded fonts, custom UI parts, Excel
file-sharing identity, Word field codes fetching external or local
content (incl. DDE), Office add-ins (webextensions), protection password
hashes, workbook absolute path (`absPath`), unused shared strings (deleted
cell text still in the string table), orphaned content parts (deleted
slides/sheets/notes/headers/charts still in the package), embedded data
model (`xl/model/`, Power Pivot), query tables (`xl/queryTables/`),
cropped images (`a:srcRect`, full original still in the file),
alternative text (`descr` on pictures/shapes), data-validation input
messages/error alerts, hidden sheet names in metadata (`TitlesOfParts`),
embedded-image EXIF/XMP or comment/text-chunk metadata (incl. GPS
location), hidden shapes, hyperlink tooltips/screen tips,
external-link cached values, Excel formulas reaching outside the workbook
(DDE, WEBSERVICE/RTD fetching, HYPERLINK to a local path),
embedded SVG images (metadata/title/description/comments or editor file
name, external web/local references, script/event handlers),
author/company metadata, and hidden text.
Default severities: `veryHidden` sheets, pivot caches, data models, macros, embedded
objects, ActiveX controls, local-path external links, and data connections with embedded
passwords or local paths, mail-merge connection strings with embedded
passwords, DDE or local-path field codes, and DDE or local-path HYPERLINK
formulas are `critical`; hidden
sheets/slides/rows/columns, unaccepted revisions, comments, speaker notes,
custom XML, other external links, other data connections, defined names
pointing at hidden sheets, Excel revision logs, Word glossary/building
blocks, mail-merge data sources, field codes fetching external
content, a local-path workbook absolute path, unused shared strings, and
orphaned content parts, query tables, hidden shapes, WEBSERVICE/RTD
fetching formulas, and embedded images carrying GPS location metadata
are `high`; cropped images,
hidden text, hidden defined names,
custom document properties, comment-author identities, slicer/timeline
caches, document variables, printer settings, digital signatures,
PowerPoint custom tags, chart data caches, embedded fonts, custom UI
parts, file-sharing identity, Office add-ins, protection password
hashes, a non-local workbook absolute path, embedded-image EXIF/XMP or
comment/text-chunk metadata, hyperlink tooltips/screen tips,
external-link cached values, and author/company metadata are `warn`.

## Interpreting the report

JSON shape (real, from the bundled example):

```json
{
  "tool": "sendvet", "version": "0.1.17",
  "file": "examples/leaky-deck.pptx", "kind": "pptx", "parts": 6, "verdict": "do-not-send",
  "findings": [
    {"severity": "high", "code": "SPEAKER_NOTES", "count": 1, "location": "ppt/notesSlides/", "message": "speaker notes present; your talk track travels with the deck", "message_zh": "含演讲者备注，你的讲稿会随演示文件发出", "fix": "send a notes-free copy if notes are private", "fix_zh": "备注私密时发送无备注副本"}
  ]
}
```

When reporting to the user:

- Summarise findings by type, severity, count, and location — e.g. "3 slides
  have speaker notes, 1 hidden slide". Never try to extract or quote the
  underlying comment/note/hidden text, author names, or local paths; the
  tool deliberately withholds them, and so should you.
- Treat findings as a prompt for a decision, not an automatic verdict:
  hidden content is sometimes intentional. Ask whether it should go out
  as-is, be removed first, or the send should be cancelled.
- If the user wants it removed, explain that `sendvet` does not clean files;
  suggest removing the items in the Office app (e.g. Document Inspector) or
  accepting/rejecting revisions and deleting comments/notes, then re-run
  `sendvet` to confirm the file is clear before sending.
- A clean result means none of the checks fired — say exactly that, not
  "the document is guaranteed safe". Visible content is still the user's
  call.

## Workflow

1. Identify the exact file to be sent. If several Office files are going
   out, check each one.
2. Run `sendvet check <file> --json` (add `--fail-on warn` for strict
   gates).
3. Branch on the exit code as above. On `1`, stop the send and report. On
   `2`, report that the check could not run and ask how to proceed — never
   silently send an unchecked file when a check was requested.
4. Only after a `0` (or explicit user approval of the findings) proceed with
   sending, and note in your summary that the file was vetted.

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `sendvet` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install sendvet   # crates.io
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/sendvet/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `sendvet --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/sendvet>.

## 中文速览

发送/分享 Office 文件（docx/xlsx/pptx）前先查隐藏内容：隐藏表、批注、修订、演讲者备注、外部连接等。命令 `sendvet check <文件> --json`；退出码 0 可发、1 有高危发现先停下报告、2 没查成不能当没事。只读不改文件，不是杀毒，不查 PDF。
