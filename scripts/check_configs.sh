#!/usr/bin/env bash

# Checks the format of the device configs, as the builder reads them, without a source tree:
#   - confs/**/*.conf: every line is empty, a '#' comment, or KEY=VALUE (no quotes, no spaces);
#   - pins/lineage-<version>.pins: every line is empty, a comment, "<project path> <40-character
#     commit hash>" or "<project path> tip";
#   - patches/lineage-<version>/<project path>/NNNN-name.patch: every file is named so, holds a diff
#     git can read, and none is empty;
#   - manifests/lineage-<version>/*.xml: every file is well-formed XML;
#   - every version of pins/, patches/ and manifests/ has its confs/versions/lineage-<version>.conf.
# Whether a patch applies or a pinned commit exists needs a source tree: only a build checks that.
# Prints every problem found, and exits with 1 when there is one.
#
# Usage: scripts/check_configs.sh (from anywhere)

#############################################
#   Init Script
#############################################

set -eEuo pipefail
shopt -s inherit_errexit
IFS=$'\n\t'

SCRIPT_PATH=$(realpath "$0")
ROOT_DIRECTORY=$(dirname "$(dirname "$SCRIPT_PATH")")
cd "$ROOT_DIRECTORY"

problem_count=0

#############################################
#   Print a problem, and count it
# Usage: report <message>
#############################################

report() {
    echo "[ERROR] $*" >&2
    problem_count=$((problem_count + 1))
}

#############################################
#   Check that a version has its version file
# Usage: check_version_file <version folder or file name, lineage-<version>…> <origin>
#############################################

check_version_file() {
    local version
    version="$(basename "$1")"
    version="${version%.pins}"
    [[ -f "confs/versions/$version.conf" ]] || report "$2: no confs/versions/$version.conf, so the builder refuses this version."
}

#############################################
#   Check the Settings
#############################################

while IFS= read -r file; do
    line_number=0
    while IFS= read -r line || [[ -n "$line" ]]; do
        line_number=$((line_number + 1))
        [[ -z "$line" || "$line" == '#'* || "$line" =~ ^[A-Za-z_][A-Za-z0-9_]*=[^[:space:]\"\']*$ ]] \
            || report "$file line $line_number: expected KEY=VALUE without quotes or spaces, got: $line"
    done < "$file"
done < <(find confs -type f -name '*.conf' | sort)
[[ -n "$(find confs/versions -maxdepth 1 -name 'lineage-*.conf' 2>/dev/null)" ]] || report "confs/versions/ has no lineage-<version>.conf: no version is supported."

#############################################
#   Check the Pins
#############################################

while IFS= read -r file; do
    check_version_file "$file" "$file"
    line_number=0
    while IFS=$' \t' read -r path commit extra || [[ -n "$path" ]]; do
        line_number=$((line_number + 1))
        [[ -z "$path" || "$path" == '#'* ]] && continue
        [[ -n "$commit" && -z "$extra" ]] && { [[ "$commit" == tip ]] || [[ "$commit" =~ ^[0-9a-f]{40}$ ]]; } \
            || report "$file line $line_number: expected '<project path> <40-character commit hash>' or '<project path> tip', got: $path $commit $extra"
    done < "$file"
done < <(find pins -type f -name '*.pins' 2>/dev/null | sort)

#############################################
#   Check the Patches
#############################################

while IFS= read -r file; do
    [[ "$file" =~ ^patches/lineage-[^/]+/.+/[0-9]{4}-[^/]+\.patch$ ]] \
        || { report "$file: expected patches/lineage-<version>/<project path>/NNNN-name.patch"; continue; }
    [[ -s "$file" ]] || report "$file is empty: an empty file only disables a patch in /custom."
    [[ ! -s "$file" ]] || git apply --stat "$file" >/dev/null 2>&1 || report "$file is not a diff git can read."
done < <(find patches -type f 2>/dev/null | sort)

#############################################
#   Check the Local Manifests
#############################################

while IFS= read -r file; do
    [[ "$file" =~ ^manifests/lineage-[^/]+/[^/]+\.xml$ ]] \
        || { report "$file: expected manifests/lineage-<version>/<name>.xml"; continue; }
    python3 -c 'import sys, xml.dom.minidom; xml.dom.minidom.parse(sys.argv[1])' "$file" 2>/dev/null \
        || report "$file is not well-formed XML."
done < <(find manifests -type f 2>/dev/null | sort)

while IFS= read -r directory; do
    check_version_file "$directory" "$directory"
done < <(find patches manifests -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)

#############################################
#   Result
#############################################

if [[ "$problem_count" -gt 0 ]]; then
    echo "[ERROR] $problem_count problem(s) in the device configs." >&2
    exit 1
fi
echo "[SUCCESS] The device configs are well-formed." >&2
