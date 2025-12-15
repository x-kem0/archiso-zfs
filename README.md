this tool makes an arch ISO with zfs built-in, that's it!

requires running arch linux and installation of `archiso`

the `-i` flag allows you to include files in the ISO

generally based on this guide:
https://wiki.archlinux.org/title/Install_Arch_Linux_on_ZFS

# usage
```sh
$ ./arch_zfs.sh -i ~/isoinclude/
...
$ ls
arch_zfs.sh  archlinux-zfs-2025.12.15-x86_64.iso
```
