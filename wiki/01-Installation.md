## Official package repositories

Signed Linux packages, macOS Homebrew formulae, and Nix builds are published for every release:

- [Debian and Ubuntu (APT)](https://apt.wimpys.world/#quickemu)
- [Fedora and RHEL (RPM)](https://rpm.wimpys.world/#quickemu)
- [Arch Linux (pacman)](https://pkg.wimpys.world/#quickemu)
- [Alpine Linux (APK)](https://apk.wimpys.world/#quickemu)
- [macOS (Homebrew)](https://brew.wimpys.world/#quickemu)
- [Nix](https://nix.wimpys.world/#quickemu)

Quickemu is also available in the repositories of the following distros
(packaging status by [Repology.org](https://repology.org/project/quickemu/versions)):

## Arch Linux

Quickemu version [![](https://repology.org/badge/version-for-repo/aur/quickemu.svg?header=)](https://repology.org/project/quickemu/versions) is available from the AUR (Arch user repository), and can be installed via any AUR helper. Assuming your AUR helper is yay, Run the
the following command:

``` shell
yay -Sy quickemu
```

or for all the latest unreleased fixes (and bugs) a rolling package is available as

``` shell
yay -Sy quickemu.git
```

## Debian (and derivatives)

Quickemu is available in Debian 13 (Trixie) and later

[![Debian Trixie package](https://repology.org/badge/version-for-repo/debian_13/quickemu.svg)](https://repology.org/project/quickemu/versions) [![Debian Unstable package](https://repology.org/badge/version-for-repo/debian_unstable/quickemu.svg)](https://repology.org/project/quickemu/versions)

A [.deb package is available for Debian and derivatives on this project's GitHub releases page](https://github.com/quickemu-project/quickemu/releases/latest).
Download the .deb and install it with `apt-get`.

``` shell
sudo apt-get install ./quickemu_x.y.z_all.deb
```

## Ubuntu

Quickemu is included in the Universe repository from `plucky` (25.04)

[![Ubuntu package](https://repology.org/badge/version-for-repo/ubuntu_25_04/quickemu.svg)](https://repology.org/project/quickemu/versions) [![Ubuntu package](https://repology.org/badge/version-for-repo/ubuntu_25_10/quickemu.svg)](https://repology.org/project/quickemu/versions)

For the latest release on Ubuntu and Debian derivatives, install from the signed APT repository at <https://apt.wimpys.world/#quickemu>.

Users of `noble` (24.04) or later should install `qemu-system-modules-spice` if this is not already installed.

```
sudo apt install  qemu-system-modules-spice
```

## Fedora

[![Fedora package](https://repology.org/badge/version-for-repo/fedora_42/quickemu.svg)](https://repology.org/project/quickemu/versions) [![Fedora package](https://repology.org/badge/version-for-repo/fedora_43/quickemu.svg)](https://repology.org/project/quickemu/versions) [![Fedora package](https://repology.org/badge/version-for-repo/fedora_rawhide/quickemu.svg)](https://repology.org/project/quickemu/versions)

Quickemu is packaged natively in the Fedora repositories as of Fedora 41.


``` shell
sudo dnf install quickemu
```

## macOS / Homebrew

Quickemu is published to the Homebrew tap at <https://brew.wimpys.world/#quickemu>.

``` shell
brew tap wimpysworld/tap https://brew.wimpys.world/tap.git
brew trust wimpysworld/tap
brew install wimpysworld/tap/quickemu
```

## Nix & NixOS

### Flake

Stable releases of Quickemu are published with a binary cache at <https://nix.wimpys.world/#quickemu>.

### Nixpkgs

Add Quickemu to your `systemPackages`. For example:

```nix
systemPackages = with pkgs; [
  quickemu
];
```
[![nixpkgs unstable package](https://repology.org/badge/version-for-repo/nix_unstable/quickemu.svg)](https://repology.org/project/quickemu/versions)&nbsp;[![nixpkgs stable 25.05 package](https://repology.org/badge/version-for-repo/nix_stable_25_05/quickemu.svg)](https://repology.org/project/quickemu/versions)&nbsp;[![nixpkgs stable 24.11 package](https://repology.org/badge/version-for-repo/nix_stable_24_11/quickemu.svg)](https://repology.org/project/quickemu/versions)

### Nix Shell

You can also quickly try `quickemu` in a Nix shell.

#### New command interface

```shell
nix shell nixpkgs#quickemu
```

#### Legacy command interface

```shell
nix-shell -p quickemu
```

## Any Linux (installing from source)

``` shell
git clone --filter=blob:none https://github.com/quickemu-project/quickemu
cd quickemu/docs
sudo make install
```

When installing from source, you will need to install the following
requirements manually:

-   [QEMU](https://www.qemu.org/) (*6.0.0 or newer*) **with GTK, SDL, SPICE & VirtFS support**
-   [bash](https://www.gnu.org/software/bash/) (*4.0 or newer*)
-   [Coreutils](https://www.gnu.org/software/coreutils/)
-   [cabextract](https://www.cabextract.org.uk/)
-   [curl](https://curl.se/)
-   [EDK II](https://github.com/tianocore/edk2)
-   [gawk](https://www.gnu.org/software/gawk/)
-   [gptfdisk](https://www.rodsbooks.com/gdisk/) (*for macOS VM creation*)
-   [grep](https://www.gnu.org/software/grep/)
-   [glxinfo](https://gitlab.freedesktop.org/mesa/demos)
-   [jq](https://stedolan.github.io/jq/)
-   [mtools](https://www.gnu.org/software/mtools/) (*for macOS guests*)
-   [pciutils](https://github.com/pciutils/pciutils)
-   [procps](https://gitlab.com/procps-ng/procps)
-   [python3](https://www.python.org/)
-   [mkisofs](http://cdrtools.sourceforge.net/private/cdrecord.html)
-   [usbutils](https://github.com/gregkh/usbutils)
-   [util-linux](https://github.com/karelzak/util-linux); including `uuidgen`.
-   [sed](https://www.gnu.org/software/sed/)
-   [socat](http://www.dest-unreach.org/socat/)
-   [spicy](https://gitlab.freedesktop.org/spice/spice-gtk)
-   [swtpm](https://github.com/stefanberger/swtpm)
-   [xrandr](https://gitlab.freedesktop.org/xorg/app/xrandr)
-   [zsync](http://zsync.moria.org.uk/)
-   [unzip](http://www.info-zip.org/UnZip.html)
-   [wimlib](https://wimlib.net/)

These examples may save a little typing:

### Install requirements on Debian

These should be handled by dependencies in Trixie and later. For earlier versions (and their derivatives):


``` shell
sudo apt-get install bash cabextract coreutils curl gdisk genisoimage grep jq mesa-utils mtools ovmf pciutils procps python3 qemu sed socat spice-client-gtk swtpm-tools unzip usbutils util-linux uuidgen-runtime wimtools xrandr zsync 
```

### Install requirements on Fedora

These are handled natively for Fedora 41 on. For earlier versions:

``` shell
# it may be needed to add additional installation sources to obtain some packages
# for example zsync is no longer in the fedora repo, but can be obtained from copr
#sudo dnf copr enable elxreno/zsync -y 
sudo dnf install bash cabextract coreutils curl edk2-tools gdisk genisoimage grep jq mesa-demos mtools pciutils procps python3 qemu sed socat spice-gtk-tools swtpm unzip usbutils util-linux wimlib-utils xrandr zsync
```

### Install requirements on Gentoo

Please note that you may have to use `sys-firmware/edk2` instead of `sys-firmware/edk2-bin` - depending on how your system is configured.

``` shell
sudo emerge --ask --noreplace app-emulation/qemu \
 app-shells/bash \
 app-arch/cabextract \
 sys-apps/coreutils \
 net-misc/curl \
 sys-firmware/edk2 \
 sys-apps/gawk \
 sys-apps/grep \
 sys-apps/gptfdisk \
 x11-apps/mesa-progs \
 app-misc/jq \
 sys-fs/mtools \
 sys-apps/pciutils \
 sys-process/procps \
 app-cdr/cdrtools \
 sys-apps/usbutils \
 sys-apps/util-linux \
 sys-apps/sed \
 net-misc/socat \
 app-emulation/spice \
 app-crypt/swtpm \
 x11-apps/xrandr \
 net-misc/zsync \
 app-arch/unzip \
 app-arch/wimlib
```

## Install on macOS

Most users should install Quickemu from the [Homebrew tap](https://brew.wimpys.world/#quickemu), as described in [macOS / Homebrew](#macos--homebrew). The tap installs every requirement and keeps Quickemu up to date.

To run Quickemu from a clone of the repository instead, install the same requirements as the Homebrew formula:

``` shell
brew install bash cabextract cdrtools coreutils gnu-sed grep jq mtools python qemu socat swtpm wimlib zsync
```

Quickemu needs the GNU versions of coreutils, `sed` and `grep`, so put them before the macOS versions on your `PATH`:

``` shell
export PATH="$(brew --prefix coreutils)/libexec/gnubin:$(brew --prefix gnu-sed)/libexec/gnubin:$(brew --prefix grep)/libexec/gnubin:$PATH"
```

Now clone the project:

``` shell
git clone https://github.com/quickemu-project/quickemu
cd quickemu
```
