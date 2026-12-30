{
  description = "ABNT2 extended keyboard layout";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.flake-parts.url = "github:hercules-ci/flake-parts";
  inputs.flake-compat.url = "github:edolstra/flake-compat";
  inputs.flake-compat.flake = false;

  outputs = inputs @ {flake-parts, ...}: let
    nixosModules = {
      abnt2ext = ./module.nix;
      default = ./module.nix;
    };
    homeModules = {
      abnt2ext = ./hm-module.nix;
      default = ./hm-module.nix;
    };
  in
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [flake-parts.flakeModules.modules];

      systems = [
        "i686-linux"
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake = {
        inherit nixosModules homeModules;
        modules = {
          nixos = nixosModules;
          homeManager = homeModules;
        };
      };

      perSystem = {
        pkgs,
        config,
        ...
      }: let
        consoleMap = pkgs.callPackage ./console-map.nix {};
        consoleMapCtrl = pkgs.callPackage ./console-map.nix {capsLockAsControl = true;};
        keymapCtrl = pkgs.callPackage ./package.nix {xkbOptions = ["caps:ctrl_modifier"];};
      in {
        packages = {
          abnt2ext-keymap = pkgs.callPackage ./package.nix {};
          default = config.packages.abnt2ext-keymap;
        };

        checks = {
          inherit (config.packages) abnt2ext-keymap;
          nixos-module = import ./tests/nixos.nix {inherit pkgs;};
          home-manager-module = import ./tests/home-manager.nix {inherit pkgs;};
          console-keymap = pkgs.runCommand "abnt2ext-console-keymap" {nativeBuildInputs = [pkgs.kbd];} ''
            sed 's/^keycode 58 = Caps_Lock$/keycode 58 = Control/' ${consoleMap} > expected.map
            if cmp -s ${consoleMap} expected.map; then
              echo "the plain map does not bind Caps Lock"
              exit 1
            fi
            loadkeys -u -b ${consoleMap} > plain
            loadkeys -u -b ${consoleMapCtrl} > ctrl
            loadkeys -u -b expected.map > expected
            cmp ctrl expected
            if cmp -s plain ctrl; then
              echo "capsLockAsControl does not change the map"
              exit 1
            fi
            touch $out
          '';
          xkb-layout = pkgs.runCommand "abnt2ext-xkb-layout" {nativeBuildInputs = [pkgs.libxkbcommon];} ''
            export XDG_CONFIG_HOME=$PWD
            mkdir -p xkb/symbols
            cp ${./abnt2ext} xkb/symbols/abnt2ext
            xkbcli compile-keymap --layout abnt2ext > plain
            xkbcli compile-keymap --layout abnt2ext --options caps:ctrl_modifier > ctrl

            caps='modifier_map Control .*<CAPS>'
            for keymap in plain ${config.packages.abnt2ext-keymap}; do
              if grep -q "$caps" $keymap; then
                echo "Caps Lock is Control in $keymap"
                exit 1
              fi
            done
            grep -q "$caps" ctrl
            grep -q "$caps" ${keymapCtrl}
            touch $out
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
