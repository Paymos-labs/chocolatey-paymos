$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$launcherPath = Join-Path $toolsDir 'paymos-mcp.cmd'

Uninstall-BinFile -Name 'paymos-mcp' -Path $launcherPath
