#!/bin/sh
# Runs when a Claude Code turn ends on a rate limit (StopFailure, error "rate_limit").
# Plays one sound, at most once every 60 seconds, however many sessions hit the limit together.
#
#   GIMME_TOKENS_SOUND   path to another sound file
#   GIMME_TOKENS_VOLUME  0 to 1 (macOS only), default 1
#   GIMME_TOKENS_MODE    "limit" (default): only "You've hit your limit"; "all": every rate-limit error
#   GIMME_TOKENS_QUIET   set to 1 to switch the sound off

[ "${GIMME_TOKENS_QUIET:-0}" = "1" ] && exit 0

root=${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
sound=${GIMME_TOKENS_SOUND:-$root/sounds/gimme-tokens.mp3}
[ -f "$sound" ] || exit 0

input=$(cat 2>/dev/null)
if [ "${GIMME_TOKENS_MODE:-limit}" != "all" ]; then
  # A usage limit reads "You've hit your 5-hour limit · resets 3pm"; a plain API 429 does not.
  case "$input" in
    *"hit your"*|*"usage limit"*|*"limit reached"*) ;;
    *) exit 0 ;;
  esac
fi

stamp=${TMPDIR:-/tmp}/gimme-tokens-limit-sings.stamp
now=$(date +%s)
last=$(cat "$stamp" 2>/dev/null || echo 0)
case "$last" in ''|*[!0-9]*) last=0 ;; esac
[ $((now - last)) -lt 60 ] && exit 0
echo "$now" > "$stamp"

# The player runs in its own session, so the sound finishes even if Claude Code exits first.
play() {
  if command -v setsid >/dev/null 2>&1; then
    setsid "$@" >/dev/null 2>&1 &
  elif command -v perl >/dev/null 2>&1; then
    perl -e 'use POSIX (); fork and exit; POSIX::setsid(); exec @ARGV' "$@" >/dev/null 2>&1
  else
    nohup "$@" >/dev/null 2>&1 &
  fi
}

if command -v afplay >/dev/null 2>&1; then
  play afplay -v "${GIMME_TOKENS_VOLUME:-1}" "$sound"
elif command -v paplay >/dev/null 2>&1 && [ "${sound##*.}" != "mp3" ]; then
  play paplay "$sound"
elif command -v ffplay >/dev/null 2>&1; then
  play ffplay -nodisp -autoexit -loglevel quiet "$sound"
elif command -v mpg123 >/dev/null 2>&1; then
  play mpg123 -q "$sound"
elif command -v powershell.exe >/dev/null 2>&1; then
  play powershell.exe -NoProfile -Command "Add-Type -AssemblyName presentationCore; \$p = New-Object System.Windows.Media.MediaPlayer; \$p.Open([uri]'$(wslpath -w "$sound" 2>/dev/null || echo "$sound")'); \$p.Play(); Start-Sleep -Seconds 8"
fi
exit 0
