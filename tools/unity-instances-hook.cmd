@echo off
REM Windows entry for SessionStart (Codex/Claude hooks). Prefer Git Bash.
setlocal
set "BASH="
if exist "%ProgramFiles%\Git\bin\bash.exe" set "BASH=%ProgramFiles%\Git\bin\bash.exe"
if not defined BASH if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "BASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not defined BASH (
  echo {"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"Git Bash not found — cannot run unity-instances-hook.sh (install Git for Windows)."}}
  exit /b 0
)
"%BASH%" "%~dp0unity-instances-hook.sh"
exit /b %ERRORLEVEL%
