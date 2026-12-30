set -e
export HOME=$PWD
R="$PWD/build/stage/VCMI.app/Contents/Resources/Data"
mkdir -p "$R"/{Data,Maps,Mp3} music
hmount ../.staging/work/htest/release.img
hcd "MACHD:Heroes 3 Complete:Data"
hcopy -r "*" "$R/Data/"
hcd 'MACHD:Heroes 3 Complete:Maps'
hcopy -r '*' "$R/Maps/"
humount
hmount ../.staging/work/htest/play60.img
hcopy -r ':data:Heroes3.snd' "$R/Data/Heroes3-cd2.snd"
hcopy -r ':data:heroes3.vid' "$R/Data/Heroes3.vid"
humount
for f in music/*; do ffmpeg -loglevel error -nostdin -i "$f" -codec:a libmp3lame -q:a 3 "$R/Mp3/${f:t}.mp3"; done
du -sh "$R"/*
