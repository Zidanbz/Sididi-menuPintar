#!/bin/sh

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
project_dir=$(dirname -- "$script_dir")
temporary_root=${TMPDIR:-/private/tmp}
cache_root=${SIDIDI_BUILD_CACHE_DIR:-/private/tmp/sididi-flutter-build}
build_path="$project_dir/build"

prepare_build_link() {
  mkdir -p "$cache_root"

  if [ -L "$build_path" ]; then
    current_target=$(readlink "$build_path")
    if [ "$current_target" != "$cache_root" ]; then
      echo "Build adalah symlink ke lokasi lain: $current_target" >&2
      echo "Hapus atau pindahkan symlink tersebut secara manual sebelum melanjutkan." >&2
      exit 1
    fi
    return
  fi

  if [ -e "$build_path" ]; then
    timestamp=$(date +%Y%m%d-%H%M%S)
    backup_path="${temporary_root%/}/sididi-flutter-build-backup-$timestamp"
    mv "$build_path" "$backup_path"
    echo "Build lama dipindahkan ke $backup_path"
  fi

  ln -s "$cache_root" "$build_path"
}

clean_appledouble_sources() {
  for source_path in \
    "$project_dir/android/app/src" \
    "$project_dir/assets" \
    "$project_dir/lib" \
    "$project_dir/test"
  do
    if [ -e "$source_path" ]; then
      dot_clean -m "$source_path"
    fi
  done
}

if [ "$#" -eq 0 ]; then
  echo "Penggunaan: ./tool/flutter_exfat.sh <perintah flutter> [argumen]" >&2
  echo "Contoh: ./tool/flutter_exfat.sh run" >&2
  exit 64
fi

prepare_build_link
clean_appledouble_sources

if [ "$1" = "clean" ]; then
  COPYFILE_DISABLE=1 flutter "$@"
  prepare_build_link
  exit 0
fi

COPYFILE_DISABLE=1 exec flutter "$@"
