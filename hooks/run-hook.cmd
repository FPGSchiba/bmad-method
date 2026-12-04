: << 'CMDBLOCK'
@echo off
REM Loom kit hook shim, a polyglot that runs under cmd.exe and bash (the pattern
REM of superpowers' hooks/run-hook.cmd). Usage: run-hook.cmd <event>
REM   event = session-start | pre-tool-use | post-tool-use | stop
REM LOOM_ROLE unset or empty: exit 0, no output (a person's planning session).
REM loom on PATH: run `loom kit hook <event>`, stdin passed through.
REM loom missing: print the deny / block / plain reason, exit 0.
REM The Windows half needs no bash: it does the same job natively.

if not defined LOOM_ROLE exit /b 0
if "%~1"=="" (
    echo run-hook.cmd: missing event name >&2
    exit /b 1
)

where loom >nul 2>nul
if not errorlevel 1 (
    loom kit hook %1
    exit /b %ERRORLEVEL%
)

if /i "%~1"=="pre-tool-use" (
    echo {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"loom is missing in this worker image"}}
    exit /b 0
)
if /i "%~1"=="stop" (
    echo {"decision":"block","reason":"loom is missing in this worker image"}
    exit /b 0
)
echo loom is missing in this worker image
exit /b 0
CMDBLOCK

# Unix half. `: << 'CMDBLOCK'` above made bash skip the cmd block.
# Not a Loom worker: do nothing, say nothing (checked before anything else).
[ -n "${LOOM_ROLE:-}" ] || exit 0

event="${1:-}"
if [ -z "$event" ]; then
  echo "run-hook.cmd: missing event name" >&2
  exit 1
fi

# Loom is there: hand over, keeping stdin and CLAUDE_PLUGIN_ROOT.
if command -v loom >/dev/null 2>&1; then
  exec loom kit hook "$event"
fi

# Worker mode without loom: never a silent pass.
reason="loom is missing in this worker image"
case "$event" in
  pre-tool-use)
    printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"$reason\"}}"
    ;;
  stop)
    printf '%s\n' "{\"decision\":\"block\",\"reason\":\"$reason\"}"
    ;;
  *)
    printf '%s\n' "$reason"
    ;;
esac
exit 0
