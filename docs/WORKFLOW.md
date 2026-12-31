# How a watch face is made

The steps from an idea to the Connect IQ store, with what we learned while making
Aft Station. Build commands and release steps are in the main
[CLAUDE.md](../CLAUDE.md); the rules of each watch face are in its own folder.

## 1. Idea and design

- **Collect references first.** Note where each one comes from, and what is a fact
  and what is your own idea. Aft Station has them in
  [DESIGN_REFERENCES.md](../watch-faces/aft-station/docs/DESIGN_REFERENCES.md).
- **Pick a few colours and give each a meaning.** In Aft Station, red is only for
  alerts, so it stands out when it appears.
- **Decide which screens to support.** MIP screens show only 64 colours: each
  channel is `00`, `55`, `AA` or `FF`. Staying within them works on every watch.
  For AMOLED watches only, any colour is possible, but older and solar models are
  left out.
- **Write the rules down early.** A rule such as "stay within blue and green" ends
  many discussions later.
- **Compare variants side by side,** with one difference at a time.
- **Decide colours on a real watch.** The Forerunner 955 washes colours out: greens
  with some red or blue in them looked white, while the simulator showed them as
  green. Photos help, but the camera changes colours as well.
- **If something is hard to read,** change its size, weight or spacing first, and
  its colour last.
- **Choose a name you can publish.** Check that no other watch face in the store
  uses it. If the idea comes from a film, series or brand, keep its names and logos
  out of the name, icon, store text and pictures.

## 2. Development

- **Draw for one screen size and scale the rest.** Aft Station is written for
  260 px, and one function converts every coordinate.
- **Generate fonts for each screen size.** Scaled bitmap fonts look rough. After
  rounding to whole pixels, a font can be slightly too wide on one size only.
- **Keep readings and drawing apart.** Calculations without drawing are easy to
  test.
- **Expect missing data.** Heart rate, weather and Body Battery can all be empty.
  Show `--` instead of a wrong or old value.
- **Expect bad settings.** Fall back to a default, so a stored value can never crash
  the watch face.
- **Offer the settings on the watch as well as on the phone.** A watch face copied
  over manually has no settings in the phone app.
- **Follow the settings of the watch:** 12 or 24 hours, kilometres or miles, Celsius
  or Fahrenheit.
- **Ask for as few permissions as possible.**

## 3. Always-on screen (AMOLED)

- **Draw it separately:** only the time and date, in darker colours.
- **Move it a little every minute,** so no pixel stays lit for long. Garmin advises up
  to four pixels. A small circle works better than a line, and a jump back to the start
  is distracting.
- **Stay under 10% of the screen's luminance.** The limit is not a share of the
  pixels. The simulator checks it with File > View Screen Heat Map in low power
  mode.

## 4. Checking

1. **Build for every supported watch,** without warnings.
2. **Run the unit tests on one watch per screen size.** Include a test that the
   widest text fits, in the tightest combination of panels.
3. **Look at every screen size in the simulator.** Tests do not notice when
   something is ugly.
4. **Try the rare states:** low battery, no data, three-digit heart rate, five-digit
   steps, move reminder. If the simulator cannot show one, put in a fixed value for
   a moment.
5. **Wear it for a day.** Only then do you see whether it is readable outdoors, and
   whether the reminders come and go as they should.

## 5. Store material

- **Start with a labelled picture** that explains every part. New users do not know
  what an unlabelled ring or bar means.
- **Add plain screenshots:** the normal screen, other settings, alerts, always-on.
  The upload form takes up to five screen images under 150 KB each, the labelled
  picture included.
- **Make a cover of 500 x 500,** under 300 KB. It is the icon in the store's lists.
  Garmin's [guidelines](https://developer.garmin.com/brand-guidelines/connect-iq)
  ask for a solid background that is not black, 10 px of space around the edge and
  no descriptive text. A preview of the watch face works best.
- **Make a hero image of 1440 x 720,** up to 2048 KB, with the name and a short tagline,
  in the style of the watch face. The upload form calls it that. With more languages,
  make one for each.
- **Make two icons of 128 x 128** for the store on the watch (optional): one PNG that
  uses only the 64 MIP colours, and one 24-bit PNG without transparency. They have to
  be different files. Keep them simpler than the cover, as they are shown small.
- **Convert screenshots to sRGB.** A screen capture on a Mac uses the colour profile
  of the display. Without the conversion, our greens turned yellowish.
- **Take menu names from the real watch.** Ours is called Customize, not Settings.
- **Explain how to change the settings** and what `--` means.
- **Numbers in pictures go out of date,** such as the count of readings or watches.
  Update them with each version.
- **Draw the pictures with a script,** and keep the script and its screenshots in the
  repository, so a new version needs one command. Aft Station has
  [make_store_pictures.py](../watch-faces/aft-station/tools/make_store_pictures.py).

## 6. Publishing

Tried with Aft Station, up to the approval of the public version.

1. **Back up the developer key** outside the repository. Every update has to be
   signed with the same key.
2. **Check the files and the git history** for keys, passwords, local paths and
   private notes. Rewriting the history is easy only while nobody else has a copy.
3. **Start with a private repository,** look it over on GitHub, then make it public.
4. **Read the review guidelines.** They are on
   [Garmin's site](https://developer.garmin.com/connect-iq/app-review-guidelines/) and
   in the documentation of the SDK. The main points for a watch face:
   - Describe it completely, with everything a feature depends on, such as the phone.
   - List only watches that it works on.
   - Say what support users can expect.
   - Do not suggest a link to Garmin, and do not rate your own app.
   - Publish a privacy notice if it collects any data.
5. **Prepare all texts and pictures before the upload.** We found no official way to
   upload from a script, so this step is done by hand, on
   [apps-developer.garmin.com](https://apps-developer.garmin.com). The first page takes
   the package, the version and the "Beta App" checkbox. The second page takes the
   pictures and asks for:
   - a title (up to 50 characters), a description and "What's New" (up to 4000 each)
   - a category
   - whether the app collects user data; if so, a link to the privacy policy
   - an email address, which is shown publicly, so do not use a personal one
   - a link to the source code (optional)
   - whether the store may add newly compatible watches by itself ("App Migration")
   - whether the app earns money, which includes tips and donations
6. **Give the beta its own app id.** The store keeps a beta and the public version
   apart, so a beta cannot be turned into the public version later. Put the id in
   `beta-id.txt` and export with `tools/export_beta.sh`, which explains both.
7. **Upload the beta** with "Beta App" checked, from the Garmin account that your watch
   is paired with, because it is not visible to other accounts. It stays "pending",
   which is normal. Open the link of its store page in the Connect IQ app on the phone;
   a browser may say that the page cannot be found. Install it and test the settings
   from the phone. A beta can be updated as often as you like. A beta copied to the
   watch manually is quicker, but it has no phone settings. If a version changes those,
   upload a beta to the store as well. Build the manual copy with the app id from
   `beta-id.txt` and its own name, such as "Aft Station Beta", so that it does not
   replace the store version.
8. **Tag the version and create the GitHub release.**
9. **Publish `1.0.0` when the beta works,** as a new app with the production app id
   and "Beta App" unchecked, not as a new version of the beta. The page is visible only
   to you until Garmin approves it, which can take up to 3 days according to the
   store. For Aft Station it took one day.
10. **Upload an update** from the page of the existing app, not as a new app. The form
    has no "Beta App" checkbox. It keeps the old texts and pictures, so replace the
    description, "What's New" and any picture that changed. The new texts were public
    right after the upload, while the store still offered the old version and its list
    of watches. This happened with Aft Station 1.1.0, 1.2.0 and 1.3.1. The page may show
    "Version update pending" and say that the approval can take up to 2 hours, but it
    did not for 1.3.1. Each time, the new version followed within an hour. The Connect
    IQ Store app on the watch may show "Version: Unknown" for an app. That is not a
    mistake in the manifest: the version is in the store package, but not in the program
    on the watch.

What other developers report on the Garmin forum, not yet tried here:

- A version number can be used up even if a later step of the upload form fails.
- Some new apps show "Signature check failed" although the package is signed
  correctly.
- The review can take longer around holidays, and new pictures can take a while to
  appear.
- Garmin may add new watches to an app by itself. The next update removes them again
  unless they are in `manifest.xml`.

Donation links have a cost: Garmin counts tips as payment, and then asks developers to
[verify themselves as a trader](https://forums.garmin.com/developer/connect-iq/b/news-announcements/posts/trader-verification).

## Checklist for a new watch face

- [ ] References collected, colours and rules written down
- [ ] Screens decided: MIP and AMOLED, or AMOLED only
- [ ] Name is free in the store and uses nobody else's brand
- [ ] New folder in `watch-faces/`, with its own `manifest.xml` and a new app id
- [ ] README, `CLAUDE.md` and `CHANGELOG.md` in that folder
- [ ] Added to the list in the main README
- [ ] Nothing copied from another watch face: code that both use, such as reading the
      heart rate, is in a shared folder
- [ ] Settings work on the watch
- [ ] One watch per screen size in `test-watches.txt`
- [ ] Builds for all watches, tests pass on every screen size
- [ ] Every screen size and the rare states looked at
- [ ] Always-on screen passes the burn-in check (AMOLED)
- [ ] Worn for a day on a real watch
- [ ] Labelled picture, screenshots, cover and hero image follow Garmin's guidelines
- [ ] Store text says what features depend on and where to get support
- [ ] Beta has its own app id, in `beta-id.txt`
- [ ] Version set, changelog written, package exported
