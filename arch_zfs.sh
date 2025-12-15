#!/usr/bin/sh

ARCHLIVE_DIR="/tmp/xk/archlive"


# copy base img
rm -Rf $ARCHLIVE_DIR
mkdir -p $ARCHLIVE_DIR
cp -rf /usr/share/archiso/configs/releng/. -t $ARCHLIVE_DIR

# include requested files
while getopts ":i:" opt; do
  case $opt in
    i)
      echo "copying $OPTARG to iso" >&2
      mkdir -p $ARCHLIVE_DIR/airootfs/root/
      cp -rf $OPTARG -t $ARCHLIVE_DIR/airootfs/root
      ;;
  esac
done

# change to linux-lts and remove broadcom-wl (pulls in linux)
sed -i "s/^linux$/linux-lts/" $ARCHLIVE_DIR/packages.x86_64
sed -i "/^broadcom-wl$/d" $ARCHLIVE_DIR/packages.x86_64

# add zfs and dependencies
echo "linux-lts-headers
libunwind
zfs-utils
zfs-dkms
" >> $ARCHLIVE_DIR/packages.x86_64

# add zfs repo to pacman
echo "
# remove from airootfs!
[Trigger]
Operation = Install
When = PreTransaction
[Action]
Exec = pacman-key --init
[Action]
Exec = pacman-key --recv-keys 3A9917BF0DED5C13F69AC68FABEC0A1208037BE9
[Action]
Exec = pacman-key --lsign-key 3A9917BF0DED5C13F69AC68FABEC0A1208037BE9
" > $ARCHLIVE_DIR/airootfs/etc/pacman.d/hooks/trust_archzfs.hook.pacman

echo "
[archzfs]
SigLevel = Required
Server = https://github.com/archzfs/archzfs/releases/download/experimental
" >> $ARCHLIVE_DIR/pacman.conf

# change files to LTS
add_lts() {
    sed -i "s/vmlinuz-linux/vmlinuz-linux-lts/g" $1
    sed -i "s/initramfs-linux.img/initramfs-linux-lts.img/g" $1
}

add_lts $ARCHLIVE_DIR/airootfs/etc/mkinitcpio.d/linux.preset
add_lts $ARCHLIVE_DIR/efiboot/loader/entries/01-archiso-linux.conf
add_lts $ARCHLIVE_DIR/efiboot/loader/entries/02-archiso-speech-linux.conf
add_lts $ARCHLIVE_DIR/syslinux/archiso_pxe-linux.cfg
add_lts $ARCHLIVE_DIR/syslinux/archiso_sys-linux.cfg
add_lts $ARCHLIVE_DIR/grub/loopback.cfg
add_lts $ARCHLIVE_DIR/grub/grub.cfg


# make da iso
ISO_DATE=$(date +"%Y.%m.%d")
OG_NAME="archlinux-$ISO_DATE-x86_64.iso"
ISO_NAME="archlinux-zfs-$ISO_DATE-x86_64.iso"

echo -----------------------------------
echo sudo required for mkarchiso + chown
echo -----------------------------------

#cleanup 
sudo rm -Rf /tmp/archiso-tmp/

sudo mkarchiso -v -r -w /tmp/archiso-tmp -o ./ $ARCHLIVE_DIR
sudo mv $OG_NAME $ISO_NAME
sudo chown $USER:$USER ./$ISO_NAME
