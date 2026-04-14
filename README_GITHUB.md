# WiFi Region Fix

Version: `1.0`  
Author: `4ekav0meow`

Experimental Wi-Fi country code patch for rooted Android devices where the Wi-Fi stack remains stuck on a restrictive country code and does not expose the full 5 GHz channel set.

This patch was created around a real-world Redmi Pad SE (`xun`) case where:

- `cmd wifi get-country-code` stayed on `CN`
- `dumpsys wifi` reported `mDriverCountryCode: CN`
- 5 GHz support was partial
- channel `144` was missing from the allowed 5 GHz set

After applying the patch in the tested environments, Wi-Fi country code switched to `PA` and the 5 GHz channel list expanded to include DFS channels including `144`.

## Purpose

This module is meant to help in cases where:

- hardware supports 5 GHz
- 5 GHz works only partially
- the issue appears to be caused by regional Wi-Fi restrictions in the firmware stack
- changing normal Android props or `WifiConfigStore.xml` alone is not enough

The module tries to force a different regulatory region early and after boot, then nudges the Wi-Fi framework into using the requested country code.

## What The Module Does

The module currently does all of the following:

- sets region-related props to `PA`
- sets locale-related props to `es-PA`
- rewrites Wi-Fi country entries in `WifiConfigStore.xml`
- restarts Wi-Fi after boot
- tries `cmd wifi force-country-code enabled PA`
- tries to disable clearly China-labeled overlays when they match simple name patterns
- writes diagnostic logs into the module directory

## Tested Environment

Confirmed on:

- device: `Redmi Pad SE`
- codename: `xun`
- firmware type: `Oplus/ColorOS-based port`
- root environment: `KernelSU`
- also confirmed by the author on at least one `LineageOS-based` system

## Compatibility

### Expected To Work Best On

- rooted Android systems where `cmd wifi force-country-code` is available
- devices with the same or very similar Wi-Fi framework behavior
- systems where `cmd wifi force-country-code` is available
- systems where `resetprop` is available at `/data/adb/ksu/bin/resetprop`

### May Work On

- other devices running Oplus/ColorOS ports
- LineageOS-based systems
- similar Qualcomm-based devices with comparable vendor Wi-Fi behavior
- some rooted Android systems where the same property names and Wi-Fi config paths exist

### Not Expected To Work Reliably On

- generic AOSP ROMs
- Pixel-style ROMs
- Samsung firmware
- non-Oplus vendor stacks
- devices without `KernelSU` or compatible `resetprop`
- systems where the Wi-Fi restriction is hardcoded in vendor HAL, firmware, or regulatory database

## Why This Patch Is Device-Specific

This is not a universal Android Wi-Fi patch.

It depends on several implementation details that vary a lot between vendors and ROMs:

- `Oplus` region properties such as:
  - `persist.sys.oplus.region`
  - `ro.oplus.pipeline.region`
  - `ro.vendor.oplus.regionmark`
- a specific Wi-Fi config store path:
  - `/data/misc/apexdata/com.android.wifi/WifiConfigStore.xml`
- Android shell support for:
  - `cmd wifi force-country-code`
- a `KernelSU`-style `resetprop` binary path:
  - `/data/adb/ksu/bin/resetprop`

Some systems may still work even without the `Oplus` property set, but if the required assumptions do not hold on another device, this module may do nothing or may behave incorrectly.

## Risks

This module is experimental.

Possible risks include:

- Wi-Fi instability
- no effect at all
- USB/MTP or other system behavior changing unexpectedly due to broad regional property changes
- side effects from overlay disable attempts
- country code mismatch between framework and driver
- boot-time behavior changing after updates

This module should not be treated as a clean vendor-level fix.

## Reversibility

The module itself can be disabled or removed.

However, some of its effects may persist until manually reverted:

- changed persistent props
- rewritten `WifiConfigStore.xml`
- overlay state changes
- cached Wi-Fi region state

If you use it, assume rollback may require manual cleanup.

## Current Technical Behavior

The module contains:

- `post-fs-data.sh`
- `service.sh`
- `module.prop`

Current behavior:

1. Apply region props early during boot.
2. Wait for boot completion.
3. Rewrite Wi-Fi config store country values.
4. Re-apply region props.
5. Attempt to disable obviously China-labeled overlays.
6. Restart Wi-Fi.
7. Force Wi-Fi country code to `PA`.
8. Save diagnostics.

## Important Notes

- If the framework country code changes but the driver country code does not, the real source is likely deeper in vendor/HAL/firmware.
- If `PA` is applied but channel `144` is still missing, the limitation is probably below framework level.
- If another ROM already handles regulatory domain correctly, this module is unnecessary.

## Recommended Use

Use this only if all of the following are true:

- your device is rooted
- your device has a similar Oplus/ColorOS Wi-Fi stack problem
- 5 GHz is partially available but not fully unlocked
- you understand that this is an experiment, not a vendor-clean fix

## Not Recommended Use

Do not use this module if:

- you want a universal Wi-Fi unlock patch
- you are on a non-Oplus ROM
- you need a guaranteed safe daily-driver solution
- you are not comfortable restoring your device manually

## Suggested GitHub Disclaimer

You may want to keep this exact warning in the repository page:

> Experimental module. Confirmed on Redmi Pad SE (`xun`) with an Oplus/ColorOS-based port and on at least one LineageOS-based system. Not a universal Android Wi-Fi fix. Use at your own risk.

## Credits

- Author: `4ekav0meow`
- Built around real debugging on Redmi Pad SE (`xun`)
- Intended for research, testing, and recovery of missing 5 GHz channels on affected rooted Android systems

## License

Choose whatever fits your release model.

If you do not already have a preference, `MIT` is usually the simplest option for a small experimental module.
