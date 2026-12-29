{ pkgs, lib, config, ... }:

with lib;

let
  cfg = config.customization.abnt2ext;

  abnt2ext = fetchGit {
    url = "https://github.com/kugland/abnt2ext.git";
    ref = "main";
    rev = "0a00f1ef3597cf60498526e85d723683aadfdca3"; # main
  };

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
  };

  config = mkIf cfg.enable {
    services.xserver = {
      extraLayouts.abnt2ext = {
        description = "ABNT2 extended keyboard";
        languages = [ "br" ];
        symbolsFile = "${abnt2ext}/abnt2ext";
      };
    } // (if cfg.setAsDefault then {
      layout = "abnt2ext";
      xkbVariant = "";
    } else { });

    console.keyMap = mkIf cfg.setAsConsoleKeyMap (mkDefault "${abnt2ext}/abnt2ext.map");
  };
}
