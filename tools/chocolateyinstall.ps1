$ErrorActionPreference = 'Stop'

$packageVersion = '1.12.1'
$npmSpec = "@paymos/mcp@$packageVersion"
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$appDir = Join-Path $toolsDir 'app'
$launcherPath = Join-Path $toolsDir 'paymos-mcp.cmd'

if (Get-Command Update-SessionEnvironment -ErrorAction SilentlyContinue) {
  Update-SessionEnvironment
}

function Resolve-NpmCommand {
  $cmd = Get-Command 'npm.cmd' -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }

  $candidates = @(
    (Join-Path $env:ProgramFiles 'nodejs\npm.cmd'),
    (Join-Path ${env:ProgramFiles(x86)} 'nodejs\npm.cmd')
  )
  foreach ($candidate in $candidates) {
    if ($candidate -and (Test-Path -LiteralPath $candidate)) {
      return $candidate
    }
  }
  throw 'npm.cmd was not found. Ensure nodejs-lts (>= 22.12.0) is installed.'
}

$npmCmd = Resolve-NpmCommand
$nodeDir = Split-Path -Parent $npmCmd
if ($env:PATH -notlike "*$nodeDir*") {
  $env:PATH = "$nodeDir;$env:PATH"
}

if (Test-Path -LiteralPath $appDir) {
  Remove-Item -LiteralPath $appDir -Recurse -Force
}
New-Item -ItemType Directory -Path $appDir -Force | Out-Null

Write-Host "Installing $npmSpec into $appDir ..."
$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try {
  & $npmCmd install --no-audit --no-fund --omit=dev --prefix $appDir $npmSpec 2>&1 | ForEach-Object { Write-Host $_ }
  $npmExit = $LASTEXITCODE
} finally {
  $ErrorActionPreference = $prevEap
}

if ($npmExit -ne 0) {
  throw "npm install $npmSpec failed with exit code $npmExit."
}

$entryJs = Join-Path $appDir 'node_modules\@paymos\mcp\dist\index.js'
if (-not (Test-Path -LiteralPath $entryJs)) {
  throw "Expected MCP entrypoint not found after installation: $entryJs"
}

# Prevent Chocolatey automatic shimming of any bundled .exe inside node_modules
Get-ChildItem -Path $appDir -Recurse -Filter '*.exe' -File -ErrorAction SilentlyContinue | ForEach-Object {
  New-Item -ItemType File -Path ($_.FullName + '.ignore') -Force | Out-Null
}

Install-BinFile -Name 'paymos-mcp' -Path $launcherPath
