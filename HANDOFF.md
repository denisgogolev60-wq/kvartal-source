# Передача проекта «Квартал»

Проект восстановлен из APK, без правок карты, графики, разрушений, полёта и оружия. Открывать и экспортировать нужно в Godot 4.5.2, не в более новой версии.

## Структура

- `project.godot` — имя «Квартал: Разрушение», главная сцена `res://main.tscn`, рендер GL Compatibility, физика Jolt, окно 1280×720, альбомная ориентация, 60 FPS.
- `main.tscn` — корневой узел `Main` со скриптом `scripts/main.gd`.
- `scripts/` — 22 скрипта GDScript. Классы: `G`, `Cam`, `City`, `BigCity`, `UMap`, `Ui`, `Weapon`, `Arsenal` и остальные игровые узлы.
- `shaders/` — шейдеры города, карты, эффектов и постобработки.
- `assets/tex`, `assets/sky`, `assets/vfx`, `assets/snd`, `assets/models` — исходники текстур, неба, эффектов, звуков и моделей.
- `assets/city.json` — данные небольшой карты «Квартал».
- `assets/authors.txt` — экран «Авторы».
- `assets/big/city.big` — большая карта. В репозитории файла нет, см. ниже.
- `icon.png`, `icon_192.png`, `icon_bg.png`, `icon_fg.png`, `icon_mono.png` — иконки запуска.
- `export_presets.cfg` — пресет Android, собранный заново: в APK его не было.
- `tools/store_city_big.py` — после экспорта кладёт `city.big` в APK без сжатия ZIP, как в исходной сборке.

В APK скрипты лежали как `.gdc`. Здесь они декомпилированы в `.gd`.

## Большой файл карты

| Файл | Путь в проекте | Размер | SHA256 |
| --- | --- | --- | --- |
| `city.big` | `assets/big/city.big` | 194671349 байт | `983b6e93f0a2c9f43d6af27e9093d177c5dd058bbf0cc7888d05269b6a104d86` |

Файл начинается с сигнатуры `KVBIG`. Игра читает его как `res://assets/big/city.big`, когда выбрана карта `@city`. Без этого файла большая карта не загрузится.

Других отдельных больших файлов данных нет. Текстуры, звуки и модели лежат в `assets/` и входят в проект.

## Как открыть в Godot 4.5

1. Установите Godot 4.5.2 stable.
2. Скопируйте `city.big` в `assets/big/city.big` и сверьте SHA256.
3. В менеджере проектов укажите каталог с `project.godot`.
4. Дождитесь импорта. Первый импорт текстур занимает несколько минут.
5. Запустите главную сцену. На компьютере для кнопок меню нужен тач: в `project.godot` можно временно включить эмуляцию тача мышью, либо передать `--mouse` после `--`.

Проверка без окна:

```bash
godot --headless --path . --quit
```

Ожидаемый результат: сцена и скрипты открываются без `SCRIPT ERROR` и `Parse Error`. На программном OpenGL возможны предупреждения `ETC2 ... converting to RGBA8` — это ограничение видеодрайвера, не ошибка скрипта.

## Как экспортировать APK

Нужны Android SDK, JDK 17 или новее и шаблоны экспорта Godot 4.5.2.

В Editor Settings:

- Java SDK Path — каталог JDK
- Android SDK Path — каталог Android SDK

Пресет `Android` уже записан в `export_presets.cfg`:

- пакет `game.kvartal.sandbox`, имя на устройстве «Квартал»
- versionCode 12, versionName 1.0.0
- minSdk 24 и targetSdk 35 задаёт шаблон Godot 4.5.2; в пресете без Gradle эти поля не переопределяются
- архитектуры `arm64-v8a` и `armeabi-v7a`, как в исходном APK
- рендер берётся из проекта: GL Compatibility
- скрипты экспортируются как сжатый двоичный код (`script_export_mode=2`)
- в APK попадают `*.big`, `*.json`, `*.txt`
- иконки: `icon_192.png`, `icon_fg.png`, `icon_bg.png`, `icon_mono.png`
- immersive mode включён, резервное копирование данных выключено

Исходный APK подписан ключом `CN=Kvartal Game`. Этого ключа в восстановленном проекте нет. Подпишите сборку своим ключом.

Release-экспорт:

```bash
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=/path/to/release.keystore
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=alias
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=password

godot --headless --path . --export-release "Android" kvartal-release.apk
```

Debug-экспорт использует debug-хранилище и `--export-debug`.

## city.big без сжатия в APK

В исходном APK запись `assets/assets/big/city.big` имеет метод ZIP Stored, размер 194671349 байт. Так Android читает файл с произвольного смещения. `assets/assets.sparsepck` тоже Stored, потому что Godot не сжимает `.pck`.

Godot 4.5.2 сам не сжимает `.pck`, `.ctex`, `.png`, `.ogg` и ещё несколько типов. Расширения `.big` в этом списке нет, поэтому обычный экспорт кладёт `city.big` в APK методом Deflate. После экспорта выполните:

```bash
python3 tools/store_city_big.py kvartal-release.apk
zipalign -f -p 4 kvartal-release.apk kvartal-aligned.apk
apksigner sign --ks /path/to/release.keystore --ks-key-alias alias kvartal-aligned.apk
```

Проверка:

```bash
unzip -lv kvartal-aligned.apk | grep city.big
```

В колонке метода должно быть `Stored`, размеры uncompressed и compressed должны совпадать: 194671349.

Не включайте Gradle только ради этого шага: шаблон без Gradle проще и совпадает с исходной сборкой. Перепаковка ZIP сохраняет остальные записи как их записал Godot.

## Известные неточности декомпиляции

GDRE Tools 2.7.4 декомпилировал все 22 скрипта, ошибок конвертации ресурсов нет.

- Формат скриптов сжат: несколько операторов на одной строке, пробел перед `:`, исходные комментарии и переносы не восстановлены. Логика при открытии и запуске совпала с рабочей сборкой; перед правками скрипты лучше переформатировать вручную, не меняя поведение.
- 16 текстур с VRAM-сжатием GDRE пометил как lossy: это обратное декодирование ETC2/BPTC в PNG (`fac_a`, `fac_n`, `gnd_a`, `gnd_n`, `cars`, `grass`, `tree`, `tree_i`, `tree_in`, `tree_n`, `boom`, `burst`, `fire`, `puff`, `safe_boom`, `safe_puff`). Повторный импорт снова сожмёт их в ETC2, байт-в-байт с исходным `.ctex` они могут не совпасть.
- Небо HDR импортируется как VRAM Uncompressed. PNG-иконки и `noise`/`ground_sdf` — без потерь.
- У части скриптов и шейдеров не было `.uid` в выгрузке. Godot создаёт их при первом открытии; их нужно сохранить в git.
- `main.gd` умеет загрузить `res://tests/runner.gd` по аргументу `--test=`. Каталога `tests/` в APK не было.
- Два файла APK пропущены проверкой MD5, потому что запись хеша пустая. Это служебные `assets.sparsepck` и `_cl_`, в исходный проект они не входят.
- Ключ подписи исходного APK не восстанавливается.

Игровые тексты остаются на русском. На выборе большой карты показывается строка «© OpenStreetMap contributors».

## Как продолжать

1. Положите `city.big` на место и откройте проект в Godot 4.5.2.
2. Меняйте только ту часть, которую нужно изменить. Карта, графика, разрушения, полёт и оружие в этой передаче оставлены как в APK.
3. После правок снова экспортируйте APK и прогоните `tools/store_city_big.py`, иначе большая карта на телефоне будет читаться из сжатой ZIP-записи.
4. Не коммитьте `city.big`, `.godot/` и готовые APK.
5. Для проверки на устройстве ставьте release APK с обеими ARM-архитектурами и сверяйте, что игра доходит до меню и открывает «Песочницу» и большую карту.
