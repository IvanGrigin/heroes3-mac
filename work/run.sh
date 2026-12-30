#!/bin/zsh
# Запуск проверяемой сборки с отдельным профилем: run.sh [профиль] [приложение]
d=${0:A:h}; h=$d/${1:-home}; a=${2:-"$d/../stage/Герои III.app"}
c="$h/Library/Application Support/Heroes III RU/Library/Application Support/vcmi/config"; mkdir -p "$c"
# без звука и в окне: проверки не должны мешать Ивану
[ -e "$c/settings.json" ] || echo '{"general":{"language":"russian","music":0,"sound":0},"video":{"fullscreen":false,"resolution":{"width":1280,"height":800}}}' > "$c/settings.json"
open -g -n --env CFFIXED_USER_HOME=$h --env SDL_MOUSE_FOCUS_CLICKTHROUGH=1 "$a"
