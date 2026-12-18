 #
#	This file is part of the OrangeFox Recovery Project
# 	Copyright (C) 2020-2024 The OrangeFox Recovery Project
#
#	OrangeFox is free software: you can redistribute it and/or modify
#	it under the terms of the GNU General Public License as published by
#	the Free Software Foundation, either version 3 of the License, or
#	any later version.
#
#	OrangeFox is distributed in the hope that it will be useful,
#	but WITHOUT ANY WARRANTY; without even the implied warranty of
#	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#	GNU General Public License for more details.
#
# 	This software is released under GPL version 3 or any later version.
#	See <http://www.gnu.org/licenses/>.
#
# 	Please maintain this if you use this script or any part of it
#
FDEVICE="rock"
#set -o xtrace

fox_get_target_device() {
local chkdev=$(echo "$BASH_SOURCE" | grep -w $FDEVICE)
   if [ -n "$chkdev" ]; then
      FOX_BUILD_DEVICE="$FDEVICE"
   else
      chkdev=$(set | grep BASH_ARGV | grep -w $FDEVICE)
      [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
   fi
}

if [ -z "$1" -a -z "$FOX_BUILD_DEVICE" ]; then
   fox_get_target_device
fi

if [ "$1" = "$FDEVICE" -o "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
	export LC_ALL="C.UTF-8"
 	export ALLOW_MISSING_DEPENDENCIES=true

 	#OFR build settings & info
    export TARGET_DEVICE_ALT="rock,stone"
    export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/mapper/system"
    export FOX_RECOVERY_VENDOR_PARTITION="/dev/block/mapper/vendor"
    export FOX_RECOVERY_VENDOR_BOOT_PARTITION="/dev/block/by-name/vendor_boot"
    export FOX_VENDOR_BOOT_RECOVERY_FULL_REFLASH=1
    export FOX_VENDOR_BOOT_RECOVERY=1
    export FOX_DELETE_MAGISK_ADDON=1
    export FOX_DELETE_AROMAFM=1
    export FOX_ENABLE_APP_MANAGER=1
    export FOX_SETTINGS_ROOT_DIRECTORY=/persist/OFRP
    export FOX_ALLOW_EARLY_SETTINGS_LOAD=1
    export FOX_RESET_SETTINGS=1

    #OFR binary files
    export FOX_USE_BASH_SHELL=1
    export FOX_USE_NANO_EDITOR=1
    export FOX_USE_TAR_BINARY=1
    export FOX_USE_SED_BINARY=1
    export FOX_USE_XZ_UTILS=1
    export FOX_ASH_IS_BASH=1
    export OF_ENABLE_LPTOOLS=1

    #OTA
	 export FOX_AB_DEVICE=1
    export FOX_VIRTUAL_AB_DEVICE=1
    export OF_SUPPORT_VBMETA_AVB2_PATCHING=1

    #Flashlight
    export OF_FL_PATH1=/sys/class/leds/flashlight
    export OF_FL_PATH2=/sys/class/leds/torch-light0

	# Device tree patches (bootctrl & BoardConfig)
	_DT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
	if [ -f "$_DT_DIR/bootctrl/BootControl.cpp" ] && grep -q 'impl_.SetActiveBootSlot(slot) && implext_.SetBootRegionSlot(slot)' "$_DT_DIR/bootctrl/BootControl.cpp"; then
		python3 -c '
p = "'"$_DT_DIR"'/bootctrl/BootControl.cpp"
s = open(p).read()
old = "    if (impl_.SetActiveBootSlot(slot) && implext_.SetBootRegionSlot(slot)) {\n        cr.success = true;\n        cr.errMsg = \"Success\";\n    }"
new = "    if (impl_.SetActiveBootSlot(slot)) {\n        if (!implext_.SetBootRegionSlot(slot)) {\n            LOG(WARNING) << \"SetBootRegionSlot failed, continuing with misc/para slot switch\";\n        }\n        cr.success = true;\n        cr.errMsg = \"Success\";\n    }"
open(p, "w").write(s.replace(old, new, 1))
'
	fi
	if [ -f "$_DT_DIR/BoardConfig.mk" ] && grep -q -- '--vendor_cmdline $(BOARD_VENDOR_CMDLINE)' "$_DT_DIR/BoardConfig.mk"; then
		sed -i 's|--vendor_cmdline $(BOARD_VENDOR_CMDLINE)|--vendor_cmdline "$(BOARD_VENDOR_CMDLINE)"|' "$_DT_DIR/BoardConfig.mk"
	fi

	# let's see what are our build VARs
	if [ -n "$FOX_BUILD_LOG_FILE" -a -f "$FOX_BUILD_LOG_FILE" ]; then
  	   export | grep "FOX" >> $FOX_BUILD_LOG_FILE
  	   export | grep "OF_" >> $FOX_BUILD_LOG_FILE
   	   export | grep "TARGET_" >> $FOX_BUILD_LOG_FILE
  	   export | grep "TW_" >> $FOX_BUILD_LOG_FILE
 	fi
fi
