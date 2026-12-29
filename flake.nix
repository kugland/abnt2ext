{
  description = "ABNT2 extended keyboard layout";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.flake-parts.url = "github:hercules-ci/flake-parts";
  inputs.flake-compat.url = "github:edolstra/flake-compat";
  inputs.flake-compat.flake = false;

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [flake-parts.flakeModules.modules];

      systems = [
        "i686-linux"
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake.modules.nixos = {
        abnt2ext = ./module.nix;
        default = ./module.nix;
      };

      perSystem = {
        pkgs,
        config,
        ...
      }: {
        packages = {
          abnt2ext-keymap = pkgs.callPackage ./package.nix {};
          default = config.packages.abnt2ext-keymap;
        };

        checks = {
          inherit (config.packages) abnt2ext-keymap;
          console-keymap = pkgs.runCommand "abnt2ext-console-keymap" {nativeBuildInputs = [pkgs.kbd];} ''
            loadkeys -u -b ${./abnt2ext.map} > $out
          '';
        };

        devShells.default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            alejandra
            kbd
            libxkbcommon
          ];
        };

        formatter = pkgs.alejandra;
      };
    };
}
