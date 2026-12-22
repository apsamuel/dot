#!/usr/bin/env bash
# shellcheck shell=bash

if [ -n "${ZSH_VERSION:-}" ]; then _test_dir="${0:A:h}"
else _test_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"; fi
# shellcheck disable=SC1091
source "${_test_dir}/../framework.sh"

export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_NOSYSTEM=1

_inventory_script="${_test_dir}/../../scripts/dot-vendor-inventory.sh"
_fixture=""
_leaf=""
_middle=""
_top=""

fixture_commit() {
    git -C "$1" add .gitmodules 2>/dev/null || return 1
    git -C "$1" -c user.name=Test -c user.email=test@example.invalid \
        -c commit.gpgsign=false commit --quiet --allow-empty -m fixture
}

fixture_link() {
    git -C "$1" config -f .gitmodules "submodule.$2.path" "$3" &&
        git -C "$1" config -f .gitmodules "submodule.$2.url" "$4" &&
        git -C "$1" update-index --add --cacheinfo "160000,$5,$3"
}

test_setup() {
    _fixture="$(mktemp -d "${TEST_TMPDIR}/inventory.XXXXXX")"
    _top="${_fixture}/top level"
    _middle="${_top}/deps/middle"
    _leaf="${_middle}/leaf"
    mkdir -p "${_fixture}/scripts" "${_fixture}/docs" "${_leaf}" || return 1
    cp "${_inventory_script}" "${_fixture}/scripts/" || return 1
    git init --quiet "${_leaf}" || return 1
    touch "${_leaf}/.gitmodules"
    fixture_commit "${_leaf}" || return 1
    git init --quiet "${_middle}" || return 1
    fixture_link "${_middle}" different-name leaf \
        git@github-personal.com:example/leaf.git "$(git -C "${_leaf}" rev-parse HEAD)" || return 1
    fixture_commit "${_middle}" || return 1
    git init --quiet "${_top}" || return 1
    fixture_link "${_top}" nested deps/middle \
        git@github.com:example/middle.git "$(git -C "${_middle}" rev-parse HEAD)" || return 1
    fixture_commit "${_top}" || return 1
    git -C "${_top}" tag v1.0.0 || return 1
    git -C "${_top}" remote add upstream https://github.com/original/top.git || return 1
    git init --quiet "${_fixture}" || return 1
    fixture_link "${_fixture}" top-name 'top level' \
        https://github.com/example/top.git "$(git -C "${_top}" rev-parse HEAD)" || return 1
    fixture_commit "${_fixture}"
}

generate_inventory() {
    (cd "${TEST_TMPDIR}" && bash "${_fixture}/scripts/dot-vendor-inventory.sh") > "${_fixture}/generator.log"
}

test_recursive_inventory() {
    generate_inventory || return 1
    local output sha first
    output="$(cat "${_fixture}/docs/VENDORED_MODULES.md")"
    sha="$(git -C "${_leaf}" rev-parse HEAD)"
    assert_contains "${output}" '**Inventory:** 3 submodules; 0 not initialized.' "recursive count" || return 1
    assert_contains "${output}" '[top level/deps/middle/leaf](../top%20level/deps/middle/leaf)' "deep module link" || return 1
    assert_contains "${output}" "https://github.com/example/leaf/commit/${sha}" "checkout commit link" || return 1
    assert_contains "${output}" '[https://github.com/original/top.git](https://github.com/original/top)' "upstream link" || return 1
    assert_contains "${output}" '| v1.0.0 |' "tag description" || return 1
    first="${output}"
    generate_inventory || return 1
    assert_eq "${first}" "$(cat "${_fixture}/docs/VENDORED_MODULES.md")" "deterministic generation"
}

test_dirty_and_mismatched_checkout() {
    local pin output
    pin="$(git -C "${_top}" rev-parse HEAD)"
    git -C "${_top}" -c user.name=Test -c user.email=test@example.invalid \
        -c commit.gpgsign=false commit --quiet --allow-empty -m ahead || return 1
    touch "${_top}/untracked"
    generate_inventory || return 1
    output="$(cat "${_fixture}/docs/VENDORED_MODULES.md")"
    assert_contains "${output}" "https://github.com/example/top/commit/${pin}" "parent pin preserved" || return 1
    assert_contains "${output}" "https://github.com/example/top/commit/$(git -C "${_top}" rev-parse HEAD)" "actual checkout SHA" || return 1
    assert_contains "${output}" '| dirty; checkout differs from pin |' "honest dirty and mismatch state"
}

test_uninitialized_submodule() {
    mv "${_middle}" "${_fixture}/missing-middle" || return 1
    generate_inventory || return 1
    local output
    output="$(cat "${_fixture}/docs/VENDORED_MODULES.md")"
    assert_contains "${output}" '**Inventory:** 2 submodules; 1 not initialized.' "partial coverage count" || return 1
    assert_contains "${output}" '| not initialized |' "missing checkout state"
}

test_invalid_declaration_preserves_output() {
    generate_inventory || return 1
    local before rc=0
    before="$(cat "${_fixture}/docs/VENDORED_MODULES.md")"
    git -C "${_middle}" config -f .gitmodules --remove-section submodule.different-name || return 1
    generate_inventory 2> "${_fixture}/error.log" || rc=$?
    assert_eq 1 "${rc}" "invalid metadata exit code" || return 1
    assert_contains "$(cat "${_fixture}/error.log")" 'Gitlink has no .gitmodules declaration' "explicit error" || return 1
    assert_eq "${before}" "$(cat "${_fixture}/docs/VENDORED_MODULES.md")" "previous output preserved"
}

describe "Vendored module inventory"
it "includes all depths, URLs, full SHAs and repeatable output from any directory" test_recursive_inventory
it "distinguishes actual dirty checkouts from parent pins" test_dirty_and_mismatched_checkout
it "reports missing checkouts without inventing descendant coverage" test_uninitialized_submodule
it "fails explicitly and preserves the previous document on invalid declarations" test_invalid_declaration_preserves_output
tap_summary
