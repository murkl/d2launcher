#!/usr/bin/env bats
# shellcheck disable=SC2016  # launcher runs the code it is given, in a shell of its own

setup() {
    # shellcheck source=tests/helper.bash
    source "${BATS_TEST_DIRNAME}/helper.bash"
    setup_launcher
    game="${d2}/bin/diablo2"
}

# A Wine that reports wine-new, on the stubbed web and pinned by the launcher.
publish_wine() {
    local new="${BATS_TEST_TMPDIR}/new" sum
    mkdir -p "${new}/wine-new/bin"
    printf '#!/usr/bin/env bash\n[[ ${1:-} != --version ]] || exec echo wine-new\nexec %q "$@"\n' \
        "${BATS_TEST_DIRNAME}/stub/wine" >"${new}/wine-new/bin/wine"
    chmod +x "${new}/wine-new/bin/wine"
    tar -cJf "${new}.tar.xz" -C "$new" wine-new
    serve https://get.example/wine.tar.xz <"${new}.tar.xz"
    sum="$(sha256sum "${new}.tar.xz")"
    pin_wine https://get.example/wine.tar.xz "${sum%% *}" wine-new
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

@test "Diablo II alone keeps its saves in Saved Games, before 1.14 in the game folder" {
    mkdir -p "$game"
    printf 'median_xl=false\n' >"${d2}/d2launcher.conf"
    run launcher 'read_settings "$conf" && saves'
    [ "$output" = "${d2}/wineprefix/drive_c/users/player/Saved Games/Diablo II" ]
    touch "${game}/D2Client.dll"
    run launcher 'read_settings "$conf" && saves'
    [ "$output" = "${game}/save" ]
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

@test "a bundled Wine of another version gives way, after the savegames are saved" {
    local saves="${d2}/wineprefix/drive_c/users/steamuser/AppData/Roaming/MedianXL"
    fake_wine
    STUB_WINE_VERSION=wine-old run launcher 'run_wine wineboot --init'
    mkdir -p "${saves}/save"
    printf 'hero' >"${saves}/save/hero.d2s"
    publish_wine
    : >"${STUB}/wine"
    STUB_WINE_VERSION=wine-old run launcher ready_wine
    [ "$status" -eq 0 ]
    [ "$(STUB_WINE_VERSION=wine-old "${d2}/bin/wine/bin/wine" --version)" = wine-new ]
    run unzip -p "${d2}"/backup/d2launcher-mxl-save-*.zip save/hero.d2s
    [ "$output" = hero ]
    grep -qx 'arg=--update' "${STUB}/wine"
    grep -q 'launcher  Wine: wine-new at ' "${d2}/logs/d2launcher.log"
}
