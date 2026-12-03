#!/usr/bin/env bash
# Lays out the kody_clientsdk_python package from the code `buf generate` writes
# (gen/python with buf.gen.yaml, gen/python36 with buf.gen.python36.yaml):
#   scripts/package.sh gen/python versions/3_12 1.2.3
# Python protoc has no package-prefix option, so com.kodypay.grpc is renamed
# to kody_clientsdk_python in the import lines (as the previous build did).
# For current generators, also records the protobuf / grpcio versions the code
# was generated with (the minimum runtime it accepts) for setup.py.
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
# protobuf: from the generated code ("# Protobuf Python Version: 5.27.2", protobuf
# 4.26+; its major does not follow the plugin version). grpcio: the grpc/python
# plugin version in buf.gen.yaml. Absent from the 3.6 code, pinned in its setup.py.
protobuf=$( { grep -rhoP '^# Protobuf Python Version: \K[0-9.]+' "$pkg" || true; } | sort -u)
if [ -n "${protobuf}" ]; then
  grpcio=$(grep -oP 'remote: buf\.build/grpc/python:v\K[0-9.]+' "$(dirname "$0")/../buf.gen.yaml")
  if [ "$(wc -w <<<"${protobuf}")" != 1 ] || [ -z "${grpcio}" ]; then
    echo "error: expected one protobuf and one grpcio version, got '${protobuf}' / '${grpcio}'" >&2; exit 1
  fi
  { echo "__protobuf_version__ = '${protobuf}'"; echo "__grpcio_version__ = '${grpcio}'"; } >> "$pkg/__init__.py"
fi
