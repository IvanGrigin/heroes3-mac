#!/bin/zsh
# Партия компьютеров без сети и без библиотек вне приложения: offline.sh язык "Карта" секунды
d=${0:A:h}; h=$d/off_$1; c="$h/Library/Application Support/Heroes III RU/Library/Application Support/vcmi/config"; mkdir -p $c
echo '{"general":{"language":"'$1'"}}' > $c/settings.json
echo '{"activePreset":"default","presets":{"default":{"mods":["vcmi","core","russian-translation"],"settings":{}}}}' > $c/modSettings.json
export HOME="$h/Library/Application Support/Heroes III RU"
cd "$d/../stage/Герои III.app/Contents/MacOS"
sandbox-exec -p '(version 1)(allow default)(deny network*)(allow network* (local ip "localhost:*"))(allow network-outbound (remote ip "localhost:*"))(allow network* (local unix-socket))(allow network* (remote unix-socket))(deny file-read* (subpath "/opt/homebrew") (subpath "'$d'/deps") (subpath "'$d'/build") (subpath "'${d:h}'/src"))' ./vcmiclient --nointro --headless --onlyAI --testmap "Maps/$2" > $d/off_$1.log 2>&1 &
p=$!; sleep $3; kill -9 $(pgrep -P $p) $p 2>/dev/null
L="$HOME/Library/Logs/vcmi/VCMI_Client_log.txt"
echo "$1, $2: дней $(grep -oE 'starting turn, day [0-9]+' "$L" | awk '{print $NF}' | sort -n | tail -1); ошибок не от ИИ: $(egrep ' ERROR ' "$L" | grep -vc ' ai - ')"
egrep ' ERROR ' "$L" | grep -v ' ai - ' | cut -c1-200 | sort -u | head -5; grep -oE 'language[^,]{0,60}|russian-translation[^,]{0,40}' "$L" | sort | uniq -c | head -4
