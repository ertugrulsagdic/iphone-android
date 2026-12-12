# Security status

This fork is a source review baseline. Do not flash it or use it with personal accounts.
The upstream transport was required for installation, so this revision deliberately
stops before device operations. The previous implementation remains in Git history.

## Changes

- Removed the root network shell, host client, background system log capture and automatic log bundling.
- Requested secure Android properties and USB debugging off by default. Removed the explicit permissive SELinux boot argument. These are source settings only.
- Removed automatic host quarantine stripping, remote shell installer piping and automatic boot helper downloads. MacPorts users must supply trusted prerequisites.
- Replaced the Mini-XML download pipeline with a local archive check before extraction. The SHA-256 pin records the observed upstream v3.1 release bytes. It does not authenticate the author.
- Blocked unreviewed system and recovery images and retired privileged archive extraction. There is no runtime override.

## Before any device use

1. Establish trusted image provenance and isolated, unprivileged assembly. Existing package managers, VM images, firmware, build dependencies and caches have not been fully audited. Use a disposable host with no credentials.
2. Review privileged Android services and their writable inputs. Replace debug security domains and validate enforcing SELinux, effective USB configuration and absence of unauthenticated listeners on a running build. The base userdebug image can override properties.
3. Resolve disabled verified boot and nonsecure key storage limitations. No hardware-backed security guarantees are made.
4. Require authenticated device management, explicit target selection and recovery validation before restoring installation. No replacement transport is implemented here.

Run `python3 -B security_checks.py` for offline source checks and digest tests.
They cannot validate a booted device or establish the safety of third-party binaries.
