#!/bin/bash
# out/thaw-coop.zip (after build.sh): the files a player copies into the game folder.
set -e; cd "$(dirname "$0")"
rm -rf out/release; mkdir -p out/release
cp out/dinput8.dll coop.ini README_RU.txt README_EN.txt LICENSE THIRD_PARTY_NOTICES.txt out/release/
(cd out && rm -f thaw-coop.zip && python3 -I -c "import shutil; shutil.make_archive('thaw-coop', 'zip', 'release')")
echo out/thaw-coop.zip
