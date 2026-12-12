"""Offline allowlist. Never use a digest supplied alongside an untrusted file."""
import hashlib
import os
from pathlib import Path
import stat
import sys

# Observed on the upstream 3.1 release. Integrity pin, not a signature.
# Image digests deliberately absent until independently reviewed.
PINS = {
    "mxml-3.1.tar.gz": "1ac8d252f62f9dc2b2004518c70d2da313bdfcd92b8350e215f46064a34b52fc",
}


def verify(path):
    expected = PINS.get(path.name)
    if not expected:
        raise ValueError(f"No reviewed digest for {path.name}")
    fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    with os.fdopen(fd, "rb") as stream:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise ValueError("Expected regular file")
        digest = hashlib.sha256()
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    if digest.hexdigest() != expected:
        raise ValueError(f"SHA-256 mismatch for {path.name}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Expected at least one input")
    try:
        for name in sys.argv[1:]:
            verify(Path(name))
    except (ValueError, OSError) as exc:
        sys.exit(str(exc))
