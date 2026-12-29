ABNT2 Extended
==============

To enable this layout globally, run as root:

    localectl set-x11-keymap --no-convert abnt2_ext

Also don't forget to disable your desktop environment's
automatic managing of keyboard layouts

Linux console
-------------

`abnt2ext.map` is a version of this layout for the virtual consoles. It also
makes Caps Lock act as Control. To try it, run as root on a console:

    loadkeys -u abnt2ext.map
