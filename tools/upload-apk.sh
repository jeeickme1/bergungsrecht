#!/usr/bin/env bash
# Nach jedem APK-Export mit dem Pfad zur fertigen APK aufrufen.
# Das rclone-Ziel "bergungsrecht_drive" muss auf Google Drive eingerichtet sein.
set -euo pipefail
if [[ $# != 1 || $1 != *.apk || ! -s $1 ]]; then
  echo "Aufruf: $0 <Datei.apk>" >&2
  exit 2
fi
target="bergungsrecht_drive:APK/Bergungsrecht/${1##*/}"
rclone copyto --immutable --checksum -- "$1" "$target"
rclone check --download --one-way -- "$1" "bergungsrecht_drive:APK/Bergungsrecht"
