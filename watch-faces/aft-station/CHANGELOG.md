# Changelog

## 1.3.2 (not released yet)

- Fixed: without a live heart rate, the watch face could show an old one, or `--` although
  there was a value a few minutes earlier. It now shows the newest value of the last 10
  minutes. The heart rate zone bar follows it.

## 1.3.1 (2026-12-31)

- Each side of the ring can show another reading: steps, battery, Body Battery, stress,
  rain chance, floors climbed or intensity minutes. Steps and battery are the default.
- New reading for the panels: the time of the next sunrise or sunset. It comes from the
  watch, so Aft Station does not need your position, but it asks for the permission to
  read complications.
- The number of phone notifications appears at the top, under `MSG`. It can be turned off
  in the settings.
- A crossed-out phone appears at the bottom while the watch has no connection to the
  phone. It can be turned off in the settings.
- The row of three panels is slightly wider, to make room for the time.
- The labels above the readings are slightly larger, so they are easier to read.
- Support for four more watch models: Forerunner 255S, 255S Music and 265S, and Venu 2S.
  The Venu 2S has no recovery time.
- Body Battery turns red at 20 or below, and stress above 75, like a low battery.
- If the battery is not on the ring or in a panel, a red battery icon appears at the
  bottom at 20% or below.
- Fixed: stress and Body Battery could show `--` although there was a value a few
  minutes earlier. They now show the newest value of the last hour.
- Body Battery no longer shows a value that is older than an hour.

## 1.2.0 (2026-12-31)

- Four new readings for the panels: stress, intensity minutes of the week, rain
  chance and recovery time. Some Venu and vívoactive watches have no recovery time.
- Support for nine more watch models: Venu 2, 2 Plus and 4 (41 and 45 mm), vívoactive
  5 and 6, Instinct 3 AMOLED (45 and 50 mm) and Enduro 3.
- Fixed: choosing floors climbed on the Forerunner 70 crashed the watch face. That
  watch does not have this reading, so it is no longer in the list.
- Each panel can be turned off, on the watch or in the phone settings. The
  remaining panels are centred. Without panels, the time moves to the middle of
  the screen.
- The always-on screen moves in a small, slow circle instead of jumping back every
  five minutes.
- The always-on date is green like the time, which is easier to read.

## 1.1.0 (2026-12-29)

- Support for 11 more watch models: Venu 3 and 3S, Forerunner 165, 255 and 265, epix
  (Gen 2) and epix Pro, with the tactix, quatix and D2 versions of the epix. The
  smaller Forerunner 255S and 265S are not supported yet.

## 1.0.0 (2026-12-28)

First public version. The watch face is the same as in the 0.9.0 beta.

## 0.9.0 (2026-12-27)

First beta version.

- Time and date, with AM and PM in 12-hour format.
- Step goal and battery ring, heart rate zone bar and move reminder.
- Three panels with a choice of eight readings, set on the watch or on the phone.
- Dim always-on screen for AMOLED watches.
- Support for 29 Forerunner, fēnix, tactix, quatix and Enduro watches.
