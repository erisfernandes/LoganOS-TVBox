# LoganOS-TVBox

[Português](README.md) · **English** · [Español](README.es.md)

Turn an old TV box into a home server. It runs Armbian (Linux) straight from the memory card, without erasing Android. Then, if you want, it installs [LoganOS](https://github.com/erisfernandes/LoganOS), a dashboard to look after the server from your browser. LoganOS is optional.

What the box can do: block ads for the whole house (Pi-hole), give you access from outside through Tailscale, send alerts to your phone and watch another server.

## Compatibility

Check the real processor first. The name on the box is misleading: the same "MXQ Pro" ships with different processors, and fake RAM and storage are common. On Android, the **CPU-Z** app shows the processor.

| Processor | Common models | System | Status |
|---|---|---|---|
| Amlogic S805 (32-bit) | B8, MXQ, M201 | B8 or MXQ image | **B8 tested.** MXQ uses the same hardware file (`meson8b-mxq.dtb`), reported by others. Weak: fine for watching and light services |
| Amlogic S905, S905W, S905L | MXQ Pro 4K, X96 mini, TX3 mini | Image for the processor | Recommended by ophub, not tested here |
| Amlogic S905X, S905X2, S905X3 | X96 Max, H96 Max X3, Tanix TX3, HK1 Max | Image for the processor | Recommended by ophub, not tested here. Best choice for LoganOS |
| Amlogic S912, S922X | T95Z Plus, Beelink GT King | Image for the processor | Recommended by ophub, not tested here |
| Rockchip RK3318, RK3328 | H96 Max RK3318, X88 Pro | [Armbian, rk3318-box](https://forum.armbian.com/) | May work. Network and Wi-Fi vary between boards |
| Allwinner H6, H616 | Tanix TX6, X96Q, T95 | Armbian, community | May work. Weak support |

For LoganOS, prefer 64-bit (S905X and up) with 2 GB of memory or more.

Did it work on your box? Open an issue with the model, the processor and the hardware file you used, and it goes into the table.

## Download

One ready image for each box. They are rebuilt automatically every week a new Armbian comes out, and each one is only replaced if it passes the automatic checks; if it fails, the previous one stays.

| Box | Image |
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

## What you need

- The TV box, with a network cable to the router.
- A memory card of 8 GB or more (class 10 or A1).
- A computer with [balenaEtcher](https://etcher.balena.io/).
- A toothpick or paper clip, for the hidden reset button.

## Installing

1. **Write your box's image to the card** with balenaEtcher. Windows may offer to format part of the card: always click **Cancel**.
2. **(Optional) Change the choices.** On the card, open `loganos-tvbox.txt` in Notepad. Everything is already set; change `sim` (yes) to `nao` (no) only if you want:
   | Line | What it does |
   |---|---|
   | `loganos=sim` | Installs LoganOS |
   | `desligar_servicos=sim` | Turns off Bluetooth, `rsyslog` and unused Wi-Fi. To turn one back on later: `systemctl enable --now <name>` |
   | `luz=sim` | Front light as a status light. On only in the B8 image, where it was tested |
3. **Start from the card.** With the box unplugged, insert the card and the network cable. Hold the reset button with the toothpick (on most boxes it is inside the AV output hole), plug in the power and let go after 10 to 15 seconds. You only do this once: after that the box always starts from the card, even after a power cut. Without the card, it goes back to Android.
4. **Wait about 30 minutes.** The box sets itself up: updates the system, holds the kernel (S805), turns on the hang watchdog, logs in memory and weekly cleanup, turns off what it does not use and installs LoganOS. If the internet is down, it tries again every minute.
5. **Open LoganOS.** Find the box's address on the router's page or with the **Fing** app on your phone and open `http://<address>:8092` in the browser. Create your account right away, before anyone else on the network.

If you need the box's terminal: `ssh root@<address>`, first password `1234`. Armbian makes you change it on this first login.

**64-bit boxes:** the image comes with the most common hardware file for that processor. If the box does not start or has no network, change the `FDT=` line in the card's `uEnv.txt` to your model's file, from the [ophub list](https://github.com/ophub/amlogic-s9xxx-armbian/blob/main/build-armbian/armbian-files/common-files/etc/model_database.conf).

## Using it to watch another server

With LoganOS installed, add a shortcut to the main server. If it goes down, the LoganOS on the TV box alerts your phone, even with the other one offline.

## Second internet for alerts (optional)

So the alert arrives even when the home internet is down, the box can have a second path. The kernel already supports USB network adapters and 4G modems.

| Option | How |
|---|---|
| **Plug-in 4G router** with a USB network adapter | The most reliable. Use an adapter with a Realtek RTL8152/8153 or ASIX AX88179 chip |
| **Old phone** with USB tethering | Works. Use a powered USB hub and turn on the battery charge limit (80 to 85%) if the phone has one |
| **USB 4G modem** straight in the box | Needs a powered USB hub. The box's port does not give enough power |

## Undo

On the S805, to make the box start only Android again: on the computer, delete `aml_autoscript` from the card, rename `restaurar` to `aml_autoscript` and start the box holding reset, as in step 3.

## Licenses and source code

The scripts in this repository are GPL-2.0 ([LICENSE](LICENSE)), the same license as Armbian and ophub. The images carry third-party software, unchanged, each under its own license. Source code for each part:

- Armbian: [armbian/build](https://github.com/armbian/build)
- S805 kernel and image: [hzyitc/armbian-onecloud](https://github.com/hzyitc/armbian-onecloud)
- 64-bit kernel and images: [ophub/amlogic-s9xxx-armbian](https://github.com/ophub/amlogic-s9xxx-armbian)
- Debian packages: [sources.debian.org](https://sources.debian.org/)

LoganOS is not inside the image: it is downloaded on first start and keeps its own license (AGPL-3.0).

## Credits

- Armbian image for the S805: [hzyitc/armbian-onecloud](https://github.com/hzyitc/armbian-onecloud).
- 64-bit boxes: [ophub/amlogic-s9xxx-armbian](https://github.com/ophub/amlogic-s9xxx-armbian).
- [Armbian](https://www.armbian.com/).
