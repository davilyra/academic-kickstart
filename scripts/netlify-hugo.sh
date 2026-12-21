#!/usr/bin/env bash
set -euo pipefail

version="${HUGO_VERSION:?HUGO_VERSION must be set}"

if command -v hugo >/dev/null && [[ $(hugo version) == *" v${version}"[+\ -]* ]]; then
  exec hugo "$@"
fi

case "$version:$(uname -s):$(uname -m)" in
  0.91.2:Linux:x86_64)
    platform=Linux-64bit
    checksum=3c768eef5b472c23f036defd07c67caf4ff8bf7a101e32bfad276b177eba0262
    ;;
  0.91.2:Linux:aarch64)
    platform=Linux-ARM64
    checksum=648e981b3a0422f5ad3b87eadc381905d9ddd26ce34c22aaed4194c0af61a632
    ;;
  *)
    printf 'Install Hugo %s locally or add a verified download for this platform.\n' "$version" >&2
    exit 1
    ;;
esac

work_dir=$(mktemp -d)
archive="hugo_${version}_${platform}.tar.gz"
trap 'rm -f -- "$work_dir/$archive" "$work_dir/hugo"; rmdir -- "$work_dir"' EXIT
curl --fail --silent --show-error --location --retry 3 --output "$work_dir/$archive" \
  "https://github.com/gohugoio/hugo/releases/download/v${version}/${archive}"
printf '%s  %s\n' "$checksum" "$work_dir/$archive" | sha256sum --check --quiet
tar -xzf "$work_dir/$archive" -C "$work_dir" hugo
"$work_dir/hugo" "$@"
