<!--
  Thanks for contributing!

  Title: a Conventional Commit, like the commits of the repository: `type(scope): summary`
  (`fix(patches): drop the NFC patch now in the vendor blobs`).
  Anything non-trivial is easier to merge when an issue agreed on the approach first: see CONTRIBUTING.md.
-->

## Description

<!-- What does this change, and why? For a patch: the error it fixes, or what breaks without it. For pins: the build they were tested with. -->

## Related issue

<!-- `Closes #123` closes the issue when the pull request is merged. Write "None" when there is none. -->

Closes #

## Type of change

<!-- Put an `x` in every box that applies. -->

- [ ] 🩹 Patch (added, updated or removed)
- [ ] 📌 Pins updated
- [ ] 🧾 Local manifests or settings
- [ ] 🆕 LineageOS version added or removed
- [ ] 📝 Documentation
- [ ] 🔧 CI or tooling

## How it was tested

- Builder version: <!-- 1.0.0 -->
- LineageOS version built: <!-- 22.2 / 23.2 / not built -->
- Variant: <!-- WITH_GMS=true / false -->
- Tested on the phone: <!-- boots, calls, sound… or "not flashed" -->

## Checklist

- [ ] `scripts/check_configs.sh` passes
- [ ] A change of the patches, the pins or the local manifests was tested with a real build
- [ ] A new or changed patch explains its reason in a comment, and has its row in the README
- [ ] The documentation is up to date (`README.md`, `docs/`)
- [ ] The pull request holds this change only
