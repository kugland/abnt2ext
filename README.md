ABNT2 Extended
==============

To enable this layout globally, run as root:

    localectl set-x11-keymap --no-convert abnt2ext

Also don't forget to disable your desktop environment's
automatic managing of keyboard layouts

Linux console
-------------

`abnt2ext.map` is a version of this layout for the virtual consoles. It also
makes Caps Lock act as Control. To try it, run as root on a console:

    loadkeys -u abnt2ext.map

NixOS
-----

Add this repository as a flake input and import its module:

    inputs.abnt2ext.url = "github:kugland/abnt2ext";

    imports = [ inputs.abnt2ext.modules.nixos.default ];
    customization.abnt2ext.enable = true;
    customization.abnt2ext.setAsDefault = true;

Without flakes, import `module.nix` from a checkout of this repository. It uses
the files next to it, so do not copy it on its own.

`config.customization.abnt2ext.compiledKeymap` is a complete keymap file, for
Hyprland's `kb_file` or Sway's `xkb_file`. The flake also has it as
`packages.<system>.default`.
