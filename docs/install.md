# Installing on the phone

How to install a LineageOS build of this repository on a Xiaomi Mi 9T Pro / Redmi K20 Pro (`raphael`): one from the [releases](https://github.com/Br0nie5/lineage-raphael-build-configs/releases), or one you built yourself.

raphael is not an official LineageOS device, so the LineageOS wiki has no page for it. These steps follow the official guide of the [POCO X3 Pro (`vayu`)](https://wiki.lineageos.org/devices/vayu/install/), the closest official device: the same Snapdragon 855 family (sm8150), the same Xiaomi bootloader unlock, the same recovery partition. Where a step is the same, this guide links to it rather than copying it.

> [!WARNING]
> Installing erases everything on the phone. These are unofficial builds: install them at your own risk. Never install a build made with `IS_DEBUG_MODE=true` that you did not make yourself: it trusts someone else's adb key.

> [!NOTE]
> These steps were tested on a phone that already ran LineageOS. A first install from stock MIUI follows the official Xiaomi procedure, but has not been tested yet: if you do it, tell us how it went in an [issue](https://github.com/Br0nie5/lineage-raphael-build-configs/issues/new/choose).

## What you need

- A computer with `adb` and `fastboot`: see [Using ADB and fastboot](https://wiki.lineageos.org/adb_fastboot_guide.html) on the LineageOS wiki.
- From the release you install, among those of [LineageOS 23.2](https://github.com/Br0nie5/lineage-raphael-build-configs/releases?q=%22lineage-23.2%22&expanded=true) and [LineageOS 22.2](https://github.com/Br0nie5/lineage-raphael-build-configs/releases?q=%22lineage-22.2%22&expanded=true) (or from `<build folder>/lineage-<version>/src/out/target/product/raphael/` for your own build):
  - the LineageOS package, `lineage-<version>-<date>-UNOFFICIAL-raphael.zip` (`…-raphael-microg.zip` for microG), and its checksum, the same name followed by `.sha256sum`;
  - the recovery image, `recovery.img`.

  Each build has two releases: the plain one, and the microG one (its title says "with microG"). Choose now: see [Google apps or microG](#4-google-apps-or-microg).

Check the package you downloaded, from the folder where both files are. It must print `OK`:

```sh
sha256sum -c lineage-<version>-<date>-UNOFFICIAL-raphael.zip.sha256sum
```

Before you start, on the phone's stock system:

- Update it to the latest MIUI 12.5 (Android 11) for its region, raphael's last official update. The proprietary files of these builds come from MIUI V12.5.2.0 (`RFKMIXM`), and the installer doesn't check the firmware: an older one may install, then misbehave. These builds were tested on MIUI 12.5 firmware only.
- Make sure that calls and SMS work: if they don't, they won't work on LineageOS either.

## 1. Unlock the bootloader

Follow [Unlocking the bootloader](https://wiki.lineageos.org/devices/vayu/install/#unlocking-the-bootloader) in the official guide: the Mi account, the Mi Unlock app and its waiting time are the same for every Xiaomi phone. It is needed once per phone, and it erases the phone.

## 2. Install the LineageOS recovery

Only the recovery needs flashing: it carries its own DTBO, and the LineageOS package flashes `dtbo`, `vbmeta` and `vbmeta_system` itself at the end of its install (the recovery shows `Patching firmware images...`).

1. Turn the phone off, then hold <kbd>Volume Down</kbd> + <kbd>Power</kbd> until `FASTBOOT` appears.
2. Connect it to the computer, and check that it is seen:

   ```sh
   fastboot devices
   ```

3. Flash the recovery of the release:

   ```sh
   fastboot flash recovery recovery.img
   ```

4. Boot into the recovery right away, before the stock system can replace it:

   ```sh
   fastboot reboot recovery
   ```

   As soon as you run it, hold <kbd>Volume Up</kbd> + <kbd>Power</kbd> until the `MI` logo appears, so the phone starts the recovery you flashed.

## 3. Install LineageOS

Follow [Installing LineageOS from recovery](https://wiki.lineageos.org/devices/vayu/install/#installing-lineageos-from-recovery) in the official guide, with the package of this release:

1. In the recovery, tap `Factory Reset`, then `Format data / factory reset`.
2. Go back, tap `Apply Update`, then `Apply from ADB`, and send the package from the computer:

   ```sh
   adb -d sideload lineage-<version>-<date>-UNOFFICIAL-raphael.zip
   ```

   The computer may stop at `47%` or report an error at the end: it is normal when the recovery says the installation succeeded.

## 4. Google apps or microG

Choose one, or neither:

- **microG**: install the microG release of the build (built with `WITH_GMS=true`), which already contains microG and F-Droid. Install nothing more. See [How to install microG](https://wiki.lineageos.org/microg/) on the LineageOS wiki for its setup on the phone.
- **Google apps**: with the plain variant only. LineageOS recommends MindTheGapps, for the Android version of the build, arm64:

  | Build | Android | Package |
  | --- | --- | --- |
  | LineageOS 23.2 | 16 | [MindTheGapps 16.0.0 arm64](https://github.com/MindTheGapps/16.0.0-arm64/releases/latest) |
  | LineageOS 22.2 | 15 | [MindTheGapps 15.0.0 arm64](https://github.com/MindTheGapps/15.0.0-arm64/releases/latest) |

  They must be installed **right after LineageOS, before the first boot**: follow [Installing Add-Ons](https://wiki.lineageos.org/devices/vayu/install/#installing-add-ons) in the official guide (in short: reboot to the recovery from its menu, then `Apply Update`, `Apply from ADB` and `adb -d sideload MindTheGapps-<…>.zip`). The recovery may say `Signature verification failed`: the Google apps aren't signed with the keys of the build, so confirm with `Yes`. If the phone boots LineageOS before they are installed, you have to format the data again to install them. See [Google Apps](https://wiki.lineageos.org/gapps/) on the LineageOS wiki.

Never install Google apps on the microG variant.

## 5. First boot

In the recovery, tap the back arrow, then `Reboot system now`. The first boot takes a few minutes.

## Updating

**A new build of the same LineageOS version** (e.g. 23.2 to a later 23.2), signed with the same keys: no data is erased. Follow [Update LineageOS](https://wiki.lineageos.org/devices/vayu/update/) in the official guide: boot into the recovery, `Apply Update`, `Apply from ADB`, then sideload the new package.

**A new LineageOS version** (22.2 to 23.2): follow [Upgrade LineageOS](https://wiki.lineageos.org/devices/vayu/upgrade/) in the official guide: flash the `recovery.img` of the new version first, then sideload the new package, then the Google apps of the new Android version if you use them, right after and before the first boot. The installed MindTheGapps of the old version come back by themselves during the sideload: the new ones must still replace them.

> [!WARNING]
> Upgrading from 22.2 to 23.2 without formatting the data has not been tested: back up first, and format the data if the phone does not boot.

## Switching from Google apps to microG or to the plain variant

MindTheGapps survive a `Format data` and a new sideload: their `addon.d` script makes the recovery back them up and put them back during every sideload. To remove them, format the system first:

1. In the recovery, tap `Factory Reset`, then `Format system partition`, and check that the screen says `System wipe complete`. It can say `System wipe failed` the first time (a timing problem of the recovery with raphael's dynamic partitions): do it again.
2. Tap `Format data / factory reset`.
3. Install the new package as in [3. Install LineageOS](#3-install-lineageos), from `Apply Update`.

Switching between the microG and the plain variant without Google apps needs only steps 2 and 3.

## Changing the signing keys

Every build is signed with a set of keys: the public test keys of AOSP, or the keys of whoever built it with `SIGN_BUILDS=true`. Its snapshot (`….pins`) says which, in its first lines. The recovery of a build warns (`Signature verification failed`) before installing a package signed with other keys, and the apps on the phone carry the signature of their build, so the data of one build doesn't work with a build signed with other keys. Moving to a build signed with other keys (a test-keys build to a signed one, or the reverse, or two people's builds) needs a clean install:

1. Flash the `recovery.img` of the new build, as in [2. Install the LineageOS recovery](#2-install-the-lineageos-recovery), so the recovery holds the keys of the new build.
2. In the new recovery, tap `Factory Reset`, then `Format system partition` (do it again if it says `System wipe failed`), then `Format data / factory reset`.
3. Install the new package as in [3. Install LineageOS](#3-install-lineageos), from `Apply Update`, then the Google apps if you use them.

Every update between builds signed with the same keys then works without erasing anything.

## Something went wrong?

Open a [phone issue](https://github.com/Br0nie5/lineage-raphael-build-configs/issues/new/choose) with the build you installed and what you did. The LineageOS team does not support unofficial builds: don't report them to LineageOS.
