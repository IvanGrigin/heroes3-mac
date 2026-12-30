#!/bin/zsh
# Сетевая игра двух экземпляров на этом Mac: хост на русском, гость на украинском; без звука и без захвата фокуса
d=${0:A:h}; mkdir -p $d/shots
start() { h=$d/mp_$1; c="$h/Library/Application Support/Heroes III RU/Library/Application Support/vcmi/config"; mkdir -p "$c"
  echo '{"general":{"language":"'$2'","music":0,"sound":0},"video":{"fullscreen":false,"resolution":{"width":1000,"height":700}}}' > "$c/settings.json"
  CFFIXED_USER_HOME=$h SDL_WINDOW_ACTIVATE_WHEN_SHOWN=0 H3_TEST_MP=$1 "$d/testapp/Герои III.app/Contents/MacOS/Start" > $h/out.log 2>&1 & }
start host russian; a=$!; start guest ukrainian; b=$!
sleep 9; echo "порт:"; lsof -nP -iTCP -sTCP:LISTEN,ESTABLISHED -a -p $a -p $b | awk 'NR>1{print $1,$2,$9,$10}'
for t in lobby map; do for p in $a $b; do w=$($d/winid $p); [ -n "$w" ] && screencapture -x -o -l"$w" $d/shots/mp_${t}_$([ $p = $a ] && echo host || echo guest).png; done; [ $t = lobby ] && sleep 11; done
sleep 14; kill -9 $a $b 2>/dev/null
for x in host guest; do echo "== $x"; sed 's/\x1b\[[0-9;]*m//g' $d/mp_$x/out.log | egrep 'MPTEST|ERROR|xception|desync|isconnect' | cut -c1-150 | sort | uniq -c | sort -k5 | head -30; done; find $d/mp_host -name '*.vsgm*' -exec ls -la {} \;
