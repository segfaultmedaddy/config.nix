# config.nix

Personal Nix flake for macOS (`nix-darwin`) and Linux (`nixos` + `home-manager`) machines.

## Start here

- `flake.nix`: machine registry and top-level outputs.
- `machines/darwin/mkSystem.nix` and `machines/linux/mkSystem.nix`: how a host is assembled.
- `modules/darwin/default.nix` and `modules/linux/default.nix`: shared OS defaults.
- `modules/home/default.nix`: shared `home-manager` config.
- `machines/<platform>/<machine>/`: host-specific config.

## Layout

- `machines/darwin/<machine>/default.nix`: machine-level macOS settings.
- `machines/darwin/<machine>/users/<user>/darwin.nix`: user-specific `nix-darwin` settings.
- `machines/darwin/<machine>/users/<user>/home.nix`: user-specific `home-manager` settings.
- `machines/linux/<machine>/default.nix`: machine-level NixOS settings.
- `machines/linux/<machine>/users/<user>/home.nix`: user-specific `home-manager` settings.
- `modules/`: reusable shared modules.
- `packages/`: custom packages and overlays.
- `secrets/`: agenix-backed secret definitions.

## Apply

Linux hosts use the [official Rex stable flake](https://www.superlogical.com/rex/docs/linux/installation#nix-and-nixos).
To update Rex on its own, run:

```sh
nix flake update rex
```

macOS, first setup: from the repository root, replace `<darwinConfiguration>`
with the machine's flake output name. Build as your normal user, then use sudo
to update the system profile and activate it:

```sh
system_config=$(nix build --no-link --print-out-paths '.#darwinConfigurations.<darwinConfiguration>.system') &&
  sudo nix-env -p /nix/var/nix/profiles/system --set "$system_config" &&
  sudo "$system_config/sw/bin/darwin-rebuild" activate
```

After activation, open a new shell and use `nix-switch-system` for subsequent
updates. It builds as your user and requests sudo for activation.

Linux:

```sh
nixos-rebuild switch --flake .#<nixosConfiguration> --impure --sudo
```

Run `nixos-rebuild` as your normal user. `--sudo` elevates only the privileged
deployment steps.

`--impure` is required for NixOS hosts here because the shared Linux module imports `/etc/nixos/hardware-configuration.nix`, the default hardware config generated on the target machine.

## Spin up a new machine

1. Set up Nix on the target machine: install [Determinate Nix](https://docs.determinate.systems/determinate-nix/) on macOS, or install NixOS, which includes Nix.
2. Pick the platform: `machines/darwin` or `machines/linux`.
3. Copy a nearby machine as a template.
4. Add the minimum host files:
   `default.nix`, plus `users/<user>/home.nix`, and on Darwin also `users/<user>/darwin.nix`.
5. Register the machine in `flake.nix` under `darwinConfigurations` or `nixosConfigurations`.
6. Apply it with the matching flake output name.

## Notes

- Shared changes usually belong in `modules/`; machine-only changes belong under `machines/`.
- On macOS, give your terminal Full Disk Access before the first switch.
