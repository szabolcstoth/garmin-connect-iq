# Garmin watch faces

Watch faces for Garmin watches, written in Monkey C with the Connect IQ SDK. Each
one is a separate app in its own folder.

| | Watch face | Description |
|---|---|---|
| <img src="watch-faces/aft-station/docs/screenshot.png" width="120" alt="Aft Station: green time and date in blue frames, with a segmented ring around the edge"> | [Aft Station](watch-faces/aft-station/README.md) | A digital watch face styled like a glowing control console |

[How a watch face is made](docs/WORKFLOW.md) describes the steps from an idea to the
store, with a checklist for a new one.

## Build and install

You need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with
its `bin` folder on your `PATH`, and a developer key. Keep the key outside the
repository.

Run the commands in the folder of the watch face:

```sh
cd watch-faces/aft-station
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

## Contributing

Issues and pull requests are welcome. Before you send a change:

- Read the `CLAUDE.md` of the watch face. It has the design rules, such as the
  colours to stay within.
- Run the tests on every screen size, as above.
- For a change you can see, add a screenshot from the simulator.

For a larger change or a new watch face, please open an issue first.

## Licence

The code is under the [MIT License](LICENSE). The fonts, Michroma and Roboto, are
under the SIL Open Font License; see `watch-faces/aft-station/tools/fonts`. So are
the bitmap fonts made from them, in the `fonts` folders of the watch face's
resources.

This is an independent project. It is not affiliated with or endorsed by Garmin.
