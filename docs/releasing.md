# Releasing

For the maintainer. The repository publishes the LineageOS builds for raphael on its [GitHub Releases](https://github.com/Br0nie5/lineage-raphael-build-configs/releases): `lineage-<version>-<date>` (`lineage-23.2-20261201`), and `…-microg` for the microG variant, one release per variant, with its files attached, when a build is tested on the phone.

A release names the builder version that built it, and its tag is on the commit of these device configs it was built with, so anyone can make the same build again (`DEVICE_CONFIGS_REF=<tag>`). The repository has no other tags, so the latest release is always the latest build.

The builder image is released by [lineage-docker-builder](https://github.com/Br0nie5/lineage-docker-builder). When these device configs need a newer builder, update the image of [examples/compose.yaml](../examples/compose.yaml) to that version.

## Releasing a build

Each build is published as **two releases**, one per variant, each with its own `recovery.img`: the plain variant (`WITH_GMS=false`), for users without Google apps or with MindTheGapps, and the microG variant (`WITH_GMS=true`).

1. **Build with a released builder image**, not `latest`: the one of [examples/compose.yaml](../examples/compose.yaml), `ghcr.io/br0nie5/lineage-docker-builder:1.2.3`. Build from a pushed commit of these device configs, `DEVICE_CONFIGS_REF=<commit>`, not from a mounted clone: the release tag goes on that commit. Build both variants, always with `IS_DEBUG_MODE=false` and `SIGN_BUILDS=true`, with your key folder mounted on `/signing_keys` (see Signing in the README): the build stops if the package is not signed with your keys. Never publish an unsigned build: anyone could make an update its recovery installs without a warning.
2. **Test each variant on the phone**: it boots, calls, SMS, mobile data, Wi-Fi, Bluetooth, sound, camera, fingerprint. Note what you didn't test.

   **Before the first signed release, and after any change of keys**, also prove that the recovery holds your key, since the build only checks the zip's certificate. You need no extra build: any zip signed with the test keys does, such as an earlier unsigned build.
   1. Flash the `recovery.img` of the signed build.
   2. Sideload the test-keys zip: the recovery must stop on `Signature verification failed` and ask whether to install it anyway. Answer `No`.
   3. Then install the signed zip as in [Changing the signing keys](install.md#changing-the-signing-keys): it must install without that warning, and boot, and `adb shell getprop ro.build.tags` must print `release-keys`.
3. **Take the release folder of each variant.** A successful build prepares it in `<build folder>/lineage-<version>/releases/<release name>-<HHMM>/`, e.g. `lineage-23.2-20261201-UNOFFICIAL-raphael-microg-2139/`. It holds every file to attach, already named for its variant:
   - `lineage-<version>-<date>-UNOFFICIAL-raphael.zip` (`…-raphael-microg.zip` for microG), the package to install. The build stamps it with the date its build started, so the two variants can have different dates;
   - its `.zip.sha256sum`, written for that name, so `sha256sum -c` works for the users;
   - `recovery.img`, the recovery to install it with;
   - the snapshot of the build, `….pins`. Its first lines say which device configs it used: check that it is the commit you meant.

   The time is in the folder's name only, so every build of a day keeps its own folder, and the next build doesn't overwrite it. The files are copies: delete the folders you no longer need. A debug build gets no folder.
4. **Check the checksum** from the folder, the way a user will. It must print `OK`:

   ```sh
   sha256sum -c lineage-<version>-<date>-UNOFFICIAL-raphael*.zip.sha256sum
   ```

5. **Create the two releases** on GitHub (`Releases` > `Draft a new release`), each with the files of its variant:

   | | Plain | microG |
   | --- | --- | --- |
   | Tag | `lineage-<version>-<date of its zip>` (`lineage-22.2-20261127`) | `lineage-<version>-<date of its zip>-microg` (`lineage-22.2-20261128-microg`) |
   | Title | `LineageOS <version> for raphael (<YYYY-MM-DD of its zip>)` | `LineageOS <version> for raphael with microG (<YYYY-MM-DD of its zip>)` |
   | Description | the plain template below | the microG template below |
   | `Set as the latest release` | checked | unchecked |

   Create each tag on publish, on the commit of these device configs you built with (the one in the snapshot). Only one release can be the latest: keep it on the plain one, which the microG one links to. When you publish a build of an older LineageOS version after a newer one, uncheck it on both.

## Templates of the build releases

Copy the template of the variant into the description, fill in the `<…>`, and delete the lines that don't apply. The two differ only in their first paragraphs and in `Files`.

### Plain

```markdown
Unofficial LineageOS <23.2> (Android <16>) for the Xiaomi Mi 9T Pro / Redmi K20 Pro (`raphael`), built on <2026-12-01>.

Without Google apps. To add them, install [MindTheGapps <16.0.0> arm64](https://github.com/MindTheGapps/<16.0.0>-arm64/releases/latest) right after LineageOS, before the first boot. For microG instead, take the [microG variant of this build](https://github.com/Br0nie5/lineage-raphael-build-configs/releases/tag/lineage-<23.2>-<date of the microG zip>-microg).

**Install:** follow the [installation guide](https://github.com/Br0nie5/lineage-raphael-build-configs/blob/main/docs/install.md). Coming from <22.2>: see [Updating](https://github.com/Br0nie5/lineage-raphael-build-configs/blob/main/docs/install.md#updating). Coming from a build signed with other keys (any build before the first signed release, or your own): see [Changing the signing keys](https://github.com/Br0nie5/lineage-raphael-build-configs/blob/main/docs/install.md#changing-the-signing-keys).

## Files

| File | What |
| --- | --- |
| `lineage-<23.2>-<20261201>-UNOFFICIAL-raphael.zip` | LineageOS, to install from the recovery |
| `lineage-<23.2>-<20261201>-UNOFFICIAL-raphael.zip.sha256sum` | The checksum of the zip |
| `recovery.img` | The LineageOS recovery of this build |
| `lineage-<23.2>-<20261201>-UNOFFICIAL-raphael.pins` | The exact commit of every project of the source tree |

## What's new

- <What changed for the user since the previous build: a newer LineageOS security patch, a fixed bug, a new feature of the device tree.>

## Tested

- Works: <boot, calls, SMS, mobile data, Wi-Fi, Bluetooth, sound, camera, fingerprint, NFC>.
- Not tested: <Miracast>.

## Known issues

- <An issue, with a link to its GitHub issue.>

## How it was built

- Builder image: [`ghcr.io/br0nie5/lineage-docker-builder:<1.2.3>`](https://github.com/Br0nie5/lineage-docker-builder/blob/<1.2.3>/CHANGELOG.md).
- Device configs: this repository at the tag of this release, with its [pins](https://github.com/Br0nie5/lineage-raphael-build-configs/blob/lineage-<23.2>-<20261201>/pins/lineage-<23.2>.pins) and [patches](https://github.com/Br0nie5/lineage-raphael-build-configs/tree/lineage-<23.2>-<20261201>/patches/lineage-<23.2>).
- Settings: `LINEAGE_VERSION=<23.2>`, `WITH_GMS=false`, `IS_DEBUG_MODE=false`, `SIGN_BUILDS=true`.
- Signed with the keys of certificate SHA-256 `<fingerprint, from the snapshot>`. To check a download: `unzip -p <zip> META-INF/com/android/otacert | openssl x509 -noout -fingerprint -sha256`.

## Source code

- LineageOS: the [LineageOS sources](https://github.com/LineageOS), at the commits listed in the attached `.pins` snapshot. Most of them are under the Apache-2.0 license.
- Linux kernel (GPL-2.0): [android_kernel_xiaomi_sm8150 at `<kernel commit>`](https://github.com/LineageOS/android_kernel_xiaomi_sm8150/tree/<kernel commit>), with the [kernel patches of this repository](https://github.com/Br0nie5/lineage-raphael-build-configs/tree/lineage-<23.2>-<20261201>/patches/lineage-<23.2>/kernel/xiaomi/sm8150).
- The proprietary files of the device come from [TheMuppets](https://github.com/TheMuppets) and belong to Xiaomi and Qualcomm.

Unofficial build, not affiliated with or endorsed by LineageOS: the LineageOS team does not support it. Report problems [here](https://github.com/Br0nie5/lineage-raphael-build-configs/issues/new/choose).
```

`<kernel commit>` is the line `kernel/xiaomi/sm8150` of the snapshot. Delete the link to the kernel patches when the version has none (23.2 has none).

### microG

The same as the plain template, with these first paragraphs and `Files`, `WITH_GMS=true` in `How it was built`, and this line added to `Source code`:

```markdown
- microG and F-Droid: [microG GmsCore](https://github.com/microg/GmsCore) (Apache-2.0) and the [F-Droid client](https://gitlab.com/fdroid/fdroidclient) (GPL-3.0), as packaged by [lineageos4microg](https://github.com/lineageos4microg/android_vendor_partner_gms).
```

The first paragraphs and `Files`:

```markdown
Unofficial LineageOS <23.2> (Android <16>) with microG for the Xiaomi Mi 9T Pro / Redmi K20 Pro (`raphael`), built on <2026-12-01>.

With [microG](https://wiki.lineageos.org/microg/) and F-Droid, an open-source replacement of Google Play Services. **Never install Google apps on it.** Without microG, take the [plain variant of this build](https://github.com/Br0nie5/lineage-raphael-build-configs/releases/tag/lineage-<23.2>-<date of the plain zip>).

**Install:** follow the [installation guide](https://github.com/Br0nie5/lineage-raphael-build-configs/blob/main/docs/install.md). Coming from <22.2>: see [Updating](https://github.com/Br0nie5/lineage-raphael-build-configs/blob/main/docs/install.md#updating). Coming from a build signed with other keys (any build before the first signed release, or your own): see [Changing the signing keys](https://github.com/Br0nie5/lineage-raphael-build-configs/blob/main/docs/install.md#changing-the-signing-keys).

## Files

| File | What |
| --- | --- |
| `lineage-<23.2>-<20261201>-UNOFFICIAL-raphael-microg.zip` | LineageOS with microG, to install from the recovery |
| `lineage-<23.2>-<20261201>-UNOFFICIAL-raphael-microg.zip.sha256sum` | The checksum of the zip |
| `recovery.img` | The LineageOS recovery of this build |
| `lineage-<23.2>-<20261201>-UNOFFICIAL-raphael-microg.pins` | The exact commit of every project of the source tree |
```
