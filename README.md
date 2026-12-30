ABNT2 Extended
==============

An extended version of the Brazilian ABNT2 keyboard layout, for graphical
sessions and for the Linux console.

Arch Linux
----------

Install [abnt2-ext] from the AUR. Then, to enable the layout globally, run as
root:

    localectl set-x11-keymap --no-convert abnt2ext

Also don't forget to disable your desktop environment's
automatic managing of keyboard layouts

To use the layout on the virtual consoles, run as root:

    localectl set-keymap --no-convert abnt2ext

With `abnt2ext-caps-ctrl` instead, Caps Lock acts as Control.

[abnt2-ext]: https://aur.archlinux.org/packages/abnt2-ext

NixOS and Home Manager
----------------------

The modules are in [nur-packages], as `modules.nixos.abnt2ext` and
`modules.homeManager.abnt2ext`. See their [documentation].

[nur-packages]: https://github.com/kugland/nur-packages
[documentation]: https://github.com/kugland/nur-packages/tree/master/modules/abnt2ext

Other distributions
-------------------

To try `abnt2ext.map` on a virtual console, run as root:

    loadkeys -u abnt2ext.map
