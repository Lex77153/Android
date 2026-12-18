# Как устроено eskert.kz

Шпаргалка к защите: из каких частей состоит приложение, как они связаны и где в коде лежит каждый критерий.

## 1. Дерево проекта

```
lib/
├── main.dart                  # запуск: читаем диск, потом runApp()
├── app.dart                   # экран входа или приложение вошедшего аккаунта
├── l10n/                     # ПЕРЕВОДЫ: ARB-файлы и сгенерированный AppLocalizations
│   ├── app_ru.arb, app_kk.arb, app_en.arb  #   тексты (ru — шаблон)
│   ├── app_localizations*.dart #   сгенерировано gen_l10n
│   └── l10n.dart              #   context.l10n, подписи enum-ов, тексты ошибок
├── theme/app_theme.dart       # цвета, шрифты, стили (светлая и тёмная тема)
├── models/                    # ДАННЫЕ: как выглядит объект
│   ├── report.dart            #   обращение, категория, статус, срок; fromJson / toJson
│   ├── citizen_profile.dart   #   профиль гражданина
│   ├── account.dart           #   аккаунт: номер телефона, пароль, имя, тема
│   ├── news_item.dart         #   новость (RSS), разбор даты RFC-822, очистка анонса
│   └── changelog_entry.dart   #   запись журнала изменений
├── services/                  # ВНЕШНИЙ МИР: сеть, диск, камера, GPS
│   ├── api_service.dart       #   HTTP GET + понятные ошибки
│   ├── news_service.dart      #   RSS Tengrinews.kz: GET + разбор XML
│   ├── changelog_service.dart #   assets/changelog.json, AppInfo (версия)
│   ├── whats_new.dart         #   показывать ли «Что нового» после обновления
│   ├── version_utils.dart     #   сравнение версий по числам
│   ├── storage_service.dart   #   SharedPreferences (диск): тема, язык, данные аккаунта, кэш ответов
│   ├── auth_service.dart      #   демо-аккаунты, проверка номера и пароля
│   ├── phone_utils.dart       #   нормализация номера: 8707… -> 77077777777
│   ├── camera_service.dart    #   камера (только съёмка)
│   ├── location_service.dart  #   GPS и адрес по координатам
│   ├── capture_validator.dart #   проверки на фейки (чистые функции)
│   └── status_simulator.dart  #   имитация обработки, kDemoMode
├── providers/                 # СОСТОЯНИЕ: ChangeNotifier
│   ├── auth_provider.dart        # кто вошёл
│   ├── reports_provider.dart     # лента: загрузка, поиск, фильтры
│   ├── my_reports_provider.dart  # свои обращения, статусы, число активных
│   ├── supports_provider.dart    # поддержанные обращения
│   ├── profile_provider.dart     # профиль
│   ├── news_provider.dart        # новости: три состояния, смена языка
│   ├── locale_provider.dart      # язык интерфейса
│   └── theme_provider.dart       # тема
├── screens/                   # ЭКРАНЫ
│   ├── login_screen.dart          # вход
│   ├── main_screen.dart           # нижнее меню, 4 вкладки, «Что нового» после обновления и кнопка «Сообщить»
│   ├── home_screen.dart           # лента: поиск, категории, карусель, список
│   ├── news_screen.dart           # «Новости»: новости Казахстана и «Что нового»
│   ├── changelog_screen.dart      # «Что нового» отдельным экраном (из профиля)
│   ├── report_details_screen.dart # обращение, Hero, «Поддержать»
│   ├── new_report_screen.dart     # новое обращение: камера, место, проверки
│   ├── my_reports_screen.dart     # «Мои»
│   ├── profile_screen.dart        # профиль
│   └── edit_profile_screen.dart   # редактирование профиля
└── widgets/                   # ДЕТАЛИ ЭКРАНОВ, которые повторяются
    ├── report_card.dart, featured_card.dart, category_tile.dart
    ├── report_photo.dart (Hero), status_badge.dart, status_timeline.dart, deadline_bar.dart
    ├── app_map.dart (мини-карта в обращении), news_card.dart, changelog_view.dart, whats_new_sheet.dart
    ├── phone_formatter.dart (маска), section_header.dart, language_sheet.dart (выбор языка)
    └── formatters.dart, layout.dart, empty_view.dart, error_view.dart, offline_banner.dart (плашка «нет интернета»)
```

Правило одной фразой: **модели** описывают данные, **сервисы** достают и сохраняют их (и общаются с камерой и GPS), **провайдеры** хранят состояние и сообщают экранам об изменениях, **экраны** собираются из **виджетов**.

## 2. Слои и кто к кому обращается

```mermaid
flowchart TD
    S["Экраны (screens/)<br/>watch в build, read в нажатиях"]
    S --> AP["AuthProvider<br/>кто вошёл"]
    S --> RP["ReportsProvider<br/>лента, поиск, фильтры"]
    S --> UP["MyReportsProvider, SupportsProvider,<br/>ProfileProvider, ThemeProvider,<br/>LocaleProvider — свои у аккаунта"]
    S --> NP["NewsProvider<br/>новости, смена языка"]
    S --> CS["CameraService, LocationService<br/>+ CaptureValidator"]
    AP --> AS["AuthService<br/>демо-аккаунты"]
    AP --> ST["StorageService<br/>SharedPreferences"]
    RP --> API["ApiService<br/>HTTP GET"]
    NP --> NS["NewsService<br/>HTTP GET + XML"]
    RP -. "видит свои обращения" .-> UP
    UP --> ST
    UP --> SIM["status_simulator<br/>статус по возрасту"]
    API --> GH[("GitHub<br/>api/reports.json")]
    NS --> TN[("Tengrinews.kz<br/>RSS на языке интерфейса")]
    CS --> HW[("Камера и GPS телефона")]
    ST --> D[("Диск устройства")]
```

Экран **никогда** не ходит в сеть, на диск, к камере или GPS сам: он только просит провайдер или сервис. Камера и GPS спрятаны за интерфейсами, поэтому в тестах вместо них подставляются фейки.

## 3. Что происходит при запуске

```mermaid
sequenceDiagram
    participant M as main()
    participant St as StorageService
    participant A as EskertApp (app.dart)
    participant P as Провайдеры аккаунта
    participant U as Экран

    M->>St: create() — читаем диск ДО runApp
    St-->>M: готово (аккаунт, тема, данные)
    M->>A: runApp(MultiProvider: Storage, Api, News, Changelog, AppInfo, Camera, Location, Auth)
    A->>A: watch AuthProvider: кто-то вошёл?
    alt никто не вошёл
        A->>U: LoginScreen
        U->>A: номер телефона и пароль верны (login)
    end
    A->>P: MultiProvider(key: ValueKey(account.id))
    P->>St: тема, язык, профиль, поддержанные, свои обращения
    P->>P: ReportsProvider.load() — запрос ленты
    A->>U: MainScreen: Лента · Новости · Сообщить · Мои · Профиль
```

Тема и язык читаются с диска **до первого кадра**, поэтому тёмная тема не «мигает» светлой, а интерфейс сразу на нужном языке.

## 4. Лента: три состояния

```mermaid
stateDiagram-v2
    [*] --> loading
    loading --> success: код 200, JSON разобран
    loading --> error: нет сети, таймаут, код не 200, плохой JSON
    error --> loading: «Повторить»
    success --> success: Pull-to-Refresh (список остаётся на экране)
```

`ApiService` превращает любую ошибку в `ApiException` с кодом (`ApiError.noInternet`, `timeout`, `badFormat`, `server` + код ответа), `ReportsProvider` ставит статус `error`, экран переводит код в текст через l10n и показывает `ErrorView` с кнопкой «Повторить». Приложение не падает. Если лента уже загружена, а обновление не удалось, список остаётся на экране: Pull-to-Refresh не стирает данные.

### Кэш: работа без интернета

После каждой удачной загрузки `ReportsProvider` и `NewsProvider` сохраняют **сырой ответ** сервера (JSON ленты; RSS по каждому языку отдельно) вместе со временем в SharedPreferences через `StorageService.saveCache` (ключи `cache_reports`, `cache_news_<язык>`). Хранить именно сырой текст удобно: при чтении кэша работает тот же разбор (`ApiService.parse`, `NewsService.parse`), что и для ответа сервера, а для ленты время разбора берётся равным времени сохранения, чтобы «возраст» обращений не сдвигался.

```mermaid
stateDiagram-v2
    [*] --> loading
    loading --> success: ответ получен (кэш обновлён)
    loading --> cached: сети нет, кэш есть
    loading --> error: сети нет, кэша нет
    cached --> success: «Повторить» / Pull-to-Refresh удался
    error --> loading: «Повторить»
```

Состояние `cached` — это тот же `LoadStatus.success`, но с `offlineSince` (время сохранённых данных); по нему экран показывает `OfflineBanner` («Нет интернета · показаны данные от 18.12 21:40» и кнопка «Повторить»). Если список уже был на экране, а обновление не удалось, он остаётся, и плашка показывается тоже. Повреждённый кэш считается отсутствием кэша. Кэш общий для всех аккаунтов (это публичные данные), поэтому ключи без id пользователя.

## 5. Новое обращение и защита от фейков

```mermaid
flowchart TD
    A["Нажали «Сообщить»"] --> B["Камера: ImageSource.camera<br/>(галереи нет)"]
    B -->|"отменили"| A
    B --> C["Копия снимка в папку приложения,<br/>запоминаем время съёмки"]
    C --> D["GPS сразу после снимка:<br/>точность high, таймаут 15 с"]
    D --> E{"Проверки CaptureValidator"}
    E -->|"GPS выключен / нет разрешения"| F1["Отказ + «Открыть настройки»"]
    E -->|"isMocked == true"| F2["Отказ: подменённая геолокация"]
    E -->|"точность хуже 100 м"| F3["Отказ: выйдите на открытое место"]
    E -->|"всё хорошо"| G["Категория + описание 10–500 символов"]
    G --> H["Нажали «Отправить»:<br/>проверки ещё раз"]
    H -->|"снимок старше 5 минут"| F4["Отказ: сфотографируйте заново"]
    H -->|"имя в профиле пустое"| F5["Предложить заполнить профиль"]
    H -->|"всё хорошо"| I["MyReportsProvider.add() → диск"]
    I --> J["Диалог «Обращение №… принято, срок до …»<br/>и переход на вкладку «Мои»"]
```

Проверки лежат в `CaptureValidator` и написаны как чистые функции (на вход данные, на выход результат с кодом `CaptureProblem`, текст подбирает экран), поэтому каждый отказ покрыт тестом без настоящих камеры и GPS.

## 6. Как меняются статусы своих обращений

Сервера нет, поэтому обработку обращения **имитирует** `status_simulator.dart`. Статус считается по возрасту обращения:

| Возраст | Статус |
|---|---|
| меньше 1 дня | Принято |
| от 1 до 5 дней | В работе |
| от 5 дней | Исправлено (`fixedAt` = дата создания + 5 дней) |

Если обращение не исправлено и прошло больше 7 дней, оно считается просроченным (`isOverdue`). В демо-режиме (`kDemoMode = true`) «день» длится **1 минуту**: через минуту — «В работе», через 5 минут — «Исправлено». `MyReportsProvider` пересчитывает статусы при загрузке и по таймеру каждые 30 секунд, после чего сразу сохраняет их на диск и уведомляет экраны, в том числе значок на вкладке «Мои».

Данные ленты города («сервер») не хранят дату: в JSON лежит возраст в часах (`created_hours_ago`), а `Report.fromJson` превращает его в дату от текущего момента. Так демо-обращения не «протухают» через неделю.

## 7. Аккаунты: почему данные не смешиваются

| Что | Мейрам Даниял | Алмасбек Балтабай |
|---|---|---|
| Вход (телефон / пароль) | `+7 (707) 777-77-77` / `123` | `+7 (701) 234-56-78` / `456` |
| Имя в приветствии (`firstName`) | Даниял | Алмасбек |
| Внутренний ключ (`id`) | `daniel` | `almazbek` |
| Свои обращения на диске | `my_reports_daniel` | `my_reports_almazbek` |
| Поддержанные на диске | `supported_daniel` | `supported_almazbek` |
| Тема на диске | `dark_mode_daniel` | `dark_mode_almazbek` |
| Профиль на диске | `profile_daniel` | `profile_almazbek` |
| Язык на диске | `locale_daniel` | `locale_almazbek` |

В `app.dart` провайдеры аккаунта создаются внутри `MultiProvider` с `key: ValueKey(account.id)`. Вошёл другой аккаунт → ключ другой → Flutter создаёт провайдеры заново, и они читают с диска ключи уже этого аккаунта. Общих ключей два: `current_user` (кто сейчас вошёл) и `locale_guest` (язык экрана входа, когда никто не вошёл).

## 8. Локализация: қазақша · русский · English

```mermaid
flowchart LR
    ARB["lib/l10n/*.arb<br/>app_ru (шаблон), app_kk, app_en"] -->|"flutter gen-l10n"| GEN["AppLocalizations<br/>(сгенерированный класс)"]
    GEN --> EXT["context.l10n<br/>(l10n/l10n.dart)"]
    EXT --> UI["Экраны и виджеты:<br/>только ключи, без русских строк"]
    SH["Нижний лист выбора языка<br/>(профиль, экран входа)"] -->|"setLocale()"| LP["LocaleProvider"]
    LP -->|"locale_‹id› / locale_guest"| ST[("SharedPreferences")]
    LP -->|"watch в _AccountApp / _GuestApp"| MA["MaterialApp(locale: …)"]
    MA -->|"пересборка"| UI
    SV["ApiService, CaptureValidator"] -.->|"коды ApiError, CaptureProblem"| EXT
```

- **ARB-файлы** — единственное место с текстами. Ключи одинаковые во всех трёх (это проверяет тест `test/l10n/arb_test.dart`), у сообщений с параметрами совпадают и сами `{параметры}`.
- **Плюралы ICU.** «осталось N дней»: у русского формы one / few / many / other (1 день, 2 дня, 5 дней), у казахского и английского one / other. Склонение делает `gen_l10n`, в коде `l.daysLeftLower(count)`.
- **Сервисы не знают про язык.** `ApiException` несёт `ApiError`, `CaptureCheck` — `CaptureProblem`; расширения `ApiExceptionL10n` и `CaptureProblemL10n` в `lib/l10n/l10n.dart` превращают код в текст. Подписи категорий и статусов — тоже расширения (`ReportCategoryL10n`, `DisplayStatusL10n`), а в самих enum только иконки.
- **Даты** форматирует `intl` (`DateFormat.yMd(locale)`), локаль берётся из `context.l10n.localeName`.
- **Что не переводится:** тексты и адреса обращений, имена и города — это данные пользователей, как в настоящих сервисах.
- **Казахский перевод** — литературный, кириллицей; его желательно вычитать носителю языка.

## 9. Где в коде каждый критерий

| № | Критерий | Где смотреть |
|---|---|---|
| 1 | Папки models / providers / screens / widgets / services / theme | `lib/` (дерево выше) |
| 2 | 3+ экранов через `Navigator.push` | [report_card.dart:19](../lib/widgets/report_card.dart), [main_screen.dart:63](../lib/screens/main_screen.dart), [profile_screen.dart:127](../lib/screens/profile_screen.dart) (редактирование), [profile_screen.dart:173](../lib/screens/profile_screen.dart) («О приложении» → `ChangelogScreen`) |
| 3 | Hero-анимация (фото обращения) | [report_photo.dart:38](../lib/widgets/report_photo.dart) |
| 4 | Карусель на `PageView` | [home_screen.dart:264](../lib/screens/home_screen.dart) |
| 5 | Pull-to-Refresh (`RefreshIndicator`) | [home_screen.dart:50](../lib/screens/home_screen.dart), [news_screen.dart:134](../lib/screens/news_screen.dart) (лента новостей) |
| 6 | Provider + `ChangeNotifier` | [main.dart:25](../lib/main.dart), [app.dart:52](../lib/app.dart), [reports_provider.dart:13](../lib/providers/reports_provider.dart), [news_provider.dart:9](../lib/providers/news_provider.dart) и остальные в `providers/` |
| 6 | `watch` в build, `read` в нажатии | [home_screen.dart:26](../lib/screens/home_screen.dart) (watch) и [home_screen.dart:52](../lib/screens/home_screen.dart), [home_screen.dart:91](../lib/screens/home_screen.dart) (read); для новостей — [news_screen.dart:130](../lib/screens/news_screen.dart) (watch), [news_screen.dart:136](../lib/screens/news_screen.dart), [news_screen.dart:151](../lib/screens/news_screen.dart) (read) |
| 7 | Значок (`Badge`) на вкладке «Мои» | [main_screen.dart:190](../lib/screens/main_screen.dart), число берётся в [main_screen.dart:73](../lib/screens/main_screen.dart), считает [my_reports_provider.dart:41](../lib/providers/my_reports_provider.dart) |
| 8 | HTTP GET с таймаутом 10 с | [api_service.dart:44](../lib/services/api_service.dart), [news_service.dart:34](../lib/services/news_service.dart) (новости) |
| 8 | `(json['lat'] as num).toDouble()` | [report.dart:163](../lib/models/report.dart) |
| 9 | Три состояния | [reports_provider.dart:10](../lib/providers/reports_provider.dart) (`LoadStatus`), [home_screen.dart:77–95](../lib/screens/home_screen.dart) (загрузка, ошибка, список); для новостей — [news_provider.dart:12](../lib/providers/news_provider.dart), [news_screen.dart:140–155](../lib/screens/news_screen.dart) |
| 9 | Понятные ошибки сети | [api_service.dart:46–76](../lib/services/api_service.dart) (код ≠ 200, `SocketException`, `ClientException`, `TimeoutException`, `FormatException`, `TypeError`) |
| 10 | Тема читается до `runApp()` | [main.dart:18](../lib/main.dart) (`StorageService.create()`), [theme_provider.dart:12](../lib/providers/theme_provider.dart) |
| 11 | `jsonEncode` на диск | [storage_service.dart:73](../lib/services/storage_service.dart) (обращения), [storage_service.dart:91](../lib/services/storage_service.dart) (поддержанные), [storage_service.dart:124](../lib/services/storage_service.dart) (профиль) |
| 11 | Ключи у каждого аккаунта свои | [storage_service.dart:32](../lib/services/storage_service.dart), [app.dart:53](../lib/app.dart) |
| 12 | Поиск с debounce 400 мс | [reports_provider.dart:87](../lib/providers/reports_provider.dart) |
| 13 | Иконка и экран загрузки | `assets/icon/`, настройки в конце [pubspec.yaml](../pubspec.yaml), рисует [tool/generate_icon.dart](../tool/generate_icon.dart) |
| 13а | Три языка: ARB + `gen_l10n` | [l10n.yaml](../l10n.yaml), [lib/l10n/app_ru.arb](../lib/l10n/app_ru.arb) (шаблон), `app_kk.arb`, `app_en.arb`; плюралы — [app_ru.arb:24](../lib/l10n/app_ru.arb) |
| 13б | Смена языка без перезапуска | [locale_provider.dart:52](../lib/providers/locale_provider.dart) (`setLocale`), [app.dart:103](../lib/app.dart) и [app.dart:127](../lib/app.dart) (`locale:` и делегаты), [language_sheet.dart:10](../lib/widgets/language_sheet.dart) (выбор), [storage_service.dart:97](../lib/services/storage_service.dart) (язык на диске) |
| 13в | Сервисы без готовых текстов | коды `ApiError` ([api_service.dart:11](../lib/services/api_service.dart)) и `CaptureProblem`; перевод кодов — [l10n.dart:41](../lib/l10n/l10n.dart), [l10n.dart:51](../lib/l10n/l10n.dart) |
| 14 | Тесты | папка `test/` (251 тест), запуск `flutter analyze` и `flutter test` |
| 15 | README и документация | [README.md](../README.md), этот файл |
| — | Только камера (защита от фейков) | [camera_service.dart:28](../lib/services/camera_service.dart) |
| — | Проверки: подмена, точность, возраст снимка | [capture_validator.dart:44](../lib/services/capture_validator.dart) (`isMocked`), [capture_validator.dart:47](../lib/services/capture_validator.dart) (точность), [capture_validator.dart:55](../lib/services/capture_validator.dart) (возраст снимка) |
| — | Имитация статусов, `kDemoMode` | [status_simulator.dart:6](../lib/services/status_simulator.dart) |

## 10. Вопросы, которые могут задать

**Чем `context.watch` отличается от `context.read`?**
`watch` подписывает виджет на изменения: когда провайдер вызовет `notifyListeners()`, виджет перестроится. Поэтому он в `build`. `read` просто берёт провайдер один раз, без подписки — для нажатий, где нужно только вызвать метод.

**Почему только камера, без галереи?**
Из галереи можно выбрать старый или чужой снимок, например скачанный из интернета. Камера делает снимок прямо сейчас, и приложение запоминает время съёмки. В коде стоит `ImageSource.camera`, а выбора из галереи нет нигде.

**Как проверяется местоположение?**
Сразу после снимка `geolocator` берёт координаты с высокой точностью (таймаут 15 с), а `geocoding` превращает их в адрес. Дальше `CaptureValidator` проверяет: GPS включён и есть разрешение, геолокация не подменена, точность не хуже 100 м. Адрес вручную ввести нельзя. Если GPS выключен, показывается кнопка «Открыть настройки».

**Что такое `isMocked`?**
Это признак у позиции от `geolocator`: на Android он равен `true`, если координаты пришли не от настоящего GPS, а от приложения для подмены местоположения («фиктивное местоположение» в настройках разработчика). В этом случае обращение отправить нельзя: «Обнаружена подменённая геолокация».

**Можно ли обмануть защиту?**
Фото экрана, снятое камерой, приложение отличить от настоящего не может, это честное ограничение. Полную проверку делал бы сервер. Но случайно или лениво отправить старое фото из галереи, подменить GPS или отправить нечёткое местоположение не получится.

**Зачем в JSON `created_hours_ago`, а не дата?**
Демо-данные лежат на GitHub и не меняются. Если бы там была дата, через неделю все обращения стали бы «просроченными». Возраст в часах `Report.fromJson` превращает в дату от текущего момента (`now − часы`), поэтому лента всегда выглядит свежей. Свои обращения на телефоне хранятся с обычной датой `created_at`, `fromJson` понимает оба варианта.

**Почему на ленте `watch`, а в кнопке «Повторить» — `read`?**
В `build` экран должен перерисовываться при смене состояния ленты — это `watch`. Кнопка «Повторить» (и Pull-to-Refresh) только запускает загрузку заново, подписка не нужна — это `read`.

**Зачем `(json['lat'] as num).toDouble()`?**
В JSON координата может прийти как `43` (int) или `43.25` (double). Прямое `as double` упадёт на целом числе. `num` — общий тип для int и double, а `.toDouble()` всегда даёт double.

**Почему тема не мигает при запуске?**
В `main()` мы ждём `StorageService.create()` до `runApp()`. `ThemeProvider` читает значение синхронно из уже готового хранилища, и первый кадр сразу рисуется в нужной теме.

**Что будет без интернета?**
`ApiService` ловит `SocketException` и выдаёт код `ApiError.noInternet` (на экране — «Нет подключения к интернету», на казахском и английском свой текст). Провайдер ставит статус `error`, экран показывает кнопку «Повторить». Падения нет. Свои обращения лежат на телефоне, поэтому они остаются. Если лента уже была загружена, при неудачном обновлении она остаётся на экране.

**Как значок на вкладке «Мои» обновляется сразу?**
`MainScreen` в `build` делает `context.watch<MyReportsProvider>().activeCount`. Когда `add()` добавляет обращение (или таймер меняет статус на «Исправлено»), провайдер вызывает `notifyListeners()`, `MainScreen` перестраивается и `Badge` показывает новое число без перезапуска.

**Почему пароли прямо в коде?**
Это демо-версия. В настоящем приложении номер и пароль проверял бы сервер (с кодом из SMS), а пароль не хранился бы открытым текстом.

**Как работает Kill App & Restart?**
Каждое изменение темы, языка, своих обращений, поддержанных и профиля сразу записывается в SharedPreferences (`jsonEncode`). При следующем запуске провайдеры читают эти значения в конструкторе. Статусы своих обращений при этом пересчитываются по времени.

**Как устроена смена языка?**
Тексты лежат в трёх ARB-файлах (`lib/l10n/app_ru.arb` — шаблон, `app_kk.arb`, `app_en.arb`), из них `flutter gen-l10n` создаёт класс `AppLocalizations`; в коде тексты берутся как `context.l10n.ключ`. Выбранный язык хранит `LocaleProvider` (свой у каждого аккаунта: `locale_daniel`, `locale_almazbek`; на экране входа — общий `locale_guest`). В профиле «Настройки → Язык» открывает нижний лист с тремя вариантами (названия всегда на своём языке: «Қазақша», «Русский», «English»); выбор вызывает `setLocale()`: язык записывается в SharedPreferences и `notifyListeners()`. `MaterialApp` в `app.dart` делает `watch` на `LocaleProvider` и получает новый `locale`, поэтому весь интерфейс перестраивается сразу, без перезапуска. При запуске язык читается с диска до `runApp()`, как тема. Склонение дней («1 день, 2 дня, 5 дней») делают плюралы ICU прямо в ARB, даты — `intl`. Сервисы возвращают коды ошибок, а не готовые тексты, чтобы язык выбирал только интерфейс.

**Что такое `IndexedStack` в нижнем меню?**
Он держит все вкладки живыми и показывает одну. Поэтому при переключении не сбрасываются прокрутка и введённый текст.

**Почему у статуса есть иконка и светлый бейдж, а не просто цветная карточка?**
Цвет нельзя делать единственным признаком: люди с нарушением цветовосприятия путают красный, оранжевый и зелёный, а цветной фон карточки ещё и «сливается» с самим статусом. Поэтому статус всегда показан бейджем на белой части карточки: светлый фон цвета статуса, тёмный текст того же оттенка (контраст не меньше 4.5:1) и иконка, своя у каждого статуса (письмо, каска, галочка, восклицательный знак). Статус понятен по слову и по иконке даже в чёрно-белом режиме. Все цвета и иконки лежат в одном месте, в перечислении `DisplayStatus` (`lib/models/report.dart`), виджеты своих цветов не заводят. «Просрочено» — не статус сервера, а вычисляется: не исправлено и прошло больше 7 дней.

**Зачем нормализовать номер телефона?**
Один и тот же номер люди пишут по-разному: `+77077777777`, `87077777777`, `7077777777`, `+7 (707) 777-77-77`. Сравнивать такие строки напрямую нельзя. `normalizePhone` (`lib/services/phone_utils.dart`) убирает пробелы, скобки и дефисы, заменяет ведущую 8 на 7 и всегда возвращает 11 цифр вида `77077777777`; если это не мобильный номер Казахстана (`+7 7XX`), возвращает `null` и экран входа показывает подсказку о формате. Аккаунты хранят номер уже в нормализованном виде, поэтому проверка входа сводится к сравнению двух одинаковых строк. Маска в поле (`PhoneInputFormatter`) делает ввод удобнее, но проверка не зависит от неё: нормализуется и вставленный из буфера номер.

**Откуда берутся новости и почему их не нужно переводить?**
Из открытых RSS-лент Tengrinews.kz на языке интерфейса: `tengrinews.kz/news.rss` (русский), `kaz.tengrinews.kz/news.rss` (қазақша), `en.tengrinews.kz/news.rss` (English). `NewsService` (`lib/services/news_service.dart`) делает GET с таймаутом 10 с, как `ApiService`, разбирает XML пакетом `xml` и превращает ошибки в те же коды `ApiError`. Из каждой `<item>` берутся заголовок, ссылка, анонс (из `description`, без HTML-тегов и сущностей, до ~200 символов), дата `pubDate` (формат RFC-822 с часовым поясом, например `+0500`, разбирается вручную в `NewsItem.parseRfc822`) и картинка из `media:content` или `enclosure`. `NewsProvider` показывает три состояния (загрузка → список → ошибка с «Повторить»), Pull-to-Refresh не стирает уже загруженный список, а при смене языка `NewsScreen` вызывает `load()` с новым языком и грузит ленту другого языка. Полный текст статей мы не копируем (авторские права): только заголовок, анонс и ссылка, нажатие открывает статью во внешнем браузере через `url_launcher`.

**Как «Что нового» показывается только один раз?**
Журнал версий лежит в `assets/changelog.json`, а текущая версия приложения берётся из `package_info_plus` (она равна `version` в `pubspec.yaml`). После входа `MainScreen` в `initState` вызывает `WhatsNew.pending()` (`lib/services/whats_new.dart`): он читает общий ключ `last_seen_version` и сравнивает версии по числам (`compareVersions`: `0.10.0` новее `0.9.0`, а не по тексту). Если ключа нет, это первая установка: версия просто сохраняется, лист не показывается. Если сохранённая версия меньше текущей, версия **сразу** записывается как «увиденная», а лист «Что нового в версии X» открывается с пунктами на языке интерфейса. Так как запись происходит до показа, лист не появится второй раз ни при перезапуске, ни при входе другого аккаунта (ключ общий для всех). Тот же журнал открывается вручную: вкладка «Новости» → «Что нового в приложении» или «О приложении» в профиле.

**Почему вкладку «Карта» убрали, а карта в обращении осталась?**
Отдельная карта города нужна была мало, а место конкретной проблемы на экране обращения по-прежнему полезно: там остаётся мини-карта OpenStreetMap (`AppMap` только для неё), поэтому пакеты `flutter_map` и `latlong2` остались.

## 11. Доступность, крупный шрифт и ограничения демо

**Крупный шрифт и альбомная ориентация.** Вёрстка не зависит от фиксированной высоты под текст: ряд категорий — горизонтальная прокрутка с плитками по высоте текста, у карусели «Недавно исправлено» высота растёт с масштабом шрифта, вкладки «Активные / Исправленные» и сегменты «Новости / Что нового» переносят подпись и растут, а нижнее меню ограничивает масштаб текста до 1.3 и уменьшает подпись через `FittedBox`. Тесты `test/widgets/large_font_test.dart` прогоняют главные экраны при `TextScaler` 1.6 на 360×780 и в альбомной 780×360; любой overflow превращается в ошибку теста.

**Экранный диктор.** `Semantics`/`tooltip` добавлены там, где смысл несёт иконка или цвет: кнопка «Сообщить», показ пароля, фото обращения, миниатюра новости, бейдж статуса («Статус: Принято»), значок на «Мои» («Мои, Активных обращений: N»), плитки категорий («выбрана / не выбрана»). Строки лежат в ARB, а не в коде (`test/widgets/semantics_test.dart`).

**Ограничения демо.**
- Обращения не отправляются на сервер: настоящего API нет, свои обращения хранятся на телефоне, лента города читается из статического JSON.
- Статусы своих обращений — имитация по времени (`status_simulator.dart`).
- Проверка возраста снимка использует часы телефона, поэтому их перевод обманет проверку; фото экрана камерой отличить нельзя. Настоящая проверка возможна только на сервере.
- Сборка release подписана отладочным ключом (`signingConfig` = debug): для магазина нужен свой keystore.
- Кэш только для чтения: без сети данные не обновить.
