#!/bin/sh
# Build SNDH & YM Archive Player for Linux x86_64 (Linux Mint / Ubuntu / Debian).
set -e
sudo apt-get update
sudo apt-get install -y git cmake g++ pkg-config libasound2-dev libgl1-mesa-dev \
    libx11-dev libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev libxkbcommon-dev
git clone --recurse-submodules https://github.com/arnaud-carre/sndh-player.git
cd sndh-player
git apply ../sndh-player-linux.patch
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"
echo "Done: $(pwd)/build/SndhArchivePlayer (keep app-about.png next to it)"
