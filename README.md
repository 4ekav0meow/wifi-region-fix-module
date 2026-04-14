# WiFi Region Fix

Version `1.0`  
Author `4ekav0meow`

Experimental KernelSU/Magisk-style module for Wi-Fi region issues on Oplus/ColorOS-based firmware, created around Redmi Pad SE (`xun`).

## What It Is

This module targets a specific class of issue where:

- Wi-Fi country code stays on `CN`
- 5 GHz support is only partial
- DFS channels such as `144` are missing
- normal prop edits are not enough to move the Wi-Fi stack away from `CN`

In the tested environment, applying this patch moved Wi-Fi country handling to `PA` and expanded the allowed 5 GHz channel set to include DFS channels including `144`.

## Tested On

- Device: `Redmi Pad SE`
- Codename: `xun`
- Firmware base: `Oplus/ColorOS-based port`
- Root environment: `KernelSU`

## Compatibility Summary

Best fit:

- Redmi/Xiaomi devices on Oplus/ColorOS-based ports
- similar rooted devices using the same Wi-Fi framework behavior

May work:

- other Oplus/ColorOS-based ports
- similar Qualcomm-based devices with matching Wi-Fi stack assumptions

Not considered universal:

- AOSP-based ROMs
- LineageOS-based ROMs
- Pixel-style ROMs
- Samsung firmware
- non-Oplus vendor stacks

## Important Warning

This is not a clean universal Wi-Fi fix.

The module is device- and firmware-specific. It modifies boot-time behavior, rewrites Wi-Fi config values, and may affect more than just Wi-Fi on unsupported systems.

Use at your own risk.

## What The Module Does

- sets region-related props to `PA`
- sets locale-related props to `es-PA`
- rewrites Wi-Fi country values in `WifiConfigStore.xml`
- restarts Wi-Fi after boot
- tries `cmd wifi force-country-code enabled PA`
- tries to disable obviously China-labeled overlays by simple name matching
- writes diagnostics into the module log directory

## Files

- [module.prop](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/module.prop)
- [post-fs-data.sh](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/post-fs-data.sh)
- [service.sh](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/service.sh)
- [README_GITHUB.md](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/README_GITHUB.md)
- [CHANGELOG.md](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/CHANGELOG.md)
- [LICENSE](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/LICENSE)

## Release Artifact

Current packaged module:

- [wifi-region-fix-module-v1.2.zip](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/wifi-region-fix-module-v1.2.zip)

## Before You Use It

- make sure you understand how to disable KernelSU/Magisk modules from recovery
- do not assume it is safe on unrelated devices
- do not assume it will fix vendor or firmware-level regulatory restrictions

## Notes

If you want the full compatibility explanation, device-specific caveats, and risk details, read [README_GITHUB.md](C:/Users/feklistov/Documents/Playground/wifi-region-fix-module/README_GITHUB.md).
