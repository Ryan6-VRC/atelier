# Create Codex skill discovery links under .agents/skills → .claude/skills.
# Git symlinks become plain text files on Windows when core.symlinks=false; this
# script materializes Directory Junctions (Windows) so Codex can load SKILL.md.
# Idempotent. Run from anywhere; resolves the meta-repo root from this file.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$srcRoot = Join-Path $root '.claude\skills'
$dstRoot = Join-Path $root '.agents\skills'
if (-not (Test-Path -LiteralPath $srcRoot)) { throw "missing $srcRoot" }
New-Item -ItemType Directory -Force -Path $dstRoot | Out-Null

Get-ChildItem -LiteralPath $dstRoot -Force -ErrorAction SilentlyContinue | ForEach-Object {
  # Drop prior junctions, symlinks, or git symlink placeholders (text files).
  cmd /c "rmdir `"$($_.FullName)`" >NUL 2>&1"
  if (Test-Path -LiteralPath $_.FullName) {
    Remove-Item -LiteralPath $_.FullName -Force -Recurse -ErrorAction SilentlyContinue
  }
}

Get-ChildItem -LiteralPath $srcRoot -Directory | ForEach-Object {
  $dst = Join-Path $dstRoot $_.Name
  $null = cmd /c "mklink /J `"$dst`" `"$($_.FullName)`""
  if (-not (Test-Path -LiteralPath (Join-Path $dst 'SKILL.md'))) {
    throw "junction failed for $($_.Name)"
  }
  Write-Output "ok $($_.Name)"
}
Write-Output "Codex skills linked under $dstRoot"
