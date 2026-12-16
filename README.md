<!-- tailor:social-header:start -->
<p align="center">
  <a href="https://quickemu.wimpys.world"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/hero-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/hero-light.svg" alt="Quickemu"></picture></a>
</p>
<!-- tailor:social-header:end -->

<!-- tailor:social-links:start -->
<p align="center">
  <a href="https://bsky.app/profile/wimpys.world"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/link-bluesky-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/link-bluesky-light.svg" alt="Bluesky"></picture></a>
  <a href="https://wimpysworld.social/@martin"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/link-mastodon-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/link-mastodon-light.svg" alt="Mastodon"></picture></a>
  <a href="https://linkedin.com/in/martinwimpress"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/link-linkedin-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/link-linkedin-light.svg" alt="LinkedIn"></picture></a>
</p>
<!-- tailor:social-links:end -->

<!-- tailor:social-community:start -->
<p align="center">
  <a href="https://discord.com/invite/vUsydfP"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/community-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/community-light.svg" alt="Discord community"></picture></a>
</p>
<!-- tailor:social-community:end -->

**Quickemu** is a wrapper for the excellent [QEMU](https://www.qemu.org/) that
automatically *"does the right thing"* when creating virtual machines. No
requirement for exhaustive configuration options. You decide what operating
system you want to run and Quickemu takes care of the rest 🤖

- `quickget` **automatically downloads the upstream OS** and creates the configuration 📀
- `quickemu` enumerates your hardware and launches the virtual machine with the **optimum configuration best suited to your computer** ⚡️

The original objective of the project was to [enable quick testing of Linux
distributions](https://github.com/quickemu-project/quickemu/wiki/02-Create-Linux-virtual-machines)
where the virtual machines and their configuration can be stored anywhere (such
as external USB storage or your home directory) and no elevated permissions are
required to run the virtual machines.

**Today, Quickemu includes comprehensive support for [macOS](https://github.com/quickemu-project/quickemu/wiki/03-Create-macOS-virtual-machines),
[Windows](https://github.com/quickemu-project/quickemu/wiki/04-Create-Windows-virtual-machines)**, most of the BSDs, novel non-Linux operating systems such as FreeDOS, Haiku, KolibriOS, OpenIndiana, ReactOS, and more.

## Features

- Host support for **Linux and macOS**
- **macOS** Sequoia, Sonoma, Ventura, Monterey, Big Sur, Catalina & Mojave
- **Windows** 10 and 11 including TPM 2.0
- **Windows Server** 2022 2019 2016
- **ARM64 guest support** for running aarch64 VMs (native on ARM hosts, emulated on x86_64)
- [Ubuntu](https://ubuntu.com/desktop) and all the **[official Ubuntu
  flavours](https://ubuntu.com/download/flavours)**
- **Nearly 1000 operating system editions are supported!**
- Full SPICE support including host/guest clipboard sharing
- VirtIO-webdavd file sharing for Linux and Windows guests
- VirtIO-9p file sharing for Linux and macOS guests
- [QEMU Guest Agent
  support](https://wiki.qemu.org/Features/GuestAgent); provides access
  to a system-level agent via standard QMP commands
- Samba file sharing for Linux, macOS and Windows guests (*if `smbd`
  is installed on the host*)
- VirGL acceleration
- USB device pass-through
- Smartcard pass-through
- Automatic SSH port forwarding to guests
- Network port forwarding
- Full duplex audio
- Braille support
- EFI (with or without SecureBoot) and Legacy BIOS boot

<!-- tailor:social-stats:start -->
<p align="center">
  <a href="https://github.com/quickemu-project/quickemu/pulse"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/stats-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/stats-light.svg" alt="Quickemu statistics"></picture></a>
</p>
<!-- tailor:social-stats:end -->

## Install

Install Quickemu from the first-party signed Linux package repositories, macOS (Homebrew), and Nix on `wimpys.world`. Each repository page gives the setup steps and keeps Quickemu up to date.

<!-- tailor:social-packages:start -->
<p align="center">
  <a href="https://apt.wimpys.world/#quickemu"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-apt-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-apt-light.svg" alt="Debian and Ubuntu"></picture></a>
  <a href="https://rpm.wimpys.world/#quickemu"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-rpm-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-rpm-light.svg" alt="Fedora and openSUSE"></picture></a>
  <a href="https://pkg.wimpys.world/#quickemu"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-pkg-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-pkg-light.svg" alt="Arch Linux"></picture></a>
  <br>
  <a href="https://apk.wimpys.world/#quickemu"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-apk-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-apk-light.svg" alt="Alpine Linux"></picture></a>
  <a href="https://brew.wimpys.world/#quickemu"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-brew-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-brew-light.svg" alt="macOS (Homebrew)"></picture></a>
  <a href="https://nix.wimpys.world/#quickemu"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-nix-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/pkg-nix-light.svg" alt="Nix and NixOS"></picture></a>
</p>
<!-- tailor:social-packages:end -->

For distribution packages and installing from source, see the [Installation guide](https://github.com/quickemu-project/quickemu/wiki/01-Installation).

<!-- tailor:social-sponsors:start -->
<p align="center">
  <a href="https://github.com/sponsors/flexiondotorg"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/sponsors-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/sponsors-light.svg" alt="Quickemu sponsors"></picture></a>
</p>
<!-- tailor:social-sponsors:end -->

## Quick start

[Once Quickemu is installed](https://github.com/quickemu-project/quickemu/wiki/01-Installation), there are two simple steps to create and run a virtual machine:

- `quickget` automatically downloads the ISO image for the operating system you want to run and creates a configuration file for the virtual machine.

``` shell
quickget nixos unstable minimal
```

- `quickemu` starts the virtual machine using the configuration file created by `quickget`.

``` shell
quickemu --vm nixos-unstable-minimal.conf
```

Execute `quickget` (with no arguments) to see a list of all the supported operating systems.

### Demo

<div align="center">

<a href="https://asciinema.org/a/658148?autoplay=1" target="_blank"><img src=".github/demo.svg" alt="Quickemu terminal demo on asciinema"/></a>

</div>

## Documentation

The wiki describes how to get up and running with Quickemu and also covers more advanced configuration and usage.

- [**Installation**](https://github.com/quickemu-project/quickemu/wiki/01-Installation) 💾
- [**Create Linux virtual machines**](https://github.com/quickemu-project/quickemu/wiki/02-Create-Linux-virtual-machines) 🐧
- [**Create macOS virtual machines**](https://github.com/quickemu-project/quickemu/wiki/03-Create-macOS-virtual-machines) 🍏 ([host CPU requirements](#macos-host-cpu-requirements))
- [**Create Windows virtual machines**](https://github.com/quickemu-project/quickemu/wiki/04-Create-Windows-virtual-machines) 🪟
- [**Advanced quickemu configuration**](https://github.com/quickemu-project/quickemu/wiki/05-Advanced-quickemu-configuration) 🔧
- [**Advanced quickget features**](https://github.com/quickemu-project/quickemu/wiki/06-Advanced-quickget-features) 🤓
- [**Alternative frontends**](https://github.com/quickemu-project/quickemu/wiki/07-Alternative-frontends) 🧑‍💻
- [**References**](https://github.com/quickemu-project/quickemu/wiki/08-References) 📚️

### macOS host CPU requirements

Before downloading an x86-64 macOS guest with `quickget`, check the CPU features that Quickemu requires for hardware acceleration.

| macOS release (`quickget` name) | Required host CPU features |
| --- | --- |
| Mojave (`mojave`) | SSE 4.1 (`sse4_1`) |
| Catalina (`catalina`), Big Sur (`big-sur`), Monterey (`monterey`) | SSE 4.2 (`sse4_2`) |
| Ventura (`ventura`), Sonoma (`sonoma`), Sequoia (`sequoia`), Tahoe (`tahoe`) | SSE 4.2 (`sse4_2`) and AVX2 (`avx2`) |

On Linux, `LC_ALL=C lscpu | grep '^Flags:'` lists the flags exposed to the host OS. Quickemu skips these host CPU checks when it uses QEMU's software emulation (TCG).

## As featured on [Linux Matters](https://linuxmatters.sh) podcast!

The presenters of Linux Matters 🐧🎙️ are the creators of each of the principal Quickemu projects. We discussed Quickemu's 2024 reboot in [Episode 30 - Quickemu Rising From the Bashes](https://linuxmatters.sh/30). <!-- and in [Episode 32 - Quick, quicker, quickest](https://linuxmatters.sh/32) [Martin](https://github.com/flexiondotorg) unveils macOS host support for [**Quickemu**](https://github.com/quickemu-project/quickemu), [Mark](https://github.com/marxjohnson) explains the origins of the [**Quickgui**](https://github.com/quickemu-project/quickgui) desktop app and upcoming improvements, and [Alan](https://github.com/popey) debuts [**Quicktest**](https://github.com/quickemu-project/quicktest); a framework for automatically testing operating systems via Quickemu -->

<div align="center">

<a href="https://linuxmatters.sh" target="_blank"><img src=".github/linuxmatters.png" alt="Linux Matters Podcast"/></a>
<br />
<em>Linux Matters Podcast</em>

</div>

<!-- tailor:social-stars:start -->
<p align="center">
  <a href="https://github.com/quickemu-project/quickemu"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/stars-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/stars-light.svg" alt="Quickemu star history"></picture></a>
</p>
<!-- tailor:social-stars:end -->

<!-- tailor:social-contributors:start -->
<p align="center">
  <a href="https://github.com/quickemu-project/quickemu/graphs/contributors"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/contributors-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/contributors-light.svg" alt="Quickemu contributors"></picture></a>
</p>
<!-- tailor:social-contributors:end -->

<!-- tailor:social-footer:start -->
<p align="center">
  <a href="https://tailor.wimpys.world"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/footer-dark.svg"><img src="https://raw.githubusercontent.com/quickemu-project/quickemu/social-assets/footer-light.svg" alt="Fitted by Tailor"></picture></a>
</p>
<!-- tailor:social-footer:end -->
