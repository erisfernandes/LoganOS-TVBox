#!/bin/bash
# =====================================================================
#  Luz de estado da TV box B8 (LED power). Outras placas: pino diferente, use CHIP e LINHA
#
#  Verde:    tudo certo.
#  Vermelho: um serviço de SERVICOS parou, ou a box está desligando, desligada
#            ou reiniciando.
#
#  O LED power desta placa é comandado pelo pino GPIOAO_13 (gpiochip1,
#  linha 13): nível 1 acende o verde e nível 0 acende o vermelho.
#
#  Instalar (uma vez, como root):
#      chmod +x /usr/local/bin/loganos-luz.sh
#      /usr/local/bin/loganos-luz.sh --instalar
#
#  Outros usos:
#      loganos-luz.sh estado        mostra o que a luz deveria estar indicando
#      loganos-luz.sh verde         acende o verde agora (teste)
#      loganos-luz.sh vermelho      acende o vermelho agora (teste)
#      loganos-luz.sh --desinstalar remove o serviço e devolve o LED ao verde
# =====================================================================

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

CHIP="${CHIP:-gpiochip1}"            # banco AO do S805
LINHA="${LINHA:-13}"                 # GPIOAO_13
VERDE="${VERDE:-1}"                  # nível do pino para o verde
VERMELHO="${VERMELHO:-0}"            # nível do pino para o vermelho
SERVICOS="${SERVICOS:-}"   # se algum destes parar, a luz fica vermelha
INTERVALO="${INTERVALO:-10}"         # segundos entre as conferências
UNIDADE="${UNIDADE:-/etc/systemd/system/loganos-luz.service}"
EU="$(readlink -f "$0")"

acender() {  # acender verde|vermelho
    local nivel="$VERMELHO"
    [ "$1" = "verde" ] && nivel="$VERDE"
    gpioset "$CHIP" "$LINHA=$nivel"
}

tudo_certo() {
    local s
    for s in $SERVICOS; do
        systemctl is-active --quiet "$s" || return 1
    done
    return 0
}

ao_parar() {
    # Parada por desligamento ou reinício: vermelho, que fica aceso depois
    # que a box termina de desligar. Parada à mão: volta ao verde.
    local sistema
    sistema=$(timeout 3 systemctl is-system-running 2>/dev/null)
    if [ "$sistema" = "stopping" ] || [ -z "$sistema" ]; then acender vermelho; else acender verde; fi
    exit 0
}

vigiar() {
    local atual="" quer voltas=0
    trap ao_parar TERM INT
    while true; do
        if tudo_certo; then quer=verde; else quer=vermelho; fi
        # só mexe no pino quando o estado muda, e reafirma a cada 5 minutos
        if [ "$quer" != "$atual" ] || [ "$voltas" -ge $(( 300 / INTERVALO )) ]; then
            if acender "$quer"; then
                [ "$quer" != "$atual" ] && logger -t loganos-luz "LED power em $quer" 2>/dev/null
                atual="$quer"; voltas=0
            fi
        fi
        voltas=$(( voltas + 1 ))
        sleep "$INTERVALO" & wait $!
    done
}

case "${1:-}" in
--vigiar)
    vigiar
    ;;
--instalar)
    [ "$(id -u)" = "0" ] || { echo "Rode como root."; exit 1; }
    command -v gpioset >/dev/null 2>&1 || apt-get install -y gpiod >/dev/null 2>&1
    command -v gpioset >/dev/null 2>&1 || { echo "Falta o pacote gpiod. Rode: apt install gpiod"; exit 1; }
    chmod 755 "$EU"
    # Começa cedo na partida e é parado no desligamento, quando acende o vermelho.
    cat > "$UNIDADE" << FIM
[Unit]
Description=Luz de estado da box (LED power verde ou vermelho)
DefaultDependencies=no
After=local-fs.target
Conflicts=shutdown.target
Before=shutdown.target

[Service]
ExecStart=$EU --vigiar
Restart=always
RestartSec=5
TimeoutStopSec=10

[Install]
WantedBy=sysinit.target
FIM
    systemctl daemon-reload
    systemctl enable --quiet loganos-luz.service
    systemctl restart loganos-luz.service
    sleep 2
    if systemctl is-active --quiet loganos-luz.service; then
        echo "Luz de estado no ar. Vermelho quando parar: $SERVICOS. Vermelho também ao desligar e reiniciar."
        "$EU" estado
    else
        echo "O serviço não ficou de pé. Veja o motivo com: journalctl -u loganos-luz -n 20"
        exit 1
    fi
    ;;
--desinstalar)
    [ "$(id -u)" = "0" ] || { echo "Rode como root."; exit 1; }
    systemctl disable --now loganos-luz.service 2>/dev/null
    rm -f "$UNIDADE"
    systemctl daemon-reload
    gpioget "$CHIP" "$LINHA" >/dev/null 2>&1      # solta o pino, e o LED volta ao verde de fábrica
    echo "Removido. O LED voltou a ficar sempre verde."
    ;;
verde|vermelho)
    acender "$1" && echo "LED power em $1. O serviço, se estiver rodando, volta ao estado certo em até 5 minutos."
    ;;
estado)
    if tudo_certo; then echo "Deveria estar verde: $SERVICOS rodando."
    else echo "Deveria estar vermelho: há serviço parado entre: $SERVICOS."; fi
    ;;
*)
    echo "Uso: $0 [--instalar | --desinstalar | estado | verde | vermelho]"
    exit 1
    ;;
esac
