pkgname=abnt2-ext
pkgver=3.1.0
pkgrel=1
pkgdesc="ABNT2 extended keyboard"
arch=(any)
url="https://github.com/kugland/abnt2-ext-arch"
license=('GPL')
depends=(
    'kbd'
    'xkeyboard-config'
    'python-lxml'
)
source=(
    'abnt2ext'
    'abnt2ext.map'
    'patch_evdev.py'
    'abnt2-patch-evdev.hook'
)
sha256sums=('6dbd2beaaaffb8b1c10e5f81b7cb8eddda03c8ad0a88398da56d2b87821a551b'
            '3fe8f220fba07b6b6737fca3a76db89b1be04715d2e6a20aaf21613f8340f827'
            '74194d63c9bde72e8cd9a4c05d2711cda99a2208bc0ce43b0d6973aaae5edee3'
            'cc2b039de1cf0f6e179a3fdb9c6c9959626e9378343388aadf63e05a3f2fc93a')
install=abnt2-ext.install

package() {
  cd "$srcdir/"

  install -D -m 644 -o root -g root abnt2ext "$pkgdir/usr/share/X11/xkb/symbols/abnt2ext"
  install -D -m 644 -o root -g root patch_evdev.py "$pkgdir/usr/share/abnt2-ext/patch_evdev.py"
  install -D -m 644 -o root -g root abnt2-patch-evdev.hook "$pkgdir/usr/share/libalpm/hooks/abnt2-patch-evdev.hook"

  # Console maps, with a normal Caps Lock and with Caps Lock as Control
  local keymaps="$pkgdir/usr/share/kbd/keymaps/i386/qwerty"
  { cat abnt2ext.map; echo "keycode 58 = Control"; } > abnt2ext-ctrl.map
  install -D -m 644 -o root -g root abnt2ext.map "$keymaps/abnt2ext.map"
  install -D -m 644 -o root -g root abnt2ext-ctrl.map "$keymaps/abnt2ext-ctrl.map"
}
