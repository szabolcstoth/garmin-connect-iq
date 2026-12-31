# Aft Station

A Garmin Connect IQ watch face in Monkey C, styled like a blue and green
control console. Supports round Forerunner, fēnix, epix, Venu, vívoactive, Instinct
and Enduro watches with MIP screens (218, 240, 260 and 280 px) and AMOLED screens (360,
390, 416, 454 and 466 px). The full list is in `manifest.xml`.

## Layout

- `source/AftStationView.mc`: all drawing. Coordinates are written for a 260 px
  screen and scaled with `px()`.
- `source/Readings.mc`: sensor values, and the arithmetic behind the ring, zones
  and move strikes. No drawing.
- `source/AlwaysOn.mc`: where the always-on text moves each minute.
- `source/PanelLayout.mc`: widths of the three configurable panels.
- `source/PanelSettings.mc`: the settings menu on the watch, for the panels, the ring and
  the switches.
  It uses the same properties as the phone settings.
- `source/Tests.mc`: unit tests.
- `resources/`: strings, settings, icon and 260 px fonts. The
  `resources-round-<size>x<size>/` folders override the fonts, and the icon where
  the watch needs a larger one. The folders named after a watch,
  such as `resources-venu3/`, only have an icon, because these watches need another
  size than others with the same screen.
- `resources-no-.../`: the phone settings for watches that lack a reading.
  `monkey.jungle` says which watch uses which.
- `tools/make_settings.py`: generates the phone settings, in `resources/` and in the
  folders above, and the defaults in `properties.xml`, from `Readings.mc` and
  `PanelSettings.mc`. Do not edit the `settings.xml` and `properties.xml` files by hand.
  With `--check`, it only says whether they are up to date.
- `tools/check_readings.py`: compares `monkey.jungle` with the device files of the SDK,
  and finds watches that lack a reading.
- `tools/make_fonts.py`: generates the bitmap fonts from the font files in
  `tools/fonts/`. Do not edit the `.fnt` and `.png` files by hand.
  See "Font script" below.
- `tools/make_store_pictures.py`: draws the store cover, hero image, guide and icons
  in `docs/`. See "Store pictures" below.
- `beta-id.txt`: the app id of the beta, used by `tools/export_beta.sh` at the top of
  the repository. The id in `manifest.xml` is for the public version only.
- `test-watches.txt`: one watch per screen size, and one for each reading that some
  watches lack, for `tools/run_tests.sh` at the top of the repository.
- `docs/DESIGN_REFERENCES.md`: palette and design background.

## Design rules

- Stay within blue and green on black. Red is only for alerts: bright red for a
  low battery, low Body Battery or high stress, deep red for move strikes.
- The left side of the ring is green and the right side light blue, whichever reading
  they show. A side cannot be off.
- Use only the 64 MIP colours: each channel is `00`, `55`, `AA` or `FF`.
- The Forerunner 955 screen washes colours out, so greens with red or blue mixed
  in look white. The simulator does not show this; check colours on a watch.
- If something is hard to read, change its size, weight or spacing before its
  colour.
- Unlit step segments are dark green. Unlit battery, zone and strike cells are
  navy.
- Keep film and series names, logos and ship shapes out of the app name, icon,
  store text and screenshots.

## Font script

Run these from this folder. After changing the script, check and format it, then
generate the fonts again and look at what changed with `git status`.

```sh
python3 -m pip install -r tools/requirements-dev.txt
ruff check tools
ruff format tools
python3 tools/make_fonts.py
```

## Store pictures

The counts of readings and watches in the hero image and the guide come from the
code and the manifest. After changing either, draw the pictures again and look at
them:

```sh
python3 tools/make_store_pictures.py
```

The watch face in them comes from two simulator screenshots in `tools/pictures/`.
After a change to the look, take new ones, and new `docs/screenshot*.png` files too.
These steps are still done by hand:

1. Run the watch face on the fr965, like the current ones. Use a
   temporary copy with fixed values. For the guide, they have to show every part: a
   heart rate zone, move strikes, notifications, the low battery icon and the phone icon.
2. Capture the simulator window and convert it from the colour profile of the
   display to sRGB. Set values a few steps next to 0, 85, 170 or 255 to exactly those,
   which also makes the files much smaller.
3. Cut out the round screen with a transparent background: 906 x 906 px for
   `tools/pictures/`, 454 x 454 px for `docs/`.

## Things to know

- The AMOLED always-on screen is drawn separately in `drawAlwaysOn`. It must stay
  under 10% luminance and moves every minute, in a small circle without jumps
  (`AlwaysOn.mc`). After changing it, run the simulator's File > View Screen Heat Map
  with Settings > Display Mode > Always-On. It peaked at 2.10 to 2.15% across all five
  AMOLED sizes. The result depends on the screen size, not the model.
- The move strikes reduce Garmin's five move bar levels to three cells: levels 1,
  2-3 and 4-5. The row is hidden at level 0. The simulator reported level 5, so all
  three strikes are lit there, and it has no setting to change that. To see the
  other states, temporarily pass a fixed number to `drawStrikes`.
- To add a reading, add a `FIELD_*` constant to `Readings.mc` and its name to
  `strings.xml` and `FIELD_NAMES` in `PanelSettings.mc`, then run
  `tools/make_settings.py`. It takes the numbers from `Readings.mc`. If the reading has
  a goal or runs from 0 to 100, it can also go in `RING_FIELDS`. `PANEL_OFF` is
  100 so that new readings can continue the numbers.
- Sunrise and sunset come from the watch's complications, which need the
  `ComplicationSubscriber` permission but no position. All supported watches have them.
  The simulator's times are made up, with sunrise in the afternoon.
- The Forerunner 955 reports the phone as not connected even when its phone connection is
  turned off, unlike the simulator's "Not Initialized". So the phone icon has a switch.
- The temperature and rain chance panels hide weather older than three hours. The
  simulator's weather can be older than that, and the panels then show `--`.
- Not every watch has every reading, and asking for a missing one crashes with
  "Symbol Not Found". The compiler does not warn about it, and the lists in Garmin's
  documentation are not always right. `everyReadingHasText` and
  `onlyAvailableReadingsAreOffered` find it, so run the tests on each new watch.
  The `.debug.xml` file of each watch, in the `Devices` folder that the SDK Manager
  downloads to, lists what it supports. `tools/check_readings.py` reads it for all
  watches at once. For 1.2.0, it agreed with every test.
- To add a watch, add its id to `manifest.xml`. If it lacks a reading, add it to
  `Readings.isAvailable` and `monkey.jungle`; `tools/check_readings.py` says which
  ones it lacks. If its launcher icon has another size
  than the one for its screen, add a folder such as `resources-venu3/`. A new
  screen size also needs an entry in `tools/make_fonts.py`, a resource folder with
  `fonts.xml`, and a watch in `test-watches.txt`, since the tests check that the text
  fits.
