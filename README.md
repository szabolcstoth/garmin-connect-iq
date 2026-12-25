# Aft Station

A digital watch face for Garmin watches, styled like a glowing control console:
green readings in blue frames on black.

| Normal | Other panels | Move reminder | Always-on (AMOLED) |
|---|---|---|---|
| <img src="docs/screenshot.png" width="200" alt="Green time and date in blue frames, three panels below, and a segmented ring around the edge"> | <img src="docs/screenshot-other-panels.png" width="200" alt="The same screen with the panels set to calories, distance and Body Battery"> | <img src="docs/screenshot-move-reminder.png" width="200" alt="The same screen with two of three red strikes lit under the heart rate zone bar"> | <img src="docs/screenshot-always-on.png" width="200" alt="Only the time in dim green and the date in blue, on black"> |

## Features

- Time and date, in 12 or 24-hour format to match the watch.
- A ring with step goal progress on the left and battery on the right.
- Three configurable panels. Each can show heart rate, steps, battery, calories,
  distance, floors climbed or Body Battery. Change them in the watch face
  settings in the Connect IQ phone app.
- A heart rate zone bar with five cells.
- Move reminder: up to three red strikes after sitting still too long. The row
  is hidden the rest of the time.
- Battery display turns red at 20% or below.
- A dim always-on screen for AMOLED watches.

## Supported watches

| Watch | Screen | Tested |
|---|---|---|
| Forerunner 955 | 260 px MIP | on a watch |
| Forerunner 965 | 454 px AMOLED | in the simulator |
| Forerunner 970 | 454 px AMOLED | in the simulator |

## Build and install

You need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with
its `bin` folder on your `PATH`, and a developer key. Keep the key outside the
repository.

```sh
monkeyc -f monkey.jungle -d fr955 -o bin/fr955.prg -y /path/to/developer_key.der
```

Use `fr965` or `fr970` for the other watches. Then either:

- open the simulator with `connectiq` and run `monkeydo bin/fr955.prg fr955`, or
- connect the watch by USB and copy the `.prg` file to its `GARMIN/Apps` folder.

`CLAUDE.md` covers the code structure, tests and design rules. The background to
the design is in `docs/DESIGN_REFERENCES.md`.

## Privacy

The watch face reads your activity data, sensor history and heart rate zones only
to display them. It does not store or send anything.

## Licence

The code is under the [MIT License](LICENSE). The fonts, Michroma and Roboto, are
under the SIL Open Font License; see `tools/fonts`.

Aft Station is an independent project. It is not affiliated with or endorsed by
Garmin.
