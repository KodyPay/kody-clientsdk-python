#!/usr/bin/env bash
# Lays out the kody_clientsdk_python package from the code kp-protocols-clientsdk's
# sdk-generate workflow generates with Buf (gen/python or gen/python36):
#   scripts/package.sh gen/python versions/3_12 1.2.3
# Python protoc has no package-prefix option, so com.kodypay.grpc is renamed
# to kody_clientsdk_python in the import lines (as the previous build did).
set -euo pipefail
gen=$1 dest=$2 version=$3
pkg="$dest/kody_clientsdk_python"
rm -rf "$pkg"
cp -R "$gen/com/kodypay/grpc" "$pkg"
find "$pkg" -type d -not -name '__pycache__' -exec touch {}/__init__.py \;
find "$pkg" -type f -name '*.py' -exec sed -i \
  -e '/^import / s/com\.kodypay\.grpc/kody_clientsdk_python/g' \
  -e '/^from / s/com\.kodypay\.grpc/kody_clientsdk_python/g' {} +
echo "__version__ = '${version}'" > "$pkg/__init__.py"
