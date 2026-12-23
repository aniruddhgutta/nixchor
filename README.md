# nixchor

to be deterministic or imperative, that is the question.

**nixchor** is a [finix](https://github.com/finix-community/finix)-based fork of
[petrichor](https://codeberg.org/oceanicc/petrichor) which (hopefully) sticks to
the original idea of user friendly, functional and clean dotfiles.

- Why? Because nix is an AWESOME packaging method, and its declarative nature is
  a nice addon.
- Why finix? One of the biggest weaknesses of `nixos` has always been it's
  imperative module imports. Finix solves that by leaving everything opt-out,
  and providing abstractions for common modules such as `firewalls` and `inits`.
- `petrichor` will still remain installable by (WIP) setup scripts.

> [!NOTE]
> Looking for a vanilla `nixos` configuration? check out the
[nixos branch](../nixos), but please don't use it, it's not maintained anymore.

---

## Info

| nixchor   | utils                                                   |
| --------- | ------------------------------------------------------- |
| init      | dinit                                                   |
| boot      | limine (opt: secure-boot)                               |
| coreutils | busybox                                                 |
| network   | iwd (opt: dhcpcd)                                       |
| cron      | fcron                                                   |
| logger    | s6                                                      |
| session   | seatd                                                   |
| device    | gardendevd                                              |
| greeter   | tuigreet                                                |
| container | docker (WIP)                                            |

> [!NOTE]
> Session and device options are defined in `base/stack.nix` and can be
> configured with:
> `stack.devices = <device manager` and `stack.session = <session>`
>
> Defaults: `eudev` and `elogind`

---

## Prerequisites

For `misato` (my homelabs):
- Tailscale auth key: `/etc/tailscale-key`
- Duckdns token: `/etc/duckdns-token`

---

## Installation

The recommended installation method according to the
[wiki](https://finix-community.github.io/finix) is to bootstrap it from a
`nixos` image or use their experimental
[graphical installer](https://github.com/finix-community/installer).

An existing `nixos` installation can also be converted to a `finix` install by
following the [configuration](https://finix-community.github.io/finix/installation.html#configuration)
section on the installation page of the wiki, and building a new _bootable_
generation (eg: `nh os boot .`), but isn't recommended by the community due to
messy issues which can arise. However I haven't observed any myself when I was
daily driving a `finix`-`nixos` multi-boot install on my laptop.

---

## Secure-boot instructions

- Reboot into firmware and clear the Secure Boot keys ("Reset to Setup Mode" /
  "Clear all keys", not "restore factory defaults"), then boot back into Finix
- Confirm `doas sbctl status | grep 'Setup Mode'` says `Enabled`
- Rebuild with `nixos-rebuild boot --sudo --flake .` (Important: `boot`, not
  `switch`). Limine's install hook generates the keys, enrolls them
  (`autoEnrollKeys`) and signs `BOOTX64.EFI` in this single run, so Setup Mode
  must already be active. This only happens when no keys exist yet: if an
  earlier attempt left `/var/lib/sbctl` behind, `doas rm -rf /var/lib/sbctl`
  first
- Before rebooting, check `doas sbctl status` shows `Setup Mode: Disabled`
  (PK enrolled) and `doas sbctl verify` lists Limine's `BOOTX64.EFI` as signed
- Reboot into firmware and enable secure boot (separate toggle from Setup Mode)
- After booting into your system, verify secure boot status with `doas sbctl
  status | grep 'Secure Boot'`

---

## TODO

Some experiments I haven't gotten to yet:

**NIX RELATED**
- [x] try [harmonix](https://github.com/harmonix-community/harmonix) with `dinit`
- [ ] try [hjem](https://hjem.feel-co.org) for pure-nix dotfiles
- [ ] configure [sops](https://github.com/mic92/sops-nix) for secrets management
- [ ] explore overlays made by the [finix community](https://discord.gg/nVe5Zkaypg)


**KERNEL**
- [x] custom kernel
- [ ] modify acpi table to fix warnings and speedup boot
- [ ] push coldplug to finish in the background ([ref](https://tangled.org/fixeq.dev/finixified/commit/a3fdf1e0db3e879127cc14d41247853ea7fcd69d))
- [x] go initrdless
- [ ] setup hibernation with `zzz`


**LEANER STACK**
- [x] flesh out `mdevd + seatd` stack for `nixey`
- [x] try out `keventd` and `gardendevd`
- [x] restructure repo to allow for drop-in config switches
- [ ] flesh out `chimerautils` to replace `busybox`
- [ ] add a river config aiming to be super minimal
- [ ] switch from `docker` to `podman`
