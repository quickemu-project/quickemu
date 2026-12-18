# Upgrading to Quickemu 5

Quickemu 5 makes file sharing opt-in, removes Samba and SPICE WebDAV, moves Linux and Windows guests on Linux hosts to virtiofs, changes two USB behaviours, and downloads Windows 10 and 11 from a new source. Existing VMs keep working, but several settings need action. Quickemu never edits your VM configuration files.

Each section below says who is affected and what to do.

## File sharing is off by default

**Who is affected:** everyone who relied on the `~/Public` directory (or the `xdg-user-dir PUBLICSHARE` directory) being shared with every VM.

Quickemu now shares a directory only when `public_dir` or `--public-dir` names one. `public_dir="none"` still turns sharing off.

**What to do:** add `public_dir` to each VM configuration, or pass `--public-dir`:

```shell
public_dir="/home/user/Public"
```

## Samba is removed

**Who is affected:** hosts where `smbd` was installed, and guests that opened `smb://10.0.2.4/qemu`.

Quickemu no longer starts a Samba share. The Nix package no longer depends on Samba.

**What to do:**

- On Linux hosts, use the virtiofs share described below.
- On macOS hosts, Windows guests have no file sharing. Other guests use 9p.

## SPICE WebDAV is removed

**Who is affected:** guests that opened `dav://localhost:9843/` (or `http://localhost:9843/` in the macOS Finder) on a SPICE display, and Windows guests where `quickget` installed `spice-webdavd`.

Quickemu no longer provides a WebDAV channel, and `quickget` no longer installs `spice-webdavd`.

**What to do:** use the virtiofs or 9p share.

## Linux guests on Linux hosts use virtiofs, not 9p

**Who is affected:** Linux guests on Linux hosts that mount the share with 9p.

The guest mounts the share with virtiofs. The mount tag is unchanged. There is no fallback to 9p.

| | Command |
|---|---|
| Quickemu 4 or older | `sudo mount -t 9p -o trans=virtio,version=9p2000.L,msize=104857600 <tag> ~/Public` |
| Now | `sudo mount -t virtiofs <tag> ~/Public` |

Quickemu prints the exact command when the VM starts.

**What to do:** change the mount type in the guest from `9p` to `virtiofs`. In an `/etc/fstab` entry, also remove the 9p options (`trans`, `version` and `msize`). The guest kernel must support virtiofs (Linux 5.4 or newer).

## Guests that keep 9p

**Who is affected:** nobody needs to act.

Guests other than Linux and Windows, such as macOS and BSD guests, still use 9p. Every guest on a macOS host still uses 9p, except Windows guests, which have no sharing there.

## Windows guests on Linux hosts use virtiofs

**Who is affected:** Windows guests on Linux hosts. They used Samba before.

New unattended installs from `quickget` set up virtiofs. The share is drive `Z:`, or the next free letter below it.

**What to do:** for a VM installed with Quickemu 4 or older, set `public_dir` first. Then run these steps in the guest, in an elevated Command Prompt:

1. Install [WinFsp](https://github.com/winfsp/winfsp/releases/download/v2.2/winfsp-2.2.26323.msi).
2. Install the VirtIO-FS driver from the virtio-win ISO. Quickemu attaches the ISO as a CD drive. Replace `<virtio-win CD>` with the drive letter that Windows shows for it:

   ```text
   msiexec /i <virtio-win CD>:\virtio-win-gt-x64.msi ADDLOCAL=FE_viofs_driver /quiet /passive /qn /norestart
   ```

3. Set the VirtIO-FS service to start with WinFsp:

   ```text
   sc config VirtioFsSvc start= auto depend= WinFsp.Launcher
   ```

4. Restart the guest.

## `virtiofsd` is required on Linux hosts

**Who is affected:** Linux hosts that share a directory with a Linux or Windows guest.

The standalone Rust `virtiofsd` must be installed. Quickemu stops before boot when `virtiofsd` is missing or cannot start. Sharing is off while the VM boots from an ISO.

**What to do:** install `virtiofsd`. The rpm, apk and Arch packages of Quickemu now depend on it. The deb package depends on it on Debian 13, Ubuntu 24.04 and newer. Debian 12 and Ubuntu 22.04 have no `virtiofsd` package. To boot without sharing, set `public_dir="none"`. `virtiofsd` writes its output to `<vm>-virtiofsd.log` in the VM directory.

## macOS guests need `mtools`

**Who is affected:** hosts that run a macOS guest.

Quickemu writes the display resolution to the OpenCore configuration of a macOS guest each time the VM starts. It uses `mcopy` from `mtools` to do this. Quickemu stops before boot when `mcopy` is missing.

**What to do:** install `mtools`. The Quickemu packages and the Homebrew formula now depend on it. Set `width` and `height` in the VM configuration to choose the resolution. The default is 1920 x 1080.

## `usb_controller` is ignored

**Who is affected:** VM configurations that set `usb_controller`, and commands or desktop shortcuts that pass `--usb-controller`.

Quickemu chooses the USB controller for each guest. It prints a warning when it finds the old setting.

**What to do:** remove the `usb_controller` line from the VM configuration. Remove `--usb-controller` from commands and desktop shortcuts.

## USB redirection needs a SPICE display

**Who is affected:** nobody loses a working setup. With a display other than `spice`, `spice-app` or `none`, Quickemu 4 or older attached SPICE redirection devices, but no SPICE server ran, so no viewer could use them.

Quickemu now attaches the SPICE redirection devices only for the `spice`, `spice-app` and `none` displays.

**What to do:** list the device in `usb_devices`, which works with every display. To redirect from the viewer, use `--display spice`.

## Windows 10 and 11 download from the ESD catalogue

**Who is affected:** everyone who runs `quickget windows 10` or `quickget windows 11`.

`quickget` no longer reads Microsoft's ISO download page, which blocks some hosts. It downloads the Media Creation Tool ESD file, checks its hash, and builds a Pro-only ISO. The ISO is named like `Win11_26H2_Pro_en-gb_x64.iso`, and the VM configuration uses that name. Windows 11 is now 26H2. Home and other editions are not available. Existing VMs are unaffected.

`quickget` needs `wimlib` and `cabextract`. The Quickemu packages install them. The build needs about 16.5 GB of free disk space for Windows 11.

**What to do:** when you install from source, install `wimlib` and `cabextract` (see [Installation](01-Installation)). Keep enough free disk space. If `quickget` cannot build the ISO, it prints the name to use when you download the ISO in a browser.

<!-- TODO(WW-953): USB passthrough on macOS hosts. Add the result and the action when the spike reports. -->
