#!/bin/zsh
# Готовит сборку с нуля и собирает движок: библиотеки VCMI (53 МБ), conan и ninja кладёт в work/deps. Нужны cmake и uv.
set -e
w=${0:A:h}; cd $w/..; mkdir -p work/deps
export UV_CACHE_DIR=$w/deps/uv CONAN_HOME=$w/deps/conan PATH=$w/deps/venv/bin:$PATH
[ -x work/deps/venv/bin/conan ] || { uv venv -q --python 3.12 work/deps/venv; uv pip install -q --python work/deps/venv/bin/python conan ninja fonttools; }
f=work/deps/dependencies-mac-arm.txz
[ -f $f ] || curl --proto =https -fsSL --retry 3 -o $f https://github.com/vcmi/vcmi-dependencies/releases/download/2026-12-14/dependencies-mac-arm.txz
echo "58a8283adff169667739941f35d824041f428332c990ede0429ec98a66ac09a1  $f" | shasum -a 256 -c -
conan profile detect --force >/dev/null 2>&1; conan cache restore $f >/dev/null 2>&1
cd src
conan install . --output-folder=conan-generated --build=never --profile=dependencies/conan_profiles/macos-arm \
  --profile=dependencies/conan_profiles/base/apple-system --conf="tools.cmake.cmaketoolchain:generator=Ninja" > ../work/conan.log 2>&1
cmake --fresh --preset macos-arm-conan-ninja-release -B ../work/build -DCMAKE_MAKE_PROGRAM=$(which ninja) -DENABLE_LAUNCHER=OFF \
  -DENABLE_EDITOR=OFF -DENABLE_DISCORD=OFF -DENABLE_TRANSLATIONS=OFF -DENABLE_TEST=OFF > ../work/cmake.log 2>&1
[ "$1" = config ] && { echo "настроено"; exit 0; }
nice ninja -C ../work/build -j6 vcmiclient vcmiserver
