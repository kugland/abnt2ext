ABNT2 Extended
==============

An extended version of the Brazilian ABNT2 keyboard layout, for graphical
sessions and for the Linux console.

Arch Linux
----------

Build and install the package with `makepkg -si`. Then, to enable the layout
globally, run as root:

    localectl set-x11-keymap --no-convert abnt2ext

Also don't forget to disable your desktop environment's
automatic managing of keyboard layouts

To use the layout on the virtual consoles, run as root:

    localectl set-keymap --no-convert abnt2ext

With `abnt2ext-ctrl` instead, Caps Lock acts as Control.

NixOS
-----

Add this repository as a flake input and import its module:

    inputs.abnt2ext.url = "github:kugland/abnt2ext";

    imports = [ inputs.abnt2ext.nixosModules.default ];
    i18n.abnt2ext = {
      enable = true;
      defaultLayout = true;
    };

Without flakes, import `module.nix` from a checkout of this repository. It uses
the files next to it, so do not copy it on its own.

The options, under `i18n.abnt2ext`:

| Option              | Default         | Effect                          |
| ------------------- | --------------- | ------------------------------- |
| `enable`            | `false`         | Makes the layout available      |
| `defaultLayout`     | `false`         | Makes it the default layout     |
| `console.enable`    | `defaultLayout` | Uses it on the virtual consoles |
| `capsLockAsControl` | `false`         | Makes Caps Lock act as Control  |
| `keymap`            | read-only       | Complete keymap file, see below |

With `defaultLayout`, `capsLockAsControl` replaces the default value of
`services.xserver.xkb.options`, `terminate:ctrl_alt_bksp`. Add that value to the
option yourself to keep Ctrl+Alt+Backspace.

Home Manager
------------

The Home Manager module does not need the NixOS one, so it also works on Arch
Linux and other distributions:

    imports = [ inputs.abnt2ext.homeModules.default ];
    i18n.abnt2ext.enable = true;

It installs the layout in `~/.config/xkb`, and configures Sway and Hyprland to
use it if Home Manager manages them. Other Wayland compositors can use the
layout by its name, `abnt2ext`. X11 sessions do not look in `~/.config/xkb`: for
them, use the NixOS module or the Arch Linux package.

The options, under `i18n.abnt2ext`:

| Option              | Default                | Effect                          |
| ------------------- | ---------------------- | ------------------------------- |
| `enable`            | `false`                | Installs the layout             |
| `capsLockAsControl` | `false`                | Makes Caps Lock act as Control  |
| `xkbOptions`        | `[ ]`                  | Further XKB options             |
| `hyprland.enable`   | if Hyprland is enabled | Uses the layout in Hyprland     |
| `sway.enable`       | if Sway is enabled     | Uses the layout in Sway         |
| `keymap`            | read-only              | Complete keymap file, see below |

Remove `kb_file` and `xkb_file` from your settings: with them, the compositors
ignore the layout and the options. Home Manager's check of the Sway
configuration does not find custom layouts, so `sway.enable` turns off
`wayland.windowManager.sway.checkConfig` by default.

Complete keymap file
--------------------

`config.i18n.abnt2ext.keymap` is a complete keymap file, for programs that
cannot load a layout by its name. The flake also has it, without any XKB
options, as `packages.<system>.default`.

Upgrading from `customization.abnt2ext`
---------------------------------------

The NixOS options have new names, and the old ones no longer work:

| Old                                         | New                            |
| ------------------------------------------- | ------------------------------ |
| `customization.abnt2ext.enable`             | `i18n.abnt2ext.enable`         |
| `customization.abnt2ext.setAsDefault`       | `i18n.abnt2ext.defaultLayout`  |
| `customization.abnt2ext.setAsConsoleKeyMap` | `i18n.abnt2ext.console.enable` |
| `customization.abnt2ext.compiledKeymap`     | `i18n.abnt2ext.keymap`         |

Caps Lock on the console used to act as Control. It is now a normal Caps Lock
unless `capsLockAsControl` is set.

Other distributions
-------------------

To try `abnt2ext.map` on a virtual console, run as root:

    loadkeys -u abnt2ext.map
