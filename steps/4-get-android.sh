#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
python3 -I tools/verify_inputs.py out/cf-16968706.zip out/rd.zip
echo "Image assembly disabled pending review of privileged extraction. See SECURITY.md." >&2
exit 1
