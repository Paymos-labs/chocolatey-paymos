@echo off
setlocal
set "NODE_EXE=node"
where node >nul 2>&1
if errorlevel 1 (
  if exist "%ProgramFiles%\nodejs\node.exe" (
    set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
  )
)
"%NODE_EXE%" "%~dp0app\node_modules\@paymos\mcp\dist\index.js" %*
exit /b %ERRORLEVEL%
