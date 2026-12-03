# LineageOS build configs for Xiaomi raphael

The device configs of the Xiaomi Mi 9T Pro / Redmi K20 Pro (`raphael`) for [lineage-docker-builder](https://github.com/Br0nie5/lineage-docker-builder), a Docker image that builds unofficial LineageOS. They hold what raphael needs: its codename, the LineageOS versions it supports, its vendor blobs, the patches that make it build and work, and the commits tested on the phone.

Supported versions: LineageOS 22.2 (Android 15) and 23.2 (Android 16).

**Just want to install LineageOS on your phone?** Download a tested build from the releases of [LineageOS 23.2](https://github.com/Br0nie5/lineage-raphael-build-configs/releases?q=%22lineage-23.2%22&expanded=true) (Android 16) or [LineageOS 22.2](https://github.com/Br0nie5/lineage-raphael-build-configs/releases?q=%22lineage-22.2%22&expanded=true) (Android 15), and follow the [installation guide](docs/install.md). You don't need to build anything.

## Building

You need what the builder needs: an x86_64 Linux host with Docker, and a build folder with room for a complete build (350 GB), owned by your user: a folder of your main disk, or better, a dedicated drive. See its [requirements](https://github.com/Br0nie5/lineage-docker-builder#requirements).

Copy [examples/compose.yaml](examples/compose.yaml) and [examples/.env.example](examples/.env.example) into a folder of yours, rename the second to `.env`, and set `BUILD_DIR` in it: the rest is optional. Then, from that folder:

```sh
docker compose up -d       # start the build in the background
docker compose logs -f     # follow it: Ctrl-C stops only the log view
docker compose stop        # stop it: the next 'up -d' resumes it
```

The example `.env` points the builder to this repository (`DEVICE_CONFIGS_URL`), which the container fetches on every start. Set `DEVICE_CONFIGS_REF` to a commit, or to the tag of a release (`lineage-<version>-<date>`), to build with the same patches and pins every time. Without it, the build follows the `main` branch.

When the build has finished, the zip is in `<build folder>/lineage-<version>/src/out/target/product/raphael/`, with `recovery.img`. The builder's [README](https://github.com/Br0nie5/lineage-docker-builder#readme) explains the rest: the settings, what is in the build folder, debug mode, and a shell in the build environment.

**Builder version**: these device configs are tested with the builder version of [examples/compose.yaml](examples/compose.yaml). Use that one, not `latest`.

### Trying changes

To try changes to these device configs before you commit them, mount your clone in place of the URL: in `.env`, comment out `DEVICE_CONFIGS_URL` and set `DEVICE_CONFIGS_PATH` to your clone, then uncomment its volume in `compose.yaml`. The snapshot of each build records the commit of your clone, and whether it had uncommitted changes.

To add your own patches or pins without forking, mount a `/custom` folder: see the builder's [Your own changes](https://github.com/Br0nie5/lineage-docker-builder#your-own-changes), and [examples/custom/](examples/custom/) for raphael.

### Signing

Your builds are signed with the public test keys unless you set `SIGN_BUILDS=true`: see the builder's [Signing](https://github.com/Br0nie5/lineage-docker-builder#signing), and the commented lines of the examples. A phone moving between builds signed with different keys needs its data formatted: see [Changing the signing keys](docs/install.md#changing-the-signing-keys).

On raphael, signing protects the updates the recovery installs, and the signatures of the system's apps, not the boot: its `vbmeta` stays on the AVB test key with verification disabled (`--flags 3` in the common device tree), and its bootloader can't be relocked with custom keys.

## Installing on the phone

Follow the [installation guide](docs/install.md): unlocking the bootloader, the recovery, installing LineageOS, updating. It links to the official LineageOS guides wherever they apply to raphael.

For Google apps, install the MindTheGapps package of the build's Android version, right after LineageOS, before the first boot. Never install them on a build made with `WITH_GMS=true`, which already has microG.

| Build | Android | Google apps |
| --- | --- | --- |
| LineageOS 23.2 | 16 | [MindTheGapps 16.0.0 arm64](https://github.com/MindTheGapps/16.0.0-arm64/releases/latest) |
| LineageOS 22.2 | 15 | [MindTheGapps 15.0.0 arm64](https://github.com/MindTheGapps/15.0.0-arm64/releases/latest) |

These are the packages the [LineageOS wiki](https://wiki.lineageos.org/gapps/) recommends for each version.

## What these device configs hold

| Path | Content |
| --- | --- |
| [confs/defaults.conf](confs/defaults.conf) | `DEVICE=raphael`, the version built by default (`23.2`), and the room a raphael build needs |
| [confs/versions/](confs/versions/) | One file per supported version, without settings of their own |
| [manifests/](manifests/) | The vendor blobs of raphael and of sm8150 from [TheMuppets](https://github.com/TheMuppets), which roomservice doesn't fetch for an unofficial device |
| [patches/](patches/) | The patches below |
| [pins/](pins/) | The pinned commits below |

## The patches

raphael is not an official LineageOS device: its device tree, its kernel and its proprietary vendor blobs ([TheMuppets](https://github.com/TheMuppets)) are updated separately, and don't always fit together. These fixes are applied on top of them. Each patch also explains its reason in a comment.

**LineageOS 23.2 (Android 16)**

| Patch | Why | Until |
| --- | --- | --- |
| `vendor/xiaomi/raphael/0001-drop-nfc-configs-now-in-device-tree` | Build error only. Since 30 November 2026, the device tree installs the NFC configuration files itself (`libnfc-nci.conf`, `libnfc-nxp.conf`, `libnfc-nxp_RF.conf`). The vendor blobs, which haven't been regenerated since, still copy the same three files, so the build stops with `overriding commands for target …/vendor/etc/libnfc-nci.conf`. The patch removes the vendor blobs' copies. | TheMuppets regenerate the raphael vendor blobs, and the pin of `vendor/xiaomi/raphael` moves to that commit. The patch will then stop applying, and the build will say so. |
| `device/xiaomi/raphael/0001-DEBUG-trust-adb-key` | Debug mode only: makes the device tree trust the `adb_keys` the builder copies next to its `device.mk` (`PRODUCT_ADB_KEYS`). See the builder's [Debug mode](https://github.com/Br0nie5/lineage-docker-builder#debug-mode). | |

**LineageOS 22.2 (Android 15)**

Without the two kernel patches, the phone has no sound card at all. The 22.2 kernel hasn't changed since July 2025, so they're still needed. On 23.2, the kernel's audio code was reworked upstream on 1 December 2026, which fixed both problems: the patches don't exist for 23.2, and sound works there.

| Patch | Why |
| --- | --- |
| `kernel/xiaomi/sm8150/0001-raphael-disable-tas256x` | The kernel configuration enabled the driver of a TAS256x amplifier, which raphael doesn't have: its amplifier is an NXP TFA98xx (TFA9874). The sound card waited forever for that amplifier and never registered. |
| `kernel/xiaomi/sm8150/0002-sm8150-audio-avoid-duplicate-quat-hostless-links` | The sm8150 audio driver added two "Quaternary MI2S hostless" audio links twice on raphael (and on every Xiaomi sm8150 device except vayu and nabu). The sound card then failed with `-EEXIST`. The patch adds them only once. |
| `device/xiaomi/raphael/0001-DEBUG-trust-adb-key` | Debug mode only, as on 23.2. |

## The pinned commits

Each version's `.pins` file in [pins/](pins/) freezes the six raphael projects (device trees, kernel, `hardware/xiaomi`, vendor blobs) at a combination tested on the phone. No later commit is known to break anything: when the files were written, every pinned commit was the tip of its branch.

- **22.2:** the commits of the working builds of 28 November 2026, with sound and a microG variant.
- **23.2:** the commits of the build of 1 December 2026, tested on the phone: it boots, and sound works.

The pins are there because these projects move independently. Between 29 November and 1 December 2026, the device tree and the kernel changed upstream while the vendor blobs stayed old. That broke the build (the NFC collision above), and made five local kernel patches obsolete at once. With pins, a future build stays on a tested combination.

When a pinned project falls behind its branch, the build says so, and repeats it at the end of the log. That's the signal to test newer commits and update the pins. Pinning `vendor/xiaomi/raphael` to its current commit also keeps the NFC patch necessary for as long as that pin stays.

## Releases

Each tested build is published in the [releases](https://github.com/Br0nie5/lineage-raphael-build-configs/releases) ([23.2](https://github.com/Br0nie5/lineage-raphael-build-configs/releases?q=%22lineage-23.2%22&expanded=true), [22.2](https://github.com/Br0nie5/lineage-raphael-build-configs/releases?q=%22lineage-22.2%22&expanded=true)), with its zip, its checksum, its recovery and its snapshot, signed with the maintainer's keys: its release notes give the SHA-256 fingerprint of the certificate, to check the zip against. Its tag (`lineage-23.2-20261201`) is on the commit of these device configs that built it, so `DEVICE_CONFIGS_REF=<tag>` builds it again. The [release process](docs/releasing.md) has the details.

## Contributing

Bug reports, fixes for raphael and pull requests are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). A problem of the builder itself, whatever the device, belongs to [lineage-docker-builder](https://github.com/Br0nie5/lineage-docker-builder/issues/new/choose).

## Licenses

- The configuration, the scripts and the documentation of this repository are under the [MIT license](LICENSE).
- Each patch in [patches/](patches/) is under the license of the project it modifies: GPL-2.0 for the kernel (`kernel/…`), Apache-2.0 for the device trees (`device/…`). The patches of the vendor blobs (`vendor/…`) change makefiles generated by LineageOS's extraction tools.
- A build for raphael contains the LineageOS sources (mostly Apache-2.0), the Linux kernel (GPL-2.0), the device's proprietary files from [TheMuppets](https://github.com/TheMuppets), which belong to Xiaomi and Qualcomm, and with `WITH_GMS=true`, microG (Apache-2.0) and F-Droid (GPL-3.0). Its release notes link the source of each, at the commits of the build.

## Disclaimer

These are unofficial builds, not affiliated with or endorsed by LineageOS, Xiaomi or Google. Flashing one is at your own risk.
