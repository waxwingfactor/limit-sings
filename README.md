# limit-sings

A Claude Code plugin. When you hit your usage limit ("You've hit your 5-hour limit"), your terminal belts
**"Gimme tokens!"** from the song [GIMME TOKENS](https://gimmetokens.store/pages/listen) by XANDER S-YZ.

## Install

In Claude Code:

```
/plugin marketplace add waxwingfactor/limit-sings
/plugin install limit-sings@gimme-tokens
```

Or from a shell, as one line:

```
claude plugin marketplace add waxwingfactor/limit-sings && claude plugin install limit-sings@gimme-tokens
```

Needs Claude Code with the `StopFailure` hook and a sound player: `afplay` (macOS, built in), or `ffplay` /
`mpg123` (Linux), or PowerShell (Windows, untested).

## How it works

Claude Code runs the `StopFailure` hook when a turn ends on an API error. The plugin listens for the error
`rate_limit` and plays `sounds/gimme-tokens.mp3`, at most once a minute, so ten subagents
hitting the limit together sing once.

## Settings

Environment variables:

| Variable | What it does |
|---|---|
| `GIMME_TOKENS_MODE=all` | Also sing on plain API rate-limit errors (429), not only on the plan's usage limit |
| `GIMME_TOKENS_SOUND=/path/file` | Play your own sound |
| `GIMME_TOKENS_VOLUME=0.5` | Volume from 0 to 1 (macOS) |
| `GIMME_TOKENS_QUIET=1` | Switch it off |

## Licence

The code is MIT. The sound in `sounds/` is from the song GIMME TOKENS, © XANDER S-YZ, all rights reserved:
it ships with this plugin for use with it, and is not covered by the MIT licence.
