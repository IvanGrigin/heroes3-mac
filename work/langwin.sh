#!/bin/zsh
# langwin.sh язык_сейчас язык_выбрать -> shots/list_X.png и shots/after_Y.png; без звука и без захвата фокуса
d=${0:A:h}; h=$d/lw_$1_$2; c="$h/Library/Application Support/Heroes III RU/Library/Application Support/vcmi/config"; mkdir -p "$c"
echo '{"general":{"language":"'$1'","music":0,"sound":0},"video":{"fullscreen":false,"resolution":{"width":1200,"height":800}}}' > "$c/settings.json"
CFFIXED_USER_HOME=$h SDL_WINDOW_ACTIVATE_WHEN_SHOWN=0 H3_TEST_LANGUAGE=$2 "$d/testapp/Герои III.app/Contents/MacOS/Start" > $h/out.log 2>&1 &
p=$!; sleep 4; w=$($d/winid $p); echo "pid $p окно $w"; screencapture -x -o -l"$w" "$d/shots/list_$1.png"; sleep 7; w=$($d/winid $p); echo "после: окно $w"; screencapture -x -o -l"$w" "$d/shots/after_$2.png"; kill -9 $p
tr -d '\n\t' < "$c/settings.json" | grep -oE '"language" : "[a-z]+"' || echo "язык по умолчанию (русский)"
