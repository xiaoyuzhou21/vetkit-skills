# vetkit-skills 一键安装（Windows PowerShell）：把 8 个 agent 体检技能
# 装进你的 agent 技能目录。
#
# 一键：
#   irm https://raw.githubusercontent.com/xiaoyuzhou21/vetkit-skills/main/install.ps1 | iex
# 指定目录/版本：先设 $env:VETKIT_SKILLS_DIR / $env:VETKIT_VERSION 再运行。
#
# 行为：下载最新 Release 的 zip + SHA256SUMS.txt，校验哈希后把
# skills\<名字> 拷进技能目录（默认已存在的 ~\.claude\skills 与
# ~\.agents\skills 都装；都不存在则建 ~\.claude\skills）。
# 不放心 irm|iex 就先打开脚本看完，或手动下载 zip 解压拷贝。
$ErrorActionPreference = "Stop"
$Repo = "xiaoyuzhou21/vetkit-skills"
$AllSkills = @("sendvet","unpackvet","ingestvet","mojivet","svgvet","allowvet","descfit","pipefit")

$tag = $env:VETKIT_VERSION
if (-not $tag) {
    $resp = Invoke-WebRequest -Uri "https://github.com/$Repo/releases/latest" -MaximumRedirection 0 -ErrorAction SilentlyContinue
    $loc = $resp.Headers.Location
    if ($loc -match "/tag/(.+)$") { $tag = $Matches[1] }
}
if (-not $tag) { throw "解析最新版本失败，可设 `$env:VETKIT_VERSION='vX.Y.Z' 重试" }

$zip = "vetkit-skills-$tag.zip"
$base = "https://github.com/$Repo/releases/download/$tag"
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("vetkit-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    Write-Host "下载 $zip ($tag)…"
    Invoke-WebRequest -Uri "$base/$zip" -OutFile (Join-Path $tmp $zip)
    Invoke-WebRequest -Uri "$base/SHA256SUMS.txt" -OutFile (Join-Path $tmp "SHA256SUMS.txt")
    $line = Get-Content (Join-Path $tmp "SHA256SUMS.txt") | Where-Object { $_ -match " $zip$" } | Select-Object -First 1
    if (-not $line) { throw "SHA256SUMS.txt 里没有 $zip，已中止" }
    $expected = ($line -split "\s+")[0].ToLower()
    $actual = (Get-FileHash -Algorithm SHA256 (Join-Path $tmp $zip)).Hash.ToLower()
    if ($actual -ne $expected) { throw "SHA256 校验失败，已中止，没有安装任何东西" }
    Write-Host "SHA256 校验通过。"
    Expand-Archive -Path (Join-Path $tmp $zip) -DestinationPath (Join-Path $tmp "unzip") -Force
    $src = Get-ChildItem -Path (Join-Path $tmp "unzip") -Directory -Recurse -Filter "skills" | Select-Object -First 1
    if (-not $src) { throw "zip 里没找到 skills 目录，已中止" }

    $targets = @()
    if ($env:VETKIT_SKILLS_DIR) {
        $targets = @($env:VETKIT_SKILLS_DIR)
    } else {
        if (Test-Path (Join-Path $HOME ".claude")) { $targets += Join-Path $HOME ".claude\skills" }
        if (Test-Path (Join-Path $HOME ".agents")) { $targets += Join-Path $HOME ".agents\skills" }
        if ($targets.Count -eq 0) { $targets = @(Join-Path $HOME ".claude\skills") }
    }
    foreach ($destRoot in $targets) {
        New-Item -ItemType Directory -Force -Path $destRoot | Out-Null
        foreach ($skill in $AllSkills) {
            $from = Join-Path $src.FullName $skill
            if (-not (Test-Path (Join-Path $from "SKILL.md"))) { throw "源里没有技能 $skill，已中止" }
            $to = Join-Path $destRoot $skill
            if (Test-Path $to) { Remove-Item -Recurse -Force $to }
            Copy-Item -Recurse $from $to
            if (-not (Test-Path (Join-Path $to "SKILL.md"))) { throw "安装 $skill 后校验失败" }
            Write-Host "已安装 $skill -> $to"
        }
    }
    Write-Host "完成。重启/新开 agent 会话后技能生效；CLI 本体另装（见 README）。"
} finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
