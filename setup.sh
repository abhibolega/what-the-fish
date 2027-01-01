#!/bin/bash
# Prepares /home/claude for making a video. Run from the folder of this branch. Takes 1 to 3 minutes.
K=$(cd "$(dirname "$0")" && pwd); H=/home/claude; mkdir -p $H; cd $H
for d in ad ad10 ad11 art promo; do mkdir -p $H/$d; cp -n $K/$d/* $H/$d/; done
python3 -c "import tinysoundfont,pyloudnorm,scipy,PIL,playwright" 2>/dev/null || pip install --break-system-packages -q tinysoundfont pyloudnorm scipy pillow playwright numpy
[ -f /usr/share/sounds/sf2/TimGM6mb.sf2 ] || { (apt-get update -qq; apt-get install -y -qq timgm6mb-soundfont) >/dev/null 2>&1; }
(cd ad && [ -d node_modules ] || npm install --silent --no-fund --no-audit); (cd promo && [ -d node_modules ] || npm install --silent --no-fund --no-audit)
for d in ad10 ad11; do ln -sfn ../ad/node_modules $H/$d/node_modules; ln -sfn ../ad/phone.bundle.js $H/$d/phone.bundle.js; done
rm -rf $H/live; git clone -q --depth 60 https://github.com/abhibolega/what-the-fish $H/live && python3 $K/mkpage.py $H/live/index.html
ls /usr/share/sounds/sf2/TimGM6mb.sf2 && which google-chrome chromium ffmpeg node; echo setup done
