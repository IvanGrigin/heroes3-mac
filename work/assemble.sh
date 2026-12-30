#!/bin/zsh
# Вкладывает собранный движок и исправленные настройки в приложение и подписывает его заново
set -e
d=${0:A:h}/..; cd $d
a="stage/Герои III.app/Contents"
b=work/build/bin
cp -c $b/vcmiclient "$a/MacOS/"
[ -f $b/vcmiserver ] && cp -c $b/vcmiserver "$a/MacOS/"
cp -c $b/libvcmi.dylib "$a/Frameworks/"
cp src/config/schemas/settings.json "$a/Resources/Data/config/schemas/"
cp -R src/Mods/vcmi/Content/Data/NotoSerifCJK-L* "$a/Resources/Data/Mods/vcmi/Content/Data/"
cp src/Mods/vcmi/Content/config/fonts.json "$a/Resources/Data/Mods/vcmi/Content/config/"
cp src/config/mainmenu.json "$a/Resources/Data/config/"
cp src/Mods/vcmi/Content/config/translations/*.json "$a/Resources/Data/Mods/vcmi/Content/config/translations/"
for f in "$a"/MacOS/vcmi{client,server} "$a/Frameworks/libvcmi.dylib"; do
  otool -l "$f" | awk '/LC_RPATH/{getline;getline;print $2}' | while read r; do case $r in /*) install_name_tool -delete_rpath "$r" "$f";; esac; done
  otool -l "$f" | grep -q 'path @executable_path/../Frameworks ' || install_name_tool -add_rpath @executable_path/../Frameworks "$f"
done
clang -fobjc-arc -O2 -framework Foundation start.m -o "$a/MacOS/Start"
zsh sign.sh
