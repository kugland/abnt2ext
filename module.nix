{ pkgs, lib, config, ... }:

with lib;

let
  cfg = config.customization.abnt2ext;

  # Complete keymap, for compositors that cannot load a symbols file.
  compiledKeymap = pkgs.runCommand "abnt2ext.xkb"
    { nativeBuildInputs = [ pkgs.libxkbcommon ]; }
    ''
      mkdir symbols
      cp ${./abnt2ext} symbols/abnt2ext
      xkbcli compile-keymap --format v1 --include . --include-defaults \
        --layout abnt2ext > $out
    '';

in
{
  options.customization.abnt2ext = {
    enable = mkEnableOption "Enable ABNT2 extended keyboard layout";
    setAsDefault = mkOption {
      type = lib.types.bool;
      default = false;
      description = "Set ABNT2 extended keyboard layout as default";
    };
    setAsConsoleKeyMap = mkOption {
      type = lib.types.bool;
      default = cfg.setAsDefault;
      defaultText = literalExpression "config.customization.abnt2ext.setAsDefault";
      description = ''
        Use the ABNT2 extended keymap on the virtual consoles. Caps Lock acts
        as Control in it. An explicit `console.keyMap` takes precedence.
      '';
    };
    compiledKeymap = mkOption {
      type = lib.types.package;
      readOnly = true;
      default = compiledKeymap;
      defaultText = literalMD "keymap compiled from the `abnt2ext` symbols file";
      description = ''
        Complete XKB keymap file, for example for Hyprland's `kb_file` or
        Sway's `xkb_file`. It is only built if something uses it.
      '';
    };
  };

  config = mkIf cfg.enable {
    services.xserver = {
      extraLayouts.abnt2ext = {
        description = "ABNT2 extended keyboard";
        languages = [ "br" ];
        symbolsFile = ./abnt2ext;
      };
    } // (if cfg.setAsDefault then {
      layout = "abnt2ext";
      xkbVariant = "";
    } else { });

    console.keyMap = mkIf cfg.setAsConsoleKeyMap (mkDefault "${./abnt2ext.map}");
  };
}
