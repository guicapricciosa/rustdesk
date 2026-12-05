#!/usr/bin/env bash
# Bee Assist: embeds the default rendezvous server and its public key in hbb_common, so the app
# registers with the Bee Assist server without any manual configuration on the device.
# hbb_common is a git submodule, so the change is applied at build time instead of being committed.
set -euo pipefail

SERVER="bee-assist.gcpai.pt"
PUB_KEY="VxWqyKEfJHyiDp0K3XBOjoWHem5U5GDcy6U2iWsofqk="
FILE="libs/hbb_common/src/config.rs"

sed -i.orig \
  -e "s|^pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[.*\];|pub const RENDEZVOUS_SERVERS: \&[\&str] = \&[\"${SERVER}\"];|" \
  -e "s|^pub const RS_PUB_KEY: &str = \".*\";|pub const RS_PUB_KEY: \&str = \"${PUB_KEY}\";|" \
  "$FILE"
rm -f "$FILE.orig"

grep -qF "pub const RENDEZVOUS_SERVERS: &[&str] = &[\"${SERVER}\"];" "$FILE" || { echo "server not embedded" >&2; exit 1; }
grep -qF "pub const RS_PUB_KEY: &str = \"${PUB_KEY}\";" "$FILE" || { echo "key not embedded" >&2; exit 1; }
grep -n -E "^pub const (RENDEZVOUS_SERVERS|RS_PUB_KEY)" "$FILE"
