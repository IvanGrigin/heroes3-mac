#!/bin/zsh
# Партию играют компьютеры, окно показывает наблюдателя: spectate.sh "Имя карты" [доп. ключи]
d=${0:A:h}; export HOME="$d/${PROFILE:-home}/Library/Application Support/Heroes III RU"
mkdir -p "$HOME"
cd "$d/../stage/Герои III.app/Contents/MacOS"
map=$1; shift
exec ./vcmiclient --nointro --testmap "Maps/$map" --onlyAI "$@" > "$d/run_${PROFILE:-home}.log" 2>&1
