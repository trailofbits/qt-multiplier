#!/usr/bin/env bash
set -euo pipefail

bundle=${1:?Missing installation directory}
lib_dir=${2:?Missing system library directory}
notices="$bundle/share/multiplier/licenses"
mkdir -p "$notices/common-licenses"

# Debian copyright files can refer to these license texts by path.
cp -L /usr/share/common-licenses/{Apache-2.0,GPL-2,GPL-3,LGPL-2.1,LGPL-3} "$notices/common-licenses/"

# Match each real library to its runtime package. The unversioned symlink
# can belong to a different development package.
shopt -s nullglob
for file in "$bundle"/lib/libQt6*.so* "$bundle"/lib/libicu*.so* "$bundle"/plugins/*/*.so*; do
  [[ -f "$file" && ! -L "$file" ]] || continue
  case "$file" in
  "$bundle"/plugins/*) source_path="$lib_dir/qt6/${file#"$bundle/"}" ;;
  *) source_path="$lib_dir/${file##*/}" ;;
  esac
  match=$(dpkg-query --search "$source_path")
  package=${match%: *}
  name=${package%%:*}
  mkdir -p "$notices/$name"
  cp -L "/usr/share/doc/$name/copyright" "$notices/$name/"
  dpkg-query --show --showformat='${binary:Package}\t${Version}\t${source:Package}\t${source:Version}\n' \
    "$package" >"$notices/$name/version.tsv"
done
