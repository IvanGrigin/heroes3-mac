#!/bin/zsh
set -e
a=(stage/*.app)
p="$a/Contents/Info.plist"
plutil -replace CFBundleExecutable -string Start "$p"
plutil -replace CFBundleIdentifier -string local.heroes.vcmi.ru "$p"
plutil -replace CFBundleName -string 'Герои III' "$p"
plutil -replace NSLocalNetworkUsageDescription -string 'Нужно для игры по локальной сети. / Needed for multiplayer over the local network.' "$p"
plutil -replace LSApplicationCategoryType -string public.app-category.strategy-games "$p"
plutil -replace GCSupportsGameMode -bool YES "$p"
codesign --force --deep --sign - "$a"
codesign --verify --deep --strict "$a"
