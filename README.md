# Ring

Ring is a watch face for round Garmin watches. I made it for my Forerunner 255 Music, because I wanted the time, the date, my steps and my body battery on one screen and nothing else, so that's what it shows. The ring around the edge is the body battery, and it goes from blue to amber to red as you run out.

![Six versions of the watch face with different colours, data and icons](docs/looks.png)

The first one is how it looks when you install it. The others are the same watch face with different settings. The pictures are from Garmin's simulator, and the numbers in them are invented.

## What you can change

Everything is in a menu on the watch, so you don't need the phone app.

| Setting | Choices |
|---|---|
| Background | Black, white, navy, forest, burgundy |
| Accent color | By level, or always blue, green, orange, red, pink, purple or plain |
| Top, and under the time | Date, steps, body battery, heart rate, calories, distance, floors, stress, watch battery, or nothing |
| Ring | Body battery, steps to goal, floors to goal, stress, watch battery |
| Ring style | Clean, a thin line, or dots every 10% |
| Icons | None, outline, solid |
| Date format | Seven, from `Wed 30` to `2026-12-30` |

12 or 24 hours, and km or miles, follow the settings of the watch. If your watch can't count floors, that choice isn't in the list.

On watches with an AMOLED screen there is also an always-on version, with only the time, the top line and a thin ring on black. It moves a little every minute, and no pixel is lit for two minutes in a row, to make burn-in less likely.

## Install

It isn't in Garmin's store, so you copy one file to the watch with a USB cable. There are 70 of these files, one for each kind of watch.

**I only have the Forerunner 255 Music.** On the others I've tried every screen size in Garmin's simulator, but not on a real watch. If something looks wrong on yours, [open an issue](https://github.com/sebcachia/ring-watch-face/issues) and tell me which watch it is.

1. Find the file for your watch in [this list](docs/WATCHES.md), download it from the [latest release](https://github.com/sebcachia/ring-watch-face/releases/latest) and rename it to `Ring.prg`.
2. Connect the watch to your computer.
   - **Mac:** Finder doesn't show these watches. Install [OpenMTP](https://openmtp.ganeshrvel.com/), quit Garmin Express if it's running, and open OpenMTP.
   - **Windows:** the watch should appear in File Explorer. I've only tried this on a Mac.
3. On the watch, open the folder `GARMIN`, then `APPS`, and copy `Ring.prg` into it.
4. Unplug the watch and give it a moment.
5. Choose Ring as your watch face on the watch. On a Forerunner 255, hold **UP**, choose **Watch Face**, go to **Ring** and apply it. Its settings are in the same place.

To update, copy the new file over the old one, with the same name. Your settings stay. To remove it, delete `Ring.prg` from the same folder.

## Good to know

- If the watch has no reading yet, you see `--` instead of a number.
- Body battery and stress come from the history the watch keeps, so they can be a few minutes behind Garmin's own screens.
- The watch face asks for one permission, sensor history, because that is where body battery and stress are. It has no permission to go online, so your data stays on the watch.

## Build it yourself

You need a Mac, Java and Garmin's [Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/). In the SDK Manager, download an SDK and the device files for your watch. Devices are grouped by API level, and there is no search. Then:

```bash
./build.sh
```

This makes `bin/Ring-fr255m.prg`, for the Forerunner 255 Music. For another watch add its id from [manifest.xml](manifest.xml), such as `./build.sh fr265`, or `all` for every one. The first time it also makes a key to sign it with, which stays on your computer.

The drawing is in [RingView.mc](source/RingView.mc), and the settings are in [Settings.mc](source/Settings.mc). Fonts and icons for all nine screen sizes come from [make_fonts.py](tools/make_fonts.py), which needs Python and Pillow.

## Licence

The code is under the [Apache License 2.0](LICENSE). The font is [Nunito](https://github.com/googlefonts/nunito) (SIL Open Font License) and the icons are from [Phosphor](https://phosphoricons.com) (MIT). See [NOTICE](NOTICE).

Garmin, Forerunner and Body Battery are trademarks of Garmin. This is a personal project and has nothing to do with them.
