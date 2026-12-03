#!/bin/bash
# LoganOS-TVBox: configuração automática na primeira partida, sem perguntas.
# Roda pelo loganos-tvbox.service até dar certo uma vez; as escolhas vêm de /boot/loganos-tvbox.txt.
# Saída 1 (sem internet ainda) faz o systemd tentar de novo em 1 minuto.
set -u
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
AQUI=/usr/local/lib/loganos-tvbox
FEITO=/var/lib/loganos-tvbox/feito
CONF="${CONF:-/boot/loganos-tvbox.txt}"
RELEASE="${RELEASE:-https://github.com/erisfernandes/LoganOS/releases/latest/download}"
SERVICOS_EXTRAS="bluetooth rsyslog wpa_supplicant"  # nunca ModemManager: o 4G USB precisa dele

escolha() {  # escolha chave padrao -> sim|nao (aceita CRLF do Bloco de Notas)
    local v
    v="$(grep -iE "^[[:space:]]*$1[[:space:]]*=" "$CONF" 2>/dev/null | tail -1 | cut -d= -f2 | tr -d '\r[:space:]' | tr 'A-Z' 'a-z')"
    case "$v" in nao|não|no|n|0|false) echo nao ;; sim|yes|si|s|y|1|true) echo sim ;; *) echo "$2" ;; esac
}

[ -e "$FEITO" ] && exit 0
MODELO="$(tr -d '\0' </proc/device-tree/compatible 2>/dev/null)"
echo "Placa: $MODELO"

# Espera a internet (o serviço tenta de novo se ainda não houver)
curl -fsS -m 20 -o /dev/null https://github.com || { echo "Sem internet ainda."; exit 1; }

# Kernel travado só na S805, onde o boot é feito pelos nossos scripts: um kernel novo impediria a caixa de ligar.
case "$MODELO" in *meson8b*)
    apt-mark hold $(dpkg-query -W -f '${Package}\n' 'linux-image-*' 'linux-dtb-*' 'linux-u-boot-*' 2>/dev/null) >/dev/null 2>&1 ;;
esac

export DEBIAN_FRONTEND=noninteractive
apt-get update -q || exit 1
apt-get upgrade -y -q -o Dpkg::Options::=--force-confold || exit 1
apt-get install -y -q unattended-upgrades curl python3 || exit 1
echo 'APT::Periodic::Update-Package-Lists "1"; APT::Periodic::Unattended-Upgrade "1";' >/etc/apt/apt.conf.d/20auto-upgrades

if [ -e /dev/watchdog ]; then
    sed -i 's/^#\?RuntimeWatchdogSec=.*/RuntimeWatchdogSec=8s/; s/^#\?RebootWatchdogSec=.*/RebootWatchdogSec=3min/' /etc/systemd/system.conf
    systemctl daemon-reexec
fi

[ -f /etc/default/armbian-ramlog ] && sed -i 's/^ENABLED=.*/ENABLED=true/' /etc/default/armbian-ramlog

if [ "$(escolha desligar_servicos sim)" = sim ]; then
    for s in $SERVICOS_EXTRAS; do
        [ "$s" = wpa_supplicant ] && ip -br addr 2>/dev/null | grep -q '^wlan.* UP .*[0-9]\.' && continue  # Wi-Fi em uso fica
        systemctl disable --now "$s" >/dev/null 2>&1 && echo "Desligado: $s"
    done
fi

systemctl enable --now loganos-tvbox-limpeza.timer >/dev/null 2>&1

LOGANOS=nao
if [ "$(escolha loganos sim)" = sim ] && [ ! -e /etc/systemd/system/loganos.service ]; then
    mkdir -p /opt/loganos && cd /opt/loganos || exit 1
    curl -fsSL -o loganos.py.novo "$RELEASE/loganos.py" && curl -fsSL -o loganos.py.sha256 "$RELEASE/loganos.py.sha256" || exit 1
    # shortcut: o hash vem do mesmo lugar que o arquivo (pega download corrompido, não release adulterada); trocar pelo minisig
    [ "$(sha256sum loganos.py.novo | cut -d' ' -f1)" = "$(cut -d' ' -f1 loganos.py.sha256)" ] || { rm -f loganos.py.novo; echo "SHA-256 não confere."; exit 1; }
    mv loganos.py.novo loganos.py
    python3 /opt/loganos/loganos.py --instalar </dev/null || exit 1
fi
[ -e /etc/systemd/system/loganos.service ] && LOGANOS=sim

case "$MODELO" in *meson8b*)
    if [ "$(escolha luz nao)" = sim ]; then
        install -m 755 "$AQUI/luz.sh" /usr/local/bin/loganos-luz.sh
        [ "$LOGANOS" = sim ] && sed -i 's/^SERVICOS="${SERVICOS:-}"/SERVICOS="${SERVICOS:-loganos}"/' /usr/local/bin/loganos-luz.sh
        /usr/local/bin/loganos-luz.sh --instalar
    fi ;;
esac

mkdir -p "$(dirname "$FEITO")" && date -Is >"$FEITO"
echo "Pronto. LoganOS: $LOGANOS. Endereço: http://$(hostname -I | awk '{print $1}'):8092"
exit 0
