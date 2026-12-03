# LoganOS-TVBox

[Português](README.md) · [English](README.en.md) · **Español**

Convierta una TV box vieja en un servidor de casa. Funciona con Armbian (Linux) directo desde la tarjeta de memoria, sin borrar Android. Después, si quiere, instala [LoganOS](https://github.com/erisfernandes/LoganOS), un panel para cuidar el servidor desde el navegador. LoganOS es opcional.

Lo que la caja puede hacer: bloquear anuncios en toda la casa (Pi-hole), dar acceso desde fuera con Tailscale, enviar avisos al celular y vigilar otro servidor.

## Compatibilidad

Primero verifique el procesador real. El nombre en la caja engaña: el mismo "MXQ Pro" sale con procesadores distintos, y la memoria falsa es común. En Android, la app **CPU-Z** muestra el procesador.

| Procesador | Modelos comunes | Sistema | Estado |
|---|---|---|---|
| Amlogic S805 (32 bits) | B8, MXQ, M201 | Imagen B8 o MXQ | **B8 probada.** MXQ usa el mismo archivo de hardware (`meson8b-mxq.dtb`), según otras personas. Débil: sirve para vigilar y servicios livianos |
| Amlogic S905, S905W, S905L | MXQ Pro 4K, X96 mini, TX3 mini | Imagen del procesador | Recomendada por ophub, no probada aquí |
| Amlogic S905X, S905X2, S905X3 | X96 Max, H96 Max X3, Tanix TX3, HK1 Max | Imagen del procesador | Recomendada por ophub, no probada aquí. La mejor opción para LoganOS |
| Amlogic S912, S922X | T95Z Plus, Beelink GT King | Imagen del procesador | Recomendada por ophub, no probada aquí |
| Rockchip RK3318, RK3328 | H96 Max RK3318, X88 Pro | [Armbian, rk3318-box](https://forum.armbian.com/) | Puede funcionar. Red y Wi-Fi varían entre placas |
| Allwinner H6, H616 | Tanix TX6, X96Q, T95 | Armbian, comunidad | Puede funcionar. Soporte débil |

Para LoganOS, prefiera 64 bits (S905X en adelante) con 2 GB de memoria o más.

¿Funcionó en su caja? Abra un *issue* con el modelo, el procesador y el archivo de hardware usado, y entra en la tabla.

## Descargar

Una imagen lista para cada caja. Se generan de nuevo solas cada semana en que sale un Armbian nuevo, y cada una solo se reemplaza si pasa las verificaciones automáticas; si falla, sigue la anterior.

| Caja | Imagen |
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

## Lo que necesita

- La TV box, con cable de red al router.
- Una tarjeta de memoria de 8 GB o más (clase 10 o A1).
- Una computadora con [balenaEtcher](https://etcher.balena.io/).
- Un palillo o clip, para el botón de reset escondido.

## Instalación

1. **Grabe la imagen de su caja en la tarjeta** con balenaEtcher. Windows puede ofrecer formatear una parte de la tarjeta: haga clic siempre en **Cancelar**.
2. **(Opcional) Cambie las opciones.** En la tarjeta, abra `loganos-tvbox.txt` con el Bloc de notas. Ya viene todo listo; cambie `sim` (sí) por `nao` (no) solo si quiere:
   | Línea | Qué hace |
   |---|---|
   | `loganos=sim` | Instala LoganOS |
   | `desligar_servicos=sim` | Apaga Bluetooth, `rsyslog` y el Wi-Fi sin uso. Para volver a activar uno: `systemctl enable --now <nombre>` |
   | `luz=sim` | Luz frontal como aviso. Activada solo en la imagen de la B8, donde fue probada |
3. **Arranque desde la tarjeta.** Con la caja desenchufada, ponga la tarjeta y el cable de red. Mantenga el botón de reset con el palillo (en la mayoría de las cajas está dentro del agujero de la salida AV), enchufe y suelte después de 10 a 15 segundos. Se hace una sola vez: después la caja arranca siempre desde la tarjeta, incluso tras un corte de luz. Sin la tarjeta, vuelve a Android.
4. **Espere unos 30 minutos.** La caja se configura sola: actualiza el sistema, bloquea el kernel (S805), activa el vigilante de bloqueo, los registros en memoria y la limpieza semanal, apaga lo que no usa e instala LoganOS. Si falta internet, lo intenta de nuevo cada minuto.
5. **Abra LoganOS.** Busque la dirección de la caja en la página del router o con la app **Fing** y abra `http://<dirección>:8092` en el navegador. Cree su cuenta enseguida, antes que otra persona de la red.

Si necesita la terminal de la caja: `ssh root@<dirección>`, contraseña inicial `1234`. Armbian obliga a cambiarla en ese primer acceso.

**Cajas de 64 bits:** la imagen trae el archivo de hardware más común de ese procesador. Si la caja no arranca o no tiene red, cambie la línea `FDT=` del `uEnv.txt` de la tarjeta por el archivo de su modelo, según la [lista de ophub](https://github.com/ophub/amlogic-s9xxx-armbian/blob/main/build-armbian/armbian-files/common-files/etc/model_database.conf).

## Usar como vigilante de otro servidor

Con LoganOS instalado, cree un acceso directo al servidor principal. Si se cae, el LoganOS de la TV box avisa al celular, aunque el otro esté fuera de línea.

## Segunda internet para los avisos (opcional)

Para que el aviso llegue aunque la internet de casa caiga, la caja puede tener un segundo camino. El kernel ya reconoce adaptadores de red USB y módems 4G.

| Opción | Cómo |
|---|---|
| **Router 4G de enchufe** con adaptador de red USB | La más confiable. Use un adaptador con chip Realtek RTL8152/8153 o ASIX AX88179 |
| **Celular viejo** con anclaje USB | Funciona. Use un hub USB con fuente propia y active el límite de carga de la batería (80 a 85%) si el celular lo tiene |
| **Módem 4G USB** directo en la caja | Necesita hub USB con fuente propia. El puerto de la caja no da energía suficiente |

## Deshacer

En la S805, para que la caja vuelva a arrancar solo Android: en la computadora, borre el `aml_autoscript` de la tarjeta, cambie el nombre de `restaurar` a `aml_autoscript` y arranque la caja presionando el reset, como en el paso 3.

## Licencias y código fuente

Los scripts de este repositorio son GPL-2.0 ([LICENSE](LICENSE)), la misma licencia de Armbian y ophub. Las imágenes traen programas de terceros, sin cambios, cada uno con su licencia. El código fuente de cada parte:

- Armbian: [armbian/build](https://github.com/armbian/build)
- Kernel e imagen de la S805: [hzyitc/armbian-onecloud](https://github.com/hzyitc/armbian-onecloud)
- Kernel e imágenes de 64 bits: [ophub/amlogic-s9xxx-armbian](https://github.com/ophub/amlogic-s9xxx-armbian)
- Paquetes de Debian: [sources.debian.org](https://sources.debian.org/)

LoganOS no va dentro de la imagen: se descarga en el primer arranque y mantiene su propia licencia (AGPL-3.0).

## Créditos

- Imagen de Armbian para S805: [hzyitc/armbian-onecloud](https://github.com/hzyitc/armbian-onecloud).
- Cajas de 64 bits: [ophub/amlogic-s9xxx-armbian](https://github.com/ophub/amlogic-s9xxx-armbian).
- [Armbian](https://www.armbian.com/).
