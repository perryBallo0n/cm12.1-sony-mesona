# CyanogenMod 12.1 (Android 5.1.1) for Sony Xperia Miro (`mesona` / `ST23i`)

Неофициальная сборка и исходники CyanogenMod 12.1 (Android 5.1.1 LMY49J) для **Sony Xperia Miro (`ST23i` / `mesona`)** на базе Qualcomm MSM7225A (`msm7x27a`, Adreno 200, 512 MB RAM).

---

## Что работает / Status (v1.4)

- **Загрузка и стабильность**: холодная загрузка ~70–85 с, ZRAM (~196 MB, `vm.page-cluster=0`, `vm.swappiness=100`), CPU `interactive` 800 MHz с `input_boost=1`, `/dev/ion 0666` (устранены зависания и фризы).
- **Облегчённая система «из коробки»**: ненужные системные приложения (`Terminal`, `AudioFX`, `LockClock`, `CMUpdater`, `CellBroadcastReceiver`, `BasicDreams`, `ManagedProvisioning`, `PicoTts`, `PrintSpooler`, `SharedStorageBackup`) исключены на этапе сборки. Сохранены `ThemeChooser`, `ThemesProvider`, `CMWallpapers`, `Email`, `Exchange2`, `Calendar`, `CalendarProvider`.
- **Бутлого и графика**: кастомный `logo_M.rle` (*XPERIA + Powered by android*) без полос и искажения палитры (`drivers/video/msm/logo.c`), облегчённая `bootanimation.zip`, аппаратное ускорение Adreno 200, миниатюры в «Недавних», масштаб анимаций `0.5x`.
- **Обои, строка состояния и экран блокировки**: встроенный выбор/сброс обоев блокировки в **Настройки → Экран блокировки → Обои экрана блокировки**, 3-вариантный диалог установки (**Рабочий стол / Экран блокировки / Оба экрана**) в `Trebuchet` и `WallpaperCropper`, прозрачная строка состояния (`persist.sys.force_highendgfx=true` + `ro.config.low_ram=true`) и корректное позиционирование уведомлений под часами.
- **Bluetooth (`BCM4330B1`)**: добавлены профильный конфиг `vnd_mesona.txt` (`/dev/ttyHS0`, `/system/etc/bcm4330/`) и `bdroid_buildcfg.h` (`Xperia Miro`, отключён проблемный BLE на старой прошивке BCM4330 для корректного отображения имён Classic BT-устройств вместо голых MAC-адресов). Исправлен мгновенный запуск диалога подтверждения приёма файлов OPP (`FLAG_RECEIVER_FOREGROUND` в `packages/apps/Bluetooth`).
- **GPS (`gps.msm7x27a.so` + `libloc_api-rpc-qc.so`)**: подключён Qualcomm LOC API v50001 поверх ONCRPC (`librpc.so`, `libcommondefs.so`, `/dev/oncrpc/3000008c:00050000`).
- **Камеры и кодеки**: фото на основной `isx006` (5 МП) и фронтальной `mt9v115` работают; очищен `media_codecs.xml` (удалены несуществующие `OMX.qcom.*`/`OMX.ittiam.*`, оставлены рабочие `OMX.google.*` и `media_codecs_ffmpeg.xml`), в `media_profiles.xml` частота выровнена на поддерживаемые `15/30 fps`.
- **Датчики, LED, вибро, Wi-Fi, USB/MTP, RIL**: акселерометр `bma250`, датчик приближения `qpdss702`, компас `akm8975`; `liblights` + `vibrator_hal`; Wi-Fi `bcmdhd`, MTP `mtp_boot_fix.sh`; программный стек RIL (`qmuxd`/`netmgrd`/`rild`, v6 request/unsol guard, 408-байтная `RIL_CardStatus`).
- **Recovery и OTA `.zip`**: исправлен `recovery.fstab` (формат v2) и `releasetools/common.py` для сборки flashable `.zip`.

### Известные ограничения / Known Limitations
- **Запись видео (`Camera2`)**: `CameraSource` и аудиокодек запускаются на `15 fps`, однако видеодорожка на программном `OMX.google.h264.encoder` пока завершается с ошибкой `MediaRecorder -1007` (фотосъёмка на обе камеры и воспроизведение медиа работают).
- **FM-радио** не включено: BCM4330 использует проприетарный Broadcom `btld` (`libfmradio.brcm-prop_rx.so`), несовместимый с AOSP/CM Bluedroid без отдельного ядерного V4L2-драйвера.
- **SIM / microSD**: программный стек модема RIL/UIM поднят, однако на тестовом экземпляре физически повреждены контакты SIM-лотка (`card_error: 3`) и неисправна microSD-карта — живой тест звонков, мобильных данных и внешней SD не проводился.

---

## Установка / Installation

Готовые образы и установочный архив выложены в разделе **[Releases](https://github.com/perryBallo0n/cm12.1-sony-mesona/releases)**:
- `lineage-12.1-20261214-UNOFFICIAL-mesona.zip` — установочный архив для CM Recovery / TWRP (**рекомендуемый способ**).
- `boot.img` + sparse `system.img` + `SHA256SUMS.txt`.

> ⚠️ **Важно для Sony S1 Bootloader (`fastboot`)**:
> Загрузчик Sony имеет ограничение на размер одного передаваемого файла (`Download size too large` при объёме `system.img` ~320 МБ), а флаг `fastboot -S ...` использовать **нельзя**, так как загрузчик S1 стирает весь раздел при каждом новом чанке.
> Для установки полного образа прошейте `boot.img` по `fastboot`, перезагрузитесь в **Recovery** (клавиша **Громкость-** при жёлтом диоде) и установите `.zip` через **Apply update / ADB Sideload** (либо распакуйте raw `system.img` через `dd if=... of=/dev/block/mmcblk0p10` из ADB в Recovery).

```bash
sha256sum -c SHA256SUMS.txt
fastboot flash boot boot.img
fastboot reboot
# Войдите в Recovery (Громкость- при жёлтом LED) -> Install ZIP / adb sideload:
adb sideload lineage-12.1-20261214-UNOFFICIAL-mesona.zip
```

---

## Репозитории и сборка из исходников

| Репозиторий | Ветка | Назначение |
| --- | --- | --- |
| [`perryBallo0n/android_device_sony_mesona`](https://github.com/perryBallo0n/android_device_sony_mesona) | `cm-12.1` | Конфигурация устройства Sony Xperia Miro (`mesona`) |
| [`perryBallo0n/android_device_sony_tamsui-common`](https://github.com/perryBallo0n/android_device_sony_tamsui-common) | `cm-12.1` | Общая платформа `tamsui-common` (HAL камеры, датчиков, вибро, подсветки, BT/GPS/Media конфиги, `init.sony.rc`, логотип) |
| [`perryBallo0n/android_kernel_sony_msm7x27a`](https://github.com/perryBallo0n/android_kernel_sony_msm7x27a) | `cm-12.1` | Ядро Linux 3.4 MSM7x27a (ZRAM, `logo.c`, `bcmdhd`, `hci_conn`, KGSL) |
| [`perryBallo0n/proprietary_vendor_sony`](https://github.com/perryBallo0n/proprietary_vendor_sony) | `cm-12.1` | Проприетарные блобы Adreno 200, Qualcomm RIL/ONCRPC (`librpc`, `libcommondefs`), Wi-Fi, тачскрина |
| [`perryBallo0n/cm12.1-sony-mesona`](https://github.com/perryBallo0n/cm12.1-sony-mesona) | `main` | Локальный манифест, патчи платформы (`patches/`) и готовые релизы |

### Инструкция по сборке CM12.1

```bash
repo init -u https://github.com/CyanogenMod/android.git -b cm-12.1
mkdir -p .repo/local_manifests
cp local_manifest.xml .repo/local_manifests/mesona.xml
repo sync -c -j4
/path/to/cm12.1-sony-mesona/apply_patches.sh /path/to/cm12.1
source build/envsetup.sh
lunch cm_mesona-userdebug
mka bacon
```
