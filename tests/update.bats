#!/usr/bin/env bats
# shellcheck disable=SC2016  # launcher runs the code it is given, in a shell of its own

setup() {
    # shellcheck source=tests/helper.bash
    source "${BATS_TEST_DIRNAME}/helper.bash"
    setup_launcher
    game="${d2}/bin/diablo2"
}

# A release 9.9.9 on the stubbed web, under the sha256 named, by default its own.
publish_release() {
    local release="${BATS_TEST_TMPDIR}/release/d2launcher-9.9.9" sum
    mkdir -p "${release}/tweaks"
    cp -R "${app}"/{d2launcher,d2launcher.desktop,d2launcher.svg} "$release/"
    sed -i "s/^VERSION='{{VERSION}}'$/VERSION='9.9.9'/" "${release}/d2launcher"
    printf 'echo new\n' >"${release}/tweaks/new.sh"
    tar -czf "${BATS_TEST_TMPDIR}/release.tar.gz" -C "${BATS_TEST_TMPDIR}/release" d2launcher-9.9.9
    serve https://get.example/release.tar.gz <"${BATS_TEST_TMPDIR}/release.tar.gz"
    sum="$(sha256sum "${BATS_TEST_TMPDIR}/release.tar.gz")"
    jq -n --arg digest "sha256:${1:-${sum%% *}}" \
        '{tag_name: "9.9.9", assets: [{name: "d2launcher-9.9.9.tar.gz", browser_download_url: "https://get.example/release.tar.gz", digest: $digest}]}' |
        serve https://api.github.com/repos/murkl/d2launcher/releases/latest
}

@test "a copy unpacked by hand updates itself file by file from a release" {
    publish_release
    answer 0
    run launcher update_launcher
    [ "$status" -eq 0 ]
    [ "$("${app}/d2launcher" --version)" = 9.9.9 ]
    [ "$(ls "${app}/tweaks")" = new.sh ]
    run ls -A "$app"
    [ "${lines[*]}" = 'd2launcher d2launcher.desktop d2launcher.svg tweaks' ]
}

@test "a release with another sha256 is not installed, and nothing of it stays" {
    publish_release "$(printf '0%.0s' {1..64})"
    answer 0
    run launcher update_launcher
    [ "$status" -eq 0 ]
    grep -q 'D2Launcher 9.9.9 installation failed' "${STUB}/calls"
    [ "$("${app}/d2launcher" --version)" = unknown ]
    run ls -A "$app"
    [ "${lines[*]}" = 'd2launcher d2launcher.desktop d2launcher.svg tweaks' ]
}
