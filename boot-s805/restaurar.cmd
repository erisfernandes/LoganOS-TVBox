if test -n "${bootcmd_orig}"; then setenv bootcmd "${bootcmd_orig}"; setenv bootcmd_orig; setenv sdboot; saveenv; fi
reset
