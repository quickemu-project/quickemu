---
author: Martin Wimpress
date: February 2, 2026
footer: quickemu_conf
header: Quickemu Configuration Manual
section: 5
title: QUICKEMU_CONF
---

# NAME

quickemu_conf - Options and parameters in the quickemu \<vm\>.conf

# DESCRIPTION

**quickemu** will create and run highly optimised desktop virtual
machines for Linux, macOS and Windows. It uses sensible defaults, but
many configuration options can be overridden in the required
configuration file, which will as a minimum specify the path to the
installation ISO and QEMU disk for the installed VM

The configuration file is *parsed as data*, never executed as shell.
Each non-comment line must be a single assignment using one of these
forms:

- `key="value"`, `key='value'`, `key=value` or `key=` (empty)
- `key+="value"`, `key+='value'`, `key+=value` (append to a scalar)
- `key=("item" ...)` or `key+=("item" ...)` (lists; only
  `port_forwards` and `usb_devices` are list options)

Unknown keys are an error. Scalar values must not contain `$`, `` ` ``,
`\` or the quote character in use; list items are limited to
`[A-Za-z0-9._:/+-]`. Unquoted values may not contain spaces or shell
metacharacters, and trailing commands or command substitution are
rejected. Quoted values are stored as data and are shell-quoted again
when the launcher script is written.

# OPTIONS

These are the accepted keys and defaults for the \<vm\>.conf file,
including `vulkan`. Any key not listed here is rejected.

``` shell
# Lowercase variables are used in the VM config file only
arch=""
boot="efi"
bridge=""
cpu_cores=""
# QEMU CPU model; empty = auto
cpu_model=""
disk_format="qcow2"
disk_img=""
disk_size=""
display=""
extra_args=""
fixed_iso=""
floppy=""
gl=""
guest_os="linux"
height=""
img=""
iso=""
macaddr=""
macos_mlb=""
macos_release=""
macos_serial=""
macos_uuid=""
macos_verbose="off"
max_outputs=""
network=""
port_forwards=()
preallocation="off"
ram=""
secureboot="off"
tpm="off"
usb_devices=()
viewer=""    # empty: spicy, else remote-viewer, else none, whichever is installed
viewer_extra_args=""
# options: off, on (Venus Vulkan for Linux guests with VirGL)
vulkan="off"
width=""
ssh_port=""
spice_port=""
public_dir=""  # empty: no file sharing
monitor="socket"
monitor_telnet_port="4440"
monitor_telnet_host="localhost"
monitor_cmd=""
serial="socket"
serial_telnet_port="6660"
serial_telnet_host="localhost"
# options: ps2, usb, virtio
keyboard="usb"
keyboard_layout="en-us"
# options: ps2, usb, tablet, virtio
mouse="tablet"
# options: ac97, es1370, ich9-intel-hda, intel-hda, sb16, usb-audio, virtio-sound-pci, none
sound_card=""
# options: hda-duplex, hda-micro, hda-output
sound_duplex="hda-micro"
```

# EXAMPLES

``` shell
guest_os="linux"
disk_img="debian-bullseye/disk.qcow2"
iso="debian-bullseye/firmware-11.0.0-amd64-DVD-1.iso"
```

The default macOS configuration looks like this:

``` shell
guest_os="macos"
img="macos-catalina/RecoveryImage.img"
disk_img="macos-catalina/disk.qcow2"
macos_release="catalina"
```

- `guest_os="macos"` instructs Quickemu to optimise for macOS.
- `macos_release="catalina"` instructs Quickemu to optimise for a
  particular macOS release.
  - For example VirtIO Network and Memory Ballooning are available in
    Big Sur and newer, but not previous releases.
  - And VirtIO Block Media (disks) are supported/stable in Catalina and
    newer.
- `macos_verbose="on"` shows the verbose kernel text while macOS boots.
  The default `off` boots to the Apple logo.
- `macos_serial` and `macos_mlb` give the VM its own Mac serial number
  and logic board serial (MLB). When both are set with `macaddr`,
  Quickemu writes them to the OpenCore config at each launch, with the
  ROM taken from `macaddr`, and gives the network device that MAC
  address in user, restrict and bridge networking. `quickget` writes `macos_serial`,
  `macos_mlb` and `macaddr` for macOS VMs. Without these keys, the VM
  uses the shared identity of the OpenCore image.
- `macos_uuid` sets the `SystemUUID` in the OpenCore config at each
  launch. macOS reports a Hardware UUID that it derives from this value,
  so the two values differ. `quickget` writes `macos_uuid` for macOS
  VMs. Without this key, the VM uses the shared `SystemUUID` of the
  OpenCore image.

The default Windows 11 configuration looks like this:

``` shell
guest_os="windows"
disk_img="windows-11/disk.qcow2"
iso="windows-11/Win11_EnglishInternational_x64.iso"
fixed_iso="windows-11/virtio-win.iso"
tpm="on"
secureboot="on"
```

- `guest_os="windows"` instructs `quickemu` to optimise for Windows.
- `fixed_iso=` specifies the ISO image that provides VirtIO drivers.
- `tpm="on"` instructs `quickemu` to create a software emulated TPM
  device using `swtpm`.

### BIOS and EFI

Since Quickemu 2.1.0 `efi` is the default boot option. If you want to
override this behaviour then add the following line to you VM
configuration to enable legacy BIOS.

- `boot="legacy"` - Enable Legacy BIOS boot

### Tuning CPU cores, RAM & disks

By default, Quickemu will calculate the number of CPUs cores and RAM to
allocate to a VM based on the specifications of your host computer. You
can override this default behaviour and tune the VM configuration to
your liking.

Add additional lines to your virtual machine configuration:

- `cpu_cores="4"` - Specify the number of CPU cores allocated to the VM
- `ram="4G"` - Specify the amount of RAM to allocate to the VM
- `disk_size="16G"` - Specify the size of the virtual disk allocated to
  the VM

### Disk preallocation

Preallocation mode (allowed values: `off` (default), `metadata`,
`falloc`, `full`). An image with preallocated metadata is initially
larger but can improve performance when the image needs to grow.

Specify what disk preallocation should be used, if any, when creating
the system disk image by adding a line like this to your VM
configuration.

- `preallocation="metadata"`

### CD-ROM disks

If you want to expose an ISO image from the host to guest add the
following line to the VM configuration:

- `fixed_iso="/path/to/image.iso"`

### Floppy disks

If you're like [Alan Pope](https://popey.com) you'll probably want to
mount a floppy disk image in the guest. To do so add the following line
to the VM configuration:

- `floppy="/path/to/floppy.img"`

### File Sharing

File sharing is off by default. To share a host directory with the
guest, set `public_dir` in the VM configuration or pass `--public-dir`:

``` shell
public_dir="/home/user/Public"
```

`public_dir="none"` turns file sharing off. Quickemu attaches one
sharing device, chosen by the host and guest operating systems:

| Guest (`guest_os`)          | Linux host | macOS host |
|-----------------------------|------------|------------|
| `linux`                     | virtiofs   | 9p         |
| `windows`, `windows-server` | virtiofs   | none       |
| every other guest           | 9p         | 9p         |

virtiofs needs the standalone Rust `virtiofsd` on the host. When
`virtiofsd` is not installed, or exits during start-up, Quickemu
stops before boot. A common cause of the exit is a host that blocks
unprivileged user namespaces, such as Ubuntu 24.04 with AppArmor.
virtiofs is off while the VM boots from an ISO, and is available after
installation.

Quickemu prints the guest mount command when the virtual machine is
started. For example:

     - virtiofs: On guest: sudo mount -t virtiofs Public-user ~/Public

`virtiofsd` writes its output to `<vm>-virtiofsd.log` in the VM
directory.

### Networking

#### Port forwarding

Add an additional line to your virtual machine configuration. For
example:

- `port_forwards=("8123:8123" "8888:80")`

In the example above:

- Port 8123 on the host is forwarded to port 8123 on the guest.
- Port 8888 on the host is forwarded to port 80 on the guest.

#### Disable networking

To completely disable all network interfaces in a guest VM add this
additional line to your virtual machine configuration:

- `network="none"`

#### Restricted networking

You can isolate the guest from the host (and broader network) using the
restrict option, which will restrict networking to just the guest and
any virtual devices.

This can be used to prevent software running inside the guest from
phoning home while still providing a network inside the guest. Add this
additional line to your virtual machine configuration:

- `network="restrict"`

#### Bridged networking

Connect your virtual machine to a preconfigured network bridge. Add an
additional line to your virtual machine configuration:

- `network="br0"`

If you want to have a persistent MAC address for your bridged network
interface in the guest VM you can add `macaddr` to the virtual machine
configuration. QEMU requires that the MAC address is in the range:
**52:54:00:AB:00:00 - 52:54:00:AB:FF:FF**

So you can generate your own MAC addresses with:

- `macaddr="52:54:00:AB:51:AE"`

### USB redirection

Quickemu passes host USB devices through to the guest with the
`usb_devices` setting. With a SPICE display, a SPICE viewer can also
redirect devices while the VM runs.

**NOTE!** When a USB device is redirected from the host, it will not be
usable by host operating system until the guest redirection is stopped.
Therefore, do not redirect the input devices, such as the keyboard and
mouse, as it will be difficult (or impossible) to revert the situation.

Quickemu chooses the USB controller for each guest. The `usb_controller`
setting and the `--usb-controller` option are ignored.

#### Host pass-through

Add a `usb_devices` line to your virtual machine configuration. It works
with every display. For example:

- `usb_devices=("046d:082d" "046d:085e")`

In the example above:

- The USB device with vendor_id 046d and product_id 082d will be exposed
  to the guest.
- The USB device with vendor_id 046d and product_id 085e will be exposed
  to the guest.

The USB device nodes must be writable by your user. If they are not,
`quickemu` will display the appropriate commands to modify the USB
device(s) access permissions, like this:

     - USB:      Host pass-through requested:
                 x Sennheiser Communications EPOS GTW 270 on bus 001 device 005 needs permission changes:
                   sudo chown -v user:root /dev/bus/usb/001/005
                   ERROR! USB permission changes are required 👆

#### SPICE redirection

When `display` is `spice`, `spice-app` or `none`, a SPICE viewer can
attach USB devices to the running guest. It does not require any
elevated permission. With `spice-app`, QEMU opens the viewer, so use the
menu in that viewer. With the `gtk` or `sdl` display, use `usb_devices`
instead.

Both `spicy` from
[spice-gtk](https://www.spice-space.org/spice-gtk.html) and
`remote-viewer` from
[virt-viewer](https://gitlab.com/virt-viewer/virt-viewer) support this
feature. Start Quickemu with `--display spice`, then choose the
device(s) to attach to the guest:

- `spicy` (default when installed)
  - Select `Input` -\> `Select USB Device for redirection` from the
    menu.
- `remote-viewer`
  - Select `File` -\> `USB device selection` from the menu.

To ensure that this functionality works as expected, make sure that you
have installed the necessary SPICE Guest Tools on the virtual machine.

Automatic redirection of specific devices can be configured in the
configuration file by setting the `viewer_extra_args` variable.

For example (in the configuration file):

    viewer_extra_args="--spice-usbredir-redirect-on-connect=-1,0x1234,0x5678,-1,1"

Where `0x1234` and `0x5678` are example USB VID and PID, respectively.

The string format is described at:
<https://www.spice-space.org/usbredir.html#filter-string-format>.

##### Enabling SPICE redirection on NixOS

On NixOS, if you encounter this error:

    Error setting facl: Operation not permitted

Try setting [the following
option](https://search.nixos.org/options?channel=23.11&show=virtualisation.spiceUSBRedirection.enable&from=0&size=50&sort=relevance&type=packages&query=spiceusbredirec):

``` nix
virtualisation.spiceUSBRedirection.enable = true;
```

### TPM

Since Quickemu 2.2.0 a software emulated TPM device can be added to
guest virtual machines. Just add `tpm="on"` to your VM configuration.
`quickget` will automatically add this line to Windows 11 virtual
machines.

# AUTHORS

Written by Martin Wimpress.

# BUGS

Submit bug reports online at:
<https://github.com/quickemu-project/quickemu/issues>

# SEE ALSO

Full sources at: <https://github.com/quickemu-project/quickemu>

quickget(1), quickemu(1), quickgui(1)
