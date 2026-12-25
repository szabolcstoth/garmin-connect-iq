# Aft Station

A Garmin Connect IQ watch face in Monkey C, styled like a blue and green
control console. Supports round Forerunner and fēnix watches with MIP screens
(240, 260 and 280 px) and AMOLED screens (390, 416, 454 and 466 px). The full
list is in `manifest.xml`.

## Layout

- `source/AftStationView.mc`: all drawing. Coordinates are written for a 260 px
  screen and scaled with `px()`.
- `source/Readings.mc`: sensor values, and the arithmetic behind the ring, zones
  and move strikes. No drawing.
- `source/PanelLayout.mc`: widths of the three configurable panels.
- `source/PanelSettings.mc`: the settings menu on the watch. It uses the same
  properties as the phone settings.
- `source/Tests.mc`: unit tests.
- `resources/`: strings, settings, icon and 260 px fonts. The
  `resources-round-<size>x<size>/` folders override the fonts, and the icon where
  the watch needs a larger one.
- `tools/make_fonts.py`: generates the bitmap fonts. Do not edit the `.fnt` and
  `.png` files by hand.
- `docs/DESIGN_REFERENCES.md`: palette and design background.

## Build and test

Needs the Connect IQ SDK with its `bin` folder on `PATH`, and your own developer
key. Keep the key outside the repository. Build output goes to `bin/`, which git
ignores.

```sh
KEY=/path/to/developer_key.der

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

## Design rules

- Stay within blue and green on black. Red is only for alerts: bright red for a
  low battery, deep red for move strikes.
- Use only the 64 MIP colours: each channel is `00`, `55`, `AA` or `FF`.
- The Forerunner 955 screen washes colours out, so greens with red or blue mixed
  in look white. The simulator does not show this; check colours on a watch.
- If something is hard to read, change its size, weight or spacing before its
  colour.
- Unlit step segments are dark green. Unlit battery, zone and strike cells are
  navy.
- Keep film and series names, logos and ship shapes out of the app name, icon,
  store text and screenshots.

## Things to know

- The AMOLED always-on screen is drawn separately in `drawAlwaysOn`. It must stay
  under 10% luminance and shifts every minute. After changing it, run the
  simulator's File > View Screen Heat Map in low power mode. It peaked at about
  2% on the fr965 and fr970. The result depends on the screen size, not the
  model, and the other AMOLED sizes measured the same in screenshots.
- The move strikes reduce Garmin's five move bar levels to three cells: levels 1,
  2-3 and 4-5. The row is hidden at level 0. The simulator reported level 5, so all
  three strikes are lit there, and it has no setting to change that. To see the
  other states, temporarily pass a fixed number to `drawStrikes`.
- The values in `resources/settings/settings.xml` and the order of
  `FIELD_NAMES` in `PanelSettings.mc` must match the `FIELD_*` constants in
  `Readings.mc`.
- The temperature panel hides weather older than three hours. The simulator's
  weather was about a day old when checked, so the panel shows `--` there.
- To add a watch, add its id to `manifest.xml`. A new screen size also needs an
  entry in `tools/make_fonts.py`, a resource folder with `fonts.xml`, and a watch
  in the test loop here and in `README.md`, since the tests check that the text
  fits.
- The simulator can stay in test mode after a test run. The next normal build then
  crashes once with "Symbol Not Found" and an empty stack; load it again.
