# Notifications Scheduler

Magisk / KernelSU / APatch module for scheduling silent mode and Do Not Disturb by time and weekday.

Модуль для Magisk / KernelSU / APatch: расписание «Не беспокоить» и беззвучного звонка по времени и дням недели.

## Возможности

- Несколько независимых правил: у каждого свои дни, время начала и конца.
- Интервалы через полночь (например, 23:00–07:00).
- Для каждого правила можно отдельно выбрать:
  - режим «Не беспокоить»: не менять / приоритетные / только будильники / полная тишина;
  - звонок: не менять / беззвучно / вибрация.
- После окончания расписания модуль возвращает DND и звонок в состояние, которое было до включения (можно отключить).
- WebUI на русском и английском, открывается в **KsuWebUI** (и совместимых менеджерах с KernelSU WebUI API).
- Автоматические обновления через Magisk: `updateJson` в `module.prop`.
- Настройки хранятся в `/data/adb/notifications_scheduler/config` и переживают обновление модуля.

## Требования

- Android 8.0+.
- Root: Magisk (24+ для автообновления), KernelSU или APatch.
- Для настройки: KsuWebUI (рекомендуется) или другой менеджер с KernelSU WebUI API.
- На Android 11+ DND переключается через `cmd notification set_dnd`, на Android 8–10 — через `INotificationManager.setInterruptionFilter`.
- На Android 13+ звонок переключается через `cmd audio set-ringer-mode`, на Android 8–12 — через `IAudioService.setRingerModeInternal`.
- На некоторых OEM-прошивках системные shell-вызовы могут быть ограничены; модуль пробует несколько способов и пишет ошибку в `scheduler.log`.

## Установка

1. Скачайте ZIP из [Releases](https://github.com/Pro228099/Notifications-magisk/releases) или соберите его сами.
2. Установите ZIP в Magisk / KernelSU / APatch.
3. Перезагрузите устройство.
4. Откройте WebUI модуля в KsuWebUI.
5. Добавьте правила и нажмите «Сохранить».

## Настройка

- **Правило** — набор дней недели, времени начала и конца и действий.
- Если правило начинается и заканчивается в разные стороны полуночи, оно считается ночным: конец относится к следующему дню.
- Начало включительно, конец не включительно (23:00–07:00: в 07:00 режим уже выключен).
- Если несколько правил пересекаются, выбирается более строгий режим: «полная тишина» > «только будильники» > «приоритетные»; для звонка «беззвучно» > «вибрация».
- «Восстанавливать прежний режим» — вернуть DND и звонок, которые были до начала расписания. Если выключено, после расписания DND выключается, а звонок переходит в обычный режим.

### Ручное редактирование конфигурации

Файл `/data/adb/notifications_scheduler/config`:

```text
# notifications_scheduler config v1
lang=ru
restore=1
rule=1|1,2,3,4,5|23:00|07:00|2|1
rule=1|6,7|00:00|09:00|1|0
```

Поля правила:

```text
rule=включено|дни|начало|конец|dnd|ringer
```

- `включено`: `0` или `1`.
- `дни`: номера дней через запятую, `1` = понедельник … `7` = воскресенье.
- `dnd`: `0` не менять, `1` приоритетные, `2` полная тишина, `3` только будильники.
- `ringer`: `0` не менять, `1` беззвучно, `2` вибрация.

После ручного изменения выполните:

```sh
su -c 'sh /data/adb/modules/notifications_scheduler/bin/ctl.sh tick'
```

## Обновления

`module.prop` содержит `updateJson`, поэтому Magisk показывает кнопку обновления, когда в репозитории появляется новый `update.json` и GitHub Release. CI обновляет версию, собирает ZIP, создаёт тег и релиз при каждом пуше в `main`.

## Ограничения

- В глубоком сне Android может отложить выполнение до следующего пробуждения; при пробуждении состояние применяется сразу. Проверка выполняется раз в минуту, по границе минуты.
- Не используйте одновременно встроенное расписание DND Android и этот модуль: они будут переопределять друг друга.
- Ручное изменение DND или звонка во время активного правила будет перезаписано при следующей проверке (раз в минуту).
- Некоторые OEM-прошивки (Samsung, Xiaomi и др.) могут ограничивать смену DND/звонка из shell. Проверьте работу на своём устройстве.
- После отключения модуля без удаления состояние DND может остаться прежним; при удалении модуля `uninstall.sh` пытается восстановить сохранённое состояние.

## Сборка

```sh
./build.sh
```

Скрипт создаёт `dist/Notifications-magisk-<version>.zip`. Локальные проверки:

```sh
sh tests/test_ctl.sh
sh -n module/bin/*.sh module/*.sh tests/*.sh build.sh
node --check module/webroot/app.js
```

## English

Silent mode / Do Not Disturb scheduler for Magisk, KernelSU and APatch. Create any number of rules with weekday, start and end time, and per-rule DND and ringer actions. Overnight intervals are supported. The WebUI is available in Russian and English and opens in KsuWebUI or another manager with the KernelSU WebUI API. Magisk auto-updates the module through `updateJson`.

## License

MIT
