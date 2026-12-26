#!/bin/bash
set -eu
cd "$(dirname "$0")"
sudo install -d -m 755 /usr/share/sddm/themes/sunrise /etc/sddm.conf.d
sudo install -m 644 sunrise/{Main.qml,metadata.desktop,ichika_sunrise.png,VT323-Regular.ttf,OFL.txt} /usr/share/sddm/themes/sunrise/
sudo install -m 644 90-sunrise.conf /etc/sddm.conf.d/90-sunrise.conf
