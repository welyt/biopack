#!/usr/bin/env bash
# Source this file in Bash for immediate access. --cli-only leaves shell profiles unchanged.
# The default install enables the per-user reader service when supported.
# BIOPACK_NO_SERVICE=1 skips automatic startup. Manual stop persists across shells.
# Upgrades fully verify console projects. Include any other local archive trees
# with source install.sh --check-archives "/path/to/archives" before switching.
biopack_has_service() (
    set -o pipefail
    "$1" service --help </dev/null 2>/dev/null | grep -w enable >/dev/null
)

# NAME UCSC_ASSEMBLY GENOME_DIGEST BUNDLE_SHA256 DOWNLOAD_SHA256 FASTA_SHA256
biopack_official_references() {
    cat <<'PINS'
cow bosTau9 c10d1e5037343611 c1b94d8604e6b6a6a7f309dee7e6de0eab2adf71820310f6448db397aec3afc7 e2aeb7618184d06b1c798dac095cc711912adf59f642deaeba8a17a584236d29 a96a799e7d51a4212ae296ca45c75a2f7e74fdc6faaa493811e5ed62fb632e3f
dog canFam6 c845d94f98432d1b 4e7844b10986b339d60afd7b679559375054d4ed0e89eb359b693677fa2ac211 afa04bd592455bd3efaa8d96a7ca36114644fc0f9c348115b791b226f71f2771 7ce3885eca07ce4c12ba7f14d38e63b872b58e0851beb0ba2c1075f4e207af4b
fly dm6 fc3b26e1975fd2b9 b2a96f3b94cceddb916750902f243da9ffbc410a82c501d064809e1ea512fe90 2fcace3b24c50300d8ced6ad8fb465ac51cb4820cc20ad6ff801aabd7046aa82 2c211a6789ebaee418ecf9df847daee6d60e14d9b3377a2e55678890a212d7a9
human hs1 7053818a306fd809 e60c7b04d0e36f069018df652cf615656124f7884334b01598f3d6f6d4be6674 402413ddb5c328a31b776f898d8ccde35296e8b244e45e4daf60625b8d38e279 4b0b35cf6ba2cc4553e8bb8bbc3c53710c8467dec30948936823139f140a8859
mouse mm39 d15e6124e8a81e51 1deedd04be8e931fa3f82431e5f957271836358d7fcbe309479d150dc14456a7 e558d498b49ee50b2ae14262f65c55b0feae733e833d1f4f0da0c0b789fffe59 34a1e72bb3edce582b3d5ab40fc6082039ac24fd40cf6472d73a69284c60a2b4
rat rn7 84d7bea5c5b3ca64 88e59bbdbb43b20274f7249447577c9646476d50d8c1df5038fb6a172ad3e76d 6062bd0240af0cee10aafad4d88adaa1f7a4d0c9ddbd4587f4c7dbd132a149c4 96904dd4f449baac5f95286c67944f8104a06c9d765c4cb00380a9206564a9bd
worm ce11 caef164c9b2cfeb3 37eff38046fd69f3093f91d4471d2697bb30ce9d512dc56cadb8ef84c38156a6 4d9e449c80a412675a66db9bb256fafc5f46d685439b3a8b38c7c680bcaf88a1 d33713cf1cb5fc04e7a4cee609b0719ae248b2539e372aade6dd9357601146f7
yeast sacCer3 167015d9d9436408 29bb7d66361ac90a5f8800b7bbd0685b5ae7536185a0ba54ccdab4878b07b90c 7538d736aa80168448819c75faf299abe6672061fa38a4606fec8ca4f575c35d 2599387bb76406ad845a38fa4e2a153ee7d0b5beeb69d232cb21e7e7b5ab0524
zebrafish danRer11 68a4edf0616145f7 f3e1078af4220f8a2a0ad56e6a4d0c600de13fd80a29e1c0d3131d276bc6a8c2 b03819292b480ea65046e0c1a7140ed5a67f6e723fb76318ce941946f636c061 9d45886b4c686f5fef63e53f14a02277c0c4467d46982dd8dee742420f84661a
PINS
}

# Run in a private, empty directory so local filenames cannot shadow store names.
biopack_install_reference() (
    set -euo pipefail
    local name=$1 build id bundle_pin compressed_pin fasta_pin url src actual member
    read -r build id bundle_pin compressed_pin fasta_pin <<< "${official[$name]}"
    mkdir "$tmp/ref-$name"
    cd "$tmp/ref-$name"
    if "$file" reference check "$name" >check.txt 2>error.txt; then
        grep -Fxq "genome_digest: \"$id\"" check.txt ||
            fail "$name already points to another genome. Choose a separate BIOPACK_REFERENCE_HOME."
        echo "Verified $name ($build). No download needed."
        exit 0
    fi
    if ! grep -Fq "unknown reference $name;" error.txt; then
        cat error.txt >&2
        fail "Cannot verify $name. Existing reference retained."
    fi
    echo "Installing $name ($build) for compression and recovery."
    # Local bundles are verified by the reader. Online FASTA import has no thread option.
    if [[ -n $refdir ]]; then
        src=$refdir/$name.bp
        if [[ $name == human && ! -e $src && -f $kit/share/biopack/references/human.bp ]]; then
            src=$kit/share/biopack/references/human.bp
        fi
        [[ -f $src ]] || fail "Missing offline reference $src"
        "$file" reference add "$name" --bundle "$src" --sha256 "$bundle_pin" -t 8
    else
        src=$build.fa.gz
        case $name in worm|yeast) src=chromFa.tar.gz;; esac
        url="https://hgdownload.soe.ucsc.edu/goldenPath/$build/bigZips/$src"
        if command -v curl >/dev/null; then
            local -a transfer=(curl -q -fsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 30)
            if ! "${transfer[@]}" --max-time 3600 --max-filesize 1500000000 -o source.gz "$url"; then
                [[ $build == hs1 ]] || fail "Download failed for $name"
                # Some proxies reject large responses. Keep the same URL and pins.
                echo 'Retrying human T2T in smaller pieces.' >&2
                local start end code size=974842401 width=16777216 pid part failed
                local -a pending=() parts=()
                : >source.gz
                for ((start=0; start<size; start+=width)); do
                    end=$((start+width-1))
                    if ((end>=size)); then end=$((size-1)); fi
                    part=part-$start
                    (
                        code=$("${transfer[@]}" --max-time 300 --max-filesize "$width" \
                            --range "$start-$end" -w '%{http_code}' -o "$part" "$url") || exit 1
                        [[ $code == 206 && $(wc -c <"$part") -eq $((end-start+1)) ]]
                    ) &
                    pending+=("$!")
                    parts+=("$part")
                    if ((${#pending[@]} == 4 || end+1 == size)); then
                        failed=0
                        for pid in "${pending[@]}"; do wait "$pid" || failed=1; done
                        ((failed == 0)) || fail 'T2T download interrupted. Retry or install with --no-human.'
                        cat "${parts[@]}" >>source.gz
                        rm -f -- "${parts[@]}"
                        pending=()
                        parts=()
                    fi
                done
            fi
        else
            wget --https-only --tries=3 -O source.gz "$url"
        fi
        actual=$(sha256sum <source.gz)
        [[ ${actual%% *} == "$compressed_pin" ]] || fail "Unexpected UCSC download for $name"
        if [[ $src == chromFa.tar.gz ]]; then
            tar -tzf source.gz | LC_ALL=C grep '\.fa$' | LC_ALL=C sort >members
            while IFS= read -r member; do
                tar -xOzf source.gz -- "$member"
                printf '\n'
            done <members >genome.fa
        else
            gzip -dc source.gz >genome.fa
        fi
        actual=$(sha256sum <genome.fa)
        [[ ${actual%% *} == "$fasta_pin" ]] || fail "Unexpected FASTA for $name"
        "$file" reference add "$name" -r genome.fa
        rm -f -- source.gz genome.fa
    fi
    "$file" reference check "$name" >check.txt
    grep -Fxq "genome_digest: \"$id\"" check.txt || fail "Installed $name failed verification"
    echo "Verified $name ($build). Keep this reference for recovery."
)

install_biopack() (
    set -euo pipefail
    fail() { printf 'BioPack: %s\n' "$*" >&2; exit 1; }
    [[ $(uname -sm) == 'Linux x86_64' ]] || fail 'Requires Linux x86-64.'
    views=yes
    case ${1:-} in --views) shift;; --cli-only) views=no; shift;; esac
    usage='Usage: source install.sh [--cli-only|--views] [--no-human] [--with-reference NAME]... [--reference-dir DIR] [--check-archives DIR]... [local-binary]'
    local -a archive_dirs=() requested=()
    local -A official=() selected=()
    local name data human=auto refdir= kit
    while read -r name data; do official[$name]=$data; done < <(biopack_official_references)
    kit=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd -P)
    while (( $# )); do
        case $1 in
            --check-archives) [[ -n ${2:-} ]] || fail "$usage"; archive_dirs+=("$2"); shift 2;;
            --reference-dir) [[ -d ${2:-} ]] || fail "$usage"; refdir=$(CDPATH= cd -P -- "$2" && pwd -P); shift 2;;
            --with-reference)
                [[ ${2:-} =~ ^[a-z]+$ ]] || fail "$usage"
                [[ -n ${official[$2]:-} ]] || fail "Unknown official reference $2. See --list-references."
                requested+=("$2"); shift 2;;
            --no-human) human=no; shift;;
            --list-references) biopack_official_references | cut -d' ' -f1,2; exit 0;;
            --help) echo "$usage"; exit 0;;
            --uninstall) break;;
            --*) fail "$usage";;
            *) break;;
        esac
    done
    if (( ! $# )) && [[ -f $kit/bin/biopack && -d $kit/share/biopack/references ]]; then
        set -- "$kit/bin/biopack"
        refdir=${refdir:-$kit/share/biopack/references}
    fi
    # A standalone local binary is the minimal, strictly offline deployment.
    if (( $# )) && [[ -z $refdir ]]; then
        (( ! ${#requested[@]} )) || fail 'Provide --reference-dir DIR with a local binary.'
        human=no
    fi
    if [[ $human != no ]]; then requested=(human "${requested[@]}"); fi
    (( $# <= 1 )) || fail "$usage"
    if [[ ${1:-} == --uninstall ]]; then
        (( ${#archive_dirs[@]} == 0 )) || fail "$usage"
    fi
    version=7.1.0
    if [[ ${1:-} != --uninstall ]]; then
        echo "BioPack $version license https://github.com/welyt/biopack/blob/v$version/LICENSE" >&2
        echo "Third-party notices https://github.com/welyt/biopack/blob/v$version/docs/THIRD-PARTY.txt" >&2
    fi
    digest=83d8a501e15a7224c221fab11c52244b0a988003945205221e8a6a47d180f861
    if [[ $views == yes && $version != 6.* && $version != 7.* ]]; then fail 'Automatic readers require a 6.x or 7.x installer.'; fi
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
                [[ ${target#"$root/share/biopack/"} =~ ^[4567]\.[0-9]+\.[0-9]+/bin/biopack$ ]] || fail "Unmanaged link at $link"
                previous=$target ;;
            *) fail "Unmanaged link at $link" ;;
        esac
    fi
    tmp=$(mktemp -d "$root/share/biopack/.install.XXXXXXXX")
    cleanup_install() {
        local status=$?
        # fail may exit inside the archive loop with stdin still open on
        # "$tmp/archives". NFS keeps an open file as .nfs* until it closes.
        exec </dev/null
        rm -rf -- "$tmp" || printf 'BioPack: cannot clean temporary directory %s\n' "$tmp" >&2
        exit "$status"
    }
    trap cleanup_install EXIT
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
    echo 'Usage: biopack-run [--stream|--files] [-r REF] [-t N] [--view ARCHIVE] [--] PROGRAM [ARGS...]
  biopack-run samtools view -c study.bp::wgs.bam
  biopack-run samtools view -c study.bp::sorted.bam chr1:1-10000
  biopack-run bwa mem ref.fa study.bp::R1.fastq.gz study.bp::R2.fastq.gz
  biopack-run --view project.bp -- python3 analyze.py
--stream pipes one or two sequential inputs. --files uses private temporary files.
Simple samtools view and supported paired bwa mem commands stream automatically.
Region queries on a sorted BAM use a private file and a fresh CSI index.
Use --files if a tool reopens inputs or seeks. Write outputs outside TMPDIR.'
}
die(){ echo "biopack-run: $*" >&2; exit 2; }
view= ref= threads=8 mode=auto
while (( $# )); do
    case $1 in
        --help|-h) usage; exit 0;;
        --stream|--files) mode=${1#--}; shift;;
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
if [[ $mode != auto && -z $archive ]]; then die "use --$mode with archive.bp::input"; fi
if [[ -n $view ]]; then
    [[ -z $archive && -z $ref ]] || die 'use --view only for published views'
    exec "$bp" activate "$view" -- "$tool" "${argv[@]}"
fi
if [[ -z $archive ]]; then
    [[ -z $ref ]] || die 'use -r with archive.bp::input'
    exec "$bp" activate --auto -- "$tool" "${argv[@]}"
fi
opts=(-t "$threads")
if [[ -n $ref ]]; then opts+=(-r "$ref"); fi
# Probe before starting BWA. Never retry after a tool starts writing.
# Only two unambiguous layouts qualify for automatic streaming.
if [[ $mode == auto && -d /dev/fd && ${tool##*/} == bwa && ${argv[0]:-} == mem &&
      ${#indices[@]} == 2 && ${#members[@]} == 2 &&
      ${indices[0]} == $((${#argv[@]} - 2)) && ${indices[1]} == $((${#argv[@]} - 1)) &&
      -z ${prefixes[0]} && -z ${prefixes[1]} &&
      ( ( ${#argv[@]} == 4 && ${argv[1]} != -* ) ||
        ( ${#argv[@]} == 6 && ${argv[1]} == -t && ${argv[2]} =~ ^[1-9][0-9]*$ && ${argv[3]} != -* ) ) ]] &&
      "$bp" pair-tool --probe "$archive" "${names[@]}" "${opts[@]}" -- "$tool" "${argv[@]:0:${indices[0]}}" >/dev/null 2>&1; then
    mode=stream
fi
# An index for the original BAM cannot address recompressed BGZF blocks.
# A region query gets a private CSI derived from the actual restored bytes.
region_query=no
if [[ ${tool##*/} == samtools && ${argv[0]:-} == view &&
      ${#indices[@]} == 1 && -z ${prefixes[0]} && ${members[0]} == *.bam &&
      ${indices[0]} -lt $((${#argv[@]} - 1)) ]]; then
    case ${indices[0]}:${argv[1]} in
        1:*|2:-c|2:-h|2:-b) region_query=yes;;
    esac
    if [[ $region_query == yes ]]; then
        for region in "${argv[@]:${indices[0]}+1}"; do
            if [[ $region == -* || -z $region ]]; then region_query=no; break; fi
        done
    fi
    if [[ $region_query == yes && $mode == stream ]]; then
        die 'BAM regions need indexed reads. Omit --stream to create a temporary CSI.'
    fi
fi
# Only sequential SAMtools commands with one last input qualify automatically.
if [[ $mode == auto && ${tool##*/} == samtools && ${argv[0]:-} == view &&
      ${#indices[@]} == 1 && ${indices[0]} == $((${#argv[@]} - 1)) &&
      -z ${prefixes[0]} && ${members[0]} == *.bam ]]; then
    case ${#argv[@]}:${argv[1]} in
        2:*|3:-c|3:-h|3:-b) mode=stream;;
    esac
fi
if [[ $mode == stream ]]; then
    # /dev/fd preserves stdin and leaves argument order and output redirections alone.
    [[ -d /dev/fd && ${#indices[@]} -le 2 ]] || die 'streaming needs /dev/fd and one or two inputs'
    [[ ${#indices[@]} == ${#members[@]} ]] || die 'repeated inputs require --files'
    echo "BioPack: streaming ${#members[@]} input(s) from $archive" >&2
    # New readers decode a linked pair together. Older installations retain
    # the independent input path until their binary is upgraded.
    if [[ ${tool##*/} == bwa && ${argv[0]:-} == mem && ${#indices[@]} == 2 &&
          ${indices[0]} == $((${#argv[@]} - 2)) && ${indices[1]} == $((${#argv[@]} - 1)) &&
          -z ${prefixes[0]} && -z ${prefixes[1]} ]] &&
          "$bp" pair-tool --help >/dev/null 2>&1; then
        exec "$bp" pair-tool "$archive" "${names[@]}" "${opts[@]}" -- "$tool" "${argv[@]:0:${indices[0]}}"
    fi
    stream_input() {
        # BWA reads plain FASTQ directly. Preserve BGZF for BAM.
        local -a flags=()
        if [[ ${tool##*/} == bwa && $1 == *.f*q.gz ]]; then flags+=(--raw); fi
        exec "$bp" unpack "$archive" "${opts[@]}" "${flags[@]}" --stdout -p "$1"
    }
    exec 7< <(stream_input "${names[0]}")
    first=$!
    argv[${indices[0]}]=${prefixes[0]}/dev/fd/7
    if (( ${#indices[@]} == 2 )); then
        exec 8< <(exec 7<&-; stream_input "${names[1]}")
        second=$!
        argv[${indices[1]}]=${prefixes[1]}/dev/fd/8
    fi
    result=0
    "$bp" activate --auto -- "$tool" "${argv[@]}" || result=$?
    exec 7<&- 8<&-
    failed=0
    wait "$first" || failed=1
    if (( ${#indices[@]} == 2 )); then wait "$second" || failed=1; fi
    if (( failed )); then
        echo 'BioPack: incomplete input stream. Discard partial output.' >&2
        if (( !result )); then result=1; fi
    fi
    exit "$result"
fi
base=$(cd -P -- "${TMPDIR:-/tmp}" && pwd -P)
scratch=$(mktemp -d -- "$base/biopack-run.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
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
if [[ $region_query == yes ]]; then
    echo "BioPack: indexing the restored BAM for region access" >&2
    prepared+=("$output.csi")
    "$tool" index -c "$output" "$output.csi" ||
        die 'Cannot index this BAM. Check coordinate sort order and temporary space. For sequential reads omit the region.'
fi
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

    if (( ${#requested[@]} )); then
        [[ -z ${BIOPACK_REFERENCE_HOME+x} || $BIOPACK_REFERENCE_HOME == /* ]] || fail 'BIOPACK_REFERENCE_HOME must be absolute.'
        [[ -z ${XDG_CACHE_HOME+x} || $XDG_CACHE_HOME == /* ]] || fail 'XDG_CACHE_HOME must be absolute.'
        for name in "${requested[@]}"; do
            [[ -z ${selected[$name]:-} ]] || continue
            biopack_install_reference "$name"
            selected[$name]=1
        done
    fi

    # Verify with the staged reader before publishing any link, runner or profile.
    # Default discovery stays inside console archive trees. Never walk HOME or
    # silently treat an explicitly requested but empty check as a success.
    local checked=0
    local -A seen_archives=()
    verify_archives() {
        local tree=$1 required=$2 archive stamp found=0
        [[ -d $tree && ! -L $tree ]] || fail "Expected a real archive directory: $tree"
        tree=$(cd -P -- "$tree" && pwd -P) || fail "Cannot open archive directory: $tree"
        find -P "$tree" \( -name '*.bp' -o -name '*.bc' -o -name '*.biopack' -o -name '*.ngsa' \) ! -type d -print0 >"$tmp/archives" ||
            fail "Could not list $tree. Existing installation unchanged."
        while IFS= read -r -d '' archive; do
            [[ -f $archive && ! -L $archive ]] || fail "Expected a regular archive: $archive"
            found=1
            [[ -z ${seen_archives["$archive"]:-} ]] || continue
            stamp=$(stat -c '%d:%i:%s:%y:%z' -- "$archive")
            printf 'BioPack: checking archive %q with the new reader\n' "$archive" >&2
            "$file" verify -t 8 "$archive" </dev/null >/dev/null ||
                fail "Cannot verify $archive with the new reader. Check the archive and its reference. Existing installation unchanged."
            [[ $stamp == "$(stat -c '%d:%i:%s:%y:%z' -- "$archive")" ]] ||
                fail "Archive changed during verification: $archive. Existing installation unchanged."
            seen_archives["$archive"]=1
            checked=$((checked+1))
        done <"$tmp/archives"
        if [[ $required == yes && $found == 0 ]]; then
            fail "No regular .bp, .bc, .biopack or .ngsa archives found in $tree. Existing installation unchanged."
        fi
    }
    local tree workspace console=$root/share/biopack/console
    for tree in "${archive_dirs[@]}"; do verify_archives "$tree" yes; done
    if [[ -n $previous ]]; then
        shopt -s nullglob
        [[ ! -L $console ]] || fail "Expected a real console directory: $console"
        if [[ -d $console && ( ! -r $console || ! -x $console ) ]]; then
            fail "Cannot inspect console directory: $console"
        fi
        for workspace in "$console"/* ${BIOPACK_WORKSPACE:+"$BIOPACK_WORKSPACE"}; do
            [[ ! -L $workspace ]] || fail "Expected a real workspace: $workspace"
            [[ -d $workspace ]] || continue
            [[ -r $workspace && -x $workspace ]] || fail "Cannot inspect workspace: $workspace"
            for tree in "$workspace"/archives-*; do
                [[ -d $tree ]] || continue
                verify_archives "$tree" no
            done
        done
        shopt -u nullglob
        echo 'BioPack: for archives outside console projects, use --check-archives DIR.' >&2
    fi
    if [[ -n $previous || $checked != 0 ]]; then
        echo "BioPack: verified $checked archive(s) with the new reader." >&2
    fi
    "$file" --version
    if [[ $views == yes ]]; then
        "$file" activate --help | grep -F -- '--auto' >/dev/null || fail 'Missing automatic reader support.'
        "$file" doctor --view
    fi
    if [[ -e $dir || -L $dir ]]; then
        [[ -d $dir && ! -L $dir && ! -L $dir/bin ]] || fail "Unexpected installation at $dir"
        check_binary "$dest"
    else
        mv -T "$tmp/app" "$dir"
    fi
    if [[ ! -L $link ]]; then
        ln -sT "$dest" "$link"
    elif [[ -n "$previous" && $(readlink "$link") == "$previous" ]]; then
        ln -s "$dest" "$tmp/link"
        mv -T "$tmp/link" "$link"
        echo "Previous reader retained at $previous"
    fi
    mv -T "$tmp/biopack-run" "$runner"
    if [[ $views == yes ]]; then
        local service=no
        if [[ ${BIOPACK_NO_SERVICE:-0} != 1 ]] && biopack_has_service "$dest"; then
            service=yes
        fi
        biopack_configure_readers enable "$service"
        if [[ $service == yes ]]; then
            if ! "$dest" service enable </dev/null; then
                echo 'BioPack: reader service unavailable. Bash readers remain configured. Try biopack service start.' >&2
            fi
            echo 'Reader service controls: biopack service status | biopack service stop | biopack service start'
            echo 'Stopping the service keeps it off until you start it again.'
        fi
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
        # Never run a PATH lookup or an unrelated executable during cleanup.
        local link=$HOME/.local/bin/biopack target base=$HOME/.local/share/biopack
        if [[ -L $link ]]; then
            target=$(readlink "$link")
            if [[ $target == "$base/"* && ${target#"$base/"} =~ ^[0-9]+\.[0-9]+\.[0-9]+/bin/biopack$ &&
                  -f $target && -x $target && -O $target && ! -L $target &&
                  ! -L ${target%/*} && ! -L ${target%/bin/*} ]] && biopack_has_service "$target"; then
                "$target" service disable </dev/null || {
                    echo 'BioPack: could not disable the reader service. Installation retained.' >&2
                    exit 1
                }
            fi
        fi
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
READERS
    if [[ ${2:-no} == yes ]]; then
        cat >> "$temp" <<'READERS'
# One startup check per interactive shell. The CLI honors a manual stop.
if [[ $- == *i* && ${BIOPACK_NO_SERVICE:-0} != 1 &&
      ${__biopack_service_pid:-} != "$BASHPID" && -x $HOME/.local/bin/biopack ]]; then
    __biopack_service_pid=$BASHPID
    "$HOME/.local/bin/biopack" service enable </dev/null >/dev/null 2>&1 ||
        echo 'BioPack: reader service unavailable. Check biopack service status.' >&2
fi
READERS
    fi
    cat >> "$temp" <<'READERS'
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
function __biopack_refresh_readers {
    local tool
    local -a retained=()
    # Keep one entry per live wrapper across module unload/reload.
    for tool in "${__biopack_bound_readers[@]}"; do
        if [[ $(declare -f "$tool") == *'__biopack_read_fastq "$@"'* ]]; then
            if type -P "$tool" >/dev/null; then retained+=("$tool"); else unset -f "$tool"; fi
        fi
    done
    __biopack_bound_readers=("${retained[@]}")
    __biopack_reader_path=$PATH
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
    cat >> "$temp" <<'READERS'
    return 0
}
__biopack_refresh_readers
function __biopack_prompt_refresh {
    if [[ ${__biopack_reader_path:-} != "$PATH" ]]; then __biopack_refresh_readers; fi
}
# Let an interactive Bash session discover tools added by modules or Conda.
# Keep custom string prompts intact. Array entries run after existing hooks.
if [[ $- == *i* && ${BIOPACK_AUTO_READERS:-1} == 1 ]] &&
   (( BASH_VERSINFO[0] > 5 || BASH_VERSINFO[0] == 5 && BASH_VERSINFO[1] >= 1 )); then
    if ! declare -p PROMPT_COMMAND &>/dev/null; then
        PROMPT_COMMAND=(__biopack_prompt_refresh)
        __biopack_created_prompt=1
    elif [[ $(declare -p PROMPT_COMMAND) == 'declare -a PROMPT_COMMAND='* &&
            " ${PROMPT_COMMAND[*]} " != *' __biopack_prompt_refresh '* ]]; then
        PROMPT_COMMAND+=(__biopack_prompt_refresh)
    fi
fi
READERS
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
    if [[ " $* " == *" --list-references "* || " $* " == *" --help "* ]]; then
        :
    elif [[ ${1:-} != --cli-only && ${1:-} != --disable-views && ${1:-} != --uninstall ]]; then
        # The installer subprocess already handled service startup.
        __biopack_service_pid=$BASHPID
        source "$HOME/.local/share/biopack/readers.bash"
    elif [[ ${1:-} == --disable-views || ${1:-} == --uninstall ]]; then
        biopack_unload_readers() {
            local tool
            for tool in "${__biopack_bound_readers[@]}"; do
                if [[ $(declare -f "$tool") == *'__biopack_read_fastq "$@"'* ]]; then unset -f "$tool"; fi
            done
            if [[ $(declare -p PROMPT_COMMAND 2>/dev/null) == 'declare -a PROMPT_COMMAND='* ]]; then
                local index
                for index in "${!PROMPT_COMMAND[@]}"; do
                    if [[ ${PROMPT_COMMAND[index]} == __biopack_prompt_refresh ]]; then
                        unset 'PROMPT_COMMAND[index]'
                    fi
                done
                if [[ ${__biopack_created_prompt:-} == 1 && ${#PROMPT_COMMAND[@]} == 0 ]]; then
                    unset PROMPT_COMMAND
                fi
            fi
            unset __biopack_bound_readers __biopack_reader_path __biopack_created_prompt __biopack_service_pid
            unset -f __biopack_read_fastq __biopack_refresh_readers __biopack_prompt_refresh
        }
        biopack_unload_readers
        unset -f biopack_unload_readers
        hash -r
    fi
    unset -f biopack_install_reference biopack_official_references install_biopack biopack_configure_readers biopack_has_service
elif [[ ${1:-} == --disable-views ]]; then
    biopack_configure_readers disable
else
    set -e
    install_biopack "$@"
    if [[ " $* " != *" --list-references "* && " $* " != *" --help "* && ${1:-} != --cli-only && ${1:-} != --uninstall ]]; then
        echo 'For other open terminals run: source "$HOME/.local/share/biopack/readers.bash"'
    fi
fi
