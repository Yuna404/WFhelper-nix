# wfhelper-nix

Nix package for [WFHelper](https://github.com/WFHelper/WFHelper), an unofficial Warframe companion app, based on the official AppImage (not built from source).

A GitHub Action checks for a new release every 6 hours, bumps the version and hash, test-builds the package, then commits automatically.

## Try it without installing

```sh
nix run github:Yuna404/wfhelper-nix
```

## Install on NixOS (flake)

```nix
{
  inputs.wfhelper-nix.url = "github:Yuna404/wfhelper-nix";
  inputs.wfhelper-nix.inputs.nixpkgs.follows = "nixpkgs";
}
```

```nix
{ inputs, pkgs, ... }:
{
  environment.systemPackages = [
    inputs.wfhelper-nix.packages.${pkgs.system}.default
  ];
}
```

Or with the overlay:

```nix
{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.wfhelper-nix.overlays.default ];
  environment.systemPackages = [ pkgs.wfhelper ];
}
```

## Update

```sh
nix flake update wfhelper-nix
```

## Notes

- Linux `x86_64` only
- Reading the running game's memory (inventory, mission tracking) needs `kernel.yama.ptrace_scope=0`, see the [upstream README](https://github.com/WFHelper/WFHelper#linux-requirements)
