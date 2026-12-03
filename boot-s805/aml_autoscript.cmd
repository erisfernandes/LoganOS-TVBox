echo "== Configurando boot permanente pelo SD =="
if test -n "${bootcmd_orig}"; then echo "original ja salvo"; else setenv bootcmd_orig "${bootcmd}"; fi
setenv sdboot 'if mmcinfo; then if fatload mmc 0 0x11000000 /s805_autoscript; then autoscr 0x11000000; fi; fi'
setenv bootcmd 'run sdboot; run bootcmd_orig'
saveenv
run sdboot
