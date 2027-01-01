# What the Fish! promo videos: how to make the next one

One video each time. The finished video is only delivered in the chat. Nothing is posted anywhere.

## Every run
1. `git clone -q -b promo-kit https://github.com/abhibolega/what-the-fish /home/claude/promo-kit` (or `git pull` if it is there), then `bash /home/claude/promo-kit/setup.sh`. It also fetches the live game and builds the page that is filmed.
2. Read `PAST.md` in the chat's own workspace if it is there, else the list below. Look at `git -C /home/claude/live log --oneline -30` for real updates since the last video.
3. Pick ONE idea: a dated event in the next 3 days first (Ocean hour every Saturday 9 pm IST, a festival), then a new update players can see, then the next theme from the list. Never the same theme, opening line or joke twice.
4. Copy `/home/claude/ad11` to `/home/claude/adNN`, change the scenes in `mk.py` (it takes the drawing helpers from ad10/ad.js and the end card from ad10/mk.py), change the score in `music.py` (and the output name), fix the folder names inside both.
5. `python3 mk.py && python3 film.py sheet "" 6` and LOOK at sheet.png. Fix words that overlap, are cut, or sit on something busy. Repeat until clean.
6. `python3 music.py`, then `python3 film.py film` (scenes can run side by side: `film.py film alone,crowd`). Write l.txt, join: `ffmpeg -f concat -safe 0 -i l.txt -i adNN.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -t LENGTH -movflags +faststart NAME.mp4`.
7. Check the finished file: length, 1080x1920, sound present, and look at one frame for each second.
8. Send the video with one line on what it is about, a short caption to copy, and "Link for the sticker: https://abhibolega.github.io/fish". Add a line to `/home/claude/PAST.md`.

## The film
- 1080x1920, 30 pictures a second, 15 to 20 seconds, at 96 beats a minute: scene lengths are multiples of 0.625 s, and the scenes add up to the whole.
- The first picture already shows the opening line (people decide in one second). A hook, two or three funny turns, then the end card: logo, one line, `abhibolega.github.io/fish`, "Free. No download." End card at least 2.5 s.
- Words big, few, two lines a scene, white then yellow. Keep words between 250 and 1600 from the top, since Instagram covers the rest.
- Humour comes from what really happens in the game. Dry and playful. No hype words, no emoji walls, no em dashes.
- Creatures keep their own design and size from the game. Everything is drawn by the game itself.
- New music each time, made by music.py. Never copyrighted music, songs, characters or brands.

## What to leave out
The chat's own instructions say what must never be shown. Never invent numbers of players, reviews or praise. At a festival: warm and respectful, no jokes about it.

## Made so far
- 40 s reel: storms, dolphins, cats and parties (December)
- "How to lose first place": buying a cat costs you the top spot (31 December)
- "Fishing alone? Peaceful. All of us at once? Chaos.": Ocean hour invite (1 January)

## Themes to come
1. Things your cat will do (steals, naps, fishes when it feels like it)
2. Rate my fishing trip (a trip going wrong, scored out of ten)
3. Is it gone? (the patient shark)
4. Your phone is the rod (flick, tilt, pull: how it works)
5. Pond party: 5 minutes, one code, old friends become rivals
6. Trust nobody: the kingfisher steals your fish
7. Every weather has its own crowd (rain, fog, storm, snow)
8. Don't pull (the bite that felt wrong)
9. The otter's shop: everything a fisher doesn't need
10. Night fishing
11. Dress for the job (silly outfits, serious fishing)
12. What's in the water? (a guess from the shadow)
