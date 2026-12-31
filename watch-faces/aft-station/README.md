# Aft Station

A digital watch face for Garmin watches, styled like a glowing control console:
green readings in blue frames on black.

[Get it in the Connect IQ Store](https://apps.garmin.com/en-US/apps/2adec477-abf2-4bd0-9c0a-c1ed97920518)

<img src="docs/store-guide.png" width="800" alt="The watch face with its parts labelled: date, time, both sides of the ring, heart rate zone, three panels, move reminder, notifications, low battery and no phone">

| Normal | Other panels | Two panels |
|---|---|---|
| <img src="docs/screenshot.png" width="200" alt="Green time and date in blue frames, three panels below, and a segmented ring around the edge"> | <img src="docs/screenshot-other-panels.png" width="200" alt="The same screen with the panels set to calories, sunset and Body Battery"> | <img src="docs/screenshot-two-panels.png" width="200" alt="The same screen with only two panels, heart rate and steps, centred below the time"> |
| **No panels** | **Move reminder** | **Always-on (AMOLED)** |
| <img src="docs/screenshot-no-panels.png" width="200" alt="The same screen without panels, with the time in the middle and the heart rate zone bar right below it"> | <img src="docs/screenshot-move-reminder.png" width="200" alt="The same screen with two of three red strikes lit under the heart rate zone bar"> | <img src="docs/screenshot-always-on.png" width="200" alt="Only the time and date in dim green, on black"> |
| **Alerts and icons** | | |
| <img src="docs/screenshot-alerts.png" width="200" alt="Stress and Body Battery in red in the panels and on the ring, three notifications at the top, and a red battery and a crossed-out phone at the bottom"> | | |

## Features

- Time and date, in 24-hour format or 12-hour with AM and PM, to match the watch.
- A ring with step goal progress on the left and battery on the right. Each side can
  show another reading instead: steps, battery, Body Battery, stress, rain chance,
  floors climbed or intensity minutes. Change them in the same settings as the panels.
- Three configurable panels. Each can show one of the readings below, or be turned off.
  Change them in the watch face settings, on the watch or in the Connect IQ phone
  app. With all three panels off, the time moves to the middle of the screen.
- A heart rate zone bar with five cells.
- Move reminder: up to three red strikes after sitting still too long. The row
  is hidden the rest of the time.
- Battery and Body Battery turn red at 20 or below, and stress above 75. If the battery
  is not on the ring or in a panel, a red battery icon appears at the bottom at 20% or
  below.
- The number of phone notifications at the top, under `MSG`. It is hidden when there are
  none, and can be turned off in the settings.
- A crossed-out phone at the bottom while the watch has no connection to the phone. It
  can be turned off in the settings.
- A dim always-on screen for AMOLED watches.

## Readings

| Reading | Label | Notes |
|---|---|---|
| Heart rate | `HR` | The last value of the past 10 minutes if there is no live one |
| Steps | `STEPS` | |
| Battery | `BATT` | |
| Calories | `KCAL` | |
| Distance | `KM` or `MI` | |
| Floors climbed | `FLOORS` | Not on the Forerunner 70, vívoactive 5 and 6 |
| Body Battery | `BODY` | From 0 to 100. The last value of the past hour |
| Temperature | `TEMP` | Local weather from the phone |
| Stress | `STRESS` | From 0 to 100. The last score of the past hour if there is no current one |
| Intensity minutes | `INTENS` | This week's total, with vigorous minutes counted twice |
| Rain chance | `RAIN` | Local weather from the phone |
| Recovery time | `RECOV` | In hours. Not on the Venu 2, 2S, 2 Plus, 3 and 3S, and the vívoactive 5 |
| Sunrise and sunset | `SUNRISE` or `SUNSET` | The time of whichever comes next. `SUN` if the watch knows neither |

The settings leave out the readings that a watch does not offer to watch faces. A
panel shows `--` when there is no value. The temperature and the rain chance do
so when the weather is more than three hours old.

## Supported watches

| Series | Models | Screen |
|---|---|---|
| Forerunner | 255, 255S and their Music versions, 955 | MIP |
| Forerunner | 70, 165, 165 Music, 170, 170 Music, 265, 265S, 570, 965, 970 | AMOLED |
| fēnix 7 | 7, 7S, 7X and their Pro versions | MIP |
| fēnix 8 | Solar 47 and 51 mm | MIP |
| fēnix 8 | 8, 8 Pro, E | AMOLED |
| fēnix 9 | Pro Solar 47 and 51 mm | MIP |
| fēnix 9 | 9, 9 Pro | AMOLED |
| epix | Gen 2, and Pro 42, 47 and 51 mm | AMOLED |
| tactix | 7, 8 Solar 51 mm | MIP |
| tactix | 7 AMOLED Edition, 8 | AMOLED |
| quatix | 7, 7X Solar | MIP |
| quatix | 7 Sapphire, 7 Pro, 8, 8 Pro | AMOLED |
| Enduro | 2, 3 | MIP |
| D2 | Air X15, Mach 1 Pro | AMOLED |
| Instinct | 3 AMOLED 45 and 50 mm | AMOLED |
| Venu | 2, 2S, 2 Plus, 3, 3S, 4 | AMOLED |
| vívoactive | 5, 6 | AMOLED |

`manifest.xml` has the exact list. It has no separate entries for the tactix,
quatix, Enduro 2 and D2 watches, because Garmin gives them the ids of fēnix, epix
and Venu models.

The watch face has been worn on a Forerunner 955. The other screen sizes were
checked in the simulator, on one or more watches each.

## Build

See the [main README](../../README.md#build-and-install) for how to build, install
and test it. `CLAUDE.md` covers the code structure and design rules. The
background to the design is in `docs/DESIGN_REFERENCES.md`.

## Privacy

The watch face reads your activity data, sensor history, heart rate zones, local
weather, sunrise and sunset times, the number of notifications and whether the phone is
connected, only to display them. It does not store or send anything. The watch may ask
to "Read and display data from other apps": this is only for the sunrise and sunset
times, which come from the watch itself.
