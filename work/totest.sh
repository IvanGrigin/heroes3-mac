#!/bin/zsh
# Кладёт последний собранный vcmiclient в отдельную тестовую копию приложения
d=${0:A:h}; F="$d/testapp/Герои III.app/Contents/MacOS/vcmiclient"; cp $d/build/bin/vcmiclient $F
otool -l "$F" | awk '/LC_RPATH/{getline;getline;print $2}' | grep '^/' | while read r; do install_name_tool -delete_rpath "$r" "$F" 2>/dev/null; done
install_name_tool -add_rpath @executable_path/../Frameworks "$F" 2>/dev/null; codesign --force --sign - "$F" 2>/dev/null
