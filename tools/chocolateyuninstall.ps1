$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$appDir = Join-Path $toolsDir 'app'
$launcherPath = Join-Path $toolsDir 'paymos-mcp.cmd'

Uninstall-BinFile -Name 'paymos-mcp' -Path $launcherPath

if (Test-Path -LiteralPath $appDir) {
  try {
    Remove-Item -LiteralPath $appDir -Recurse -Force -ErrorAction Stop
  } catch {
    & cmd.exe /c "rd /s /q `"$appDir`"" | Out-Null
  }
}
