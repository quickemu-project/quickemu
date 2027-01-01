# Automatically create macOS guests

**Installing macOS in a VM can be a bit finicky, if you encounter problems, [check the Discussions](https://github.com/quickemu-project/quickemu/discussions) for solutions or ask for help there** 🛟

`quickget` automatically downloads a macOS recovery image and creates a virtual machine configuration. 

Note: Some VPN users may need to [turn off their VPN](https://github.com/quickemu-project/quickemu/issues/1391#issuecomment-3506845235) in order to download a recovery image. Some other users may find [using a VPN](https://github.com/quickemu-project/quickemu/issues/1391#issuecomment-2429146013) necessary in order to download a recover image. 

``` shell
quickget macos big-sur
quickemu --vm macos-big-sur.conf
```

macOS `mojave`, `catalina`, `big-sur`, `monterey`, `ventura`, `sonoma`, `sequoia` and `tahoe` are supported.

**Experimental graphics on Linux:** New x86_64 guests from Catalina to Tahoe use Cuprum by default. Existing VMs, Mojave and older guests, and macOS hosts keep their previous display and security settings.

You need Linux 6.13 or later, a Vulkan driver, access to a render node under `/dev/dri` and QEMU with Venus, blob resources and host memory on `virtio-vga-gl`. SPICE and headless displays also need `egl-headless`. The host uses Python 3 and its standard library to contact Apple's guest agent.

Quickemu relaxes System Integrity Protection (SIP) and Apple Mobile File Integrity across the guest to load the drivers. From Catalina to Ventura, it sets `csr-active-config` to `0x203`. From Sonoma to Tahoe, it sets `0xA03` and disables authenticated root. Copying the Metal bundle to the system volume for Safari breaks the system seal.

-   Use cursor keys and enter key to select the **macOS Base System**.
    The picker starts the default entry after 5 seconds, and any key
    stops the countdown.
-   From **macOS Utilities**
    -   Click **Disk Utility** and **Continue**
        -   Choose **View** > **Show All Devices**, so Disk Utility
            lists whole disks and not only their volumes.
        -   Select the large, empty disk: `Apple Inc. VirtIO Block
            Device` on Big Sur and later, or `QEMU HARDDISK Media` on
            Mojave and Catalina. With the default `disk_size="128G"` it
            shows as about 137 GB. Do not erase the small disks: one
            holds the OpenCore bootloader (about 400 MB), and erasing it
            stops the VM from booting.
        -   Click **Erase**.
        -   Enter a `Name:` for the disk
        -   If you are installing macOS Mojave or later (Catalina, Big
            Sur, Monterey, Ventura and Sonoma), choose any of the APFS
            options as the filesystem. MacOS Extended may not work.
    -   Click **Erase**.
    -   Click **Done**.
    -   Close Disk Utility
-   From **macOS Utilities**
    -   Click **Reinstall macOS** and **Continue**
-   Complete the installation as you normally would.
    -   On the first reboot use cursor keys and enter key to select
        **macOS Installer**
    -   On the subsequent reboots use cursor keys and enter key to
        select the disk you named
-   With Cuprum, Recovery and the installer use the firmware display.
    Leave Setup Assistant untouched on the first boot of the installed system.
    Quickemu uses the built-in guest agent to check the kit against a SHA-256
    digest on the host before running it. Wait for the automatic restart.
    If installation stops, check `cuprum.log` in the VM directory on Linux.
    If you interact with Setup Assistant before installation starts, Quickemu
    skips Cuprum without restarting the VM or trying again. Complete setup
    normally. On the next normal launch of Sequoia or Tahoe, Quickemu
    re-enables the OpenCore patches it disabled for installation.
-   On Tahoe, CuprumMetal excludes the account helper `mbsystemadministration`
    by default because it crashed while decoding the default HEIF account picture.
-   Complete Setup Assistant and create your account.
-   On Tahoe without graphics acceleration, if Setup Assistant stalls after
    **Update Mac Automatically**, restart the VM only after setup has finished.
    See [Tahoe: Setup Assistant stops on a spinner](#tahoe-setup-assistant-stops-on-a-spinner).
-   OPTIONAL: After you have concluded the out-of-the-box wizard, you
    may want to enable the TRIM feature that the computer industry
    created for SSD disks. This feature in our macOS installation will
    allow QuickEmu to compact (shrink) your macOS disk image whenever
    you delete files inside the Virtual Machine. Without this step your
    macOS disk image will only ever get larger and will not shrink even
    when you delete lots of data inside macOS.
    -   To enable TRIM, open the Terminal application and type the
        following command followed by pressing
        <kbd>enter</kbd> to tell macos to use the TRIM
        command on the hard disk when files are deleted:

``` shell
sudo trimforce enable
```

You will be prompted to enter your account's password to gain the
privilege needed. Once you've entered your password and pressed
<kbd>enter</kbd> the command will request confirmation
in the form of two questions that require you to type
<kbd>y</kbd> (for a "yes" response) followed by
<kbd>enter</kbd> to confirm.

If you press <kbd>enter</kbd> without first typing
<kbd>y</kbd> the system will consider that a negative
response as though you said "no":

``` plain
IMPORTANT NOTICE: This tool force-enables TRIM for all relevant attached devices, even though such devices may not have been validated for data integrity while using TRIM. Use of this tool to enable TRIM may result in unintended data loss or data corruption. It should not be used in a commercial operating environment or with important data. Before using this tool, you should back up all of your data and regularly back up data while TRIM is enabled. This tool is provided on an "as is" basis. APPLE MAKES NO WARRANTIES, EXPRESS OR IMPLIED, INCLUDING WITHOUT LIMITATION THE IMPLIED WARRANTIES OF NON-INFRINGEMENT, MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE, REGARDING THIS TOOL OR ITS USE ALONE OR IN COMBINATION WITH YOUR DEVICES, SYSTEMS, OR SERVICES. BY USING THIS TOOL TO ENABLE TRIM, YOU AGREE THAT, TO THE EXTENT PERMITTED BY APPLICABLE LAW, USE OF THE TOOL IS AT YOUR SOLE RISK AND THAT THE ENTIRE RISK AS TO SATISFACTORY QUALITY, PERFORMANCE, ACCURACY AND EFFORT IS WITH YOU.
Are you sure you with to proceed (y/N)?
```

And a second confirmation once you've confirmed the previous one:

``` plain
Your system will immediately reboot when this is complete.
Is this OK (y/N)?
```

As the last message states, your system will automatically reboot as
soon as the command completes.

The default macOS configuration looks like this:

``` shell
guest_os="macos"
img="macos-big-sur/RecoveryImage.img"
disk_img="macos-big-sur/disk.qcow2"
macos_release="big-sur"
```

-   `guest_os="macos"` instructs Quickemu to optimise for macOS.
-   `macos_release="big-sur"` instructs Quickemu to optimise for a
    particular macOS release.
    -   For example VirtIO Network and Memory Ballooning are available
        in Big Sur and newer, but not previous releases.
    -   And VirtIO Block Media (disks) are supported/stable in Catalina
        and newer.
-   `macos_verbose="on"` shows the verbose kernel text while macOS
    boots. The default `off` boots to the Apple logo.

# macOS compatibility

There are some considerations when running macOS via Quickemu.

-   Supported macOS releases:
    -   Mojave
    -   Catalina
    -   Big Sur
    -   Monterey
    -   Ventura
    -   Sonoma
    -   Sequoia
    -   Tahoe
-   If the Cuprum desktop fails, add `cuprumoff=1` to the guest's OpenCore boot arguments. This disables the driver but does not restore security settings or the system seal. See [Cuprum recovery and removal](https://github.com/quickemu-project/cuprum/blob/main/docs/INSTALL.md#repair-or-remove).
-   The host CPU must support these features for hardware acceleration:

    | macOS release (`quickget` name) | Required host CPU features |
    | --- | --- |
    | Mojave (`mojave`) | SSE 4.1 (`sse4_1`) |
    | Catalina (`catalina`), Big Sur (`big-sur`), Monterey (`monterey`) | SSE 4.2 (`sse4_2`) |
    | Ventura (`ventura`), Sonoma (`sonoma`), Sequoia (`sequoia`), Tahoe (`tahoe`) | SSE 4.2 (`sse4_2`) and AVX2 (`avx2`) |

    On Linux, `LC_ALL=C lscpu | grep '^Flags:'` lists the host CPU flags. Quickemu skips these checks when it uses QEMU's software emulation (TCG).
-   Quickemu chooses the guest CPU model from the host and the macOS release:

    | Host | Guest CPU model | CPUID spoof in OpenCore |
    | --- | --- | --- |
    | Intel, bare metal | `host` | Yes |
    | Other hosts, such as AMD, with KVM and every flag below, Mojave to Tahoe | `Skylake-Client` (with `-hle,-rtm`) | No |
    | Other hosts, all other cases | `Haswell-v2` | Yes |

    The flags are `3dnowprefetch abm adx aes avx avx2 bmi1 bmi2 erms f16c fma fsgsbase invpcid movbe pclmulqdq popcnt rdrand rdseed smap smep sse4_1 sse4_2 ssse3 xgetbv1 xsave xsavec xsaveopt`. When one flag is missing, or when Quickemu uses TCG, the guest falls back to `Haswell-v2`. When the missing flag is one that the release needs, as the table above lists, Quickemu stops with an error instead. A `cpu_model` in the VM configuration overrides this choice. The spoof is off only when that model name starts with `Skylake-Client`.
-   At each launch, Quickemu sets the Mac model (`SystemProductName`) in the OpenCore config to a model that Apple supports for the release:

    | macOS release | Mac model | Apple's list |
    | --- | --- | --- |
    | Mojave 10.14 | `iMacPro1,1` | [Mojave specifications](https://support.apple.com/kb/SP777) |
    | Catalina 10.15 | `iMacPro1,1` | [Catalina specifications](https://support.apple.com/kb/SP803) |
    | Big Sur 11 | `iMacPro1,1` | [Big Sur specifications](https://support.apple.com/en-us/111980) |
    | Monterey 12 | `iMacPro1,1` | [Monterey compatibility](https://support.apple.com/en-us/103260) |
    | Ventura 13 | `iMacPro1,1` | [Ventura compatibility](https://support.apple.com/en-us/102861) |
    | Sonoma 14 | `iMacPro1,1` | [Sonoma compatibility](https://support.apple.com/en-us/105113) |
    | Sequoia 15 | `iMacPro1,1` | [Sequoia compatibility](https://support.apple.com/en-us/120282) |
    | Tahoe 26 | `iMac20,1` | [Tahoe compatibility](https://support.apple.com/en-us/122867) |
-   `quickemu` will automatically download the required [OpenCore](https://github.com/acidanthera/OpenCorePkg) bootloader from [quickemu-opencore](https://github.com/quickemu-project/quickemu-opencore) and OVMF firmware from [OSX-KVM](https://github.com/kholia/OSX-KVM).
    -   On Intel Mac hosts with QEMU 10.0 or newer, macOS Big Sur and newer guests use `apple-gfx-pci` for Metal acceleration. This is untested. Guests without Cuprum or `apple-gfx-pci` use `vmware-svga` without acceleration.
    -   Host CPU vendor is detected, and the guest CPU is optimised accordingly.
    -   [VirtIO Block Media](https://www.kraxel.org/blog/2019/06/macos-qemu-guest/) is used for the system disk, where supported.
    -   [VirtIO `usb-tablet`](http://philjordan.eu/osx-virt/) is used for the mouse.
    -   VirtIO Network (`virtio-net`) is supported and enabled on macOS Big Sur and newer, but earlier releases use `vmxnet3`.
    -   VirtIO Memory Ballooning is supported and enabled on macOS Big Sur and newer, but disabled for other supported macOS releases.
-   USB host and SPICE pass-through is:
    -   UHCI (USB 2.0) on macOS Catalina and earlier.
    -   XHCI (USB 3.0) on macOS Big Sur and newer.
-   Display resolution is set on the host, not in macOS. Set `width` and `height` in the VM configuration, or pass `--width` and `--height` to `quickemu`, then restart the VM. With `vmware-svga`, macOS has no driver, so the guest draws to the boot framebuffer at the one fixed resolution that OpenCore sets from `width` and `height` (default 1920x1080). System Settings offers no other resolutions. VGA is not used because macOS starts it in a HiDPI mode that halves the workspace. For example, for 1920x1200, add these lines to the VM configuration:

    ```shell
    width="1920"
    height="1200"
    ```

    The tested sizes are in [macOS display resolutions](https://github.com/quickemu-project/quickemu/wiki/05-Advanced-quickemu-configuration#macos-display-resolutions).
-   File sharing between guest and host uses [virtio-9p](https://wiki.qemu.org/Documentation/9psetup). File sharing is opt-in: set `public_dir` in the VM configuration or pass `--public-dir` to enable it.
-   [Share the clipboard](#share-the-clipboard) on Linux with Ventura, Sonoma, Sequoia or Tahoe.

## Share the clipboard

On Linux, Quickemu selects SPICE automatically for x86_64 guests running Ventura, Sonoma, Sequoia or Tahoe with `--access local` (the default). It uses `spicy` first, then `remote-viewer`. If QEMU lacks SPICE support or neither viewer is available, Quickemu keeps the usual GTK or SDL display. With `--access remote` or `--access clientipaddress`, Quickemu does not select SPICE automatically. An explicit display or viewer choice still applies.

Install the agent once in macOS. Mounting the disk does not install it.

1. Start the VM normally and log in to macOS with an administrator account. In Finder, press Shift-Command-G and enter `/Volumes/GUEST TOOLS`.
2. Open `spice-vdagent-0.22.1-2.pkg`. Choose **Continue**, then **Install** and enter your macOS administrator credentials.
3. Close Installer. Leave the Turing Software background items enabled. The agent starts at login and shares text and images in both directions while the SPICE viewer is connected.

`quickget` downloads the read-only tools image for new VMs. For an existing VM or a failed download, shut down the VM and save [utm-guest-tools-macos-0.22.1-2.img](https://github.com/utmapp/vd_agent/releases/download/v0.22.1-2/utm-guest-tools-macos-0.22.1-2.img) beside `disk.qcow2`. Keep the filename. Quickemu checks the SHA-256 before attaching the image. After installation, you can remove the image while the VM is off. Quickemu does not download it at launch.

To run without clipboard sharing, shut down the VM and start it with `--display gtk`. Changing the display requires a restart. Closing the SPICE viewer disconnects sharing until you reconnect.

On Mojave, Catalina, Big Sur and Monterey, the package installs but both programs need a missing library, `libpcre2-8.0.dylib`. These releases keep their previous display.

To remove the agent, run these commands in Terminal in the macOS guest:

```sh
launchctl bootout gui/$(id -u)/com.redhat.spice.vdagent
sudo launchctl bootout system/com.redhat.spice.vdagentd
sudo rm -f /Library/LaunchAgents/com.redhat.spice.vdagent.plist /Library/LaunchDaemons/com.redhat.spice.vdagentd.plist
sudo rm -f /usr/local/bin/spice-vdagent /usr/local/bin/spice-vdagentd
sudo pkgutil --forget com.redhat.spice.vdagent
```

## Tested releases

These tests predate Cuprum. They do not verify accelerated graphics or the automatic installation. On AMD and Intel Linux hosts with KVM, every release installed with SIP on and the guest network worked (HTTP 200). The guest CPU shows as "Intel Core Processor (Skylake)" on AMD, and as the host CPU on Intel. The Mac model for each release is in the Mac model table above. The host CPU requirements and the guest CPU model are in the CPU tables above.

| Release | Tested version | Display | Network | USB | Audio | Apple ID | App Store | Known issues |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Mojave | 10.14.4 | 1920x1080 | Works | UHCI | `usb-audio` | Untested | Untested | [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login), [power button](#mojave-and-catalina-the-power-button-does-nothing) |
| Catalina | 10.15.7 | 1920x1080 | Works | UHCI | `usb-audio` | Untested | Untested | [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login), [power button](#mojave-and-catalina-the-power-button-does-nothing) |
| Big Sur | 11.7.11 | 1920x1080 | Works | XHCI | `virtio-sound-pci` | Untested | Untested | [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login) |
| Monterey | 12.7.6 | 1920x1080 | Works | XHCI | `virtio-sound-pci` | Untested | Untested | [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login) |
| Ventura | 13.7.8 | 1920x1080 | Works | XHCI | `virtio-sound-pci` | Untested | Untested | [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login) |
| Sonoma | 14.8.9 | 1920x1080 | Works | XHCI | `virtio-sound-pci` | Untested | Untested | [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login), [Creating account hang](#sonoma-creating-account-can-hang) |
| Sequoia | 15.8.4 | 1920x1080 | Works | XHCI | `virtio-sound-pci` | Untested | Untested | [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login), [power button](#sequoia-and-tahoe-the-power-button-does-nothing-with-the-current-opencore-image) |
| Tahoe | 26.7.4 | 1920x1080 | Works | XHCI | `virtio-sound-pci` | Untested | Untested | [Setup Assistant spinner](#tahoe-setup-assistant-stops-on-a-spinner), [power button](#sequoia-and-tahoe-the-power-button-does-nothing-with-the-current-opencore-image), [Keyboard Setup Assistant](#all-releases-keyboard-setup-assistant-opens-at-the-first-login) |

Every release booted in tests with OpenCore v0.4.0. Big Sur, Monterey, Ventura and Sequoia installed with it at 1920x1200, Mojave and Catalina booted their installed disks, Sonoma installed 5 of 5 times, and Tahoe ran through Setup Assistant 5 of 5 times. For USB and audio details, see the USB bullet above and [Audio support](#audio-support).

## Audio support

Quickemu automatically selects the correct sound card based on macOS version:

| macOS Version | Sound Card | Notes |
|---------------|------------|-------|
| Big Sur, Monterey, Ventura, Sonoma, Sequoia, Tahoe | `virtio-sound-pci` | Native VirtIO driver, duplex (2 input and 2 output channels) |
| Mojave, Catalina | `usb-audio` | Native USB audio driver, output only (2 output channels) |
| High Sierra and earlier | `intel-hda` | No native driver, requires VoodooHDA kext |

**Key points:**

-   macOS Big Sur and later include a native VirtIO sound driver with output and microphone input, so audio works without additional software.
-   macOS Mojave and Catalina use an emulated USB audio device on its own UHCI controller. It provides stereo output only. Microphone input is not available.
-   macOS has no driver for QEMU's HDA codecs, so High Sierra and earlier have no audio unless you install [VoodooHDA OC](https://github.com/chris1111/VoodooHDA-OC). Note that [Gatekeeper](https://disable-gatekeeper.github.io/) and [System Integrity Protection (SIP)](https://developer.apple.com/documentation/security/disabling_and_enabling_system_integrity_protection) must be disabled to install it.
-   Alternatively, pass through a USB audio device to the macOS guest VM.

## TSC instability on AMD Ryzen mobile CPUs

macOS Ventura (13), Sonoma (14), and Sequoia (15) have stricter TSC (Time Stamp Counter) requirements than earlier versions. On certain AMD Ryzen mobile CPUs, the TSC is marked as unstable during boot calibration, causing these newer macOS versions to freeze or fail to boot with "Non-monotonic time" errors.

**Affected CPUs:**
- AMD Ryzen 4000U series (Renoir)
- AMD Ryzen 5000U series (Cezanne/Lucienne)
- Some AMD Ryzen Zen 4 mobile chips (7945HX, Z1 Extreme)

**Not affected:**
- AMD Ryzen 6000U series (Rembrandt)
- Intel CPUs
- AMD desktop CPUs (generally)

Older macOS versions (Big Sur and earlier) are more tolerant and typically work without issues.

### Check if you're affected

Check your current clocksource:

```shell
cat /sys/devices/system/clocksource/clocksource0/current_clocksource
```

If it shows `hpet` or `acpi_pm` instead of `tsc`, your TSC has been marked unstable and you may experience issues with newer macOS versions.

You can also check dmesg for TSC warnings:

```shell
dmesg | grep -i tsc
```

Look for messages like "Marking TSC unstable" or "clocksource: timekeeping watchdog on CPU: Marking clocksource 'tsc' as unstable".

### Workaround: tsc=reliable kernel parameter

If your TSC is marked unstable but actually stabilises after boot (common on affected CPUs), you can tell Linux to trust it by adding `tsc=reliable` to your kernel boot parameters.

**For GRUB:**

1. Edit `/etc/default/grub`
2. Add `tsc=reliable` to the `GRUB_CMDLINE_LINUX_DEFAULT` line
3. Run `sudo update-grub` (Debian/Ubuntu) or `sudo grub-mkconfig -o /boot/grub/grub.cfg` (Arch/Fedora)
4. Reboot

**For systemd-boot:**

1. Edit your loader entry in `/boot/loader/entries/`
2. Add `tsc=reliable` to the `options` line
3. Reboot

**Verify it worked:**

```shell
cat /proc/cmdline | grep tsc=reliable
cat /sys/devices/system/clocksource/clocksource0/current_clocksource  # Should now show 'tsc'
```

### Alternative: use an older macOS version

If you prefer not to modify kernel parameters, macOS Big Sur (11) and earlier versions are more tolerant of TSC instability and should work without issues on affected hardware.

### Important notes

- The `tsc=reliable` parameter is system-wide and affects all VMs, not just macOS
- Only use this workaround if your TSC stabilises after boot. If you experience ongoing time-related issues, this workaround may not be appropriate for your system
- BIOS updates sometimes improve TSC calibration - check if your manufacturer has updates available

For more technical details and discussion, see [GitHub Issue #1273](https://github.com/quickemu-project/quickemu/issues/1273).

# Known issues

## Tahoe: Setup Assistant stops on a spinner

This workaround applies only to guests without graphics acceleration. Do not reset a Cuprum guest or interrupt account creation.

After **Update Mac Automatically**, Setup Assistant showed a spinner for up to 15 minutes in tests without Metal. The final animation needs Metal. The guest had already saved the account and marked setup as complete.

Workaround: restart the VM.

``` shell
quickemu --vm <vm>.conf --monitor-cmd system_reset
```

The login screen appears about 18 to 20 seconds later and the account works. `quickemu` prints this hint for new Tahoe VMs without Cuprum. When the VM is already running, `--monitor-cmd` also opens a SPICE viewer window.

## Sequoia and Tahoe: the power button does nothing with the current OpenCore image

With OpenCore v0.4.0, `quickemu --vm <vm>.conf --monitor-cmd system_powerdown` has no effect on Sequoia and Tahoe when OpenCore hides the hypervisor flag (see [Apple ID Login](#apple-id-login)). macOS then treats the guest as a real Mac and ignores the short power-button press that QEMU sends. Big Sur, Monterey, Ventura and Sonoma shut down normally.

Workaround: shut down from the Apple menu inside the guest. At the desktop, you can also shut down from the host. This shut Sequoia down in 15 seconds and Tahoe in 35 seconds, with no dialog.

``` shell
quickemu --vm <vm>.conf --monitor-cmd "sendkey ctrl-alt-meta_l-power 2000"
```

For the final Tahoe spinner without graphics acceleration, see [Tahoe: Setup Assistant stops on a spinner](#tahoe-setup-assistant-stops-on-a-spinner). There the key combination opens a dialog that ignores input.

## Mojave and Catalina: the power button does nothing

`quickemu --vm <vm>.conf --monitor-cmd system_powerdown` has no effect on Mojave and Catalina, and macOS logs no power-button event. The cause is unknown. It is not the hidden hypervisor flag, which the image sets only on Sequoia and Tahoe.

Workaround: shut down from the Apple menu inside the guest.

## All releases: Keyboard Setup Assistant opens at the first login

Keyboard Setup Assistant opens at the first login on Mojave, Catalina, Big Sur, Monterey, Ventura, Sonoma, Sequoia and Tahoe.

Workaround: close it.

## Sonoma: "Creating account" can hang

The "Creating account" spinner can run for about 5 minutes. A "Computer account creation failed" sheet then appears, and the guest clock later freezes. This happened on 2 of 9 Sonoma installs. The account is already written. SecurityAgent crashes in the guest. The host TSC was stable, so the [TSC workaround](#workaround-tscreliable-kernel-parameter) does not prevent it.

Workaround: reset the VM once.

``` shell
quickemu --vm <vm>.conf --monitor-cmd system_reset
```

The login screen appears in about 18 seconds and the account works. On one run the first login also hung with the clock frozen, and a second reset got past it.

## All releases: Apple's server can cut the recovery image download short

Apple's server can cut the recovery image download short, and `curl` reports error 18. In testing, Apple cut single Sequoia downloads two or three times each.

`quickget` retries a download up to 5 times. With curl 7.71.0 or later, it also retries a download that the server cuts short. If every retry fails, `quickget` prints `ERROR! Failed to download <URL> with curl.`, deletes the partial file and stops.

Workaround: run the same `quickget` command again. It downloads the recovery image again from the start and checks it.

# Apple ID Login

Apple ID sign-in fails when many VMs share one serial number, logic board serial (MLB) and MAC address. `quickget` gives each macOS VM its own `macos_serial`, `macos_mlb` and `macaddr` in the VM's `.conf` file. At each launch, `quickemu` writes the serial, the MLB and a ROM value taken from the MAC address to the OpenCore config, and gives the network device that MAC address.

On Sequoia and Tahoe, OpenCore normally hides the hypervisor flag (`hv_vmm_present`) that tells macOS it runs in a VM. During Cuprum installation, Quickemu temporarily disables these patches so Apple's guest agent can start. It restores the patches for the automatic restart. On Sonoma and earlier, OpenCore leaves the flag unchanged.

`quickget` also gives each macOS VM its own `macos_uuid`. At each launch, `quickemu` writes it to the OpenCore `SystemUUID`. macOS reports a Hardware UUID that it derives from `SystemUUID`, so the two values differ.

A VM that was made before this change gets its identity, or only its `macos_uuid`, when you run `quickget` for it again. If you later change `macos_release` to `tahoe`, delete the `macos_serial` and `macos_mlb` lines and run `quickget` again, because Tahoe uses a different Mac model. Apple can still refuse a sign-in.

Because macOS no longer knows that it runs in a VM, some services can behave differently. On Tahoe, one user reports that `PerfPowerServices` uses most of a CPU core with this patch. See [issue #1547](https://github.com/quickemu-project/quickemu/issues/1547) for reports and discussion.

# macOS App Store

If you see *"Your device or computer could not be verified"* when you try to login to the App Store, make sure that your wired ethernet device is `en0`. Use `ifconfig` in a terminal to verify this.

If the wired ethernet device is not `en0`, then then go to *System Preferences* -\> *Network*, delete all the network devices and apply the
changes. Next, open a terminal and run the following:

``` shell
sudo rm /Library/Preferences/SystemConfiguration/NetworkInterfaces.plist
```

Now reboot, and the App Store should work.

# iPhone USB passthrough (Experimental)

Connecting an iPhone to a macOS VM for Xcode development is possible but requires additional configuration. This is an experimental feature with varying success rates depending on your hardware and host Linux distribution.

**Important**: This process is complex and may not work reliably. Consider it experimental and unsupported. For production iOS development, a physical Mac is recommended.

## Prerequisites

- A Linux host (not macOS host)
- iPhone (iPads have lower success rates)
- USB cable (direct connection, not through a hub)
- Desktop computer (laptops report more issues)

## Host configuration

### 1. Create udev rules for iPhone access

Create a udev rule to allow access to iPhone USB devices:

```shell
sudo nano /etc/udev/rules.d/97-iphone.rules
```

Add this line (replace `your-group` with your user's primary group):

```text
SUBSYSTEMS=="usb", ATTRS{idVendor}=="05ac", ATTRS{idProduct}=="*", GROUP="your-group", MODE="0660"
```

Reload the udev rules:

```shell
sudo udevadm control --reload-rules
```

### 2. Stop conflicting services

The host's `usbmuxd` service will compete for the iPhone. Stop and disable it:

```shell
sudo systemctl stop usbmuxd
sudo systemctl mask usbmuxd
```

On some distributions, also stop:

```shell
sudo killall gvfs-afc-volume-monitor 2>/dev/null
```

## VM configuration

Add the iPhone to your macOS VM configuration:

```shell
guest_os="macos"
disk_img="macos-sonoma/disk.qcow2"
img="macos-sonoma/RecoveryImage.img"
macos_release="sonoma"
display="gtk"
usb_devices=("05ac:12a8")
```

**Note**: The product ID `12a8` is common for iPhones, but yours may differ. Find your iPhone's ID with:

```shell
lsusb | grep -i apple
```

## Limitations

- **Disconnect/reconnect loops**: The iPhone may repeatedly disconnect and reconnect. Enabling flight mode on the iPhone sometimes helps
- **Trust dialog timing**: You may need to quickly tap "Trust" on the iPhone when the dialog appears
- **Xcode detection**: Even when connected, Xcode may not detect the device reliably
- **iPads**: Generally have lower success rates than iPhones

## Alternative: Wireless debugging

For a more reliable workflow, consider using Xcode's wireless debugging feature instead of USB passthrough. After pairing the device once on a physical Mac, you can use wireless debugging from the VM.

## Troubleshooting

If you see `LIBUSB_ERROR_NOT_FOUND` or "Device is in use by another application":

1. Verify `usbmuxd` is stopped: `systemctl status usbmuxd`
2. Check no other process has claimed the device: `lsof /dev/bus/usb/*/*`
3. Try a different USB port (USB 2.0 ports sometimes work better)
4. Reboot the host and try again

For detailed troubleshooting and community solutions, see [issue #468](https://github.com/quickemu-project/quickemu/issues/468).
