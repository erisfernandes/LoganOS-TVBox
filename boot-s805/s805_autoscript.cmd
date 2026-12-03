echo "== Armbian S805: boot pelo cartao SD =="
setenv bootargs "root=LABEL=armbi_root rootwait rw rootfstype=ext4 console=ttyAML0,115200n8 console=tty0 no_console_suspend consoleblank=0 net.ifnames=0"
fatload mmc 0 0x14000000 /uImage || exit 1
fatload mmc 0 0x15000000 /uInitrd || exit 1
if fatload mmc 0 0x11800000 /dtb.img; then echo "usando /dtb.img"; else fatload mmc 0 0x11800000 /dtb/meson8b-mxq.dtb || exit 1; fi
bootm 0x14000000 0x15000000 0x11800000
