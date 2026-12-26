# Sunrise

A minimalist Qt 6 SDDM theme for the Ichika sunrise wallpaper. A translucent navy panel sits on the left, with a pixel-art 24-hour clock, subtle scanlines, session selector and compact power controls.

![Sunrise login screen](preview.png)

## Preview

Install SDDM with its Qt 6 greeter, Qt Quick Controls and JetBrainsMono Nerd Font. Install the font system-wide so the greeter can display the power icons.

From the repository root, run

```sh
sddm-greeter-qt6 --test-mode --theme "$PWD/sunrise"
```

Close the window or press Ctrl+C in the terminal to exit. Test mode requires no installation of the theme and leaves your desktop session running.

## Install or update

Back up any custom changes in the destinations below before running

```sh
./install.sh
```

The script uses sudo to copy the theme into `/usr/share/sddm/themes/sunrise/` and select it in `/etc/sddm.conf.d/90-sunrise.conf`. It overwrites matching files. Reboot when convenient to see the theme. If another theme appears, check for a conflicting `Current` setting in `/etc/sddm.conf`.

To stop selecting Sunrise, move its configuration out of the drop-in directory and restore any previous configuration you backed up.

```sh
sudo mv -i /etc/sddm.conf.d/90-sunrise.conf /etc/sddm.conf.d/90-sunrise.conf.disabled
```

## Customize

Edit `sunrise/Main.qml` to adjust the panel and wallpaper overlay. The first two digits in each `#AARRGGBB` color set opacity. Replace `sunrise/ichika_sunrise.png` with another PNG of the same name to change the wallpaper.

To regenerate the screenshot with sample data, run `qml Preview.qml` from the repository root with the Qt 6 QML runtime.

The wallpaper and screenshot contain third-party artwork. Check redistribution rights before publishing them.

## Typography

Sunrise loads [VT323](https://github.com/google/fonts/tree/main/ofl/vt323) directly from the theme directory. The bundled font is distributed under the [SIL Open Font License](sunrise/OFL.txt). JetBrainsMono Nerd Font supplies the power icons.
