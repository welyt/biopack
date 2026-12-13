#!/usr/bin/env bash
# Install the verified Linux bundle for the current user.
install_biopack() (
    set -euo pipefail
    fail() { printf 'BioPack: %s\n' "$*" >&2; exit 1; }
    [[ $(uname -sm) == 'Linux x86_64' ]] || fail 'Requires Linux x86-64 with glibc 2.34 or newer.'
    for tool in curl sha256sum tar gzip mktemp; do
        command -v "$tool" >/dev/null || fail "Missing dependency: $tool"
    done
    version=3.0.0
    name=biopack-$version-linux-x86_64
    digest=bfceeefa1bd7a5249031204a8c1cfa807b9f9a78230f0fd744eb515cad6de854
    root=${HOME:?}/.local
    dir=$root/share/biopack/$version
    link=$root/bin/biopack
    if [[ -e $link || -L $link ]]; then
        [[ -L $link && $(readlink "$link") == "$dir/bin/biopack" ]] ||
            fail "$link already exists. No files replaced."
    fi
    mkdir -p "$root/bin" "$root/share/biopack"
    tmp=$(mktemp -d "$root/share/biopack/.install.XXXXXXXX")
    trap 'rm -rf -- "$tmp"' EXIT
    cd "$tmp"
    echo "Downloading BioPack $version..."
    curl -fSsL --proto '=https' --retry 3 -o bundle.tar.gz \
        "https://github.com/welyt/biopack-releases/releases/download/v$version/$name.tar.gz"
    printf '%s  bundle.tar.gz\n' "$digest" | sha256sum --check --quiet -
    tar --no-same-owner -xzf bundle.tar.gz
    bundle=$tmp/$name
    if [[ -e $dir || -L $dir ]]; then
        [[ -d $dir && ! -L $dir ]] && diff -qr --no-dereference "$bundle" "$dir" ||
            fail "Unexpected files in $dir. Existing installation preserved."
        bundle=$dir
    fi
    (cd "$bundle" && sha256sum --check --quiet SHA256SUMS)
    for exe in "$bundle"/bin/*; do
        [[ -x $exe ]] || fail "Cannot run $exe"
        libs=$(ldd "$exe" 2>&1) || fail "$libs"
        [[ $libs != *'not found'* ]] || fail "$libs"
    done
    "$bundle/bin/biopack" --version
    if [[ $bundle != "$dir" ]]; then mv -T "$bundle" "$dir"; fi
    if [[ ! -L $link ]]; then ln -sT "$dir/bin/biopack" "$link"; fi
    echo "Installed at $link"
    if [[ $(command -v biopack || true) != "$link" ]]; then
        echo 'To use biopack in this shell, run: export PATH="$HOME/.local/bin:$PATH"'
    fi
)
install_biopack
