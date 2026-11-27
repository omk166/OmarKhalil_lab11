#!/usr/bin/env bash
set -euxo pipefail
mkdir -p build/linux dist evidence
gcc -Wall -Wextra -Werror -O2 -o build/linux/helloworld src/linux/helloworld.c
root=build/debian
mkdir -p "$root/DEBIAN" "$root/usr/local/bin" "$root/usr/share/doc/helloworld-omar-khalil"
install -m 755 build/linux/helloworld "$root/usr/local/bin/helloworld"
install -m 644 README.md docs/user_guide.txt "$root/usr/share/doc/helloworld-omar-khalil/"
install -m 644 packaging/control "$root/DEBIAN/control"
dpkg-deb --root-owner-group --build "$root" dist/helloworld_Omar_Khalil.deb
dpkg-deb --info dist/helloworld_Omar_Khalil.deb
dpkg-deb --contents dist/helloworld_Omar_Khalil.deb
sudo dpkg -i dist/helloworld_Omar_Khalil.deb
dpkg-query -W -f='${Package} ${Version} ${Status}\n' helloworld-omar-khalil
test "$(helloworld)" = "Hello, World from Omar_Khalil!"
helloworld
