# CyanogenMod 12.1 (Android 5.1.1) for Sony Xperia Miro (`mesona` / `ST23i`)

Неофициальная сборка и исходники CyanogenMod 12.1 (Android 5.1.1 LMY49J) для **Sony Xperia Miro (`ST23i` / `mesona`)** на базе Qualcomm MSM7225A (`msm7x27a`, Adreno 200, 512 MB RAM).

---

## Что работает / Status

- **Загрузка и стабильность**: холодная загрузка ~70–85 с, ZRAM (~196 MB, `vm.page-cluster=0`, `vm.swappiness=100`), CPU `interactive` 800 MHz с `input_boost=1`, `/dev/ion 0666` (устранены зависания и фризы).
- **Бутлого и анимация**: кастомный `logo_M.rle` (*XPERIA + Powered by android*) без полос и искажения палитры (`drivers/video/msm/logo.c`), облегчённая `bootanimation.zip`.
- **Графика и интерфейс**: аппаратное ускорение Adreno 200, работающие миниатюры в «Недавних» (SurfaceFlinger / GLES11 / `TaskViewThumbnail`), масштаб анимаций `0.5x`.
- **Настройки**: встроенный выбор и сброс отдельных обоев экрана блокировки прямо в **Настройки → Экран блокировки → Обои экрана блокировки** (`packages/apps/Settings`).
- **Обои, строка состояния и экран блокировки**: исправлен чёрный фон блокировки (`SystemUI`), наложение уведомлений на часы (`NotificationPanelView`), включена прозрачная строка состояния на рабочем столе и блокировке (`persist.sys.force_highendgfx=true` с лёгким Canvas для `ImageWallpaper`), добавлен стандартный выбор цели установки обоев (**Рабочий стол / Экран блокировки / Оба экрана**) в `Trebuchet` и `WallpaperCropper`.
- **Камеры**: основная `isx006` (5 МП) и фронтальная `mt9v115` (без зеркальных артефактов на фронталке).
- **Датчики**: акселерометр `bma250`, датчик приближения `qpdss702`, компас `akm8975` (автоповорот и калибровка работают).
- **LED-индикатор и вибро**: исправлена работа `liblights` при выключенном экране и цветовой баланс при разряде/зарядке, подключён `vibrator_hal`.
- **Связь / Wi-Fi / BT / Звук / USB**:
  - Wi-Fi (`bcmdhd` / BCM4330), Bluetooth, звук (`audio.primary.msm7x27a`), MTP-доступ к памяти при загрузке (`mtp_boot_fix.sh`).
  - **RIL / Модем**: non-PIE `linker` для `qmuxd`/`netmgrd`, Sony/Qualcomm `libril-qc-1.so` v6, защита от коллизии request/unsol ID (v6 vs v11) и поддержка 408-байтной структуры `RIL_CardStatus_qcril408` в `libril.so`. Программный стек модема полностью работает (IMEI, сигнал, сканирование сетей, `GET_SIM_STATUS`). *Примечание: на тестовом устройстве физически повреждены контакты SIM-лотка (`card_error: 3`), поэтому регистрация в сети с живой SIM не проверялась.*

---

## Готовые образы (Fastboot)

Готовые проверенные образы (`boot.img`, sparse `system.img` и `SHA256SUMS.txt`) выложены в разделе **[Releases](https://github.com/perryBallo0n/cm12.1-sony-mesona/releases)**.

> ⚠️ **Важно для Xperia Miro**: никогда не передавайте флаг `fastboot -S ...` при прошивке `system.img`, так как `system.img` уже находится в Android sparse-формате и старый загрузчик Sony некорректно режет чанки.

### Прошивка с ПК

```bash
sha256sum -c SHA256SUMS.txt
fastboot flash boot boot.img
fastboot flash system system.img
# При переходе с другой прошивки выполните сброс data/cache (опционально):
# fastboot erase userdata
# fastboot erase cache
fastboot reboot
```

---

## Репозитории и сборка из исходников

| Репозиторий | Ветка | Назначение |
| --- | --- | --- |
| [`perryBallo0n/android_device_sony_mesona`](https://github.com/perryBallo0n/android_device_sony_mesona) | `cm-12.1` | Конфигурация устройства Sony Xperia Miro (`mesona`) |
| [`perryBallo0n/android_device_sony_tamsui-common`](https://github.com/perryBallo0n/android_device_sony_tamsui-common) | `cm-12.1` | Общая платформа `tamsui-common` (HAL камеры, датчиков, вибро, подсветки, `init.sony.rc`, логотип) |
| [`perryBallo0n/android_kernel_sony_msm7x27a`](https://github.com/perryBallo0n/android_kernel_sony_msm7x27a) | `cm-12.1` | Ядро Linux 3.4 MSM7x27a (ZRAM, `logo.c`, `bcmdhd`, `hci_conn`, KGSL) |
| [`perryBallo0n/proprietary_vendor_sony`](https://github.com/perryBallo0n/proprietary_vendor_sony) | `cm-12.1` | Проприетарные блобы Adreno 200, Qualcomm RIL (из FXP CM10), Wi-Fi, тачскрина |
| [`perryBallo0n/cm12.1-sony-mesona`](https://github.com/perryBallo0n/cm12.1-sony-mesona) | `main` | Локальный манифест, патчи платформы (`patches/`) и готовые релизы |

### Инструкция по сборке CM12.1

```bash
# 1. Инициализируйте дерево CyanogenMod cm-12.1
repo init -u https://github.com/CyanogenMod/android.git -b cm-12.1

# 2. Добавьте local_manifest.xml из этого репозитория
mkdir -p .repo/local_manifests
cp local_manifest.xml .repo/local_manifests/mesona.xml
repo sync -c -j4

# 3. Примените патчи к системным репозиториям CM12.1
/path/to/cm12.1-sony-mesona/apply_patches.sh /path/to/cm12.1

# 4. Соберите прошивку
source build/envsetup.sh
lunch cm_mesona-userdebug
mka bacon
```
