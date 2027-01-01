# Command-line arguments

Here are the command line arguments for `quickemu`.

```text
Usage
  quickemu --vm ubuntu.conf <arguments>

Arguments
  --access                          : Enable remote spice access support. 'local' (default), 'remote', 'clientipaddress'
  --braille                         : Enable braille support. Requires SDL.
  --delete-disk                     : Delete the disk image and EFI variables
  --delete-vm                       : Delete the entire VM and it's configuration
  --display                         : Select display backend. 'gtk' (default), 'sdl', 'cocoa', 'none', 'spice' or 'spice-app'
  --fullscreen                      : Starts VM in full screen mode (Ctl+Alt+f to exit)
  --ignore-msrs-always              : Configure KVM to always ignore unhandled machine-specific registers
  --shortcut                        : Create a desktop shortcut
  --snapshot apply <tag>            : Apply/restore a snapshot.
  --snapshot create <tag>           : Create a snapshot.
  --snapshot delete <tag>           : Delete a snapshot.
  --snapshot info                   : Show disk/snapshot info.
  --status-quo                      : Do not commit any changes to disk/snapshot.
  --viewer <viewer>                 : Choose an alternative viewer. @Options: 'spicy' (default), 'remote-viewer', 'none'
  --width <width>                   : Set VM screen width. Does nothing without --height
  --height <height>                 : Set VM screen height. Does nothing without --width
  --ssh-port <port>                 : Set ssh-port manually
  --spice-port <port>               : Set spice-port manually
  --public-dir <path>               : Share a host directory with the guest. @Options: '<directory>', 'none' (default: none)
  --monitor <type>                  : Set monitor connection type. @Options: 'socket' (default), 'telnet', 'none'
  --monitor-telnet-host <ip/host>   : Set telnet host for monitor. (default: 'localhost')
  --monitor-telnet-port <port>      : Set telnet port for monitor. (default: '4440')
  --monitor-cmd <cmd>               : Send command to monitor if available. (Example: system_powerdown)
  --serial <type>                   : Set serial connection type. @Options: 'socket' (default), 'telnet', 'none'
  --serial-telnet-host <ip/host>    : Set telnet host for serial. (default: 'localhost')
  --serial-telnet-port <port>       : Set telnet port for serial. (default: '6660')
  --keyboard <type>                 : Set keyboard. @Options: 'usb' (default), 'ps2', 'virtio'
  --keyboard_layout <layout>        : Set keyboard layout.
  --mouse <type>                    : Set mouse. @Options: 'tablet' (default), 'ps2', 'usb', 'virtio'
  --sound-card <type>               : Set sound card. @Options: 'intel-hda' (default), 'ac97', 'es1370', 'sb16', 'none'
  --extra_args <arguments>          : Pass additional arguments to qemu
  --version                         : Print version
```

# Connecting to your VM

## SPICE

The following features are available while using the SPICE protocol:

- Copy/paste between the guest and host
- USB device redirection

To use SPICE add `--display spice` to the Quickemu invocation, this requires that the `spicy` client is installed, available from the `spice-client-gtk` package in Debian/Ubuntu.

```shell
quickemu --vm ubuntu-22.04.conf --display spice
```

To enable copy/paste with a Windows guest, install [SPICE Windows guest tools](https://www.spice-space.org/download.html) in the guest VM.

## Headless

To start a VM with SPICE enabled, but no display attached use `--display none`.
This requires that the `spicy` client is installed, available from the `spice-client-gtk` package in Debian/Ubuntu to connect to the running VM

```shell
quickemu --vm ubuntu-22.04.conf --display none
```

You can also use the `.ports` file in the VM directory to lookup what SSH and SPICE ports the VM is connected to.

```shell
cat ubuntu-22.04/ubuntu-22.04.ports
```

If, for example, the SSH port is set to 22220, and assuming your VM has a started SSH service (details vary by OS), you can typically SSH into it from the host as follows:

```shell
ssh -p 22220 your_vm_user@localhost
```

# Accessibility

Qemu provides support for using BrlAPI to display braille output on a real or fake device.

```shell
quickemu --vm ubuntu-22.04.conf --braille --display sdl
```

# BIOS and EFI

Since Quickemu 2.1.0 `efi` is the default boot option. If you want to override this behaviour then add the following line to the VM
configuration to enable legacy BIOS.

```shell
boot="legacy"
```

# CPU, RAM & Disks

By default, Quickemu will calculate the number of CPUs cores and RAM to allocate to a VM based on the specifications of your host computer. 
You can override this default behaviour and tune the VM configuration to your liking.

Add additional lines to your virtual machine configuration:

- `cpu_cores="4"` - Specify the number of CPU cores allocated to the VM
- `ram="4G"` - Specify the amount of RAM to allocate to the VM
- `disk_size="16G"` - Specify the size of the virtual disk allocated to the VM

## Disk preallocation

Preallocation mode (allowed values: `off` (default), `metadata`, `falloc`, `full`). An image with preallocated metadata is initially larger but can improve performance when the image needs to grow.

Specify what disk preallocation should be used, if any, when creating the system disk image by adding a line like this to your VM
configuration.

```shell
preallocation="metadata"
```

**CD-ROM disks**

If you want to expose an ISO image from the host to guest add the following line to the VM configuration:

```shell
fixed_iso="/path/to/image.iso"
```

**Floppy disks**

If you're like [Alan Pope](https://popey.com) you'll probably want to
mount a floppy disk image in the guest. To do so add the following line
to the VM configuration:

```shell
floppy="/path/to/floppy.img"
```

# Display resolutions

`qemu` will always default to the primary monitor to display the VM's window.
The default resolution that `quickemu` will request for virtual machines is 1280 x 800.
This can be overridden by setting `width` and `height` in the VM configuration files or passing `--width` and `--height` as command line arguments, for example:

```shell
quickemu --vm ubuntu-22.04-desktop.conf --width 1920 --height 1080
```

## Display backend and GPU acceleration

Quickemu selects the display device based on the guest OS and the `--display` option. **Not all combinations support GPU acceleration (VirGL).**

GPU acceleration via VirGL requires a virtio GPU device. When VirGL is on, Quickemu uses the GL variant of the device, for example `virtio-vga-gl`. Only some display backends support it:

| Guest OS | Display Backend | GPU Device | VirGL Acceleration |
|----------|-----------------|------------|-------------------|
| Linux | `gtk` (default) | virtio-vga | Yes |
| Linux | `sdl` | virtio-vga | Yes |
| Linux | `spice-app` | virtio-gpu | Yes |
| Linux | `spice` (local) | virtio-gpu | Yes |
| Linux | `spice` (`--access remote`) | virtio-gpu | No |
| Linux | `none` | virtio-gpu | No |
| Windows | `gtk` (default) | virtio-vga | Yes |
| Windows | `sdl` | virtio-vga | Yes |
| Windows | `cocoa` | virtio-vga | Yes |
| Windows | `spice-app` | virtio-vga | Yes |
| Windows | `spice` | qxl-vga | No |
| Windows | `none` | qxl-vga | No |
| macOS | All (Intel Mac host, Big Sur or newer, QEMU 10.0+; untested) | apple-gfx-pci | No (Metal acceleration) |
| macOS | All (other hosts and releases) | vmware-svga | No |
| BSD | All | VGA | No |

If QEMU has no GTK support, Quickemu falls back to `sdl`. Local `spice` renders VirGL through an `egl-headless` display, so it keeps clipboard sharing and USB redirection. Remote SPICE access cannot use VirGL.

## OpenGL 4.6 and Vulkan

When VirGL is on, Quickemu also maps host GPU memory into the guest (blob resources) if QEMU supports it and the host runs Linux 6.13 or newer. Guests then get OpenGL 4.6 instead of 4.3. The display line shows `Blob (on)` when this is active.

To give Linux guests Vulkan through Venus, add this to the VM configuration file:

```shell
vulkan="on"
```

Venus needs blob resources, and QEMU built with Venus support. The guest needs Linux 5.16 or newer and Mesa 24.2 or newer. Check it in the guest with `vulkaninfo --summary`, which lists a `Virtio-GPU Venus` device.

## Multiscreen support

To enable multiple virtual monitors, add the `max_outputs` option to your VM configuration file:

```shell
max_outputs="2"
```

This configures the virtual GPU to support up to the specified number of displays. The actual behaviour depends on your display backend and guest OS support.

## macOS display resolutions

`width` and `height` set the display resolution of a macOS guest. The default is 1920 x 1080. Quickemu writes the resolution to the OpenCore configuration each time the VM starts, so this needs `mtools` on the host.

The resolution must be a mode that the OVMF firmware supports. With another resolution, the guest keeps the firmware mode. 1920 x 1080 is tested on every release, and 1920 x 1200 on Mojave, Catalina, Big Sur, Monterey, Ventura and Sequoia. Both give a workspace of the same size. 1280 x 720 and 2560 x 1440 also work. At 3840 x 2160, macOS Sonoma uses HiDPI, so text is sharper but the workspace is 1920 x 1080.

# File Sharing

File sharing is off by default. To share a host directory with the guest, set `public_dir` in the VM configuration or pass `--public-dir`:

```shell
public_dir="/home/user/Public"
```

`public_dir="none"` turns file sharing off. Quickemu attaches one sharing device, chosen by the host and guest operating systems:

| Guest (`guest_os`)          | Linux host | macOS host |
|-----------------------------|------------|------------|
| `linux`                     | virtiofs   | 9p         |
| `windows`, `windows-server` | virtiofs   | none       |
| every other guest           | 9p         | 9p         |

virtiofs needs the standalone Rust `virtiofsd` on the host. When `virtiofsd` is not installed, or exits during start-up, Quickemu stops before boot. A common cause of the exit is a host that blocks unprivileged user namespaces, such as Ubuntu 24.04 with AppArmor. virtiofs is off while the VM boots from an ISO, and is available after installation.

Quickemu prints the guest mount command when the virtual machine is started. For example:

```text
     - virtiofs: On guest: sudo mount -t virtiofs Public-user ~/Public
```

`virtiofsd` writes its output to `<vm>-virtiofsd.log` in the VM directory.

# Networking

Quickemu sets up User Networking, which provides a full TCP/IP stack within QEMU to implement a virtual NAT'd network, which is (10.0.2.0/24) by default.
From inside the guest, connecting to a port on the "gateway" IP address of 10.0.2.2 will connect to that port on the host; so for instance `ssh 10.0.2.2` will SSH from the guest to the host.

## Disable networking

To completely disable all network interfaces in a guest VM add this additional line to your virtual machine configuration:

```shell
network="none"
```

Since Quickemu 4.9.5 you can also use the command line argument `--offline` to completely override any networking configuration and disable networking for the given VM.

## Restricted networking

You can isolate the guest from the host (and broader network) using the restrict option, which will restrict networking to just the guest and any virtual devices.

This can be used to prevent software running inside the guest from phoning home while still providing a network inside the guest. Add this additional line to your virtual machine configuration:

```shell
network="restrict"
```

## Bridged networking

To connect your virtual machine to a preconfigured network bridge, add an additional line to your virtual machine configuration:

```shell
network="br0"
```

If you want to have a persistent MAC address for your bridged network interface in the guest VM you can add `macaddr` to the virtual machine
configuration. QEMU requires that the MAC address is in the range: **52:54:00:AB:00:00 - 52:54:00:AB:FF:FF**

So you can specify a MAC address with something like this in the VM configuration:

```
macaddr="52:54:00:AB:51:AE"
```

## Port forwarding

Add an additional line to the virtual machine configuration. For example:

```shell
port_forwards=("8123:8123" "8888:80")
```

In the example above:

- Port 8123 on the host is forwarded to port 8123 on the guest.
- Port 8888 on the host is forwarded to port 80 on the guest.

# Clipboard sharing

To share the clipboard between the host computer and the guest VM you need to use the SPICE viewer on the host and have the SPICE vdagent installed on the guest.

## Host

Start the VM with `--display spice`, for example:

```shell
quickemu --vm nixos-23.11-gnome.conf --display spice
```

## Guest

A growing number of Linux distributions including the SPICE vdagent in their live images.
The SPICE vdagent needs to be installed and running on the guest in order to share the clipboard.

### SPICE vdagent on Debian & Ubuntu

On Debian and Ubuntu this can be installed as follows:

```shell
sudo apt-get install spice-vdagent
```

### SPICE vdagent on NixOS

If you run NixOS you will need to enable the SPICE vdagent daemon, by adding the following to your configuration:

```nix
services.spice-vdagentd.enable = true;
```

### SPICE vdagent on Windows

If you created your Windows 10 or Windows 11 virtual machine with `quickget`, the required drivers were automatically installed.

# USB redirection

Quickemu passes host USB devices through to the guest with the `usb_devices` setting. With a SPICE display, a SPICE viewer can also redirect devices while the VM runs.

**NOTE!** When a USB device is redirected from the host, it will not be usable by host operating system until the guest redirection is stopped. Therefore, do not redirect the input devices, such as the keyboard and mouse, as it will be difficult (or impossible) to revert the situation.

Quickemu chooses the USB controller for each guest. The `usb_controller` setting and the `--usb-controller` option are ignored.

## Host pass-through

Add a `usb_devices` line to your virtual machine configuration. It works with every display. For example:

```shell
usb_devices=("046d:082d" "046d:085e")
```

In the example above:

- The USB device with vendor_id `046d` and product_id `082d` will be exposed to the guest.
- The USB device with vendor_id `046d` and product_id `085e` will be exposed to the guest.

The USB device nodes must be writable by your user. If they are not, `quickemu` will display the appropriate commands to modify the USB device(s) access permissions, like this:

```text
 - USB:      Host pass-through requested:
             x Sennheiser Communications EPOS GTW 270 on bus 001 device 005 needs permission changes:
               sudo chown -v user:root /dev/bus/usb/001/005
               ERROR! USB permission changes are required 👆
```

## SPICE redirection

When `display` is `spice`, `spice-app` or `none`, a SPICE viewer can attach USB devices to the running guest. It does not require any elevated permission. With `spice-app`, QEMU opens the viewer, so use the menu in that viewer. With the `gtk` or `sdl` display, use `usb_devices` instead.

Both `spicy` from [spice-gtk](https://www.spice-space.org/spice-gtk.html) and `remote-viewer` from [virt-viewer](https://gitlab.com/virt-viewer/virt-viewer) support this feature. Start Quickemu with `--display spice`, then choose the device(s) to attach to the guest:

- `spicy` (default)
  - Select `Input` -> `Select USB Device for redirection` from the menu.
- `remote-viewer`
  - Select `File` -> `USB device selection` from the menu.

To ensure that this functionality works as expected, make sure that you have installed the necessary SPICE Guest Tools on the virtual machine.

### Enabling SPICE USB redirection on NixOS

If you encounter this error when using NixOS as the host:

```text
Error setting facl: Operation not permitted
```

You need to enable SPICE USB Redirection, by adding the following to your configuration:

```nix
virtualisation.spiceUSBRedirection.enable = true;
```

# TPM

Since Quickemu 2.2.0 a software emulated TPM device can be added to guest virtual machines.
Just add `tpm="on"` to your VM configuration; **`quickget` will automatically add this line to Windows 11 virtual machines.**

# Managing multiple VMs from the same OS

You can create multiple independent VMs from a single downloaded ISO image. Each VM needs its own configuration file and disk image.

## Creating additional VMs

1. Copy the original configuration file with a new name:

```shell
cp ubuntu-24.04.conf ubuntu-24.04-testing.conf
```

2. Edit the new configuration to use a different disk image path:

```shell
guest_os="linux"
disk_img="ubuntu-24.04-testing/disk.qcow2"
iso="ubuntu-24.04/ubuntu-24.04.iso"
```

3. Create the directory for the new VM:

```shell
mkdir ubuntu-24.04-testing
```

4. Start the new VM - quickemu will create a fresh disk image:

```shell
quickemu --vm ubuntu-24.04-testing.conf
```

**Important**: Each VM must have a unique `disk_img` path. The ISO can be shared between configurations since it's read-only during installation.

## Recommended directory structure

For managing multiple VMs of the same OS, consider this structure:

```text
~/quickemu/
├── ubuntu-24.04/
│   ├── ubuntu-24.04.iso      # Shared ISO
│   └── disk.qcow2            # Primary VM disk
├── ubuntu-24.04-dev/
│   └── disk.qcow2            # Development VM disk
├── ubuntu-24.04-testing/
│   └── disk.qcow2            # Testing VM disk
├── ubuntu-24.04.conf         # Primary VM config
├── ubuntu-24.04-dev.conf     # Development VM config
└── ubuntu-24.04-testing.conf # Testing VM config
```

Each configuration file points to its respective disk image while sharing the same ISO:

```shell
# ubuntu-24.04-dev.conf
guest_os="linux"
disk_img="ubuntu-24.04-dev/disk.qcow2"
iso="ubuntu-24.04/ubuntu-24.04.iso"
```

# Desktop shortcuts

Desktop shortcuts can be created for a VM, the shortcuts are saved in `~/.local/share/applications`. Here is an example of how to create a
shortcut.

```shell
quickemu --vm ubuntu-22.04-desktop.conf --shortcut
```