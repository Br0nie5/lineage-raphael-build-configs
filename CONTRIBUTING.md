# Contributing

Thanks for your interest in the raphael device configs. Bug reports, fixes for raphael and pull requests are welcome.

## Before you start

- **A problem on the phone?** Search the existing issues, then use the [issue form](https://github.com/Br0nie5/lineage-raphael-build-configs/issues/new/choose). A problem of the builder itself (the image, the container, a build step), whatever the device, belongs to [lineage-docker-builder](https://github.com/Br0nie5/lineage-docker-builder/issues/new/choose).
- **A vulnerability?** Do not open a public issue: [report it privately](https://github.com/Br0nie5/lineage-raphael-build-configs/security/advisories/new). Only the maintainer sees the report.
- **A change that is not trivial?** Open an issue first, so we agree on the approach before you write it.
- **A bug of LineageOS itself**, that official devices have too, belongs to [LineageOS](https://wiki.lineageos.org/how-to/bugreport/), not here.

Then read the [README](README.md), and the builder's for how it reads the device configs.

## Workflow

1. Fork the repository and create a branch.
2. Make your change.
3. Check it:
   - the check the CI runs too: `scripts/check_configs.sh` (the format of the settings, pins, patches and local manifests);
   - a change of the patches, the pins or the local manifests is tested with a real build: mount your clone on `/device-configs` (see [Trying changes](README.md#trying-changes)), build with the builder version of `examples/compose.yaml`, and say in the pull request which LineageOS version you built, and what you tested on the phone.
4. Update the documentation (`README.md`, `docs/`).
5. Open a pull request and fill in its template. Its title is a Conventional Commit, like the commits of the repository: `type(scope): summary` (`fix(patches): drop the NFC patch now in the vendor blobs`).

## Conventions

### Patches

- A patch is a `git apply` diff relative to its project, in `patches/lineage-<version>/<project path>/NNNN-name.patch`. Its name says what it does.
- It explains its reason in a comment inside the change itself (the error it fixes, what breaks without it), and gets a row in [The patches](README.md#the-patches): why, and until when it is needed.
- A patch for debug builds only has `DEBUG` in its name.
- When upstream fixes the problem, remove the patch and its row.

### Pins

- A pin is a commit tested on the phone. Update the pins with the snapshot of a tested build (`<build folder>/lineage-<version>/snapshots/`), never to an untested tip.

### Versions

- A supported version has its `confs/versions/lineage-<version>.conf`, even without a setting, its local manifests in `manifests/lineage-<version>/`, and its pins and patches when it needs them.
