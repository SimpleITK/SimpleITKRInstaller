#!/usr/bin/env bash
# Resolve symbolic versions to the R version and the MAJOR.MINOR used in the 
# package name. Released versions are installed as their oldest patch version 
# x.y.0, as R is forward compatible.
#
#   Usage: 
#     bash .github/scripts/resolve_r_version.sh oldrel|release|devel
# 
set -euo pipefail

alias="${1:-}"
case "${alias}" in
  oldrel|release|devel) ;;
  *) echo "usage: $0 oldrel|release|devel" >&2; exit 1 ;;
esac

version=$(curl -fsSL --retry 3 \
  "https://api.r-hub.io/rversions/resolve/${alias}/win/x86_64" |
  sed -n 's/.*"version":"\([^"]*\)".*/\1/p') || version=""

if ! [[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Could not resolve the R version of '${alias}' (got '${version}')." >&2
  exit 1
fi

short=$(echo "${version}" | cut -d'.' -f1,2)
if [[ "${alias}" == "devel" ]]; then
  spec="devel"
else
  spec="${short}.0"
fi

echo "R_SPEC=${spec}"
echo "R_VERSION_SHORT=${short}"
