# namer: design

## Why
Need unique, readable random names for git worktrees, microservices and similar.
Existing collections (dariusk/corpora) have the right content but a different
JSON shape per file; generators (petname, haikunator) don't do themes.
Conductor's 295-city pool shows a curated list is the valuable part.

## Goals
- Themed lists: cities, plants, animals, mythology, sci-fi spacecraft.
- Every theme in one uniform format: `id` (slug), `name` (display), `extra` (theme facts).
- A plain `lists/<theme>.txt` of ids, usable with `shuf` alone.
- A simple CLI wrapper.

## Non-goals (this iteration)
- ~~`--unused`~~ done in iteration 2: separate `bin/namer-used`; an ARG is a path only if it contains `/` (or is `.`, `..`, starts with `~`), otherwise a list of names.
- ~~Combining words~~ done in iteration 3 as pair themes of any two themes (`adjectives+animals`), alliterative by default, `--any-letter` for every combination; still out: 3+ words, `--letter`, separators, `info` for pairs, package-manager installs.

## Anti-goals
- Lists turning back into data dumps: keep `extra` to fields that are actually useful.
- Ids that are unsafe or awkward as directory/branch names.

## Approaches considered
- CLI language: **Bash + jq** (picked: simplest, no build step), Python (needs PyYAML), Go (needs a compiler).
- Source format: JSON only (no yq, no comments) vs YAML only (comments, needs yq).
  **Picked: support both.** YAML is converted to JSON as the first step (yq does only
  that, so either mikefarah/yq or kislyuk/yq works); jq does everything else.
- Generated JSON copies of sources were dropped: they duplicated the sources.

## Decisions
- Layout: `sources/<theme>.{yml,yaml,json}` (edited), `lists/<theme>.txt` (generated, committed),
  `bin/namer`, `lib/common.sh`, `scripts/build`, `tests/run`.
- Validation (`scripts/build`, `--check` in CI): id regex `^[a-z0-9]+(-[a-z0-9]+)*$`, ≤ 20 chars,
  unique per theme, name required, `extra` keys declared in `meta.extra_fields`,
  `meta.theme` equals file name, one source per theme, lists up to date.
- CLI: `themes`, `pick <theme> [-n N] [--where k=v]... [--name]`, `list <theme> [...]`, `info <id> [--theme t]`.
- Public repo: code MIT, lists CC0 (written from scratch, not copied); spacecraft `extra`
  limited to franchise and class, with a trademark notice.
