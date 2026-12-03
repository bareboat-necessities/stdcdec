#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

suite=${1:?Debian suite required}
arch=${2:?Debian architecture required}
directory=$(realpath "${3:?artifact directory required}")
. /etc/os-release
test "$ID" = debian
test "$VERSION_CODENAME" = "$suite"
test "$(dpkg --print-architecture)" = "$arch"

shopt -s nullglob
packages=("$directory"/stdcdec_*_"$arch".deb)
test "${#packages[@]}" -eq 1
runtime=${packages[0]}
test "$(dpkg-deb -f "$runtime" Package)" = stdcdec
test "$(dpkg-deb -f "$runtime" Architecture)" = "$arch"
version=$(dpkg-deb -f "$runtime" Version)

apt-get update
apt-get install -y --no-install-recommends "$runtime"
test "$(dpkg-query -W -f='${Version}' stdcdec)" = "$version"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

check_help() {
    local program=$1 flag=$2 status=0
    "/usr/bin/$program" --help > "$work/help" || status=$?
    test "$status" -eq 1
    grep -Fq -- "$flag" "$work/help"
}

check_help stdc_demod --source-file
check_help stdc_decoder --in-udp
check_help stdc_parser --print-all-packets

if [[ "$arch" = amd64 ]]; then
    source_package="$directory/stdcdec-src_${version}_all.deb"
    apt-get install -y --no-install-recommends dpkg-dev "$source_package"
    test "$(dpkg-query -W -f='${Architecture} ${Version}' stdcdec-src)" = "all $version"
    source_dir=/usr/src/stdcdec
    cmp "$source_dir/stdcdec_$version.dsc" "$directory/stdcdec_$version.dsc"
    cmp "$source_dir/stdcdec_$version.tar.xz" "$directory/stdcdec_$version.tar.xz"
    dpkg-source --require-strong-checksums -x "$source_dir/stdcdec_$version.dsc" "$work/stdcdec"
    test -s "$work/stdcdec/stdc_parser.cpp"
    test -s "$work/stdcdec/third_party/inmarsatc/inmarsatc_decoder.cpp"
    test "$(dpkg-parsechangelog -l "$work/stdcdec/debian/changelog" -S Version)" = "$version"
fi
