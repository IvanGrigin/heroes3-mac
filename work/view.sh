#!/bin/zsh
# Снимок партии на языке: view.sh язык  -> work/shots/язык.png (окно без захвата фокуса)
d=${0:A:h}; h=$d/view_$1; r="$h/Library/Application Support/Heroes III RU"; c="$r/Library/Application Support/vcmi/config"; mkdir -p "$c" $d/shots
echo '{"general":{"language":"'$1'","music":0,"sound":0},"video":{"fullscreen":false,"resolution":{"width":1000,"height":700}}}' > "$c/settings.json"
m=$(cd "$d/../stage/Герои III.app/Contents/Resources/Data/Mods"; for x in *(/); do grep -q '"modType"[^,]*"Translation"' $x/mod.json && printf ',"%s"' $x; done)
echo '{"activePreset":"default","presets":{"default":{"mods":["vcmi","core"'$m'],"settings":{}}}}' > "$c/modSettings.json"
cd "$d/../stage/Герои III.app/Contents/MacOS"
HOME=$r SDL_WINDOW_ACTIVATE_WHEN_SHOWN=0 ./vcmiclient --nointro --onlyAI --spectate --testmap "Maps/Arrogance" > $h/out.log 2>&1 &
p=$!; sleep ${2:-9}; w=$($d/winid $p); [ -n "$w" ] && screencapture -x -o -l$w $d/shots/$1.png; kill -9 $p
L="$r/Library/Logs/vcmi/VCMI_Client_log.txt"; echo "$1: включено $(grep -oE 'Loading mod: OK \([^)]*' "$L" | sed 's/.*(//' | tr '\n' ' ') ошибок $(egrep ' ERROR ' "$L" | grep -vc ' ai - ')"
egrep ' ERROR ' "$L" | grep -v ' ai - ' | cut -c27-200 | sort | uniq -c | sort -rn | head -4
