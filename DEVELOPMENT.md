# Developing RacePace

RacePace is a Connect IQ **data field** written in Monkey C. This file covers how to build and test it, how the code is laid out, and the things that aren't obvious from the code.

## Building and running

You need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/), its device files, and a developer key.

- **VS Code:** with the Monkey C extension, use **Run → Run Without Debugging** and pick a watch.
- **Command line:**

  ```sh
  monkeyc -f monkey.jungle -d fr955 -o bin/RacePace.prg -y path/to/developer_key.der
  connectiq &                 # start the simulator
  monkeydo bin/RacePace.prg fr955
  ```

- **Store package:** `monkeyc -e -f monkey.jungle -o dist/RacePace.iq -y path/to/developer_key.der` builds every watch in `manifest.xml` into one `.iq` file for upload. `bin/` and `dist/` are git-ignored.

Before releasing, build every watch in the manifest. A change that compiles for one watch can fail on another, for example when a watch lacks a field such as `currentPower`.

### Simulator tips

- **Opening the settings menu:** run the field, then choose **Settings → Trigger App Settings** and press **MENU** on the watch.
- **Phone settings:** change them in the simulator's **App Settings Editor**, then save to send them to the running field.
- **"No settings file found for this app":** the simulator keys settings by the app's name. If you've ever run a build with a different name, delete that app's files under the simulator's `GARMIN/APPS/` folders (`DATA`, `SETTINGS`, `MEDIA`) and run it again.
- **Switching watches:** if the simulator stops responding after changing watch, quit it and start it again before the next run.
- **Crash logs:** `GARMIN/APPS/LOGS/CIQ_LOG.YML` in the simulator's temp folder.

## How the code is laid out

| Path | What's in it |
| --- | --- |
| `source/` | Code shared by every watch: the app, the maths (`RacePaceCalc.mc`), the on-watch settings menus and the pace alert. |
| `source-full/RacePaceView.mc` | The full screen: rows that resize to fit, the race progress ring, the heart rate zone arc, and heart rate at the bottom centre. |
| `source-lite/RacePaceView.mc` | A simpler screen for watches that give data fields only 32 KB of memory. |
| `resources/` | Settings (`properties.xml`, `settings/settings.xml`), text (`strings/strings.xml`), the icon and the screenshots used by the README. |
| `docs/` | The website, published with GitHub Pages. |

`monkey.jungle` picks the screen for each watch. Most use `source;source-full`. The Forerunner 55 and 245, vívoactive 4 / 4S, Venu, Venu Sq, fēnix 6 / 6S and Enduro use `source;source-lite`.

## The 32 KB watches

These watches give a data field 32 KB of memory, and RacePace uses nearly all of it. The fēnix 6 is the tightest, with about 100–200 bytes to spare when 6 values are shown. Anything new has to be measured there before it ships.

To keep them working:

- **Annotations.** Code in `source/` tagged `(:fullOnly)` is left out of the lite builds, and code tagged `(:liteOnly)` is a smaller stand-in used only there. `monkey.jungle` sets this up with `excludeAnnotations`.
- **Size optimisation.** `project.optimization = 3z` saves about 350 bytes. The jungle only allows it project-wide.
- **Trade-offs on the lite watches.** A custom race distance set on the watch is a whole number of km or miles, the Layout menu is phone-only, and there's no heart rate zone arc or bottom-centre heart rate.

**Measuring memory:** print `System.getSystemStats().usedMemory` and `freeMemory` from the view, then run the busiest layout on the fēnix 6 in the simulator. To check headroom, add a throwaway `ByteArray` of a few hundred bytes and make sure it still runs. An out-of-memory crash can show up as an unrelated error, such as "Failed invoking symbol".

## Settings and layouts

- **Placements.** Properties `p0` to `p12` hold where each value goes: `0` hidden, `1` top row, `2` bottom row. Their order is the `ITEM_*` constants in `RacePaceCalc.mc`.
- **Layouts.** The `layout` property is `0` Race, `1` Training, `2` Power, `3` Custom. Each preset is stored in `LAYOUT_CODES` as one base-3 number whose digits are the placements, which costs far less memory than arrays. Race's code is the same as the original default placements.
- **Protecting custom layouts.** `syncLayout()` keeps the last placements and layout in `Application.Storage` (keys `pl` and `ly`). When placements change while the layout stays the same, someone edited a field on their phone, so it switches to Custom. When someone who had already customised their placements gets the update for the first time, it starts on Custom so their screen doesn't change. Choosing a preset never overwrites `p0`–`p12`.
- **Where it runs.** `syncLayout()` is called from the views' `refreshLayout()`, not `onStart()`. Reading properties in `onStart()` failed on the 32 KB watches.
- **Adding a value.** Add an `ITEM_*` constant and label, a `pN` property, setting and string, handle it in both views, update `ITEM_COUNT`, and check `LAYOUT_CODES` still decodes correctly. Then measure the fēnix 6.

## The website and screenshots

The site is plain HTML and CSS in `docs/`, served by GitHub Pages from the `main` branch's `/docs` folder at <https://mrvautin.github.io/racepace/>. Pushing to `main` updates it. Preview it by opening `docs/index.html` in a browser.

Screenshots are taken in the simulator on the **Forerunner 955** against an **#EBEBEB** background. The originals are in `resources/images/` (used by the README). The site only serves files inside `docs/`, so copy any new or changed image into `docs/images/` too.

The hero banner (`resources/images/hero.png`, also used on the site and the store) is built from `resources/hero/hero.html`, using the Race screenshot cut out of its grey background as `resources/hero/watch-race.png`. After a new Race screenshot (at least 650 px wide, so the banner doesn't stretch it), make that cut-out again: turn the #EBEBEB background transparent, and unmix the grey out of the pixels along the watch's edge rather than keeping them as they are, or they show as a pale outline on the dark banner. Then check the callout positions in `hero.html` and render it at 1440 × 720:

```sh
cd resources/hero
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --hide-scrollbars \
  --allow-file-access-from-files --force-device-scale-factor=1 --window-size=1440,720 \
  --screenshot=../images/hero.png "file://$PWD/hero.html"
```

Copy the result to `docs/images/hero.png`. The store cover (500 × 500) is rendered the same way from `cover.html`. Connect IQ Store images must be under 150 KB, so the store copy needs reducing to 256 colours first.
