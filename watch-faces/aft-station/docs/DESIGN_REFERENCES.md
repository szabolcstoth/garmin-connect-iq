# Design references: Star Trek V / VI control panel style

Reference notes for a Garmin watchface based on the green-blue movie-era panels
(Michael Okuda's "Okudagrams", the predecessor of TNG's LCARS).

This is an independent fan project. It is not affiliated with or endorsed by the
owners of Star Trek, and it uses no material from the films.

Labels: **[sourced]** = found on a linked page. **[suggestion]** = design advice,
not taken from the films. **[verify]** = general knowledge, check the Garmin docs.

## Style summary

- [sourced] Star Trek IV (1986): first Okuda panels. Blue/white oval buttons, green
  single-color readouts. Not the target look.
- [sourced] Star Trek V (1989): **target look**. Large black panels, strong blue-green
  palette, rounded-square buttons.
- [sourced] Star Trek VI (1991): new Okuda graphics, more military-looking bridge, some
  physical switches and sliders alongside the touch panels.
- [sourced] A surviving Excelsior panel from VI has a blue border, green details, and
  top and side views of the ship.
- [sourced] Real panels were film negatives with colored gels, lit from behind dark gray
  plexiglass. Hence flat glowing shapes on black.

The color and button descriptions for IV and V come from a fan analysis (TrekBBS), not
from the designers.

## Design rules [suggestion]

- Black background, flat shapes, no gradients or bevels.
- Rounded squares in tight grids with thin black gaps.
- No large LCARS elbows, no orange or purple: those read as TNG.
- Blue: frames and button blocks. Green: live data (time, heart rate, steps, battery).
- Prefer segmented bars and small status diagrams over plain numbers.

## Starting palette [suggestion]

Not sampled from the films. Sample the references below before finalizing.

| Role | Hex |
|---|---|
| Background | `0x000000` |
| Frames | `0x0055AA` |
| Button blocks | `0x00AAAA` |
| Secondary data | `0x00AA00` |
| Primary data / time | `0x00FF00` |

The greens were first `0x00AA55` and `0x55FFAA`. In photos of a Forerunner 955
with these, and with `0x55FF55` for the time, the time looked icy white. Pure
green was the first to look green next to the blue frames.

## Garmin constraints [verify]

- Many MIP screens show 64 colors: each RGB channel is `00`, `55`, `AA` or `FF`. The
  palette above fits this.
- AMOLED always-on mode limits lit pixels to prevent burn-in. Plan a sparse variant:
  outlines and time only.
- Confirm limits for each target device in the Connect IQ documentation.

## Publishing [suggestion]

For a Connect IQ store release, use an original layout without Star Trek names, logos or
ship silhouettes.

## Visual references

- TrekBBS style comparison:
  https://www.trekbbs.com/threads/late-23rd-century-control-panel-ui.319689/
- V bridge image (looks like a 3D recreation, not a film frame):
  http://st-v-sw.net/images/Trek/Special/ControlPanels/103-RXIO-EA2ndST5-1287x652.jpg
- VI bridge screencap:
  https://movies.trekcore.com/gallery/albums/movie-06/screencaps/undiscovered-country-2009/chapter-04/tuchd0754.jpg
- Original Excelsior screen from VI:
  https://propstore.com/product/star-trek-vi-the-undiscovered-country/lot-331-uss-excelsior-lcars-screen/
- Original bridge panel from V:
  http://www.icollector.com/Star-Trek-V-The-Final-Frontier-Enterprise-Bridge-Panel_i21744948
- Roddenberry Archive 3D bridges: https://roddenberry.x.io

## Background reading

- How panels were made:
  http://wrathofdhanprops.blogspot.com/2018/06/okudagrams-part-ii-creating-24th.html
- Origins in Star Trek IV:
  http://wrathofdhanprops.blogspot.com/2018/06/okudagrams-part-4-seven-seconds-that.html
- Set history: https://memory-alpha.fandom.com/wiki/Constitution_class_sets
- Filming VI:
  https://theasc.com/articles/star-trek-50-part-viii-undiscovered-cinematography
- Blue/green panels on reused TNG props:
  https://www.ex-astris-scientia.org/inconsistencies/prop-oddities.htm
