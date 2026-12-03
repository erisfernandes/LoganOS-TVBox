#!/bin/bash
# Monta uma imagem LoganOS-TVBox a partir de uma imagem Armbian (hzyitc para S805, ophub para 64 bits)
# e faz as conferências. Se uma conferência falhar, sai com erro e nada é publicado.
# Uso (root, Linux, com qemu-user-static): montar-imagem.sh <origem.img.xz|.img.gz> <perfil: b8|mxq|amlogic> <saida.img.xz>
set -euo pipefail
ORIGEM="$1"; PERFIL="$2"; SAIDA="$3"
REPO="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; IMG="$T/imagem.img"; R="$T/raiz"; B="$T/boot"; LOOP=""
falha() { echo "CONFERÊNCIA FALHOU: $*" >&2; exit 1; }
limpar() { set +e; umount "$R" "$B" 2>/dev/null; [ -n "$LOOP" ] && losetup -d "$LOOP"; rm -rf "$T"; }
trap limpar EXIT

case "$ORIGEM" in *.xz) xz -dc "$ORIGEM" >"$IMG" ;; *.gz) gzip -dc "$ORIGEM" >"$IMG" ;; *) cp "$ORIGEM" "$IMG" ;; esac
LOOP="$(losetup -P --show -f "$IMG")"; udevadm settle || true
PBOOT=""; PRAIZ=""
for p in "$LOOP"p*; do
    case "$(blkid -o value -s TYPE "$p" 2>/dev/null)" in vfat) PBOOT="$p" ;; ext4|btrfs) PRAIZ="$p" ;; esac
done
[ -n "$PBOOT" ] && [ -n "$PRAIZ" ] || falha "partições de boot (vfat) e sistema (ext4/btrfs) não encontradas"
mkdir -p "$R" "$B"; mount "$PRAIZ" "$R"; mount "$PBOOT" "$B"

# A camada: configuração da primeira partida, limpeza semanal e luz
cp -r "$REPO/camada/." "$R/"
chmod 755 "$R/usr/local/lib/loganos-tvbox/"*.sh
mkdir -p "$R/etc/systemd/system/multi-user.target.wants"
ln -sf /etc/systemd/system/loganos-tvbox.service "$R/etc/systemd/system/multi-user.target.wants/loganos-tvbox.service"

LUZ=nao; [ "$PERFIL" = b8 ] && LUZ=sim
printf '%s\r\n' \
  "# LoganOS-TVBox: escolhas da primeira partida. Troque sim por nao se quiser." \
  "# First start choices. Change sim (yes) to nao (no) if you want." \
  "# Opciones del primer arranque. Cambie sim (si) por nao (no) si quiere." \
  "" "loganos=sim" "desligar_servicos=sim" "luz=$LUZ" >"$B/loganos-tvbox.txt"

case "$PERFIL" in b8|mxq) cp "$REPO/boot-s805/s805_autoscript" "$REPO/boot-s805/aml_autoscript" "$REPO/boot-s805/restaurar" "$B/" ;; esac

# Conferências
[ -L "$R/etc/systemd/system/multi-user.target.wants/loganos-tvbox.service" ] || falha "serviço da primeira partida não ligado"
grep -qE '[[:space:]]/boot[[:space:]]' "$R/etc/fstab" || falha "/boot não é montado: o arquivo de escolhas não seria lido"
bash -n "$R/usr/local/lib/loganos-tvbox/configurar.sh" || falha "configurar.sh com erro de sintaxe"
chroot "$R" /bin/bash -n /usr/local/lib/loganos-tvbox/configurar.sh || falha "o bash da imagem não roda (qemu) ou recusa o configurar.sh"
chroot "$R" /usr/bin/dpkg-query -W apt systemd curl >/dev/null || falha "falta apt, systemd ou curl na imagem"
case "$PERFIL" in
  b8|mxq)
    for f in uImage uInitrd dtb/meson8b-mxq.dtb s805_autoscript; do [ -e "$B/$f" ] || falha "falta /boot/$f"; done ;;
  amlogic)
    FDT="$(grep -E '^FDT=' "$B/uEnv.txt" | cut -d= -f2 | tr -d '\r')" || falha "uEnv.txt sem FDT"
    [ -e "$B$FDT" ] || falha "o dtb padrão $FDT não está na imagem" ;;
esac
CONF="$B/loganos-tvbox.txt" bash -c "source <(sed -n '/^escolha()/,/^}/p' '$R/usr/local/lib/loganos-tvbox/configurar.sh'); [ \$(escolha loganos x) = sim ] && [ \$(escolha luz x) = $LUZ ]" \
  || falha "o arquivo de escolhas não é lido"

sync; umount "$R" "$B"; losetup -d "$LOOP"; LOOP=""
xz -T0 -6 -c "$IMG" >"$SAIDA"
echo "Pronto: $SAIDA"
