#!/bin/zsh
# Каждый язык: запуск без окна и без сети, партия несколько секунд, проверка журнала
w=${0:A:h:h}
one() { l=$1; h=${TMPDIR:-/tmp}/heroes-lang/$l; c="$h/Library/Application Support/vcmi/config"; mkdir -p "$c"
  echo '{"general":{"language":"'$l'"}}' > "$c/settings.json"; echo "{\"activePreset\":\"default\",\"presets\":{\"default\":{\"mods\":[\"vcmi\",\"core\"$MODS],\"settings\":{}}}}" > "$c/modSettings.json"
  cd "$w/../stage/Герои III.app/Contents/MacOS"
  HOME=$h sandbox-exec -p '(version 1)(allow default)(deny network*)(allow network* (local ip "localhost:*"))(allow network-outbound (remote ip "localhost:*"))(allow network* (local unix-socket))(allow network* (remote unix-socket))(deny file-read* (subpath "/opt/homebrew") (subpath "'$w'/deps") (subpath "'${w:h}'/src"))' ./vcmiclient --nointro --headless --onlyAI --testmap "Maps/Arrogance" > $h/out.log 2>&1 &
  p=$!; sleep 6; kill -9 $(pgrep -P $p) $p 2>/dev/null; L="$h/Library/Logs/vcmi/VCMI_Client_log.txt"
  echo "$l: дней $(grep -oE 'starting turn, day [0-9]+' "$L" | awk '{print $NF}' | sort -n | tail -1), пакет $(grep -c "Loading mod: OK (.*$2" "$L"), ошибок $(egrep ' ERROR ' "$L" | grep -vc ' ai - ') $(egrep ' ERROR ' "$L" | grep -v ' ai - ' | cut -c28-150 | sort -u | head -2 | tr '\n' ';')"; }
cd "$w/../stage/Герои III.app/Contents/Resources/Data/Mods"
MODS=$(for x in *(/); do grep -q '"modType"[^,]*"Translation"' $x/mod.json && printf ',"%s"' $x; done)
i=0; one english core & for x in *(/); do l=$(grep -m1 -oE '"language"[^,]*' $x/mod.json | cut -d'"' -f4); [ $x = vcmi -o $x = roe-demo ] && continue; one $l $x & i=$((i+1)); [ $((i%5)) = 0 ] && wait; done; wait
