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
    cp -r "${app}"/{d2launcher,d2launcher.desktop,d2launcher.svg} "$release/"
    sed -i "s/^VERSION='{{VERSION}}'$/VERSION='9.9.9'/" "${release}/d2launcher"
    printf 'echo new\n' >"${release}/tweaks/new.sh"
    tar -czf "${BATS_TEST_TMPDIR}/release.tar.gz" -C "${BATS_TEST_TMPDIR}/release" d2launcher-9.9.9
    serve https://get.example/release.tar.gz <"${BATS_TEST_TMPDIR}/release.tar.gz"
    sum="$(sha256sum "${BATS_TEST_TMPDIR}/release.tar.gz")"
    jq -n --arg digest "sha256:${1:-${sum%% *}}" \
        '{tag_name: "9.9.9", assets: [{name: "d2launcher-9.9.9.tar.gz", browser_download_url: "https://get.example/release.tar.gz", digest: $digest}]}' |
        serve https://api.github.com/repos/murkl/d2launcher/releases/latest
}

@test "a failed D2Stats download keeps the D2Stats you have" {
    mkdir -p "$game" "${d2}/bin/d2-stats"
    printf 'old' >"${d2}/bin/d2-stats/D2Stats.exe"
    answer 0
    run launcher update_d2stats
    [ "$status" -eq 0 ]
    grep -q 'D2Stats installation failed' "${STUB}/calls"
    [ "$(cat "${d2}/bin/d2-stats/D2Stats.exe")" = old ]
}

@test "a new D2Stats keeps your settings, notifier rules and sounds" {
    mkdir -p "${d2}/bin/d2-stats/NotifierRules" "${BATS_TEST_TMPDIR}/zip"
    printf 'mine' >"${d2}/bin/d2-stats/D2Stats.exe.ini"
    printf 'rule' >"${d2}/bin/d2-stats/NotifierRules/a.rule"
    printf 'new' >"${BATS_TEST_TMPDIR}/zip/D2Stats.exe"
    printf 'default' >"${BATS_TEST_TMPDIR}/zip/D2Stats.exe.ini"
    (cd "${BATS_TEST_TMPDIR}/zip" && zip -q "${BATS_TEST_TMPDIR}/D2Stats.zip" D2Stats.exe D2Stats.exe.ini)
    serve https://github.com/azadix/D2Stats/releases/latest/download/D2Stats.zip <"${BATS_TEST_TMPDIR}/D2Stats.zip"
    run launcher install_d2stats
    [ "$status" -eq 0 ]
    [ "$(cat "${d2}/bin/d2-stats/D2Stats.exe")" = new ]
    [ "$(cat "${d2}/bin/d2-stats/D2Stats.exe.ini")" = mine ]
    [ "$(cat "${d2}/bin/d2-stats/NotifierRules/a.rule")" = rule ]
}

@test "a repair brings back Diablo II and Median XL, keeps saves and kept files, and backs up the rest" {
    mkdir -p "$game"
    printf 'd2' >"${game}/Game.exe"
    printf 'd2' >"${game}/d2data.mpq"
    launcher 'store_base "$game"'
    publish_mxl 1.0 Game.exe=mxl
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    mkdir -p "${game}/save" "${game}/Shaders"
    printf 'hero' >"${game}/save/hero.d2s"
    printf 'broken' >"${game}/Game.exe"
    printf 'mine' >"${game}/k.ini"
    printf 'mine' >"${game}/Shaders/x.slang"
    rm "${game}/d2data.mpq"
    run launcher 'keep=(K.INI) && repair_folder'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/Game.exe")" = mxl ]
    [ "$(cat "${game}/d2data.mpq")" = d2 ]
    [ "$(cat "${game}/d2launcher-patch.version")" = 1.0 ]
    [ "$(cat "${game}/save/hero.d2s")" = hero ]
    [ "$(cat "${game}/k.ini")" = mine ]
    [ ! -e "${game}/Shaders" ]
    [ "$(cat "${d2}"/backup/repair-*/Game.exe)" = broken ]
    [ "$(cat "${d2}"/backup/repair-*/Shaders/x.slang)" = mine ]
    run ls "${d2}/bin"
    [ "$output" = diablo2 ]
}

@test "a repair that fails its read back keeps the game folder" {
    mkdir -p "$game"
    printf 'd2' >"${game}/Game.exe"
    launcher 'store_base "$game"'
    printf 'mine' >"${game}/Game.exe"
    printf 'rotten' >"${d2}/patches/files/$(printf d2 | sha1sum | cut -c1-40)"
    answer 0
    run launcher repair_game
    [ "$status" -eq 0 ]
    grep -q 'Repair failed' "${STUB}/calls"
    [ "$(cat "${game}/Game.exe")" = mine ]
}

@test "a folder without Diablo II.exe, or without the space for the rest, is refused before a copy" {
    local from="${BATS_TEST_TMPDIR}/d2"
    mkdir -p "$from"
    touch "${from}/"{d2char,d2data,d2exp,d2music,d2sfx,d2speech,d2video,d2xmusic,d2xtalk,d2xvideo}.mpq
    answer 0 "$from"
    run launcher setup_game
    [ "$status" -eq 1 ]
    grep -q -- "--error --width=360 --text=No Diablo II.exe in ${from}" "${STUB}/calls"
    touch "${from}/Diablo II.exe"
    echo 1000 >"${STUB}/free"
    answer 0 "$from"
    run launcher setup_game
    [ "$status" -eq 1 ]
    grep -Eq -- "--error --width=360 --text=Not enough disk space\\\\n\\\\n[0-9.,]+GiB required in ${d2}, 1000B available." "${STUB}/calls"
    [ ! -e "$game" ]
}

@test "a Diablo II in a Flatpak of Bottles is found" {
    local found="${HOME}/.var/app/com.usebottles.bottles/data/bottles/bottles/D2/drive_c/Program Files (x86)/Diablo II"
    mkdir -p "$found"
    touch "${found}/d2exp.mpq"
    run launcher find_game
    [ "$output" = "$found" ]
}

@test "Diablo II alone keeps its saves in Saved Games, before 1.14 in the game folder" {
    mkdir -p "$game"
    printf 'median_xl=false\n' >"${d2}/d2launcher.conf"
    run launcher 'read_settings "$conf" && saves'
    [ "$output" = "${d2}/wineprefix/drive_c/users/player/Saved Games/Diablo II" ]
    touch "${game}/D2Client.dll"
    run launcher 'read_settings "$conf" && saves'
    [ "$output" = "${game}/save" ]
}

@test "D2GL gets start values where it has no settings, and yours stay" {
    mkdir -p "$game"
    launcher seed_d2gl
    [ ! -e "${game}/d2gl.ini" ]
    touch "${game}/d2gl.mpq"
    launcher seed_d2gl
    grep -qxF 'shader_preset=xbr\xbr-lv2-sharp.slangp' "${game}/d2gl.ini"
    printf 'mine\n' >"${game}/d2gl.ini"
    launcher seed_d2gl
    [ "$(cat "${game}/d2gl.ini")" = mine ]
}

@test "a copy that fails leaves no half game folder" {
    replace_program cp 'mkdir -p "${@: -1}"; exit 1'
    run launcher 'ui_progress Copy copy_game "$HOME" || echo failed'
    [ "$output" = failed ]
    [ ! -e "$game" ]
}

@test "a folder without the MPQs of a full installation is named" {
    mkdir -p "${BATS_TEST_TMPDIR}/d2"
    touch "${BATS_TEST_TMPDIR}/d2/"{D2CHAR,d2data,d2exp,d2music,d2sfx,d2speech,d2video,D2xMusic,d2xtalk}.mpq
    run launcher "missing_mpqs ${BATS_TEST_TMPDIR}/d2"
    [ "$output" = 'd2xvideo.mpq ' ]
}

@test "versions sort by number, newest first" {
    mkdir -p "${d2}/patches"
    touch "${d2}/patches/"{2.9.1,2.10.0,2.14.6}.sha1
    run launcher versions
    [ "${lines[*]}" = '2.14.6 2.10.0 2.9.1' ]
}

@test "an import keeps your savegames in the backup folder" {
    local saves="${d2}/wineprefix/drive_c/users/player/AppData/Roaming/MedianXL"
    mkdir -p "${saves}/save" "${BATS_TEST_TMPDIR}/import/save"
    printf 'mine' >"${saves}/save/hero.d2s"
    printf 'theirs' >"${BATS_TEST_TMPDIR}/import/save/hero.d2s"
    (cd "${BATS_TEST_TMPDIR}/import" && zip -qr "${BATS_TEST_TMPDIR}/d2launcher-mxl-save-1.zip" .)
    touch "${d2}/wineprefix/system.reg"
    fake_wine
    answer 0 "${BATS_TEST_TMPDIR}/d2launcher-mxl-save-1.zip"
    run launcher import_saves
    [ "$status" -eq 0 ]
    [ "$(cat "${saves}/save/hero.d2s")" = theirs ]
    run unzip -p "${d2}"/backup/d2launcher-mxl-save-*.zip save/hero.d2s
    [ "$output" = mine ]
}

@test "an import needs no saves folder, and only saves you had go into the backup folder" {
    local zip="${BATS_TEST_TMPDIR}/d2launcher-diablo2-save-1.zip"
    mkdir -p "${BATS_TEST_TMPDIR}/import" "${d2}/wineprefix"
    printf 'theirs' >"${BATS_TEST_TMPDIR}/import/hero.d2s"
    (cd "${BATS_TEST_TMPDIR}/import" && zip -q "$zip" hero.d2s)
    touch "${d2}/wineprefix/system.reg"
    printf 'median_xl=false\n' >"${d2}/d2launcher.conf"
    fake_wine
    answer 0 "$zip"
    run launcher 'read_settings "$conf" && import_saves'
    [ "$status" -eq 0 ]
    [ "$(cat "${d2}/wineprefix/drive_c/users/player/Saved Games/Diablo II/hero.d2s")" = theirs ]
    grep -q -- '--info --width=360 --text=Saves imported$' "${STUB}/calls"
    [ -z "$(ls "${d2}/backup")" ]
}

@test "an import that fails keeps the saves you had" {
    local saves="${d2}/wineprefix/drive_c/users/player/AppData/Roaming/MedianXL"
    mkdir -p "${saves}/save" "${BATS_TEST_TMPDIR}/import"
    printf 'mine' >"${saves}/save/hero.d2s"
    printf 'theirs' >"${BATS_TEST_TMPDIR}/import/other.d2s"
    (cd "${BATS_TEST_TMPDIR}/import" && zip -q "${BATS_TEST_TMPDIR}/d2launcher-mxl-save-1.zip" other.d2s)
    touch "${d2}/wineprefix/system.reg"
    fake_wine
    replace_program zip 'echo "zip: no space" >&2; exit 14'
    answer 0 "${BATS_TEST_TMPDIR}/d2launcher-mxl-save-1.zip"
    run launcher import_saves
    [ "$status" -eq 0 ]
    grep -q 'Import failed' "${STUB}/calls"
    [ ! -e "${saves}/other.d2s" ]
    grep -q '  launcher  zip: no space' "${d2}/logs/d2launcher.log"
}

@test "an export packs the savegames into a zip" {
    local saves="${d2}/wineprefix/drive_c/users/player/AppData/Roaming/MedianXL"
    mkdir -p "${saves}/save" "${BATS_TEST_TMPDIR}/out"
    printf 'hero' >"${saves}/save/hero.d2s"
    touch "${d2}/wineprefix/system.reg"
    fake_wine
    answer 0 "${BATS_TEST_TMPDIR}/out"
    run launcher export_saves
    [ "$status" -eq 0 ]
    run unzip -p "${BATS_TEST_TMPDIR}"/out/d2launcher-mxl-save-*.zip save/hero.d2s
    [ "$output" = hero ]
}

@test "an export replaces a zip of the same name" {
    local saves="${d2}/wineprefix/drive_c/users/player/AppData/Roaming/MedianXL" zip="${BATS_TEST_TMPDIR}/saves.zip"
    mkdir -p "${saves}/save"
    printf 'hero' >"${saves}/save/hero.d2s"
    launcher "zip_saves ${zip}"
    rm "${saves}/save/hero.d2s"
    printf 'other' >"${saves}/save/other.d2s"
    launcher "zip_saves ${zip}"
    run unzip -Z1 "$zip"
    [ "${lines[*]}" = 'save/ save/other.d2s' ]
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

@test "a copy unpacked by hand hears of a newer release, without one of nothing" {
    run launcher notify_update
    [ "$status" -eq 0 ]
    run grep -c 'available. Update in Settings.' "${d2}/logs/d2launcher.log"
    [ "$output" -eq 0 ]
    publish_release
    run launcher notify_update
    [ "$status" -eq 0 ]
    grep -q 'D2Launcher 9.9.9 available. Update in Settings.' "${d2}/logs/d2launcher.log"
}

@test "a checkout is a pre-release of the patch after its last release tag" {
    export GIT_CONFIG_NOSYSTEM=1
    git -C "$app" init -q
    git -C "$app" -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m 'feat: a'
    git -C "$app" tag 4.1.3
    [ "$("${app}/d2launcher" --version)" = 4.1.4-dev ]
}

@test "a checkout is no copy to update or to give a menu entry" {
    mkdir "${app}/.git"
    run launcher portable
    [ "$status" -ne 0 ]
}

@test "a folder of D2Launcher is refused as Diablo II" {
    mkdir -p "$game"
    touch "${game}/Diablo II.exe"
    answer 0 "$game"
    run launcher ready_base
    [ "$status" -eq 1 ]
    grep -q -- "--error --width=360 --text=${game} overlaps ${d2}" "${STUB}/calls"
    [ ! -e "${d2}/patches/diablo2.list" ]
}

@test "D2GL installs its last download offline, each variant its own" {
    mkdir -p "$game"
    printf '{"assets": [{"name": "D2GL.v9.zip", "browser_download_url": "https://get.example/D2GL.v9.zip"}]}' |
        serve https://api.github.com/repos/bayaraa/d2gl/releases/latest
    (cd "$BATS_TEST_TMPDIR" && printf glide >glide3x.dll && zip -q d2gl.zip glide3x.dll)
    serve https://get.example/D2GL.v9.zip <"${BATS_TEST_TMPDIR}/d2gl.zip"
    run launcher 'run_tweak D2GL "${dir}/tweaks/d2gl.sh"'
    [ "$status" -eq 0 ]
    rm -r "${STUB}/web" "${game}/glide3x.dll"
    mkdir "${STUB}/web"
    run launcher 'run_tweak D2GL "${dir}/tweaks/d2gl.sh"'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/glide3x.dll")" = glide ]
    touch "${game}/D2Sigma.dll"
    run launcher 'run_tweak D2GL "${dir}/tweaks/d2gl.sh"'
    [ "$status" -ne 0 ]
}
