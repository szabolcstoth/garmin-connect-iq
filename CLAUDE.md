# Garmin watch faces

Garmin Connect IQ watch faces in Monkey C. Each one is a separate app with its own
`manifest.xml` and app id.

## Layout

- `watch-faces/<name>/`: one watch face, with its code, resources, README, store
  text and pictures. Its `CLAUDE.md` has the code structure, design rules and
  pitfalls; read it before changing that watch face.
- `tools/make_fonts.py`: generates the bitmap fonts of Aft Station from the font
  files in `tools/fonts/`.

There is no shared code yet. When a second watch face needs the same code, move it
to a shared folder and add that folder to the `sourcePath` in each `monkey.jungle`.

## Build and test

Needs the Connect IQ SDK with its `bin` folder on `PATH`, and your own developer
key. Keep the key outside the repository. Build output goes to the `bin/` folder of
the watch face, which git ignores.

```sh
KEY=/path/to/developer_key.der
cd watch-faces/aft-station

# Build. For another watch, use its id from manifest.xml.
monkeyc -f monkey.jungle -d fr955 -o bin/fr955.prg -y "$KEY" -w -l 3

# Run in the simulator, which must already be open (`connectiq` starts it).
monkeydo bin/fr955.prg fr955

# Unit tests, on one watch per screen size. Run them after every code change.
for watch in fenix7s fr955 fenix7x fr57042mm fenix843mm fr965 fenix9pro51mm; do
    echo "$watch"
    monkeyc -f monkey.jungle -d $watch -o bin/test-$watch.prg -y "$KEY" -t &&
        monkeydo bin/test-$watch.prg $watch -t | grep -E "FAIL|ERROR|PASSED"
done

# Store package for all watches.
monkeyc -e -r -f monkey.jungle -o bin/AftStation.iq -y "$KEY" -w -l 3
```

## Things to know

- The simulator can stay in test mode after a test run. The next normal build then
  crashes once with "Symbol Not Found" and an empty stack; load it again.
