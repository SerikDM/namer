# namer

Themed name lists for naming things — git worktrees, microservices, servers, pets —
plus a tiny CLI to pick from them.

| theme      | what's in it                                        | extra fields          |
|------------|-----------------------------------------------------|-----------------------|
| cities     | capitals and well-known cities                      | `country` (ISO code)  |
| plants     | trees, flowers, herbs, grasses, vines, succulents   | `kind`                |
| animals    | mammals, birds, reptiles, fish, insects, sea life   | `class`               |
| mythology  | gods, heroes, creatures and places                  | `tradition`, `kind`   |
| spacecraft | ships and stations from science fiction             | `franchise`, `class`  |
| adjectives | positive or neutral adjectives, every letter a-z  | —                     |

Run `namer themes` for current counts.

## Use the lists without the CLI

`lists/<theme>.txt` has one id per line: lowercase, `a-z0-9` and single hyphens,
at most 20 characters. Safe for directory and branch names.

```bash
shuf -n1 lists/cities.txt
curl -s https://raw.githubusercontent.com/SerikDM/namer/main/lists/plants.txt | shuf -n1
```

## CLI

```bash
ln -s "$PWD/bin/namer" ~/.local/bin/namer

namer themes                                 # themes and counts
namer pick cities                            # lisbon
namer pick spacecraft -n 3                   # three distinct names
namer pick cities --where country=JP         # kyoto
namer pick cities --where country=BR --name  # São Paulo (display name)
namer list mythology --where tradition=norse
namer info prometheus                        # every theme that has it, with all fields
```

`pick` and `list` without `--where`/`--name` need only bash and coreutils
(`shuf`, falling back to `gshuf` or `awk`). `--where`, `--name` and `info` read the
source files and need `jq`, plus `yq` for YAML sources — either
[mikefarah/yq](https://github.com/mikefarah/yq) or [kislyuk/yq](https://github.com/kislyuk/yq).

### Two-word names

Join any two themes with `+`. By default the pairs are **alliterative**, Ubuntu style;
`--any-letter` allows every combination:

```bash
namer pick adjectives+animals              # jolly-jaguar
namer pick adjectives+cities -n 3 --unused .
namer pick adjectives+plants --name        # Brave Birch
namer pick cities+animals                  # bristol-badger
namer pick adjectives+animals --any-letter # breezy-pangolin
```

By default both words start with the same letter, so this is not every combination;
with `--any-letter` it is (about 81,000 for `adjectives+animals`). Either way pairs
longer than 20 characters and pairs of the same word are dropped. Every pair is
equally likely, which means letters with many words show up more (about 16% of
`adjectives+animals` pairs start with s).

| pair theme | alliterative pairs |
|---|---|
| adjectives+animals | 3618 |
| adjectives+cities | 3807 |
| adjectives+mythology | 3217 |
| adjectives+plants | 2520 |
| adjectives+spacecraft | 1150 |

`--unused` checks the whole pair: an existing `jolly-jaguar` blocks only `jolly-jaguar`,
not `jaguar` or `jolly-jellyfish`. `--where` is not supported for pairs. Single words stay
the shorter, default choice: with `--unused`, one word out of a few hundred is plenty for
worktrees.

### Skipping names already in use

`--unused ARG` (repeatable) skips names that are taken. Finding them is the job of a
separate tool, `bin/namer-used`, which prints used names one per line and works on its own:

| ARG | read as |
|---|---|
| `-` | names from stdin |
| contains `/`, is `.` or `..`, or starts with `~` | a **path**; error if it does not exist |
| &nbsp;&nbsp;→ file | names in it, split on spaces, commas, newlines; `#` starts a comment |
| &nbsp;&nbsp;→ directory | subdirectory names, file names without extension, and in a git repo its local branches (`claude/lisbon` counts as `claude/lisbon` and `lisbon`) and worktrees |
| anything else | the names themselves: `lisbon`, `lisbon,porto`, `"lisbon porto"` |

A bare word is always a name, never a path (`--unused worktrees` means the name
"worktrees"; you get a hint on stderr if `./worktrees` exists). Matching ignores case
and compares whole names. If every name is taken, namer exits with an error.

```bash
# a new worktree with a name not used by any existing worktree or branch
name=$(namer pick plants --unused .) && git worktree add "../$name" -b "$name"

namer pick cities --unused ~/worktrees --unused lisbon,porto
kubectl get ns -o name | cut -d/ -f2 | namer pick cities --unused -
namer-used ~/worktrees                       # just list what's taken
```

`namer` runs the `namer-used` next to it, or the one on PATH (like `git` finds `git-foo`).

## Data format

Each theme is one source file in `sources/`, YAML (`.yml`/`.yaml`) or JSON (`.json`):

```yaml
meta:
  theme: cities              # must equal the file name
  description: Cities of the world
  license: CC0-1.0
  extra_fields:              # every key used in items[].extra must be declared here
    country: ISO 3166-1 alpha-2 country code
items:
  - {id: sao-paulo, name: "São Paulo", extra: {country: BR}}
```

- `id` — unique within the theme, `^[a-z0-9]+(-[a-z0-9]+)*$`, at most 20 chars
- `name` — display name, any characters
- `extra` — optional, theme-specific facts

YAML is converted to JSON first (that is all `yq` is used for); everything else is `jq`.

## Changing a list

1. Edit `sources/<theme>.yml` (or add a new theme file).
2. `scripts/build` — validates and regenerates `lists/`.
3. `tests/run`
4. Commit both the source and the generated list. CI runs `scripts/build --check`.

What makes a good entry: short, easy to say and type, not easily confused with
another entry in the same theme, and not offensive.

## License

- Code (`bin/`, `lib/`, `scripts/`, `tests/`): MIT, see [LICENSE](LICENSE).
- Lists (`sources/`, `lists/`): CC0 1.0, see [LICENSE-DATA](LICENSE-DATA).

Names of fictional spacecraft are used for identification only and belong to their
respective owners. This project is not affiliated with or endorsed by any of them.
