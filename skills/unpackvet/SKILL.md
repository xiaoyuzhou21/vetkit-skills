---
name: unpackvet
description: Pre-extraction safety check for ZIP/TAR archives. Use before extracting, unpacking, or running anything from an archive you did not create yourself — run `unpackvet check <file> --json` first and obey the exit code.
---

# unpackvet — check before you extract

`unpackvet` is a read-only pre-extraction checker for ZIP and TAR
archives. It reports structural risks (path traversal / Zip-Slip,
escaping symlinks and hardlinks, decompression-bomb ratios, nested
archives, double-extension disguises, case collisions, Windows reserved
names, filename-encoding mojibake with a decoded preview) as JSON plus
an exit code. It never extracts anything itself. The interface is
bilingual (`--lang zh|en`, locale-following by default); JSON field
names stay English and `message`/`suggestion` values follow the
language, so pass `--lang en` if you need English messages.

## The rule

**Before extracting any archive you did not create yourself, run:**

```sh
unpackvet check <file> --json
```

Then act on the exit code — do not eyeball the archive listing instead,
and do not extract first and check later.

| Exit code | Meaning | What you must do |
| --------- | ------- | ---------------- |
| `0` | No `high`/`critical` findings (`verdict` is `"ok"` or `"warn"`). | Extraction may proceed. If `verdict` is `"warn"`, surface the warnings to the user (e.g. mojibake previews, nested archives, executables) before or alongside extracting. |
| `1` | At least one `high`/`critical` finding (`verdict` is `"block"`). | **Stop. Do not extract.** Report the blocking findings (`code`, `entry`, `message`, `suggestion`) to the user and wait for their decision. |
| `2` | Usage/parse error: unreadable, unsupported (e.g. `.tar.gz`, RAR/7z in v0.1), or corrupt archive. `verdict` is `"block"` here too — branch on exit code first. | **Stop. Nothing was verified.** "unpackvet could not check it" is not "it is safe". Tell the user what failed and ask how to proceed; do not fall back to extracting unchecked. |

## Hard prohibitions

- **Never auto-extract a suspicious archive.** On exit `1` or `2`, do
  not extract "to see what's inside", do not extract into a sandbox
  directory as a workaround, and do not retry with a different tool to
  bypass the gate. Only the user's explicit instruction, after seeing
  the findings, overrides a block.
- **Never execute or open entries to inspect them.** unpackvet's report
  is the inspection. In particular, do not run executables/scripts
  flagged by `EXECUTABLE` or `DOUBLE_EXTENSION`.
- **Never treat `verdict: "ok"` as "malware-free".** unpackvet checks
  archive structure, not file contents. Say "no structural findings",
  not "safe".
- **Do not edit the archive to make findings go away** (renaming
  entries, stripping links) unless the user explicitly asks for that
  remediation.

## Reading the JSON

```json
{
  "tool": "unpackvet",
  "version": "0.1.2",
  "file": "downloads.zip",
  "format": "zip",
  "entries": 128,
  "total_uncompressed": 104857600,
  "total_compressed": 5242880,
  "verdict": "block",
  "findings": [
    {
      "severity": "critical",
      "code": "PATH_TRAVERSAL",
      "entry": "../../etc/cron.d/evil",
      "message": "Entry path escapes the extraction directory.",
      "suggestion": "Do not extract; obtain the archive from a trusted source."
    }
  ]
}
```

- `findings[].severity`: `info | warn | high | critical` (`info` reserved, currently never emitted).
  `high`/`critical` ⇒ exit `1` ⇒ block.
- `findings[].code`: stable machine-readable code (see table below).
  Branch on `code`, not on `message` text.
- `findings[].preview`: optional decoded filename, mainly for
  `ENCODING_LEGACY`. When present, show the user both the raw entry
  name (`entry` is already shown GBK-decoded and `preview` equals it;
  a UTF-8 name merely missing the flag also triggers this) and let
  them choose the extraction encoding; do not silently rename.
- `--max-ratio N` tightens/loosens the decompression-bomb threshold.
  Only change it when the user asks or the archive is a known
  legitimately-high-ratio artifact (e.g. sparse disk images) — and say
  so when you do.

## Finding codes

| Code | Default severity | Agent action |
| ---- | ---------------- | ------------ |
| `PATH_TRAVERSAL` | critical | Block. Entry escapes the extraction directory (Zip-Slip). |
| `SYMLINK` | warn; high if target absolute or contains `..` | High: block. Warn: surface it — in ZIP the target is unseen (data region not read), so ZIP symlinks never block. |
| `HARDLINK` | warn; high if target absolute or contains `..` | High: block. Warn: surface it. |
| `ABSOLUTE_PATH` | high | Block. Entry would write to an absolute path. |
| `BOMB_RATIO` | high | Block. Possible decompression bomb. |
| `LONG_PATH` | warn | Warn; path too long for Windows extraction. |
| `UNSUPPORTED_FORMAT` | high, exit 2 | gzip/bzip2/xz/zstd/RAR/7z etc. not supported; never treat as checked. |
| `ENCRYPTED` | high | Block. Contents cannot be verified before extraction. |
| `DOUBLE_EXTENSION` | high | Block; likely type disguise (`invoice.pdf.exe`). |
| `EXECUTABLE` | warn | Warn; list the executables/scripts. Never run them. |
| `NESTED_ARCHIVE` | warn | Warn; run `unpackvet check` on the inner archive too before extracting it. |
| `CASE_COLLISION` | high | Block; entries collide on case-insensitive filesystems. |
| `DUPLICATE_ENTRY` | warn | Warn; later entries silently overwrite earlier ones. |
| `WINDOWS_RESERVED` | warn | Warn; extraction on Windows will fail or rename. |
| `ENCODING_LEGACY` | warn | Display `preview`; ask/confirm filename encoding for extraction. |
| `BIDI_SPOOF` | high | Block; displayed name/extension may be visually swapped (RTLO). |
| `CONTROL_CHARS` | high | Block; control characters in name (terminal injection). |

## Nested archives

`NESTED_ARCHIVE` means the outer archive passed or warned, but the
inner one is unchecked. After extracting the outer archive (only on
exit `0`), run `unpackvet check <inner> --json` before extracting the
inner archive, recursively. A clean outer verdict says nothing about
inner contents.

## Scope limits to state honestly

- ZIP and uncompressed TAR only in v0.1. Compressed TAR (`.tar.gz` etc.), RAR/7z (and anything else) returns exit `2`
  — report that as "unsupported, unchecked", never as a pass.
- unpackvet does not extract, does not scan contents for malware, and is
  not affiliated with WinRAR or 7-Zip.
- ZIP checking reads only the central directory's declared values:
  local headers/data regions are not read and CRCs are not verified,
  so declared sizes/ratios can lie. Hard limits: 2 GiB file,
  1,000,000 entries, 64 KiB names; split ZIPs unsupported.
- If `unpackvet` is not installed, say so and ask before extracting
  unchecked; do not silently skip the gate. Build from source with
  `cargo build --release` if the user approves.

<!-- vetkit-skills: generated footer, do not edit by hand -->

## Install the CLI / 安装 CLI

If `unpackvet` is not on `PATH`, install it before running the procedure
above — do not silently skip the check because the binary is missing.
Tell the user what you are installing, then pick one:

```sh
cargo install unpackvet   # crates.io
```

Or download a prebuilt binary (Linux/macOS/Windows) from
<https://github.com/xiaoyuzhou21/unpackvet/releases> and verify it against
that release's `SHA256SUMS.txt`. Confirm with `unpackvet --version`.

This skill is part of [vetkit-skills](https://github.com/xiaoyuzhou21/vetkit-skills);
the procedure above is synced from
<https://github.com/xiaoyuzhou21/unpackvet>.

## 中文速览

解压别人给的 ZIP/TAR 之前先体检：路径穿越、链接逃逸、解压炸弹、双扩展名伪装、GBK 乱码。命令 `unpackvet check <文件> --json`；退出码 0 可解压、1 拦截不要解压、2 没查成同样不要解压。只读，永不自己解压。
