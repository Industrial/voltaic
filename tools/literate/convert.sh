#!/usr/bin/env bash
# Turn a Voltaic source file into a literate one: `foo.vlt` becomes `foo.vlt.md`.
#
# Doc 137 (`docs/137 - 139 - Literate Everything.md`) §7. The file is renamed with
# `git mv`, so its history follows it, and so is its `.vlt.sig` sidecar. The
# expectations that sit beside a source (`foo.stdout`, `foo.stderr`, the golden
# `foo.vrs`) keep their names, because they are named for the stem.
#
#     tools/literate/convert.sh [options] <file.vlt | directory>...
#
#     --title TEXT   the page's heading; the default is the file's stem
#     --no-refs      do not rewrite mentions of the old path in tracked files
#     --verify BIN   build the old and the new file with the `voltaic` at BIN and
#                    compare the Rust, comments aside
#     --dry-run      print the page instead of writing anything
#     --ledger FILE  append each converted file's old path to FILE
#     --repoint      the arguments are ledgers: rewrite the mentions of every
#                    path in them, and convert nothing
#
# A directory is walked for tracked `.vlt` files, less the ones
# `tools/literate/stay.txt` says stay plain. A file named outright is converted
# whatever that list says.
#
# What becomes prose:
#
# - the comment run that opens the file, which becomes the page's introduction;
# - every run of `-- |` doc comments at column 0, which becomes the prose above
#   the block holding the item it documents.
#
# Every other line is code and is copied as it is, so a comment inside a body
# stays where it was. A file with no opening comment gets the placeholder
# below, which `prose.rs` refuses in the compiler's own source: write the prose
# before committing a crate's conversion.
set -euo pipefail

PLACEHOLDER='_TODO(prose): say what this file does and how its pieces fit._'

title=""
ledger=""
replay=0
refs=1
verify=""
dry=0
inputs=()
while [ "$#" -gt 0 ]; do
    case "$1" in
        --title)
            title="$2"
            shift 2
            ;;
        --no-refs)
            refs=0
            shift
            ;;
        --verify)
            verify="$2"
            shift 2
            ;;
        --dry-run)
            dry=1
            shift
            ;;
        --ledger)
            ledger="$2"
            shift 2
            ;;
        --repoint)
            replay=1
            shift
            ;;
        -h | --help)
            sed -n '2,33p' "$0" | sed -e 's/^# \{0,1\}//'
            exit 0
            ;;
        -*)
            echo "convert: unknown flag $1" >&2
            exit 2
            ;;
        *)
            inputs+=("$1")
            shift
            ;;
    esac
done
if [ "${#inputs[@]}" -eq 0 ]; then
    echo "convert: name at least one .vlt file or a directory of them" >&2
    exit 2
fi

root="$(git rev-parse --show-toplevel)"

# Rewrite every tracked mention of one old path, `CHANGELOG.md` aside. A mention
# that already ends `.md` is left as it is, so this can be run twice.
repoint() {
    local old="$1" mentions escaped
    mentions="$(cd "$root" && git grep -l -F "$old" -- ':!CHANGELOG.md' ':!*.vlt.md' ':!tools/literate/ledger' || true)"
    [ -n "$mentions" ] || return 0
    escaped="$(printf '%s' "$old" | sed -e 's/[.[\*^$/]/\\&/g')"
    while IFS= read -r file; do
        sed -i -e "s/\(${escaped}\)\(\.md\)\{0,1\}/\1.md/g" "$root/$file"
        echo "convert:   re-pointed $file"
    done <<<"$mentions"
}

# `--repoint <ledger>...` replays the ledgers of earlier conversions over the
# whole tree: what the integrator runs once the branches are merged.
if [ "$replay" -eq 1 ]; then
    for file in "${inputs[@]}"; do
        while IFS= read -r old; do
            [ -n "$old" ] || continue
            repoint "$old"
        done <"$file"
    done
    exit 0
fi

# The sources that stay `.vlt` (doc 137 §5.3), one regular expression a line.
stay="$(grep -vE '^(#|$)' "$root/tools/literate/stay.txt" | paste -sd'|' -)"

# The page for one source, on stdout.
page() {
    local source="$1" heading="$2"
    awk -v heading="$heading" -v placeholder="$PLACEHOLDER" '
    function strip(line) {
      sub(/^-- ?[!|]? ?/, "", line)
      return line
    }
    function open_block() {
      if (!opened) { print fence "voltaic"; opened = 1 }
    }
    function close_block() {
      if (opened) { print fence; print ""; opened = 0 }
      held = 0
    }
    function flush_blank() {
      while (held > 0) { print ""; held-- }
    }
    { lines[NR] = $0 }
    END {
      n = NR
      longest = 2
      for (i = 1; i <= n; i++) {
        line = lines[i]
        sub(/^ +/, "", line)
        if (match(line, /^`+/) && RLENGTH > longest) longest = RLENGTH
      }
      fence = ""
      for (i = 0; i <= longest; i++) fence = fence "`"

      print "# " heading
      print ""
      at = 1
      while (at <= n && lines[at] ~ /^--/) at++
      if (at > 1) {
        for (i = 1; i < at; i++) print strip(lines[i])
      } else {
        print placeholder
      }
      print ""
      while (at <= n && lines[at] ~ /^[ \t]*$/) at++

      opened = 0
      held = 0
      i = at
      while (i <= n) {
        if (lines[i] ~ /^-- \|/) {
          end = i
          fenced = 0
          while (end <= n && lines[end] ~ /^-- \|/) {
            if (strip(lines[end]) ~ /^ *(```|~~~)/) fenced = 1
            end++
          }
          if (!fenced && end <= n && lines[end] !~ /^[ \t]*$/) {
            close_block()
            for (k = i; k < end; k++) print strip(lines[k])
            print ""
            i = end
            continue
          }
        }
        if (lines[i] ~ /^[ \t]*$/) {
          if (opened) held++
        } else {
          open_block()
          flush_blank()
          print lines[i]
        }
        i++
      }
      if (opened) print fence
    }
  ' "$source"
}

# The Rust a source builds to, without its comment lines and blank lines.
built() {
    local bin="$1" source="$2" out="$3"
    "$bin" build "$source" -o "$out" >/dev/null
    grep -vE '^[[:space:]]*(//|$)' "$out"
}

convert() {
    local source="$1"
    case "$source" in
        *.vlt) ;;
        *)
            echo "convert: $source is not a .vlt file" >&2
            return 2
            ;;
    esac
    local target="$source.md"
    if [ -e "$target" ]; then
        echo "convert: $target is already there" >&2
        return 1
    fi
    local stem heading
    stem="$(basename "$source" .vlt)"
    heading="${title:-$stem}"

    if [ "$dry" -eq 1 ]; then
        page "$source" "$heading"
        return 0
    fi

    local scratch
    scratch="$(mktemp -d)"
    page "$source" "$heading" >"$scratch/page.md"
    if [ -n "$verify" ]; then
        mkdir "$scratch/before" "$scratch/after"
        cp "$source" "$scratch/before/$stem.vlt"
        cp "$scratch/page.md" "$scratch/after/$stem.vlt.md"
        built "$verify" "$scratch/before/$stem.vlt" "$scratch/before.vrs" >"$scratch/before.txt"
        built "$verify" "$scratch/after/$stem.vlt.md" "$scratch/after.vrs" >"$scratch/after.txt"
        if ! diff -q "$scratch/before.txt" "$scratch/after.txt" >/dev/null; then
            echo "convert: $target would build to different Rust than $source does, so nothing was moved:" >&2
            diff "$scratch/before.txt" "$scratch/after.txt" | head -20 >&2
            rm -rf "$scratch"
            return 1
        fi
    fi

    git mv "$source" "$target"
    cp "$scratch/page.md" "$target"
    if [ -e "$source.sig" ]; then
        git mv "$source.sig" "$target.sig"
    fi
    git add "$target"
    rm -rf "$scratch"

    local old new
    old="$(realpath --relative-to="$root" "$source")"
    new="$old.md"
    if [ -n "$ledger" ]; then
        mkdir -p "$(dirname "$ledger")"
        echo "$old" >>"$ledger"
    fi
    if [ "$refs" -eq 1 ]; then
        repoint "$old"
    fi
    if grep -qF "$PLACEHOLDER" "$target"; then
        echo "convert: $new (prose to write)"
    else
        echo "convert: $new"
    fi
}

status=0
for input in "${inputs[@]}"; do
    if [ -d "$input" ]; then
        listing="$(git ls-files --full-name -- "$input" | grep -E '\.vlt$' | grep -vE "$stay" || true)"
        while IFS= read -r file; do
            [ -n "$file" ] || continue
            convert "$root/$file" || status=1
        done <<<"$listing"
    else
        convert "$input" || status=1
    fi
done

if [ "$dry" -eq 0 ]; then
    cat <<'NEXT'
convert: next, in this order, each with VOLTAIC_UPDATE=1 and `-p voltaic-cli`:
  --test port       a compiler crate's src/
  --test examples   tests/golden/*.vrs
  --test ui         *.stderr name the new file and its lines
and then `--test prose` for the placeholders and the links.
NEXT
fi
exit "$status"
