#!/usr/bin/env bash
# Install only the static Linux reader/writer. No shell profile edits.
install_biopack() (
    set -euo pipefail
    fail() { printf 'BioPack: %s\n' "$*" >&2; exit 1; }
    [[ $(uname -sm) == 'Linux x86_64' ]] || fail 'Requires Linux x86-64.'
    (( $# <= 1 )) || fail 'Usage: bash install.sh [local-binary]'
    version=5.0.0
    digest=6f507d6e8a82e96e894a3c7028c1a7b9f6ce7f68fc06bfcc70e053f614010013
    root=${HOME:?}/.local
    dir=$root/share/biopack/$version
    link=$root/bin/biopack
    dest=$dir/bin/biopack
    previous=
    mkdir -p -- "$root/bin" "$root/share/biopack"
    if [[ -e $link || -L $link ]]; then
        [[ -L $link ]] || fail "$link already exists. No files replaced."
        target=$(readlink "$link")
        case "$target" in
            "$dest") ;;
            "$root/share/biopack/3.0.0/bin/biopack") previous=$target ;;
            "$root/share/biopack/4."*|"$root/share/biopack/5."*)
                [[ ${target#"$root/share/biopack/"} =~ ^[45]\.[0-9]+\.[0-9]+/bin/biopack$ ]] || fail "Unmanaged link at $link"
                previous=$target ;;
            *) fail "Unmanaged link at $link" ;;
        esac
    fi
    tmp=$(mktemp -d "$root/share/biopack/.install.XXXXXXXX")
    trap 'rm -rf -- "$tmp"' EXIT
    mkdir -p "$tmp/app/bin"
    file="$tmp/app/bin/biopack"
    url="https://github.com/welyt/biopack/releases/download/v$version/biopack"
    if (( $# )); then
        cp -- "$1" "$file"
    elif command -v curl >/dev/null; then
        curl -fSsL --proto '=https' --retry 3 -o "$file" "$url"
    elif command -v wget >/dev/null; then
        wget --https-only --tries=3 -O "$file" "$url"
    else
        fail 'Install curl or wget, or run bash install.sh ./biopack offline.'
    fi
    check_binary() {
        [[ -f $1 && ! -L $1 ]] || fail "Invalid binary at $1"
        local actual
        actual=$(sha256sum < "$1")
        [[ ${actual%% *} == "$digest" ]] || fail "Checksum mismatch at $1"
    }
    check_binary "$file"
    chmod 755 "$file"
    if [[ -e $dir || -L $dir ]]; then
        [[ -d $dir && ! -L $dir && ! -L $dir/bin ]] || fail "Unexpected installation at $dir"
        check_binary "$dest"
    else
        mv -T "$tmp/app" "$dir"
    fi
    "$dest" --version
    if [[ ! -L $link ]]; then
        ln -sT "$dest" "$link"
    elif [[ -n "$previous" && $(readlink "$link") == "$previous" ]]; then
        ln -s "$dest" "$tmp/link"
        mv -T "$tmp/link" "$link"
        echo "Previous reader retained at $previous"
    fi
    echo "Installed at $link"
    if [[ $(command -v biopack || true) != "$link" ]]; then
        echo 'For a new shell, add ~/.local/bin to PATH or use ~/.local/bin/biopack.'
    fi
)
install_biopack "$@"
