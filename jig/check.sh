#!/usr/bin/env bash
# Copyright (C) 2026 xMase
# SPDX-License-Identifier: GPL-3.0-only
# Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

# Jig check: ./check.sh [part...] (default: every part file).
# Renders each part with hard warnings (its assert() calls are the tests),
# checks the mesh with admesh and writes out/<part>.stl and
# out/<part>-{top,iso,bottom,section}.png (section: a cut through pads E and H).
# A part file can ask for more, one comment line each:
#   // view: <name> <camera> [args]      also writes out/<part>-<name>.png
#   // clash: <name>                      -D clash="<name>" must give an empty result
# Prints ok/failed per part, full log in out/<part>.log; exits non-zero on any
# failure. Runs in the distrobox "openscad" (re-enters it when needed).
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v openscad > /dev/null || ! command -v admesh > /dev/null; then
  exec distrobox enter openscad -- "$PWD/check.sh" "$@"
fi

parts=("$@")
if [ ${#parts[@]} -eq 0 ]; then
  for f in *.scad; do
    case $f in config.scad | jig.scad) ;; *) parts+=("${f%.scad}") ;; esac
  done
fi
mkdir -p out

png() { # png <name> <scad file> <camera> [openscad args...]
  local name=$1 src=$2 cam=$3
  shift 3
  xvfb-run -a openscad --hardwarnings --imgsize=1200,900 --colorscheme=Tomorrow \
    --camera="$cam" --viewall --autocenter "$@" -o "out/$name.png" "$src"
}

# Section: a cut through pads E and H (eh_cut() in jig.scad), seen from the front.
section_scad() { # section_scad <part>
  printf 'use <../jig.scad>\neh_cut() import("%s.stl");\n' "$1"
}

# Bash ignores set -e inside "if check_part": every step returns on failure itself.
check_part() {
  local p=$1 stl=out/$1.stl sec=out/.section-$1.scad name cam args c f vol
  rm -f "$stl"
  openscad --hardwarnings -o "$stl" "$p.scad" || return 1
  admesh "$stl" > "out/$p.admesh" || return 1
  cat "out/$p.admesh"
  # every topology repair counter must be 0: the mesh came out of OpenSCAD broken otherwise.
  # "Normals fixed" is left out: admesh recomputes the stored normal of sliver facets
  # (area ~1e-7 mm2 where the thread helix meets a cylinder); the winding stays checked.
  if grep -E '^(Degenerate facets|Edges fixed|Facets removed|Facets added|Facets reversed|Backwards edges) *: *[1-9]' "out/$p.admesh"; then
    return 1
  fi
  png "$p-top" "$p.scad" 0,0,0,0,0,0,0 --projection=o || return 1
  png "$p-iso" "$p.scad" 0,0,0,55,0,25,0 --render || return 1
  png "$p-bottom" "$p.scad" 0,0,0,180,0,0,0 --projection=o --render || return 1
  section_scad "$p" > "$sec" || return 1
  png "$p-section" "$sec" 0,0,0,90,0,0,0 --projection=o --render || return 1
  while read -r name cam args; do
    # shellcheck disable=SC2086  # the -D arguments are split on purpose
    png "$p-$name" "$p.scad" "$cam" --render $args || return 1
  done < <(sed -n 's|^// view: ||p' "$p.scad")
  while read -r c; do
    f=out/$p-clash-$c.stl
    rm -f "$f"
    # An empty intersection writes no file and exits 1; any other failure must not
    # pass for one. Faces in contact give a file with volume 0: that passes too.
    if openscad --hardwarnings -D "clash=\"$c\"" -o "$f" "$p.scad" > "out/$p-clash-$c.log" 2>&1; then
      vol=$(admesh "$f" | sed -n 's|.*Volume *: *||p')
      echo "clash $c: volume $vol mm3"
      awk -v v="$vol" 'BEGIN { exit !(v != "" && v + 0 < 0.001) }' || return 1
    elif [ ! -f "$f" ] && grep -qx 'Current top level object is empty.' "out/$p-clash-$c.log"; then
      echo "clash $c: none"
    else
      echo "clash $c: render failed (see out/$p-clash-$c.log)"
      return 1
    fi
  done < <(sed -n 's|^// clash: ||p' "$p.scad")
}

fail=0
for p in "${parts[@]}"; do
  if check_part "$p" > "out/$p.log" 2>&1; then
    echo "ok      $p"
  else
    echo "failed  $p (jig/out/$p.log)"
    fail=1
  fi
done
exit $fail
