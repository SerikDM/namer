# Shared helpers for bin/namer and scripts/build. Source, don't execute.

die() { printf 'namer: %s\n' "$*" >&2; exit 1; }

need() { command -v "$1" >/dev/null 2>&1 || die "$1 is required for this command (${2:-})"; }

# Print a source file as JSON. YAML goes through yq, which is used only for this
# conversion so that either yq works:
#   mikefarah/yq (Go, brew default):      yq -o=json FILE
#   kislyuk/yq   (Python, apt default):   yq . FILE
to_json() {
  local src=$1
  case $src in
    *.json) cat -- "$src" ;;
    *.yml | *.yaml)
      need yq "to read YAML sources"
      if yq --version 2>&1 | grep -qi mikefarah; then
        yq -o=json '.' "$src"
      else
        yq '.' "$src"
      fi
      ;;
    *) die "unsupported source format: $src" ;;
  esac
}

# Path of the source file for a theme; fails unless exactly one exists.
find_source() {
  local home=$1 theme=$2 f found=()
  for f in "$home/sources/$theme".{yml,yaml,json}; do
    [[ -f $f ]] && found+=("$f")
  done
  ((${#found[@]} == 1)) || return 1
  printf '%s\n' "${found[0]}"
}
