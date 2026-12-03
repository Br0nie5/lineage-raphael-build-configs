# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

The device configs of the Xiaomi Mi 9T Pro / Redmi K20 Pro (`raphael`, SoC `sm8150`) for `lineage-docker-builder` (`ghcr.io/br0nie5/lineage-docker-builder`), a Docker image that builds unofficial LineageOS and knows no device. The builder clones this repository at start (`DEVICE_CONFIGS_URL`, at `DEVICE_CONFIGS_REF`: a tag, a branch or a commit) or uses a clone mounted on `/device-configs`, and reads its files as described in the builder's README. There is no application code: settings, local manifests, patches, pins, one check script and the documentation.

[README.md](README.md) is the user documentation (building, the patches and pins and why), [docs/install.md](docs/install.md) the phone installation guide (it links to the official LineageOS guides of `vayu`, the closest official device, since raphael is unofficial), [docs/releasing.md](docs/releasing.md) the release process of the phone builds: GitHub Releases `lineage-<version>-<date>` (and `…-microg`), tagged on the commit of this repository that built them, and signed with the maintainer's keys (`SIGN_BUILDS=true` of the builder; never publish a test-keys build). Keep them in sync with changes. The builder version these configs are tested with is the image of [examples/compose.yaml](examples/compose.yaml).

The CI (`.github/workflows/check_configs.yaml`, `timeout-minutes: 10`) runs `shellcheck --severity=warning scripts/*.sh` and `scripts/check_configs.sh`, which checks the format of every file as the builder reads it (no source tree: whether a patch applies or a pin exists needs a real build, which cannot run in the dev container).

## The builder

The author sometimes calls this repository a "plugin" of the builder: the code and the docs say device configs. The builder is checked out next to this repository in `../lineage-docker-builder`, with its own CLAUDE.md. Its README documents the layout of device configs and the order of the settings layers, its `scripts/` how each file is read (`docker/load_settings.sh`, `build/local_manifests.sh`, `build/patches.sh`, `build/pins.sh`). Read them before changing what a file here means. The two repositories are developed together, and a session in either may change the other: when a change here needs one in the builder (a new setting, a layout change, a fix of how a file is read), make it there too, following the builder's CLAUDE.md, and say in the report what changed in each repository. A session in the builder may likewise change files here. A builder change of the layout or of a setting is breaking for this repository: update the files here and the image in `examples/compose.yaml` together.

## Commands

```bash
scripts/check_configs.sh                      # the format of every file, as the CI checks it
shellcheck --severity=warning scripts/*.sh    # lint (shellcheck may be missing from the dev container: say it was not run)
```

There are no tests. A change of the patches, the pins or the local manifests is tested only by a real build on an x86_64 host: mount the clone on `/device-configs` (README, "Trying changes"), with the builder version of `examples/compose.yaml`.

## Conventions

- Commits and pull request titles are Conventional Commits: `type(scope): summary` (`fix(patches): …`, `docs(signing): …`). The pull request template asks for the builder version, the LineageOS version built, the variant and what was tested on the phone.
- The spell checker's words are in `.vscode/settings.json` (`cSpell.words`, sorted): add a new technical word there. The docs spell "behaviour".
- Adding a LineageOS version: `confs/versions/lineage-<version>.conf`, `manifests/lineage-<version>/vendor-blobs.xml`, pins and patches when needed, `LINEAGE_VERSION` in `confs/defaults.conf` when it becomes the latest, and the README and docs/install.md (its row of MindTheGapps, its link to the releases of the version once one is published). The builder's defaults (`lineage-${LINEAGE_VERSION}` for the branch and the work folder) fit a new version unless its `confs/versions/` overrides them: check them there.
- A patch removed because upstream fixed the problem loses its README row too.

## Layout (read by the builder)

- `confs/defaults.conf`: `DEVICE=raphael`, `LINEAGE_VERSION` (the latest supported version: update it when a version is added), `REQUIRED_BUILD_BYTES`. `KEY=VALUE` lines, no quotes, no spaces, read line by line; a value can reference another setting as `${NAME}`. They override the builder's defaults; the user's `/custom` version files and environment override them.
- `confs/versions/lineage-<version>.conf`: one per supported version, required even without settings (the builder refuses a version without it). The branches and `WORK_DIR_NAME` are the builder's.
- `manifests/lineage-<version>/vendor-blobs.xml`: TheMuppets' vendor blobs of raphael and sm8150-common, which roomservice does not fetch for an unofficial device. Copied into `.repo/local_manifests/` before each sync.
- `patches/lineage-<version>/<project path>/NNNN-name.patch`: plain `git apply` diffs relative to that project, applied uncommitted after `breakfast`; a name containing `DEBUG` is applied only with `IS_DEBUG_MODE=true` (the device tree's `0001-DEBUG-trust-adb-key` sets `PRODUCT_ADB_KEYS` to the `adb_keys` the builder copies next to `device.mk`). Each patch explains its reason in a comment and has a row in the README.
- `pins/lineage-<version>.pins`: `<project path> <commit hash>` per line, `#` for comments, the six raphael projects at commits tested on the phone. Update them from the snapshot of a tested build.
- `examples/`: `compose.yaml` and `.env.example` (pointing to this repository), and `custom/`, an example `/custom` overlay for raphael.
- `scripts/check_configs.sh`: the CI check, standalone (strict mode inline, no utils).
