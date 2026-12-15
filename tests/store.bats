#!/usr/bin/env bats
# shellcheck disable=SC2016  # launcher runs the code it is given, in a shell of its own

setup() {
    # shellcheck source=tests/helper.bash
    source "${BATS_TEST_DIRNAME}/helper.bash"
    setup_launcher
    game="${d2}/bin/diablo2"
    mkdir -p "$game"
}

sum() {
    printf '%s' "$1" | sha1sum | cut -c1-40
}

@test "an update downloads only what the store lacks" {
    publish_mxl 1.0 a.mpq=alpha b.dll=beta
    run launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/a.mpq")" = alpha ]
    [ "$(cat "${game}/d2launcher-patch.version")" = 1.0 ]
    publish_mxl 1.1 a.mpq=alpha b.dll=gamma
    : >"${STUB}/requests"
    run launcher 'fetch_manifest && store_version 1.1'
    [ "$status" -eq 0 ]
    run grep -c '^https://get.example/' "${STUB}/requests"
    [ "$output" -eq 1 ]
}

@test "a file the game holds already is taken from there" {
    printf 'alpha' >"${game}/a.mpq"
    publish_mxl 1.0 a.mpq=alpha
    run launcher 'fetch_manifest && store_version 1.0'
    [ "$status" -eq 0 ]
    run grep -c '^https://get.example/' "${STUB}/requests"
    [ "$output" -eq 0 ]
    [ "$(cat "${d2}/patches/files/$(sum alpha)")" = alpha ]
}

@test "a download that does not match its sha1 stays out of the store" {
    publish_mxl 1.0 a.mpq=alpha
    printf 'tampered' | serve https://get.example/1.0/a.mpq
    run launcher 'fetch_manifest && store_version 1.0'
    [ "$status" -ne 0 ]
    [ ! -e "${d2}/patches/files/$(sum alpha)" ]
    [ ! -e "${d2}/patches/1.0.sha1" ]
}

@test "a manifest that names a path is refused" {
    jq -n --arg s "$(sum x)" '{tag: "1.0", files: [{name: "../evil.dll", sha1: $s, url: "https://get.example/x"}]}' |
        serve https://launcher.median-xl.com/mxl/release/public/manifest
    run launcher fetch_manifest
    [ "$status" -ne 0 ]
    jq -n '{tag: "null", files: []}' | serve https://launcher.median-xl.com/mxl/release/public/manifest
    run launcher fetch_manifest
    [ "$status" -ne 0 ]
}

@test "a manifest that names a file ending in a space is refused" {
    jq -n --arg s "$(sum x)" '{tag: "1.0", files: [{name: "a.dll ", sha1: $s, url: "https://get.example/x"}]}' |
        serve https://launcher.median-xl.com/mxl/release/public/manifest
    run launcher fetch_manifest
    [ "$status" -ne 0 ]
}

@test "Check for Updates writes nothing from a manifest that names a path" {
    printf 'evil' | serve https://get.example/x
    jq -n --arg s "$(sum evil)" '{tag: "1.0", files: [{name: "../evil.dll", sha1: $s, url: "https://get.example/x"}]}' |
        serve https://launcher.median-xl.com/mxl/release/public/manifest
    answer 0
    run launcher 'newest_mxl false'
    [ "$status" -eq 1 ]
    grep -q 'Median XL server unreachable' "${STUB}/calls"
    [ ! -e "${d2}/bin/evil.dll" ]
    [ ! -e "${game}/d2launcher-patch.version" ]
}

@test "a file that fails its read back leaves the version as it is" {
    publish_mxl 1.0 a.mpq=alpha
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    publish_mxl 1.1 a.mpq=beta
    launcher 'fetch_manifest && store_version 1.1'
    printf 'rotten' >"${d2}/patches/files/$(sum beta)"
    run launcher 'apply_version 1.1'
    [ "$status" -eq 1 ]
    grep -q 'Median XL 1.1 installation failed' "${STUB}/calls"
    [ "$(cat "${game}/d2launcher-patch.version")" = 1.0 ]
}

@test "a file you changed stays, unless you replace it, and what a version drops goes" {
    publish_mxl 1.0 ddraw.dll=mxl old.mpq=old
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    printf 'mine' >"${game}/ddraw.dll"
    publish_mxl 1.1 ddraw.dll=mxl-2 new.mpq=new
    answer 0
    run launcher 'fetch_manifest && store_version 1.1 && apply_version 1.1'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/ddraw.dll")" = mine ]
    [ "$(cat "${game}/new.mpq")" = new ]
    [ ! -e "${game}/old.mpq" ]
    grep -q 'They differ from Median XL 1.1' "${STUB}/calls"
    answer 1 Replace
    run launcher 'apply_version 1.1'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/ddraw.dll")" = mxl-2 ]
    [ "$(cat "${d2}"/backup/median-xl-*/ddraw.dll)" = mine ]
}

@test "a file a tweak added that a version brings is yours, and Diablo II's own is replaced" {
    mkdir -p "${BATS_TEST_TMPDIR}/d2"
    printf 'd2' >"${BATS_TEST_TMPDIR}/d2/Game.exe"
    rmdir "$game"
    launcher "copy_game ${BATS_TEST_TMPDIR}/d2"
    publish_mxl 1.0 a.mpq=alpha
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    printf 'tweak' >"${game}/ddraw.ini"
    publish_mxl 1.1 a.mpq=alpha ddraw.ini=mxl Game.exe=mxl
    answer 0
    run launcher 'fetch_manifest && store_version 1.1 && apply_version 1.1'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/ddraw.ini")" = tweak ]
    [ "$(cat "${game}/Game.exe")" = mxl ]
    grep 'Keep changed files' "${STUB}/calls" | grep -q ddraw.ini
    run grep -c Game.exe "${STUB}/calls"
    [ "$output" -eq 0 ]
}

@test "a file keep names is never asked for, replaced or removed, and comes back when it is gone" {
    publish_mxl 1.0 ddraw.dll=mxl d2gl.json=mxl old.mpq=old
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    printf 'mine' >"${game}/ddraw.dll"
    rm "${game}/d2gl.json"
    publish_mxl 1.1 ddraw.dll=mxl-2 d2gl.json=mxl-2
    run launcher 'keep=(DDRAW.DLL d2gl.json old.mpq) && fetch_manifest && store_version 1.1 && apply_version 1.1'
    [ "$status" -eq 0 ]
    run grep -c 'Keep changed files' "${STUB}/calls"
    [ "$output" -eq 0 ]
    [ "$(cat "${game}/ddraw.dll")" = mine ]
    [ "$(cat "${game}/d2gl.json")" = mxl-2 ]
    [ "$(cat "${game}/old.mpq")" = old ]
    [ "$(cat "${game}/d2launcher-patch.version")" = 1.1 ]
}

@test "a reinstall that only meets kept files succeeds" {
    publish_mxl 1.0 a.mpq=alpha
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    printf 'mine' >"${game}/a.mpq"
    run launcher 'keep=(a.mpq) && apply_version 1.0'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/a.mpq")" = mine ]
}

@test "a file with a space in its name is updated, and kept when you changed it" {
    publish_mxl 1.0 'Diablo II.exe=old' 'Game Data.dll=old'
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    printf 'mine' >"${game}/Game Data.dll"
    publish_mxl 1.1 'Diablo II.exe=new' 'Game Data.dll=new'
    answer 0
    run launcher 'fetch_manifest && store_version 1.1 && apply_version 1.1'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/Diablo II.exe")" = new ]
    [ "$(cat "${game}/Game Data.dll")" = mine ]
}

@test "Cancel at the question leaves the game as it is" {
    publish_mxl 1.0 ddraw.dll=mxl
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    printf 'mine' >"${game}/ddraw.dll"
    publish_mxl 1.1 ddraw.dll=mxl-2
    answer 1
    run launcher 'fetch_manifest && store_version 1.1 && apply_version 1.1'
    [ "$status" -ne 0 ]
    [ "$(cat "${game}/ddraw.dll")" = mine ]
    [ "$(cat "${game}/d2launcher-patch.version")" = 1.0 ]
}

@test "4.x zips move into the store, and the installed version gets its list" {
    mkdir -p "${d2}/patches" "${BATS_TEST_TMPDIR}/zip"
    printf 'alpha' >"${BATS_TEST_TMPDIR}/zip/a.mpq"
    printf 'beta' >"${BATS_TEST_TMPDIR}/zip/b dll.dll"
    (cd "${BATS_TEST_TMPDIR}/zip" && zip -q0 "${d2}/patches/d2launcher-mxl-2.14.6.zip" a.mpq 'b dll.dll')
    echo d2launcher-mxl-2.14.6 >"${game}/d2launcher-patch.version"
    run launcher migrate_patches
    [ "$status" -eq 0 ]
    [ ! -e "${d2}/patches/d2launcher-mxl-2.14.6.zip" ]
    [ "$(cat "${d2}/patches/files/$(sum beta)")" = beta ]
    printf '%s  %s\n' "$(sum alpha)" a.mpq "$(sum beta)" 'b dll.dll' | cmp - "${d2}/patches/2.14.6.sha1"
    cmp "${d2}/patches/2.14.6.sha1" "${game}/d2launcher-patch.sha1"
    run launcher installed_tag
    [ "$output" = 2.14.6 ]
}

@test "Median XL off brings back Diablo II, backs up what you changed, keeps yours and kept, and on again needs no server" {
    printf 'd2' >"${game}/Game.exe"
    printf 'tweak' >"${game}/ddraw.ini"
    launcher 'store_base "$game"'
    publish_mxl 1.0 Game.exe=mxl D2Sigma.dll=mxl a.mpq=alpha k.dll=mxl
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    printf 'mine' >"${game}/a.mpq"
    run launcher 'keep=(k.dll) && remove_version'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/Game.exe")" = d2 ]
    [ "$(cat "${game}/ddraw.ini")" = tweak ]
    [ "$(cat "${game}/k.dll")" = mxl ]
    [ ! -e "${game}/D2Sigma.dll" ]
    [ ! -e "${game}/a.mpq" ]
    [ ! -e "${game}/d2launcher-patch.sha1" ]
    [ "$(cat "${d2}"/backup/median-xl-*/a.mpq)" = mine ]
    run ls "${d2}"/backup/median-xl-*
    [ "$output" = a.mpq ]
    jq -n '{}' | serve https://launcher.median-xl.com/mxl/release/public/manifest
    run launcher ready_mxl
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/Game.exe")" = mxl ]
    [ "$(cat "${game}/d2launcher-patch.version")" = 1.0 ]
}

@test "a game folder that is gone comes back from the store, and pruning keeps Diablo II" {
    printf 'd2' >"${game}/Diablo II.exe"
    launcher 'store_base "$game"'
    publish_mxl 1.0 a.mpq=alpha
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0 && prune_store'
    rm -r "$game"
    answer 0
    run launcher ready_game
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/Diablo II.exe")" = d2 ]
}

@test "a long backup with Median XL stays out of the store" {
    mkdir -p "${d2}/backup"
    printf 'mxl' >"${game}/D2Sigma.dll"
    (cd "$game" && seq -f 'file%g.txt' 5000 | xargs touch)
    tar -cf "${d2}/backup/diablo2.tar" -C "${d2}/bin" diablo2
    run launcher migrate_vanilla
    [ "$status" -eq 0 ]
    [ ! -e "${d2}/patches/diablo2.list" ]
    [ -e "${d2}/backup/diablo2.tar" ]
}

@test "Diablo II alone moves into one folder, and a backup without Median XL into the store" {
    local vanilla="${d2}/bin/diablo2-vanilla"
    printf 'mxl' >"${game}/D2Sigma.dll"
    mkdir -p "${vanilla}/save" "${d2}/backup"
    printf 'd2' >"${vanilla}/Game.exe"
    printf 'hero' >"${vanilla}/save/hero.d2s"
    tar -cf "${d2}/backup/diablo2.tar" -C "${d2}/bin" diablo2
    tar -cf "${d2}/backup/diablo2-vanilla.tar" -C "${d2}/bin" diablo2-vanilla
    answer 1
    run launcher migrate_vanilla
    [ "$status" -eq 0 ]
    [ -e "${d2}/backup/diablo2.tar" ]
    [ ! -e "${d2}/backup/diablo2-vanilla.tar" ]
    [ "$(cut -c43- "${d2}/patches/diablo2.list")" = Game.exe ]
    [ -d "$vanilla" ]
    answer 0
    run launcher migrate_vanilla
    [ "$status" -eq 0 ]
    [ ! -e "$vanilla" ]
    [ "$(cat "${game}/save/hero.d2s")" = hero ]
}

@test "a broken 4.x zip stays where it is" {
    mkdir -p "${d2}/patches"
    printf 'no zip' >"${d2}/patches/d2launcher-mxl-1.0.zip"
    run launcher migrate_patches
    [ "$status" -eq 0 ]
    grep -q 'Median XL 1.0 migration failed' "${STUB}/calls"
    [ -e "${d2}/patches/d2launcher-mxl-1.0.zip" ]
    [ ! -e "${d2}/patches/1.0.sha1" ]
}

@test "the store keeps the three newest versions and the installed one" {
    local tag
    for tag in 1.0 1.1 1.2 1.3 1.4; do
        publish_mxl "$tag" "v.mpq=${tag}"
        launcher "fetch_manifest && store_version ${tag}"
    done
    launcher 'install_version 1.0 && prune_store'
    run launcher versions
    [ "${lines[*]}" = '1.4 1.3 1.2 1.0' ]
    [ ! -e "${d2}/patches/files/$(sum 1.1)" ]
    [ -e "${d2}/patches/files/$(sum 1.0)" ]
}

@test "a Diablo II file a version drops comes back from the store" {
    printf 'd2' >"${game}/binkw32.dll"
    launcher 'store_base "$game"'
    publish_mxl 1.0 binkw32.dll=mxl a.mpq=alpha
    launcher 'fetch_manifest && store_version 1.0 && install_version 1.0'
    publish_mxl 1.1 a.mpq=alpha
    run launcher 'fetch_manifest && store_version 1.1 && install_version 1.1'
    [ "$status" -eq 0 ]
    [ "$(cat "${game}/binkw32.dll")" = d2 ]
}

@test "Median XL off without its file list stops with a way out" {
    echo 2.14.6 >"${game}/d2launcher-patch.version"
    run launcher 'median_xl=false && ready_mxl'
    [ "$status" -eq 1 ]
    grep -q 'Median XL removal failed' "${STUB}/calls"
}

@test "Diablo II alone without a backup goes into the store from its folder, and saves of the same name into the backup" {
    local vanilla="${d2}/bin/diablo2-vanilla"
    printf 'mxl' >"${game}/D2Sigma.dll"
    mkdir -p "${vanilla}/save" "${game}/save"
    printf 'd2' >"${vanilla}/Game.exe"
    printf 'hero' >"${vanilla}/save/hero.d2s"
    printf 'vanilla' >"${vanilla}/save/twin.d2s"
    printf 'shared' >"${game}/save/twin.d2s"
    answer 0
    run launcher migrate_vanilla
    [ "$status" -eq 0 ]
    [ "$(cut -c43- "${d2}/patches/diablo2.list")" = Game.exe ]
    [ ! -e "$vanilla" ]
    [ "$(cat "${game}/save/hero.d2s")" = hero ]
    [ "$(cat "${game}/save/twin.d2s")" = shared ]
    [ "$(cat "${d2}"/backup/diablo2-vanilla-save-*/twin.d2s)" = vanilla ]
}
