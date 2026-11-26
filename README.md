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
| stars      | named stars and the 88 constellations               | `kind`                |
| minerals   | minerals, gems and rocks                            | —                     |
| scientists | historic scientists, mathematicians, inventors      | `field`               |
| adjectives | positive or neutral adjectives, every letter a-z    | —                     |
| colors     | color names, good for pairs (`cobalt-crane`)        | —                     |

Run `namer themes` for current counts.

## Use the lists without the CLI

`lists/<theme>.txt` has one id per line: lowercase, `a-z0-9` and single hyphens,
at most 20 characters. Safe for directory and branch names.

`lists/<theme>.tsv` has everything else: a header line (`id`, `name`, then the theme's
fields), one row per name, tab-separated, an empty cell where a field is missing.

```bash
shuf -n1 lists/cities.txt
curl -s https://raw.githubusercontent.com/SerikDM/namer/master/lists/plants.txt | shuf -n1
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

The CLI needs bash, coreutils (`shuf`), sed and awk, and reads only `lists/`: copying `bin/`
and `lists/` is a full install.

Names go to stdout, one per line; errors go to stderr. Exit status is 0 on success,
1 when there is no result (nothing matches, every name is used, fewer names than `-n`
asks for), 2 when the command itself is wrong (unknown theme, option or field).
`info` output is meant for people; scripts should use `list --name` or the `.tsv` files.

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

Pairs longer than 20 characters and pairs of the same word are dropped. Every pair is
equally likely, so letters with many words show up more often.

`--unused` checks the whole pair: an existing `jolly-jaguar` blocks only `jolly-jaguar`,
not `jaguar` or `jolly-jellyfish`. `--where` is not supported for pairs.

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

## Stability

For anyone reading `lists/` directly, by raw URL or as a copy:

- `lists/<theme>.txt` and `lists/<theme>.tsv` keep their paths and formats: one entry
  per line, LF line endings, a trailing newline. Line order is not guaranteed.
- New columns may be added to a `.tsv`; existing columns keep their names. Read
  columns by header name, not position (`id` and `name` stay first).
- Themes are not renamed.
- An id always means the same thing: it is never reused for something else.
- Names are added freely. Removing one is rare and is called out in the commit message.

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

Values are one line, never containing tabs. `scripts/build` checks all of this and
writes `lists/`; it needs `jq`, plus `yq` for YAML sources (either
[mikefarah/yq](https://github.com/mikefarah/yq) or [kislyuk/yq](https://github.com/kislyuk/yq),
used only to convert YAML to JSON).

## Changing a list

1. Edit `sources/<theme>.yml` (or add a new theme file).
2. `scripts/build` — validates and regenerates `lists/`.
3. `tests/run`
4. Commit the source and the generated `lists/` files. CI runs `scripts/build --check`.

What makes a good entry: short, easy to say and type, not easily confused with
another entry in the same theme, and not offensive.

## License

- Code (`bin/`, `scripts/`, `tests/`): MIT, see [LICENSE](LICENSE).
- Lists (`sources/`, `lists/`): CC0 1.0, see [LICENSE-DATA](LICENSE-DATA).

Names of fictional spacecraft are used for identification only and belong to their
respective owners. This project is not affiliated with or endorsed by any of them.
