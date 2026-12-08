#!/usr/bin/env sh
set -e
MIRROR=https://github.com/derailed/k9s/releases/download
APP=k9s
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl() {
    local ver="$1"
    local lchecksums="$2"
    local os="$3"
    local arch="$4"
    local archive_type="${5:-tar.gz}"
    local platform="${os}_${arch}"
    local file="${APP}_${platform}.${archive_type}"
    local url="$MIRROR/$ver/$file"
    local hash
    hash=$(awk -v f="$file" '$2 == f || $2 == "*" f { print $1 }' "$lchecksums")
    if ! printf '%s\n' "$hash" | grep -Eqx '[0-9a-f]{64}'; then
        echo "ERROR: no valid sha256 for $file in checksums of $ver (got '$hash')" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$hash"
}

dl_ver() {
    local ver="$1"
    local checksums="checksums.sha256"
    # https://github.com/derailed/k9s/releases/download/v0.28.0/checksums.sha256
    local url="$MIRROR/$ver/$checksums"
    local lchecksums="$DIR/${APP}-${ver}-${checksums}"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$url"

    printf "  # %s\n" "$url"
    printf "  %s:\n" "$ver"

    dl "$ver" "$lchecksums" Darwin arm64
    dl "$ver" "$lchecksums" Darwin amd64
    dl "$ver" "$lchecksums" Freebsd arm64
    dl "$ver" "$lchecksums" Linux armv7
    dl "$ver" "$lchecksums" Linux arm64
    dl "$ver" "$lchecksums" Linux ppc64le
    dl "$ver" "$lchecksums" Linux s390x
    dl "$ver" "$lchecksums" Linux amd64
    dl "$ver" "$lchecksums" Windows arm64 zip
    dl "$ver" "$lchecksums" Windows amd64 zip
}

for v in "${@:-v0.60.0}"; do
    dl_ver "$v"
done
