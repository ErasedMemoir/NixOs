# NixOS

My NixOS setup: Sway, a root that is wiped at every boot and Secure Boot, in a
single flake.

```
hosts/<name>/     a machine: user, time zone, keyboard, hardware
modules/nixos/    system
modules/home/     desktop and programs (Home Manager)
users/<name>/     Home Manager modules for that user only
install.sh        installer, for the NixOS ISO
```

Every directory in `hosts/` becomes `nixosConfigurations.<name>`. Modules are
imported automatically, but the flake only sees files known to git: run
`git add` on new ones.

## Usage

```sh
nh os switch       # apply the configuration
nh os switch -u    # update the inputs first
nh os boot         # apply at the next boot
nix fmt            # format
nix flake check    # evaluate every host
```

Older generations are in the boot menu.

## Keys

| Keys                  | Action                                   |
| --------------------- | ---------------------------------------- |
| `Super+Enter`         | terminal                                 |
| `Super+D`             | launcher                                 |
| `Super+B` / `F` / `C` | Firefox / files / Discord                |
| `Super+1` ... `0`     | workspace, with `Shift` moves the window |
| `Super+arrows`        | focus, with `Shift` moves the window     |
| `Super+Shift+Q`       | close                                    |
| `Super+Shift+F`       | fullscreen                               |
| `Super+Shift+Space`   | floating                                 |
| `Super+Shift+B` / `V` | split horizontally / vertically          |
| `Super+V`             | clipboard history                        |
| `Super+Shift+S`       | copy a screenshot of an area             |
| `Print`               | same, but open it in an editor           |
| `Super+Escape`        | lock                                     |
| `Super+Shift+E`       | power menu                               |

The words in the bar open panels: `net` for Wi-Fi, Bluetooth, airplane mode
and Cloudflare WARP, `info` for temperatures and usage, `set` for power
profile, night light and notifications, `vol` for the audio devices.

## Install

For x86_64 machines with UEFI. The disk is erased. The example is a machine
called `my-laptop` with a user called `alex`.

### 1. Boot the ISO

Write the minimal ISO from https://nixos.org/download to a USB stick, with
[Rufus](https://rufus.ie) in DD mode or

```sh
sudo dd if=nixos-minimal.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Turn off Secure Boot in the firmware, boot from the stick, connect with
`nmtui` and become root with `sudo -i`.

```sh
nix-shell -p git
git clone https://github.com/ErasedMemoir/NixOs
cd NixOs
```

### 2. Describe the machine

```sh
mkdir -p hosts/my-laptop users/alex

cat > hosts/my-laptop/default.nix <<'EOF'
{
  networking.hostName = "my-laptop";
  my.user = "alex";

  time.timeZone = "Europe/London";
  console.keyMap = "uk";
  services.xserver.xkb.layout = "gb";

  hardware.facter.reportPath = ./facter.json;
  system.stateVersion = "26.11";
}
EOF

cat > users/alex/git.nix <<'EOF'
{
  programs.git.settings.user = {
    name = "Alex";
    email = "alex@example.com";
  };
}
EOF

git add hosts/my-laptop users/alex
./install.sh facter my-laptop
```

- `console.keyMap` is the keyboard of the login screen, `xkb.layout` the one of
  the desktop. For most countries both are the country code: `de`, `fr`, `it`.
- `stateVersion` is the version of the ISO and never changes afterwards.
- `facter` writes the hardware of the machine to `facter.json`, without serial
  numbers.

### 3. Install

```sh
lsblk                                         # find the disk
./install.sh format my-laptop /dev/nvme0n1    # erase it
./install.sh install my-laptop                # choose the password, install
```

Then reboot without the stick. If something fails after `format`, run
`./install.sh mount my-laptop /dev/nvme0n1` and `install` again.

The repository is copied to `/etc/nixos`: commit the new host there.

### 4. Secure Boot

The keys are created during the installation, in `/var/lib/sbctl`.

1. In the firmware, put Secure Boot in Setup Mode ("Clear keys", "Delete all
   keys").
2. Run `sudo sbctl enroll-keys --microsoft --firmware-builtin`.
3. Turn on Secure Boot in the firmware and check with `sbctl status`.

If the machine does not boot, turn Secure Boot off and run
`sudo sbctl verify`.

## Persistence

Only `/nix`, `/home`, `/data` and `/boot` survive a reboot. A module that has
state to keep declares it with `preservation.preserveAt."/data"`.

## Password

The hash is in `/data/secrets/<user>.hash`, without it the account is locked.
To change the password:

```sh
nix run nixpkgs#mkpasswd -- -m yescrypt | sudo tee /data/secrets/$USER.hash > /dev/null
nh os switch
```

## Hardware and power

- Drivers come from `facter.json`. NVIDIA cards from the GTX 16xx on use the
  open driver and the LTS kernel. Older ones and hybrid laptops need the
  options listed in `modules/nixos/hardware/nvidia.nix`.
- The power profile is performance on AC or above 60 % of battery, balanced
  above 20 %, power-saver below. The `set` panel overrides it until reboot.
- The screen locks after 5 minutes and the machine sleeps after 15, unless
  audio is playing or a window is fullscreen. With hibernation set up as in
  `hosts/hp15`, it hibernates after two hours of sleep or when the battery is
  almost empty.
