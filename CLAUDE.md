# Garmin watch faces

Garmin Connect IQ watch faces in Monkey C. Each one is a separate app with its own
`manifest.xml` and app id.

## Layout

- `watch-faces/<name>/`: one watch face, with its code, resources, README, changelog,
  store text and pictures. Its `CLAUDE.md` has the code structure, design rules and
  pitfalls; read it before changing that watch face.
- `docs/WORKFLOW.md`: the steps from an idea to the store, and a checklist for a new
  watch face.
- `tools/run_simulator.sh`: builds a watch face and runs it in the simulator.
- `tools/run_tests.sh`: runs the unit tests on one watch per screen size, listed in
  `test-watches.txt` of the watch face.
- `tools/export_beta.sh`: exports the beta package of a watch face, with the app id
  from its `beta-id.txt`.

There is no shared code yet. When a second watch face needs the same code, move it
to a shared folder and add that folder to the `sourcePath` in each `monkey.jungle`.

## Build and test

Needs the Connect IQ SDK with its `bin` folder on `PATH`, and your own developer
key. Keep the key outside the repository. Build output goes to the `bin/` folder of
the watch face, which git ignores.

```sh
export CONNECTIQ_DEVELOPER_KEY=/path/to/developer_key.der

# Build and run in the simulator. For another watch, add its id from manifest.xml.
tools/run_simulator.sh watch-faces/aft-station

# Unit tests, on one watch per screen size. Run them after every code change, with
# the simulator open (`connectiq` starts it).
tools/run_tests.sh watch-faces/aft-station

# Store package for all watches: the beta with its own app id, and the public version.
tools/export_beta.sh watch-faces/aft-station
cd watch-faces/aft-station
monkeyc -e -r -f monkey.jungle -o bin/AftStation.iq -y "$CONNECTIQ_DEVELOPER_KEY" -w -l 3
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

Raise the version for each upload to the store, not for each commit. The store refuses
a version that it already has, also for a beta:

1. Run the unit tests, even if the last change was small.
2. Set the version in `manifest.xml` and describe the changes in the `CHANGELOG.md` of
   the watch face, under a heading like `## 1.0.0 (not released yet)`.
3. Export the package, and type the same version in the store's upload form. For a
   beta, upload the beta package and check "Beta App". For a public version, upload
   the normal package. An update of the public app has no "Beta App" option.
   Commit the new version as `Prepare Aft Station 1.0.0`.
4. Once the store has accepted the upload, tag the commit with the name of the
   watch face, such as `aft-station-v1.0.0`.
   For a public version, that is after Garmin's review: replace "not released yet"
   in the changelog with the date of the approval first. For the first one, also add
   the store link to the main README and the README of the watch face. Commit this as
   `Release Aft Station 1.0.0`, and tag that commit.
5. Create a GitHub release from the tag, titled like `Aft Station 1.0.0`, with the
   changelog notes. Mark `0.9.x` versions as pre-releases.

## Issues

- Each issue gets the label of its watch face, such as `aft-station`, and one for its
  kind, such as `enhancement`, `new watch` or `accessibility`.
- Issues planned for a version get its milestone, such as `Aft Station 1.3.0`. Ideas
  without a version get none.

## Code rules

- Keep each fact in one place, such as a list, a number or a calculation. If a script
  or another file needs it too, read it from there or generate it. If a copy can't be
  avoided, add a test or a check that fails when the two differ.
- Before writing a function, look for one that already does the job.
- Read sensor and activity data once per redraw where possible, and pass it on to the
  functions that need it.
- For a reading that the watch does not always have, such as stress, show the newest
  value that is still recent, not only the newest sample, which can be empty. Set an
  age limit for each reading, and show `--` only if there is no value within it.
- In Python scripts, read and write XML with `xml.etree.ElementTree`, not with regular
  expressions or by putting strings together. This includes `manifest.xml`, the
  resources and the device files of the SDK.
- Measure before changing code only to make it faster. Reading the activity data once
  instead of ten times made no measurable difference in the simulator.

## Things to know

- The simulator can stay in test mode after a test run. The next normal build then
  crashes once with "Symbol Not Found" and an empty stack; load it again.
  `tools/run_simulator.sh` does this by itself.
- The simulator can stop responding after it has been open for a day or more, and a
  test run then hangs without output. Quit the simulator and start it again.
