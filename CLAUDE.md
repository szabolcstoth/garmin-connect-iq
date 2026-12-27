# Garmin watch faces

Garmin Connect IQ watch faces in Monkey C. Each one is a separate app with its own
`manifest.xml` and app id.

## Layout

- `watch-faces/<name>/`: one watch face, with its code, resources, README, changelog,
  store text and pictures. Its `CLAUDE.md` has the code structure, design rules and
  pitfalls; read it before changing that watch face.
- `docs/WORKFLOW.md`: the steps from an idea to the store, and a checklist for a new
  watch face.
- `tools/export_beta.sh`: exports the beta package of a watch face, with the app id
  from its `beta-id.txt`.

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

# Store package for all watches: the public version, and the beta with its own app id.
monkeyc -e -r -f monkey.jungle -o bin/AftStation.iq -y "$KEY" -w -l 3
KEY="$KEY" ../../tools/export_beta.sh .
```

## Shell scripts

Scripts follow [Google's Shell Style Guide](https://google.github.io/styleguide/shellguide.html).
After changing one, format and check it from the top of the repository. Both tools
are in Homebrew.

```sh
shfmt -i 2 -ci -w tools/*.sh
shellcheck tools/*.sh
```

## Versions

Each watch face has its own version, set in `manifest.xml` as three numbers, such
as `1.2.0`. The compiler rejects `1.2`.

- Last number: fixes and small adjustments.
- Middle number: new features, such as a reading or more watches.
- First number: a redesign, or settings that no longer carry over.
- `0.9.x` is for beta versions. The first public release is `1.0.0`.

Raise the version for each upload to the store, not for each commit:

1. Set it in `manifest.xml` and describe the changes in the `CHANGELOG.md` of the
   watch face.
2. Export the package, and type the same version in the store's upload form. For a
   beta, upload the beta package and check "Beta App". For a public version, upload
   the normal package and leave it unchecked.
3. Once the store has accepted the upload, tag the commit with the name of the
   watch face, such as `aft-station-v1.0.0`.
4. Create a GitHub release from the tag, titled like `Aft Station 1.0.0`, with the
   changelog notes. Mark `0.9.x` versions as pre-releases.

## Things to know

- The simulator can stay in test mode after a test run. The next normal build then
  crashes once with "Symbol Not Found" and an empty stack; load it again.
