{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.i18n.abnt2ext;
  inherit (config.wayland.windowManager) hyprland sway;

  xkbOptions = lib.optional cfg.capsLockAsControl "caps:ctrl_modifier" ++ cfg.xkbOptions;

  # The settings of a compositor, with the prefix of its XKB setting names.
  mkInput = prefix:
    {"${prefix}_layout" = lib.mkDefault "abnt2ext";}
    // lib.optionalAttrs (xkbOptions != []) {
      "${prefix}_options" = lib.mkDefault (lib.concatStringsSep "," xkbOptions);
    };

  hyprlandInputPath = lib.optional (hyprland.configType == "lua") "config" ++ ["input"];

  mkLeftoverWarning = option: ''
    `${option}` is set, so the compositor ignores the layout and options from
    `i18n.abnt2ext`. Remove it to use them.
  '';
in {
  options.i18n.abnt2ext = {
    enable =
      lib.mkEnableOption null
      // {
        description = ''
          Whether to enable the ABNT2 Extended keyboard layout.

          It is installed for the programs that use libxkbcommon, such as
          Wayland compositors. X11 sessions do not find it there, and need it
          installed system-wide.
        '';
      };

    capsLockAsControl = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Whether Caps Lock acts as Control in the compositors configured by this
        module.
      '';
    };

    xkbOptions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      example = ["compose:menu"];
      description = ''
        Further XKB options for the compositors configured by this module.
      '';
    };

    hyprland.enable = lib.mkOption {
      type = lib.types.bool;
      default = hyprland.enable;
      defaultText = lib.literalExpression "config.wayland.windowManager.hyprland.enable";
      description = ''
        Whether to use ABNT2 Extended in Hyprland. Explicit settings in
        {option}`wayland.windowManager.hyprland.settings` take precedence.
      '';
    };

    sway.enable = lib.mkOption {
      type = lib.types.bool;
      default = sway.enable;
      defaultText = lib.literalExpression "config.wayland.windowManager.sway.enable";
      description = ''
        Whether to use ABNT2 Extended in Sway. Explicit settings in
        {option}`wayland.windowManager.sway.config.input` take precedence.

        This turns off {option}`wayland.windowManager.sway.checkConfig` by
        default, because the check does not find custom layouts.
      '';
    };

    keymap = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      default = pkgs.callPackage ./package.nix {inherit xkbOptions;};
      defaultText = lib.literalMD "keymap compiled from the `abnt2ext` symbols file";
      description = ''
        Complete XKB keymap file, for programs that cannot load a layout by its
        name. It is only built if something uses it.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."xkb/symbols/abnt2ext".source = ./abnt2ext;

    wayland.windowManager = {
      hyprland.settings = lib.mkIf cfg.hyprland.enable (
        lib.setAttrByPath hyprlandInputPath (mkInput "kb")
      );
      sway = lib.mkIf cfg.sway.enable {
        config.input."type:keyboard" = mkInput "xkb";
        # The check runs in the build sandbox, which does not have the layout.
        checkConfig = lib.mkDefault false;
      };
    };

    warnings =
      lib.optional (
        cfg.hyprland.enable
        && lib.hasAttrByPath (hyprlandInputPath ++ ["kb_file"]) hyprland.settings
      ) (mkLeftoverWarning (
        lib.showOption (["wayland" "windowManager" "hyprland" "settings"] ++ hyprlandInputPath ++ ["kb_file"])
      ))
      ++ lib.optional (
        cfg.sway.enable
        && sway.config.input."type:keyboard" ? xkb_file
      ) (mkLeftoverWarning ''wayland.windowManager.sway.config.input."type:keyboard".xkb_file'');
  };
}
