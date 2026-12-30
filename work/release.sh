#!/bin/zsh
# Собирает образ для раздачи: release.sh файл.dmg
# Есть сертификат Developer ID — подписывает им и отправляет на проверку Apple (профиль notarytool «heroes»),
# тогда скачанная игра открывается без предупреждений. Нет — подпись локальная, первый запуск надо разрешить вручную.
set -e
cd ${0:A:h}/..; out=${1:?имя файла .dmg}; [ -e "$out" ] && { echo "$out уже есть"; exit 1; }
a="stage/Герои III.app"; r="$a/Contents/Resources/source"
mkdir -p "$r"; git diff --quiet HEAD -- src start.m || echo "внимание: в src есть незакоммиченные правки"
git archive --format=tar HEAD src start.m sign.sh work README.md | xz -T0 > "$r/heroes3-mac-source.tar.xz"
id=$(security find-identity -v -p codesigning | sed -nE 's/.*"(Developer ID Application: [^"]*)".*/\1/p' | head -1)
zsh sign.sh
if [ -n "$id" ]; then
  find "$a/Contents" -type f \( -name '*.dylib' -o -path '*/MacOS/*' \) -print0 | xargs -0 codesign --force --timestamp --options runtime --entitlements dmg/entitlements.plist --sign "$id"
  codesign --force --timestamp --options runtime --entitlements dmg/entitlements.plist --sign "$id" "$a"
fi
codesign --verify --deep --strict "$a"
work/deps/venv/bin/dmgbuild -s dmg/settings.py 'Heroes III' "$out" > work/dmgbuild.log 2>&1
if [ -n "$id" ]; then
  codesign --force --timestamp --sign "$id" "$out"
  xcrun notarytool submit "$out" --keychain-profile heroes --wait; xcrun stapler staple "$out"
else echo "сертификата Developer ID нет: подпись локальная"; fi
hdiutil verify "$out" 2>&1 | tail -1
