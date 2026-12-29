# Complete keymap, for compositors that cannot load a symbols file.
{
  lib,
  libxkbcommon,
  runCommand,
}:
runCommand "abnt2ext.xkb" {
  nativeBuildInputs = [libxkbcommon];
  meta = {
    description = "ABNT2 extended keyboard layout, compiled to a complete XKB keymap";
    homepage = "https://github.com/kugland/abnt2ext";
    platforms = lib.platforms.linux;
  };
} ''
  mkdir symbols
  cp ${./abnt2ext} symbols/abnt2ext
  xkbcli compile-keymap --format v1 --include . --include-defaults \
    --layout abnt2ext > $out
''
