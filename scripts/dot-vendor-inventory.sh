#!/usr/bin/env bash
#% description: generate docs/VENDORED_MODULES.md from recursive gitlinks
#% usage: bash scripts/dot-vendor-inventory.sh

set -euo pipefail
export LC_ALL=C
export GIT_OPTIONAL_LOCKS=0

case "${1:-}" in
    -h|--help)
        printf 'Usage: %s\nGenerate docs/VENDORED_MODULES.md offline; no submodule changes.\n' "$0"
        exit 0 ;;
    "") ;;
    *) printf 'Unexpected argument: %s\n' "$1" >&2; exit 2 ;;
esac
if [[ $# -gt 1 ]]; then
    printf 'No arguments are supported.\n' >&2
    exit 2
fi

ROOT="$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
OUTPUT="${ROOT}/docs/VENDORED_MODULES.md"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/dot-vendor-inventory.XXXXXX")"
TEMP_OUTPUT=""
cleanup() {
    rm -rf -- "${WORK}"
    [[ -z "${TEMP_OUTPUT}" ]] || rm -f -- "${TEMP_OUTPUT}"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

markdown() {
    local text="$1"
    text="${text//&/\&amp;}"
    text="${text//</\&lt;}"
    text="${text//>/\&gt;}"
    text="${text//|/\&#124;}"
    text="${text//\`/\&#96;}"
    printf '%s' "${text}"
}

web_url() {
    local url="$1"
    case "${url}" in
        git@github.com:*|git@github-personal.com:*)
            url="https://github.com/${url#*:}" ;;
        https://github.com/*|http://github.com/*) ;;
        *) return 0 ;;
    esac
    url="${url%/}"
    printf '%s' "${url%.git}"
}

source_link() {
    local url="$1" web
    web="$(web_url "${url}")"
    if [[ -n "${web}" ]]; then
        printf '[%s](%s)' "$(markdown "${url}")" "${web}"
    else
        markdown "${url}"
    fi
}

commit_link() {
    local sha="$1" web="$2"
    if [[ -n "${web}" ]]; then
        printf "[\`%s\`](%s/commit/%s)" "${sha}" "${web}" "${sha}"
    else
        printf "\`%s\`" "${sha}"
    fi
}

COUNT=0
MISSING=0
inventory() {
    local repo="$1" prefix="$2" depth="$3"
    local entries="${WORK}/entries-${depth}" declarations="${WORK}/paths-${depth}"
    local entry metadata mode pin stage path full record key name url web module
    local checkout version state status upstream upstream_url remotes rc

    git -C "${repo}" ls-files --stage -z > "${entries}"
    : > "${declarations}"
    if [[ -f "${repo}/.gitmodules" ]]; then
        if git -C "${repo}" config -z -f .gitmodules \
            --get-regexp '^submodule\..*\.path$' > "${declarations}"; then
            :
        else
            rc=$?
            [[ ${rc} -eq 1 ]] || return "${rc}"
        fi
    fi

    while IFS= read -r -d '' entry; do
        metadata="${entry%%$'\t'*}"
        read -r mode pin stage <<< "${metadata}"
        [[ "${mode}" == 160000 ]] || continue
        path="${entry#*$'\t'}"
        full="${prefix}${path}"
        if [[ "${stage}" != 0 ]]; then
            printf 'Unmerged gitlink: %s\n' "${full}" >&2
            return 1
        fi
        name=""
        while IFS= read -r -d '' record; do
            if [[ "${record#*$'\n'}" == "${path}" ]]; then
                key="${record%%$'\n'*}"
                name="${key#submodule.}"
                name="${name%.path}"
                break
            fi
        done < "${declarations}"
        if [[ -z "${name}" ]]; then
            printf 'Gitlink has no .gitmodules declaration: %s\n' "${full}" >&2
            return 1
        fi
        url="$(git -C "${repo}" config -f .gitmodules --get "submodule.${name}.url")"
        web="$(web_url "${url}")"
        COUNT=$((COUNT + 1))
        upstream="-"
        module="$(markdown "${full}")"
        if [[ -d "${ROOT}/${full}" ]]; then
            module="[${module}](../${full// /%20})"
        fi
        if [[ -e "${ROOT}/${full}/.git" ]]; then
            checkout="$(git -C "${ROOT}/${full}" rev-parse --verify HEAD)"
            version="$(git -C "${ROOT}/${full}" describe --tags --always --abbrev=12)"
            status="$(git -C "${ROOT}/${full}" status --porcelain=v1 \
                --untracked-files=normal --ignore-submodules=none)"
            state="clean"
            [[ -z "${status}" ]] || state="dirty"
            [[ "${checkout}" == "${pin}" ]] || state="${state}; checkout differs from pin"
            remotes="$(git -C "${ROOT}/${full}" remote)"
            if grep -qx upstream <<< "${remotes}"; then
                upstream_url="$(git -C "${ROOT}/${full}" remote get-url upstream)"
                upstream="$(source_link "${upstream_url}")"
            fi
            checkout="$(commit_link "${checkout}" "${web}")"
        else
            checkout="-"
            version="-"
            state="not initialized"
            MISSING=$((MISSING + 1))
        fi
        printf '| %s | %s | %s | %s | %s | %s | %s |\n' \
            "${module}" \
            "$(source_link "${url}")" "${upstream}" "${checkout}" \
            "$(markdown "${version}")" "$(commit_link "${pin}" "${web}")" "${state}" \
            >> "${WORK}/rows"
        if [[ "${state}" != "not initialized" ]]; then
            inventory "${ROOT}/${full}" "${full}/" "$((depth + 1))"
        fi
    done < "${entries}"
}

: > "${WORK}/rows"
inventory "${ROOT}" "" 0
TEMP_OUTPUT="$(mktemp "${OUTPUT}.XXXXXX")"
{
    cat <<'HEADER'
# Vendored module inventory

Generated by [`dot-vendor-inventory.sh`](../scripts/dot-vendor-inventory.sh). Regenerate from any working directory:

```bash
bash /path/to/dot/scripts/dot-vendor-inventory.sh
```

This offline snapshot includes every indexed submodule, at the root and recursively inside initialized submodules, not just paths under `vendor/`. Regenerate after changing submodule checkouts or pins; this is not a live view.

- **Source URL** is the immediate parent's checked-out `.gitmodules` URL, which may point to a fork. GitHub SSH URLs (including this project's `github-personal.com` alias) link to their HTTPS repository pages.
- **Upstream remote** is the checkout's explicitly configured `upstream` remote, if any; `-` means no such remote is configured, not that no upstream project exists.
- **Checkout** is the actual full `HEAD` SHA. **Version** is `git describe --tags --always` (nearest reachable tag plus distance/hash, or a hash); it is not necessarily a release.
- **Parent pin** is the gitlink SHA in the immediate parent's index, including staged pin changes. Commit links use the declared source repository.
- **State** reports tracked/untracked changes and checkout/pin differences. Ignored build artifacts are excluded. This does not check remote availability or whether upstream has newer commits.
- Missing submodules are listed without pretending they are checked out. Their descendants cannot be inspected until initialized; run `git submodule update --init --recursive` and regenerate for full coverage.

See the [vendoring guide](../vendor/README.md) and [maintenance scripts](../scripts/README.md).

HEADER
    printf '**Inventory:** %s submodules; %s not initialized.\n\n' "${COUNT}" "${MISSING}"
    printf '<!-- prettier-ignore -->\n'
    printf '| Module | Source URL | Upstream remote | Checkout | Version | Parent pin | State |\n'
    printf '| --- | --- | --- | --- | --- | --- | --- |\n'
    cat "${WORK}/rows"
} > "${TEMP_OUTPUT}"
chmod 644 "${TEMP_OUTPUT}"
mv -- "${TEMP_OUTPUT}" "${OUTPUT}"
TEMP_OUTPUT=""
printf 'Generated %s (%s submodules; %s not initialized).\n' "${OUTPUT}" "${COUNT}" "${MISSING}"
