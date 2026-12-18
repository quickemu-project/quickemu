---
name: guest-testing
description: Installs and checks macOS and Windows guests headless with the bundled QMP, guest agent and image cache scripts. Use when testing a quickemu or quickget change on a macOS or Windows guest, or comparing QEMU versions.
---

# Guest testing

Install a macOS or Windows guest without a display, drive it from the host, and record pass or fail against the criteria below.

## Rules

- Never delete cached images. Microsoft blocks a host IP after repeat downloads of Windows ISOs, so a lost image can be hard to get again.
- When the image is in the cache, create the test VM with `scripts/cache.sh vm`, never with quickget.
- Run every guest with `--display none`. Judge progress by screendumps (`guest.py VM_DIR shot FILE.png`), never by desktop screenshots.
- Keep VM directory paths short. QMP and the guest agent use UNIX sockets in the VM directory, and a socket path is limited to 108 bytes on Linux and 104 bytes on macOS.
- On NixOS, run `.direnv/bin/quickemu` from the dev shell (`nix develop`). After a change to `quickemu`, run `direnv reload` to update it.
- Count running guests with `pgrep -f` on the QEMU binary path, for example `pgrep -fc '^/nix/store/[^ ]*/bin/qemu-system'`. On Linux, quickemu renames the QEMU process, so `pgrep -c qemu-system` reads 0. A looser pattern, such as `qemu-system` or `'^/nix/store/.*qemu-system'`, also matches the shell that runs `pgrep`, because the Nix shell is under `/nix/store` too.
- Run non-interactive scripts with `env -u BASH_ENV`. The `BASH_ENV` start-up file resets `PATH`, so a `PATH` wrapper, such as a test QEMU, is lost.

## Scripts

All scripts are in `scripts/`. Read the header or docstring of a script for its full usage.

| Script | Use |
|---|---|
| `cache.sh` | `vm NAME VM_DIR` creates a VM from a cache entry |
| `guest.py` | Screendumps, keys, typing, clicks and power through `qmp.sock`. `ping` and `ps` through the guest agent |
| `mac-install.sh` | From the Recovery main window, erases the 128 GB disk and runs `startosinstall` |
| `mk-unattended.sh` | Rebuilds `unattended.iso` from a given quickget, to test answer-file changes |
| `win-check.ps1` | Windows report: devices, problem devices, agent services, network, drives, share, edition |

Chain `guest.py` actions with `::`, for example `guest.py VM_DIR key meta_l+spc :: wait 2 :: type Terminal.app :: key ret`.

## Create a test VM

1. Make sure that the cache has an entry. A cache entry is the files that quickget puts in a VM directory (see the `cache.sh` header). Put an unused `OVMF_VARS-1920x1080.fd` in a macOS entry. `cache.sh vm` copies it, so the guest never writes to the cached file.
2. Run `scripts/cache.sh vm NAME VM_DIR`. It writes `VM_DIR.conf` with `extra_args` for `qmp.sock`.
3. Add `ram="8G"` (or the size the guest needs) to `VM_DIR.conf`, because `cache.sh` does not set RAM.
4. Start the guest: `quickemu --vm VM_DIR.conf --display none`.

To get a Windows image when Microsoft blocks the host, run `quickget windows N "English International"`. Use a quickget language name such as `"German"`, not a locale such as `en-gb`. It downloads the Media Creation Tool ESD, which the block does not affect, and builds the ISO in the VM directory `windows-N-English-International`. Then copy the ISO, `virtio-win.iso` and `unattended.iso` from that directory into a cache entry `windows-N-<locale>/`, such as `windows-11-en-gb/`.

## Windows

quickget's answer file installs Windows unattended. To test a change to the answer file, run `scripts/mk-unattended.sh ./quickget VM_DIR LOCALE [DRIVERS]` before the first boot. LOCALE is the locale as quickget writes it, such as `en-GB`, not the lowercase form that `cache.sh` takes. DRIVERS is the VirtIO driver folder: `w10` (the default) for Windows 10 and 11, `2k16` to `2k25` for Windows Server.

To test file sharing, use a Linux host, because quickemu turns file sharing off for Windows guests on macOS hosts. Add `public_dir="DIR"` to `VM_DIR.conf` and write one line to `DIR/share-test.txt`. quickemu leaves virtiofs off while the guest boots from the ISO. After setup, shut the guest down and start quickemu again before you run the checks.

When `guest.py VM_DIR ping` exits 0, run the checks:

```sh
scripts/guest.py VM_DIR ps "$(cat scripts/win-check.ps1)"
```

Pass when all of these are true:

- Setup completes with no prompts and reaches the desktop.
- The report lists no problem devices.
- The network is up: `Internet: 200`.
- The `QEMU-GA` and `spice-agent` services are running.
- On a Linux host with `public_dir` set, the `VirtioFsSvc` service is running.
- On a Linux host with `public_dir` set, the share drive is readable: `Share:` shows the line in `share-test.txt`.

## macOS

1. Wait for the Recovery main window. On Big Sur, Catalina and Mojave, open Terminal from the Utilities menu first, because those releases ignore shift+cmd+T.
2. Run `scripts/mac-install.sh VM_DIR`. When `startosinstall` exits with error 303, run the script once more. Error 303 is an Apple transient, and the retry passes.
3. After each reboot of `startosinstall`, the default OpenCore entry boots the installer and then the installed system. Send no keys to the picker.
4. In Setup Assistant, pick United States. A UK region selects a British layout, and `guest.py type` then types the wrong characters.
5. After login, close Keyboard Setup Assistant if it appears. Open Terminal through Spotlight with `Terminal.app`, because `Terminal` can match a web result first.

Run checks in Terminal with `guest.py type`, and read the results from a screendump:

```sh
curl -sI https://www.apple.com | head -1
system_profiler SPDisplaysDataType SPAudioDataType
```

Pass when all of these are true:

- The install completes and reaches the desktop.
- The network is up: HTTP 200.
- The resolution is 1920x1080.
- Audio devices are listed, on releases that support the configured sound card.

## QEMU versions

To test another QEMU, put its `bin` directory first on `PATH` before you start quickemu.
