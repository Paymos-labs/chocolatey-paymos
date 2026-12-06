$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$launcherPath = Join-Path $toolsDir 'paymos-mcp.cmd'

Install-BinFile -Name 'paymos-mcp' -Path $launcherPath
