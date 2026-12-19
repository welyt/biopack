#!/usr/bin/env bash
# Source this file in Bash for immediate access. --cli-only leaves shell profiles unchanged.
install_biopack() (
    set -euo pipefail
    fail() { printf 'BioPack: %s\n' "$*" >&2; exit 1; }
    [[ $(uname -sm) == 'Linux x86_64' ]] || fail 'Requires Linux x86-64.'
    views=yes
    case ${1:-} in --views) shift;; --cli-only) views=no; shift;; esac
    (( $# <= 1 )) || fail "Usage: source install.sh [--cli-only|--views] [local-binary]"
    version=6.3.0
    digest=015a1e036f4d883a109f21fde91cfd2f0b006c86aaa7f5c4241609d034c2b947
    if [[ $views == yes && $version != 6.* ]]; then fail 'Automatic readers require a 6.x installer.'; fi
    root=${HOME:?}/.local
    dir=$root/share/biopack/$version
    link=$root/bin/biopack
    dest=$dir/bin/biopack
    if [[ ${1:-} == --uninstall ]]; then
        [[ -L $link && $(readlink "$link") == "$dest" && ! -L $dir && ! -L $dir/bin &&
            -f $dest && ! -L $dest && -O $dest ]] || fail "No matching managed installation at $link"
        local installed
        installed=$(sha256sum < "$dest")
        [[ ${installed%% *} == "$digest" ]] || fail "Modified binary at $dest. Nothing removed."
        biopack_configure_readers disable
        runner=$root/bin/biopack-run
        if [[ -f $runner && ! -L $runner && -O $runner ]] && grep -Fxq "# BioPack managed analysis launcher v1" "$runner"; then unlink "$runner"; fi
        unlink "$link"
        unlink "$dest"
        rmdir "$dir/bin" "$dir" 2>/dev/null || true
        echo "Removed BioPack $version. Archives, view state and cached runtimes retained."
        exit 0
    fi
    previous=
    mkdir -p -- "$root/bin" "$root/share/biopack"
    if [[ -e $link || -L $link ]]; then
        [[ -L $link ]] || fail "$link already exists. No files replaced."
        target=$(readlink "$link")
        case "$target" in
            "$dest") ;;
            "$root/share/biopack/3.0.0/bin/biopack") previous=$target ;;
            "$root/share/biopack/"*)
                [[ ${target#"$root/share/biopack/"} =~ ^[456]\.[0-9]+\.[0-9]+/bin/biopack$ ]] || fail "Unmanaged link at $link"
                previous=$target ;;
            *) fail "Unmanaged link at $link" ;;
        esac
    fi
    tmp=$(mktemp -d "$root/share/biopack/.install.XXXXXXXX")
    trap 'rm -rf -- "$tmp"' EXIT
    runner=$root/bin/biopack-run
    runner_tag='# BioPack managed analysis launcher v1'
    if [[ -L $runner || ( -e $runner && ( ! -f $runner || ! -O $runner ) ) ]] ||
       { [[ -f $runner ]] && ! grep -Fxq "$runner_tag" "$runner"; }; then
        fail "Refusing to replace an unmanaged $runner"
    fi
    cat > "$tmp/biopack-run" <<'LAUNCH'
#!/usr/bin/env bash
# BioPack managed analysis launcher v1
set -euo pipefail
bp=${HOME:?}/.local/bin/biopack
usage() {
    echo 'Usage: biopack-run [-r REF] [-t N] [--view ARCHIVE] [--] PROGRAM [ARGS...]
  biopack-run samtools view -c study.bp::wgs.bam
  biopack-run bwa mem ref.fa study.bp::R1.fastq.gz study.bp::R2.fastq.gz
  biopack-run --view project.bp -- python3 analyze.py
Selected archive inputs are temporary files under TMPDIR. Write results outside them.'
}
die(){ echo "biopack-run: $*" >&2; exit 2; }
view= ref= threads=8
while (( $# )); do
    case $1 in
        --help|-h) usage; exit 0;;
        --) shift; break;;
        -r|--reference|--view|-t|--threads)
            [[ -n ${2:-} ]] || die "missing value for $1"
            case $1 in
                --view) view=$2;;
                -r|--reference) ref=$2;;
                *) threads=$2;;
            esac
            shift 2;;
        *) break;;
    esac
done
(( $# )) || { usage >&2; exit 2; }
[[ $threads =~ ^[1-9][0-9]*$ ]] || die 'invalid thread count'
tool=$1; shift
argv=("$@")
members=()
indices=()
names=()
prefixes=()
archive=
for i in "${!argv[@]}"; do
    path=${argv[i]}; prefix=
    if [[ $path == --*=* ]]; then prefix=${path%%=*}=; path=${path#*=}; fi
    [[ $path == *.bp::* && ! -e $path && ! -L $path ]] || continue
    file=${path%%.bp::*}.bp
    name=${path#*.bp::}
    [[ -f $file ]] || die "archive not found: $file"
    [[ -z $archive || $archive == "$file" ]] || die 'use one archive per invocation'
    archive=$file
    case /$name/ in
        *//*|*/../*|*/./*|*\**|*\?*|*\[*|*$'\n'*|*/-*) die "expected an exact relative input path: $name";;
    esac
    # Resolve a unique basename to the actual member before restoring several files.
    exact=$("$bp" info "$archive" -p "$name")
    [[ $exact == "$name" || ( $name != */* && $exact == */"$name" ) ]] ||
        die "specify a single input file (see biopack info $archive --tree)"
    case /$exact/ in
        *//*|*/../*|*/./*|*\**|*\?*|*\[*|*$'\n'*|*/-*) die 'invalid archive input';;
    esac
    name=$exact
    found=no
    for item in "${members[@]}"; do
        if [[ $item == "$name" ]]; then found=yes; break; fi
    done
    if [[ $found == no ]]; then members+=("$name"); fi
    indices+=("$i"); names+=("$name"); prefixes+=("$prefix")
done
if [[ -n $view ]]; then
    [[ -z $archive && -z $ref ]] || die 'use --view only for published views'
    exec "$bp" activate "$view" -- "$tool" "${argv[@]}"
fi
if [[ -z $archive ]]; then
    [[ -z $ref ]] || die 'use -r with archive.bp::input'
    exec "$bp" activate --auto -- "$tool" "${argv[@]}"
fi
base=$(cd -P -- "${TMPDIR:-/tmp}" && pwd -P)
scratch=$(mktemp -d -- "$base/biopack-run.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
opts=(-t "$threads")
if [[ -n $ref ]]; then opts+=(-r "$ref"); fi
if (( ${#members[@]} == 1 )); then
    output=$scratch/${members[0]##*/}
else
    output=$scratch
fi
echo "BioPack: preparing ${#members[@]} temporary input(s) from $archive in $scratch" >&2
"$bp" unpack "$archive" "${opts[@]}" -o "$output" -p "${members[@]}" >&2
prepared=()
for j in "${!indices[@]}"; do
    input=$output
    if (( ${#members[@]} > 1 )); then input=$scratch/${names[j]}; fi
    [[ -f $input && ! -L $input ]] || die "not a regular archive input: ${names[j]}"
    prepared+=("$input")
    argv[${indices[j]}]=${prefixes[j]}$input
done
# Remove only restored inputs once the tool may have written sidecar files.
cleanup_inputs() {
    local file
    for file in "${prepared[@]}"; do
        if [[ $(realpath -e -- "$file" 2>/dev/null || :) == "$file" ]]; then
            rm -f -- "$file" || :
        fi
    done
    find -P "$scratch" -depth -type d -empty -delete 2>/dev/null || :
    if [[ -d $scratch ]]; then echo "BioPack: additional tool output retained in $scratch" >&2; fi
}
trap cleanup_inputs EXIT
"$bp" activate --auto -- "$tool" "${argv[@]}"
LAUNCH
    bash -n "$tmp/biopack-run"
    chmod 755 "$tmp/biopack-run"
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
    mv -T "$tmp/biopack-run" "$runner"
    if [[ $views == yes ]]; then
        "$dest" activate --help | grep -F -- '--auto' >/dev/null || fail 'Missing automatic reader support.'
        "$dest" doctor --view
        biopack_configure_readers enable
    fi
    echo "Installed at $link"
    if [[ $views == no && $(command -v biopack || true) != "$link" ]]; then
        echo 'For a new shell, add ~/.local/bin to PATH or use ~/.local/bin/biopack.'
    fi
)

biopack_configure_readers() (
    set -eu
    umask 077
    rc=$HOME/.bashrc
    config=$HOME/.local/share/biopack/readers.bash
    line='if [[ -r "$HOME/.local/share/biopack/readers.bash" ]]; then source "$HOME/.local/share/biopack/readers.bash"; fi # BioPack FASTQ readers'
    marker='# BioPack managed Bash readers v1'
    if [[ -L $rc || ( -e $rc && ( ! -f $rc || ! -O $rc ) ) ]]; then
        echo "Cannot safely edit $rc" >&2; exit 1
    fi
    if [[ -L $config || ( -e $config && ( ! -f $config || ! -O $config ) ) ]]; then
        echo "Unexpected reader configuration at $config" >&2; exit 1
    fi
    if [[ -f $config ]] && ! grep -Fxq "$marker" "$config"; then
        echo "Refusing to replace an unmanaged $config" >&2; exit 1
    fi
    if [[ $1 == disable ]]; then
        if [[ -f $rc ]] && grep -Fxq "$line" "$rc"; then
            temp=$(mktemp "$HOME/.biopack-rc.XXXXXXXX")
            trap 'rm -f -- "$temp"' EXIT
            grep -Fxv "$line" "$rc" >"$temp" || [[ $? == 1 ]] || exit 1
            chmod --reference="$rc" "$temp"
            mv -T "$temp" "$rc"
        fi
        if [[ -f $config ]]; then unlink "$config"; fi
        exit 0
    fi
    temp=$(mktemp "$HOME/.local/share/biopack/.readers.XXXXXXXX")
    trap 'rm -f -- "$temp"' EXIT
    cat > "$temp" <<'READERS'
# BioPack managed Bash readers v1
if [[ :$PATH: != *":$HOME/.local/bin:"* ]]; then export PATH="$HOME/.local/bin:$PATH"; fi
function __biopack_read_fastq {
    local tool=${FUNCNAME[1]} arg path use_view=no
    for arg in "$@"; do
        path=$arg
        if [[ $arg == --*=* ]]; then path=${arg#*=}; fi
        if [[ $path == *.bp::* && ! -e $path && ! -L $path ]]; then
            "$HOME/.local/bin/biopack-run" "$tool" "$@"
            return $?
        fi
        if [[ -L $path && ( $path == *.fq.gz || $path == *.fastq.gz || ! -e $path ) ]]; then use_view=yes; fi
    done
    if [[ $use_view == yes ]]; then
        "$HOME/.local/bin/biopack" activate --auto -- "$tool" "$@"
        return $?
    fi
    command "$tool" "$@"
}
READERS
    # Validate each optional reader before writing a literal function name.
    extra=()
    if [[ -n ${BIOPACK_READERS:-} ]]; then
        [[ $BIOPACK_READERS != *$'\n'* ]] || exit 1
        read -r -a extra <<< "$BIOPACK_READERS"
        for tool in "${extra[@]}"; do
            if [[ ! $tool =~ ^[a-zA-Z_][a-zA-Z0-9_.-]*$ || $tool == biopack* || $tool == __biopack* ]] ||
                [[ $(type -t "$tool" || :) =~ ^(builtin|keyword)$ ]]; then
                echo "Invalid extra reader name: $tool" >&2; exit 1
            fi
        done
    fi
    for tool in zcat gzip gunzip cat seqkit seqtk samtools tabix bcftools fastqc fastp bwa minimap2 cutadapt "${extra[@]}"; do
        printf 'if type -P %s >/dev/null && ! declare -F %s >/dev/null && ! alias %s >/dev/null 2>&1; then function %s { __biopack_read_fastq "$@"; }; __biopack_bound_readers+=(%s); fi\n' "$tool" "$tool" "$tool" "$tool" "$tool" >> "$temp"
    done
    bash -n "$temp"
    mv -T "$temp" "$config"
    if [[ ! -f $rc ]] || ! grep -Fxq "$line" "$rc"; then
        if [[ -s $rc && -n $(tail -c 1 "$rc") ]]; then printf '\n' >> "$rc"; fi
        printf '%s\n' "$line" >> "$rc"
    fi
)

if [[ ${BASH_SOURCE[0]:-} != "$0" && -n ${BASH_SOURCE[0]:-} ]]; then
    # Execute installation with its own errexit context, even if sourced in an if.
    bash "${BASH_SOURCE[0]}" "$@" || return 1
    if [[ ${1:-} != --cli-only && ${1:-} != --disable-views && ${1:-} != --uninstall ]]; then
        source "$HOME/.local/share/biopack/readers.bash"
    elif [[ ${1:-} == --disable-views || ${1:-} == --uninstall ]]; then
        biopack_unload_readers() {
            local tool
            for tool in "${__biopack_bound_readers[@]}"; do
                if [[ $(declare -f "$tool") == *'__biopack_read_fastq "$@"'* ]]; then unset -f "$tool"; fi
            done
            unset __biopack_bound_readers
            unset -f __biopack_read_fastq
        }
        biopack_unload_readers
        unset -f biopack_unload_readers
        hash -r
    fi
    unset -f install_biopack biopack_configure_readers
elif [[ ${1:-} == --disable-views ]]; then
    biopack_configure_readers disable
else
    set -e
    install_biopack "$@"
    if [[ ${1:-} != --cli-only && ${1:-} != --uninstall ]]; then
        echo 'For other open terminals run: source "$HOME/.local/share/biopack/readers.bash"'
    fi
fi
