# LoganOS-TVBox

**Português** · [English](README.en.md) · [Español](README.es.md)

Transforme uma TV box velha num servidor de casa. Ela roda o Armbian (Linux) direto do cartão de memória, sem apagar o Android. Depois, se quiser, instala o [LoganOS](https://github.com/erisfernandes/LoganOS), um painel para cuidar do servidor pelo navegador. O LoganOS é opcional.

O que a caixa pode fazer: bloquear anúncios na casa toda (Pi-hole), dar acesso de fora pelo Tailscale, mandar avisos no celular e vigiar outro servidor.

## Compatibilidade

Confira o processador real antes de tudo. O nome na caixa engana: o mesmo "MXQ Pro" sai com processadores diferentes, e RAM e memória falsas são comuns. No Android, o app **CPU-Z** mostra o processador.

| Processador | Modelos comuns | Sistema | Situação |
|---|---|---|---|
| Amlogic S805 (32 bits) | B8, MXQ, M201 | Imagem B8 ou MXQ | **B8 testada.** MXQ usa o mesmo arquivo de hardware (`meson8b-mxq.dtb`), relatado por outras pessoas. Fraca: boa para vigia e serviços leves |
| Amlogic S905, S905W, S905L | MXQ Pro 4K, X96 mini, TX3 mini | Imagem do processador | Recomendada pelo ophub, não testada aqui |
| Amlogic S905X, S905X2, S905X3 | X96 Max, H96 Max X3, Tanix TX3, HK1 Max | Imagem do processador | Recomendada pelo ophub, não testada aqui. Melhor escolha para o LoganOS |
| Amlogic S912, S922X | T95Z Plus, Beelink GT King | Imagem do processador | Recomendada pelo ophub, não testada aqui |
| Rockchip RK3318, RK3328 | H96 Max RK3318, X88 Pro | [Armbian, rk3318-box](https://forum.armbian.com/) | Pode funcionar. Rede e Wi-Fi variam entre placas |
| Allwinner H6, H616 | Tanix TX6, X96Q, T95 | Armbian, comunidade | Pode funcionar. Suporte fraco |

Para o LoganOS, prefira 64 bits (S905X para cima) com 2 GB de memória ou mais.

Funcionou na sua caixa? Abra uma *issue* com o modelo, o processador e o arquivo de hardware usado, que ela entra na tabela.

## Baixar

Uma imagem pronta para cada caixa. Elas são geradas de novo sozinhas toda semana em que sai Armbian novo, e cada uma só é trocada se passar nas conferências automáticas; se falhar, continua a anterior.

| Caixa | Imagem |
|---|---|
| B8 (S805) | [LoganOS-TVBox-B8.img.xz](../../releases/latest/download/LoganOS-TVBox-B8.img.xz) |
| MXQ (S805) | [LoganOS-TVBox-MXQ.img.xz](../../releases/latest/download/LoganOS-TVBox-MXQ.img.xz) |
| S905 | [LoganOS-TVBox-S905.img.xz](../../releases/latest/download/LoganOS-TVBox-S905.img.xz) |
| S905W | [LoganOS-TVBox-S905W.img.xz](../../releases/latest/download/LoganOS-TVBox-S905W.img.xz) |
| S905X | [LoganOS-TVBox-S905X.img.xz](../../releases/latest/download/LoganOS-TVBox-S905X.img.xz) |
| S905X2 | [LoganOS-TVBox-S905X2.img.xz](../../releases/latest/download/LoganOS-TVBox-S905X2.img.xz) |
| S905X3 | [LoganOS-TVBox-S905X3.img.xz](../../releases/latest/download/LoganOS-TVBox-S905X3.img.xz) |
| S905D | [LoganOS-TVBox-S905D.img.xz](../../releases/latest/download/LoganOS-TVBox-S905D.img.xz) |
| S905L3A | [LoganOS-TVBox-S905L3A.img.xz](../../releases/latest/download/LoganOS-TVBox-S905L3A.img.xz) |
| S912 | [LoganOS-TVBox-S912.img.xz](../../releases/latest/download/LoganOS-TVBox-S912.img.xz) |
| S922X | [LoganOS-TVBox-S922X.img.xz](../../releases/latest/download/LoganOS-TVBox-S922X.img.xz) |

## O que você precisa

- A TV box, com cabo de rede ligado ao roteador.
- Um cartão de memória de 8 GB ou mais (classe 10 ou A1).
- Um computador com o [balenaEtcher](https://etcher.balena.io/).
- Um palito ou clipe, para o botão de reset escondido.

## Instalação

1. **Grave a imagem da sua caixa no cartão** com o balenaEtcher. O Windows pode oferecer formatar uma parte do cartão: clique sempre em **Cancelar**.
2. **(Opcional) Mude as escolhas.** No cartão, abra o `loganos-tvbox.txt` no Bloco de Notas. Já vem tudo pronto; troque `sim` por `nao` só se quiser:
   | Linha | O que faz |
   |---|---|
   | `loganos=sim` | Instala o LoganOS |
   | `desligar_servicos=sim` | Desliga Bluetooth, `rsyslog` e o Wi-Fi sem uso. Para religar um depois: `systemctl enable --now <nome>` |
   | `luz=sim` | Luz da frente como aviso. Vem ligada só na imagem da B8, onde foi testada |
3. **Ligue pelo cartão.** Com a caixa fora da tomada, coloque o cartão e o cabo de rede. Segure o botão de reset com o palito (na maioria das caixas ele fica dentro do buraco da saída AV), ligue na tomada e solte depois de 10 a 15 segundos. Isso só precisa ser feito uma vez: depois a caixa liga sempre pelo cartão, até depois de falta de luz. Sem o cartão, ela volta ao Android.
4. **Espere uns 30 minutos.** A caixa se configura sozinha: atualiza o sistema, trava o kernel (S805), liga o vigia de travamento, os registros na memória e a limpeza semanal, desliga o que não usa e instala o LoganOS. Se a internet faltar, ela tenta de novo a cada minuto.
5. **Abra o LoganOS.** Descubra o endereço da caixa na página do roteador ou no app **Fing** no celular e abra `http://<endereço>:8092` no navegador. Crie a sua conta logo, antes de outra pessoa da rede.

Se precisar entrar no terminal da caixa: `ssh root@<endereço>`, senha inicial `1234`. O Armbian obriga a trocar a senha nesse primeiro acesso.

**Caixas de 64 bits:** a imagem vem com o arquivo de hardware mais comum daquele processador. Se a caixa não ligar ou ficar sem rede, troque a linha `FDT=` do `uEnv.txt` do cartão pelo arquivo do seu modelo, pela [lista do ophub](https://github.com/ophub/amlogic-s9xxx-armbian/blob/main/build-armbian/armbian-files/common-files/etc/model_database.conf).

## Usar como vigia de outro servidor

Com o LoganOS instalado, crie um atalho para o servidor principal. Se ele cair, o LoganOS da TV box avisa no celular, mesmo com o outro fora do ar.

## Segunda internet para os avisos (opcional)

Para o aviso chegar mesmo com a internet de casa fora, a caixa pode ter um segundo caminho. O kernel já reconhece adaptadores de rede USB e modems 4G.

| Opção | Como |
|---|---|
| **Roteador 4G de tomada** com adaptador USB de rede | A mais confiável. Use adaptador com chip Realtek RTL8152/8153 ou ASIX AX88179 |
| **Celular velho** com ancoragem USB | Funciona. Use um hub USB com fonte própria e ligue o limite de carga da bateria (80 a 85%), se o celular tiver |
| **Modem 4G USB** direto na caixa | Precisa de hub USB com fonte própria. A porta da caixa não dá energia suficiente |

## Desfazer

Na S805, para a caixa voltar a ligar só no Android: no computador, apague o `aml_autoscript` do cartão, renomeie o `restaurar` para `aml_autoscript` e ligue a caixa segurando o reset, como no passo 3.

## Licenças e código-fonte

Os scripts deste repositório são GPL-2.0 ([LICENSE](LICENSE)), a mesma licença do Armbian e do ophub. As imagens trazem programas de terceiros, sem alteração, cada um com a sua licença. O código-fonte de cada parte:

- Armbian: [armbian/build](https://github.com/armbian/build)
- Kernel e imagem da S805: [hzyitc/armbian-onecloud](https://github.com/hzyitc/armbian-onecloud)
- Kernel e imagens de 64 bits: [ophub/amlogic-s9xxx-armbian](https://github.com/ophub/amlogic-s9xxx-armbian)
- Pacotes do Debian: [sources.debian.org](https://sources.debian.org/)

O LoganOS não vai dentro da imagem: é baixado na primeira partida e segue a licença dele (AGPL-3.0).

## Créditos

- Imagem do Armbian para S805: [hzyitc/armbian-onecloud](https://github.com/hzyitc/armbian-onecloud).
- Caixas de 64 bits: [ophub/amlogic-s9xxx-armbian](https://github.com/ophub/amlogic-s9xxx-armbian).
- [Armbian](https://www.armbian.com/).
