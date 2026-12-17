#!/usr/bin/env bash
# Installs D2GL of bayaraa for Diablo II alone.
set -euo pipefail

fetch() {
    curl --proto '=https' --proto-redir '=https' -fsSL "$@"
}

# The tested release with the sha256 of its zip. D2GL_VERSION names another,
# checked against the sha256 its release lists. Releases before mid-2025 list none.
tested=v1.3.3
version="${D2GL_VERSION:-$tested}"
if [[ ! $version =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo 'D2GL_VERSION is a release, such as v1.3.3.' >&2
    exit 1
fi
# Median XL brings its own D2GL, which an update would list as changed.
if [[ -f ${D2_DIR}/D2Sigma.dll ]]; then
    echo 'Median XL brings D2GL.' >&2
    exit 1
fi
zip="${D2_CACHE}/d2gl-${version}.zip"
if [[ ! -f $zip ]]; then
    name="D2GL.${version}.zip"
    if [[ $version == "$tested" ]]; then
        sum=33862ab74f314f9e72f992dd8850f8bfd0d6533ef0e4a0015867fc6524125ea2
    else
        sum="$(fetch "https://api.github.com/repos/bayaraa/d2gl/releases/tags/${version}" |
            jq -r --arg name "$name" '.assets[] | select(.name == $name) | .digest // "" | ltrimstr("sha256:")')"
    fi
    fetch -o "${zip}.part" "https://github.com/bayaraa/d2gl/releases/download/${version}/${name}"
    [[ -z $sum ]] || echo "${sum}  ${zip}.part" | sha256sum -c --quiet
    mv -f "${zip}.part" "$zip"
fi
unzip -qo "$zip" -x '*.md' -d "$D2_DIR"
echo 'Starts with the launch option -3dfx, the default.'
echo 'Ctrl+O opens its settings in the game.'
