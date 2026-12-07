#!/usr/bin/env bash
# Fail if any tracked path cannot be checked out on Windows.
#
# A single such path makes `git clone` abort with "error: invalid path",
# leaving an empty working tree behind. See README.md.
#
# Usage:
#   scripts/check-windows-paths.sh        # check the index (staged state)
#   scripts/check-windows-paths.sh HEAD   # check a commit/tree instead
set -uo pipefail

rev="${1:-}"
if [ -n "$rev" ]; then
  cmd=(git ls-tree -r -z --name-only "$rev")
else
  cmd=(git ls-files -z)
fi

report=$(
  "${cmd[@]}" | perl -0ne '
    chomp;
    next unless length;
    my $why;
    if    (/\\/)              { $why = "contains a backslash (a path separator on Windows)" }
    elsif (/:/)               { $why = "contains a colon, which Windows does not allow in names" }
    elsif (m{[<>"|?*]})       { $why = "contains one of < > \" | ? * which Windows does not allow in names" }
    elsif (length($_) > 200)  { $why = sprintf("is %d chars; Windows cannot exceed 260 including the clone directory", length($_)) }
    else {
      for my $c (split m{/}) {
        if    ($c =~ /[ .]$/)                                    { $why = qq{component "$c" ends with a space or a dot} }
        elsif ($c =~ /^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\..*)?$/i) { $why = qq{component "$c" is a reserved Windows device name} }
      }
    }
    printf "%s\t%s\n", $_, $why if defined $why;
  '
)

if [ -n "$report" ]; then
  printf '%s\n' "$report" | while IFS=$'\t' read -r path why; do
    echo "FAIL: $path"
    echo "      -> $why"
  done
  echo
  echo "These paths break 'git clone' / 'git checkout' on Windows."
  echo "Rename or remove them before pushing."
  exit 1
fi

echo "OK: all tracked paths are Windows-checkout-safe."
