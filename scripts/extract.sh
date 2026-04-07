#!/bin/bash
# Universal archive extractor.
# Usage: extract <archive>

set -euo pipefail

if [ $# -eq 0 ]; then
  echo "Usage: extract <archive>"
  exit 1
fi

FILE="$1"

if [ ! -f "$FILE" ]; then
  echo "File not found: $FILE"
  exit 1
fi

case "$FILE" in
  *.tar.bz2)   tar xjf "$FILE"     ;;
  *.tar.gz)    tar xzf "$FILE"     ;;
  *.tar.xz)    tar xJf "$FILE"     ;;
  *.tar.zst)   tar --zstd -xf "$FILE" ;;
  *.bz2)       bunzip2 "$FILE"     ;;
  *.rar)       unrar x "$FILE"     ;;
  *.gz)        gunzip "$FILE"      ;;
  *.tar)       tar xf "$FILE"      ;;
  *.tbz2)      tar xjf "$FILE"     ;;
  *.tgz)       tar xzf "$FILE"     ;;
  *.zip)       unzip "$FILE"       ;;
  *.Z)         uncompress "$FILE"  ;;
  *.7z)        7z x "$FILE"        ;;
  *)           echo "Cannot extract '$FILE': unknown format" ; exit 1 ;;
esac

echo "Extracted: $FILE"
