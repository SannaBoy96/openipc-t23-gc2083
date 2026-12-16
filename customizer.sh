#!/bin/sh
#
# Fuwei/Houwei T23ZN, Ingenic T23 + GalaxyCore GC2083, 8 MB NOR.
# Only values observed in the stock dump or shared by OpenIPC's T23 profiles
# are set here. IR-cut, LED, speaker and Wi-Fi pins are deliberately absent:
# they have not been identified on this board.

# The stock dump already names the sensor; set it explicitly so a clean
# install and a future firstboot both load sensor_gc2083_t23.
fw_setenv sensor gc2083

# Shared T23 lite values from OpenIPC/builder's existing T23 profiles.
fw_setenv osmem 45M@0x0
fw_setenv rmem 19M@0x2D00000

# Enable a usable out-of-the-box stream. The owner still claims the camera
# and accepts the Majestic EULA at first login/in the browser.
cli -s .video0.codec h264
cli -s .osd.enabled true

# Point sysupgrade at the matching published image if/when this profile lands
# in OpenIPC/builder releases. Leave commented until a release exists.
#fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/t23_lite_fuwei-t23zn-gc2083-nor.tgz'

# Apply the env above once, then boot into it.
(sleep 3 ; reboot -f) &

exit 0
