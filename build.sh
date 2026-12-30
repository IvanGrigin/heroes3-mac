#!/bin/zsh
set -e
out=${1:-Heroes-III-RU-HD.dmg}
[ -e "$out" ] && { echo "$out уже есть, другое имя: build.sh ИМЯ"; exit 1; }
hdiutil create -srcfolder stage -fs HFS+ -volname 'Heroes III' -format ULFO "$out"
hdiutil verify "$out" > verify.log
hdiutil attach -nobrowse -readonly "$out"
codesign --verify --deep --strict /Volumes/Heroes\ III/*.app
shasum -a 256 "$out" >> sha256.txt
