# Aft Station

A digital watch face for Garmin watches, styled like a glowing control console:
green readings in blue frames on black.

<img src="docs/store-guide.png" width="800" alt="The watch face with its parts labelled: date, time, step goal, heart rate zone, battery, three panels and move reminder">

| Normal | Other panels | Move reminder | Always-on (AMOLED) |
|---|---|---|---|
| <img src="docs/screenshot.png" width="200" alt="Green time and date in blue frames, three panels below, and a segmented ring around the edge"> | <img src="docs/screenshot-other-panels.png" width="200" alt="The same screen with the panels set to calories, distance and Body Battery"> | <img src="docs/screenshot-move-reminder.png" width="200" alt="The same screen with two of three red strikes lit under the heart rate zone bar"> | <img src="docs/screenshot-always-on.png" width="200" alt="Only the time in dim green and the date in blue, on black"> |

## Features

- Time and date, in 24-hour format or 12-hour with AM and PM, to match the watch.
- A ring with step goal progress on the left and battery on the right.
- Three configurable panels. Each can show heart rate, steps, battery, calories,
  distance, floors climbed, Body Battery or the local temperature. Change them
  in the watch face settings, on the watch or in the Connect IQ phone app. The
  temperature comes from the phone and shows `--` when it is more than three
  hours old.
- A heart rate zone bar with five cells.
- Move reminder: up to three red strikes after sitting still too long. The row
  is hidden the rest of the time.
- Battery display turns red at 20% or below.
- A dim always-on screen for AMOLED watches.

## Supported watches

| Series | Models | Screen |
|---|---|---|
| Forerunner | 955 | MIP |
| Forerunner | 70, 170, 170 Music, 570, 965, 970 | AMOLED |
| fēnix 7 | 7, 7S, 7X and their Pro versions | MIP |
| fēnix 8 | Solar 47 and 51 mm | MIP |
| fēnix 8 | 8, 8 Pro, E | AMOLED |
| fēnix 9 | Pro Solar 47 and 51 mm | MIP |
| fēnix 9 | 9, 9 Pro | AMOLED |

`manifest.xml` has the exact list. The watch face has been worn on a Forerunner
955. The other screen sizes were checked in the simulator, on one or more watches
each.

## Build and install

You need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with
its `bin` folder on your `PATH`, and a developer key. Keep the key outside the
repository.

```sh
monkeyc -f monkey.jungle -d fr955 -o bin/fr955.prg -y /path/to/developer_key.der
```

For another watch, replace `fr955` with its id from `manifest.xml`. Then either:

- open the simulator with `connectiq` and run `monkeydo bin/fr955.prg fr955`, or
- connect the watch by USB and copy the `.prg` file to its `GARMIN/Apps` folder.
  Many newer watches do not show up as a drive on a Mac; use an MTP app such as
  OpenMTP for those. A watch face copied this way has no settings in the phone
  app, so use the ones on the watch.

## Test

The unit tests are in `source/Tests.mc` and run in the simulator, which must be
open. Some check that the text fits, so run them on one watch for each screen
size:

```sh
KEY=/path/to/developer_key.der
for watch in fenix7s fr955 fenix7x fr57042mm fenix843mm fr965 fenix9pro51mm; do
    echo "$watch"
    monkeyc -f monkey.jungle -d $watch -o bin/test-$watch.prg -y "$KEY" -t &&
        monkeydo bin/test-$watch.prg $watch -t | grep -E "FAIL|ERROR|PASSED"
done
```

Every watch should end with `PASSED`.

`CLAUDE.md` covers the code structure and design rules. The background to
the design is in `docs/DESIGN_REFERENCES.md`.

## Privacy

The watch face reads your activity data, sensor history, heart rate zones and
local weather only to display them. It does not store or send anything.

## Licence

The code is under the [MIT License](LICENSE). The fonts, Michroma and Roboto, are
under the SIL Open Font License; see `tools/fonts`.

Aft Station is an independent project. It is not affiliated with or endorsed by
Garmin.
