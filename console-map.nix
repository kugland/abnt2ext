# Keymap for the virtual consoles. It must not include other store paths, because
# NixOS copies only this file to the initrd.
{
  lib,
  writeText,
  capsLockAsControl ? false,
}:
writeText "abnt2ext${lib.optionalString capsLockAsControl "-ctrl"}.map" (
  builtins.readFile ./abnt2ext.map
  # The last binding of a key wins.
  + lib.optionalString capsLockAsControl "keycode 58 = Control\n"
)
