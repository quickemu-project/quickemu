# Automatically create Windows guests

`quickget` can download **Windows 10** and **Windows 11** automatically and create an optimised virtual machine configuration.
This configuration also includes the [VirtIO drivers for Windows](https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/).

`quickget` can also download Windows Server [2016](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2016), [2019](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2019), [2022](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2022), and [2025](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2025).

`quickget` downloads Microsoft's Media Creation Tool ESD files for Windows 10 and 11, checks their hash, and builds a Pro-only ISO named like `Win11_26H2_Pro_en-gb_x64.iso`. The build needs `wimlib` and `cabextract`, and about 2.5 times the ESD size in free disk space (about 16.5 GB for Windows 11). When the ISO already exists, `quickget` skips the download and the conversion. When a download stops, run `quickget` again to resume it.

If the catalogue request or the conversion fails, `quickget` prints the manual steps. Download the ISO in a web browser from Microsoft, and save it in the VM directory under the name that `quickget` prints.

**NOTE!** Windows Server installs unattended as Standard with Desktop Experience, with the VirtIO guest drivers and agents. It uses emulated IDE disks and Intel E1000 network devices instead of VirtIO storage and networking.

``` shell
quickget windows 11
quickemu --vm windows-11.conf
```

-   Complete the installation as you normally would.
-   All relevant drivers and services should be installed automatically.
-   On a Linux host with `public_dir` set, the shared folder is mounted
    from the first start after installation, usually as drive `Z:`, or
    the next free letter below it.
-   A local administrator user account is automatically created, with
    these credentials:
    -   Username: `Quickemu`
    -   Password: `quickemu`

**Regional versions**

By default `quickget` will download the *"English International"* release (*"English (United States)"* for server releases), but you can
optionally specify one of the supported languages: For example:

``` shell
quickget windows 11 "Chinese (Traditional)"
```

The default Windows 11 configuration looks like this:

``` shell
guest_os="windows"
disk_img="windows-11/disk.qcow2"
iso="windows-11/Win11_26H2_Pro_en-gb_x64.iso"
fixed_iso="windows-11/virtio-win.iso"
tpm="on"
secureboot="off"
```

-   `guest_os="windows"` instructs `quickemu` to optimise for Windows.
-   `fixed_iso=` specifies the ISO image that provides VirtIO drivers.
-   `tpm="on"` instructs `quickemu` to create a software emulated TPM device using `swtpm`.

# Windows 11 System Requirements

Windows 11 has stricter hardware requirements than previous versions. Microsoft requires:

- **Minimum 2 CPU cores** (1 GHz or faster)
- 4 GB RAM minimum
- TPM 2.0
- Secure Boot capable

## CPU Core Requirement

As of quickemu 4.9.7, Windows 11 guests automatically receive a minimum of 2 CPU cores, even on hosts with limited resources. This prevents installation failures that occur when Windows 11 detects fewer than 2 cores.

You can still allocate more cores by setting `cpu_cores` in your configuration file:

```shell
cpu_cores="4"
```

See [PR #1797](https://github.com/quickemu-project/quickemu/pull/1797) for implementation details.

# Customising Windows VM startup

When `quickget` downloads Windows 10, Windows 11, or Windows Server, it creates an unattended installation that automatically configures the VM. You can customise this process by modifying the `autounattend.xml` file.

## Adding custom startup scripts

The unattended installation includes a `FirstLogonCommands` section that runs commands after the first user login. To add your own scripts:

1. Locate the unattended files in your VM directory:

```shell
ls windows-11/unattended/
```

2. Edit `autounattend.xml` and find the `FirstLogonCommands` section (near the end of the file)

3. Add your custom commands. Each command needs an `Order` number (higher numbers run later):

```xml
<FirstLogonCommands>
  <!-- Existing commands are here with Order 1-8 -->
  
  <SynchronousCommand wcm:action="add">
    <CommandLine>powershell -ExecutionPolicy Bypass -File F:\setup.ps1</CommandLine>
    <Description>Run custom setup script</Description>
    <Order>9</Order>
  </SynchronousCommand>
</FirstLogonCommands>
```

4. Place your script in the `unattended/` directory so it's included in the ISO

5. Regenerate the unattended ISO:

```shell
mkisofs -quiet -J -o windows-11/unattended.iso windows-11/unattended/
```

## Drive letter reference

During Windows installation, drives are assigned as follows:

- **C:** - Windows system drive
- **E:** - VirtIO drivers ISO (`virtio-win.iso`)
- **F:** - Unattended configuration ISO (`unattended.iso`)

## Disabling unattended installation

To perform a manual Windows installation instead:

```shell
quickget windows 11 --disable-unattended
```

This skips creating the `autounattend.xml` and related files, allowing you to configure Windows manually during installation.

## Starting fresh

To regenerate the default unattended configuration after making changes:

1. Delete the existing unattended files:

```shell
rm -rf windows-11/unattended/ windows-11/unattended.iso
```

2. Re-run quickget (it will recreate the unattended files):

```shell
quickget windows 11
```

# Known Issues

## SPICE display causes freezes

Windows 10 and Windows 11 guests may freeze approximately 20 seconds after boot when using `--display spice`. The freeze typically occurs when interacting with the VM, such as opening files or a web browser.

**Workaround**: Use the default SDL display instead of SPICE:

```shell
# Instead of this (causes freezes):
quickemu --vm windows-11.conf --display spice

# Use this:
quickemu --vm windows-11.conf
```

**Trade-off**: Window resizing and SPICE-specific features (clipboard sharing, USB redirection via SPICE) will not be available with SDL display.

This appears to be an upstream SPICE/QEMU limitation rather than a quickemu bug. See [issue #1670](https://github.com/quickemu-project/quickemu/issues/1670) for details.