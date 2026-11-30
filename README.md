# WFhelper-nix

Nix package for [WFHelper](https://github.com/WFHelper/WFHelper), an unofficial Warframe companion app, based on the official AppImage (not built from source).

A GitHub Action checks for a new release every 6 hours, bumps the version and hash, test-builds the package, then commits automatically.

## Try it without installing

```sh
nix run github:Yuna404/WFhelper-nix
```

## Install on NixOS (flake)

Add the flake as an input in your `flake.nix` and pass `inputs` to your configuration:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    wfhelper-nix.url = "github:Yuna404/WFhelper-nix";
    wfhelper-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, ... }@inputs: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        inputs.wfhelper-nix.nixosModules.default
      ];
    };
  };
}
```

Then enable it in your `configuration.nix`:

```nix
{
  programs.wfhelper.enable = true;
}
```

This installs WFHelper and sets `kernel.yama.ptrace_scope = 0` permanently, which WFHelper needs to read the running game's memory (live inventory sync, mission tracking). Without it you get "Linux blocks WFHelper from reading Warframe's memory". Note that this lets any program you run read the memory of your other programs.

Apply with:

```sh
sudo nixos-rebuild switch --flake .#myhost
```

### Package only (no kernel setting)

If you don't want to change `ptrace_scope`, skip the module and install only the package:

```nix
{ inputs, pkgs, ... }:
{
  environment.systemPackages = [
    inputs.wfhelper-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
```

Or with the overlay:

```nix
{ inputs, ... }:
{
  nixpkgs.overlays = [ inputs.wfhelper-nix.overlays.default ];
  environment.systemPackages = [ pkgs.wfhelper ];
}
```

Without `ptrace_scope=0`, use the JSON or AlecaFrame import in WFHelper's setup wizard instead of "Read from the running game".

## Update

```sh
nix flake update wfhelper-nix
sudo nixos-rebuild switch --flake .#myhost
```

## Notes

- Linux `x86_64` only
- The package launches WFHelper natively. The AppImage's Bubblewrap wrapper can block live sync even when `kernel.yama.ptrace_scope` is already `0`.
- See the [upstream README](https://github.com/WFHelper/WFHelper#linux-requirements) for other Linux requirements (screen capture portals, keyring, Wayland)
