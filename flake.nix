{
  description = "WFHelper (Warframe companion) pour NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      wfhelper = pkgs.callPackage ./nix/package.nix { };
    in
    {
      packages.${system} = {
        inherit wfhelper;
        default = wfhelper;
      };

      apps.${system}.default = {
        type = "app";
        program = "${wfhelper}/bin/wfhelper";
      };

      overlays.default = final: prev: {
        wfhelper = final.callPackage ./nix/package.nix { };
      };

      nixosModules.default = { config, lib, pkgs, ... }: {
        options.programs.wfhelper.enable =
          lib.mkEnableOption "WFHelper (installs the package and allows reading Warframe's memory)";

        config = lib.mkIf config.programs.wfhelper.enable {
          environment.systemPackages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.default ];
          boot.kernel.sysctl."kernel.yama.ptrace_scope" = 0;
        };
      };
    };
}
