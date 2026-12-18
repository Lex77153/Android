# Как устроено «Сообщи»

Шпаргалка к защите: из каких частей состоит приложение, как они связаны и где в коде лежит каждый критерий.

## 1. Дерево проекта

```
lib/
├── main.dart                  # запуск: читаем диск, потом runApp()
├── app.dart                   # экран входа или приложение вошедшего аккаунта
├── theme/app_theme.dart       # цвета, шрифты, стили (светлая и тёмная тема)
├── models/                    # ДАННЫЕ: как выглядит объект
│   ├── report.dart            #   обращение, категория, статус, срок; fromJson / toJson
│   ├── citizen_profile.dart   #   профиль гражданина
│   └── account.dart           #   аккаунт: номер телефона, пароль, тема
├── services/                  # ВНЕШНИЙ МИР: сеть, диск, камера, GPS
│   ├── api_service.dart       #   HTTP GET + понятные ошибки
│   ├── storage_service.dart   #   SharedPreferences (диск)
│   ├── auth_service.dart      #   демо-аккаунты, проверка номера и пароля
│   ├── phone_utils.dart       #   нормализация номера: 8701… -> 77011234567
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
│   └── theme_provider.dart       # тема
├── screens/                   # ЭКРАНЫ
│   ├── login_screen.dart          # вход
│   ├── main_screen.dart           # нижнее меню, 4 вкладки и кнопка «Сообщить»
│   ├── home_screen.dart           # лента: поиск, категории, карусель, список
│   ├── map_screen.dart            # карта
│   ├── report_details_screen.dart # обращение, Hero, «Поддержать»
│   ├── new_report_screen.dart     # новое обращение: камера, место, проверки
│   ├── my_reports_screen.dart     # «Мои»
│   ├── profile_screen.dart        # профиль
│   └── edit_profile_screen.dart   # редактирование профиля
└── widgets/                   # ДЕТАЛИ ЭКРАНОВ, которые повторяются
    ├── report_card.dart, featured_card.dart, category_tile.dart
    ├── report_photo.dart (Hero), status_badge.dart, status_timeline.dart, deadline_bar.dart
    ├── app_map.dart, phone_formatter.dart (маска), section_header.dart
    └── formatters.dart, layout.dart, empty_view.dart, error_view.dart
```

Правило одной фразой: **модели** описывают данные, **сервисы** достают и сохраняют их (и общаются с камерой и GPS), **провайдеры** хранят состояние и сообщают экранам об изменениях, **экраны** собираются из **виджетов**.

## 2. Слои и кто к кому обращается

```mermaid
flowchart TD
    S["Экраны (screens/)<br/>watch в build, read в нажатиях"]
    S --> AP["AuthProvider<br/>кто вошёл"]
    S --> RP["ReportsProvider<br/>лента, поиск, фильтры"]
    S --> UP["MyReportsProvider, SupportsProvider,<br/>ProfileProvider, ThemeProvider —<br/>свои у аккаунта"]
    S --> CS["CameraService, LocationService<br/>+ CaptureValidator"]
    AP --> AS["AuthService<br/>демо-аккаунты"]
    AP --> ST["StorageService<br/>SharedPreferences"]
    RP --> API["ApiService<br/>HTTP GET"]
    RP -. "видит свои обращения" .-> UP
    UP --> ST
    UP --> SIM["status_simulator<br/>статус по возрасту"]
    API --> GH[("GitHub<br/>api/reports.json")]
    CS --> HW[("Камера и GPS телефона")]
    ST --> D[("Диск устройства")]
```

Экран **никогда** не ходит в сеть, на диск, к камере или GPS сам: он только просит провайдер или сервис. Камера и GPS спрятаны за интерфейсами, поэтому в тестах вместо них подставляются фейки.

## 3. Что происходит при запуске

```mermaid
sequenceDiagram
    participant M as main()
    participant St as StorageService
    participant A as SoobshiApp (app.dart)
    participant P as Провайдеры аккаунта
    participant U as Экран

    M->>St: create() — читаем диск ДО runApp
    St-->>M: готово (аккаунт, тема, данные)
    M->>A: runApp(MultiProvider: Storage, Api, Camera, Location, Auth)
    A->>A: watch AuthProvider: кто-то вошёл?
    alt никто не вошёл
        A->>U: LoginScreen
        U->>A: номер телефона и пароль верны (login)
    end
    A->>P: MultiProvider(key: ValueKey(account.id))
    P->>St: тема, профиль, поддержанные, свои обращения
    P->>P: ReportsProvider.load() — запрос ленты
    A->>U: MainScreen: Лента · Карта · Сообщить · Мои · Профиль
```

Тема читается с диска **до первого кадра**, поэтому тёмная тема не «мигает» светлой при запуске.

## 4. Лента: три состояния

```mermaid
stateDiagram-v2
    [*] --> loading
    loading --> success: код 200, JSON разобран
    loading --> error: нет сети, таймаут, код не 200, плохой JSON
    error --> loading: «Повторить»
    success --> success: Pull-to-Refresh (список остаётся на экране)
```

`ApiService` превращает любую ошибку в понятный текст (`ApiException`), `ReportsProvider` ставит статус `error`, экран показывает `ErrorView` с кнопкой «Повторить». Приложение не падает. Если лента уже загружена, а обновление не удалось, список остаётся на экране: Pull-to-Refresh не стирает данные.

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

Проверки лежат в `CaptureValidator` и написаны как чистые функции (на вход данные, на выход результат), поэтому каждый отказ покрыт тестом без настоящих камеры и GPS.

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

| Что | Даниэл | Алмазбек |
|---|---|---|
| Вход (телефон / пароль) | `+7 (701) 123-45-67` / `123` | `+7 (702) 765-43-21` / `456` |
| Внутренний ключ (`id`) | `daniel` | `almazbek` |
| Свои обращения на диске | `my_reports_daniel` | `my_reports_almazbek` |
| Поддержанные на диске | `supported_daniel` | `supported_almazbek` |
| Тема на диске | `dark_mode_daniel` | `dark_mode_almazbek` |
| Профиль на диске | `profile_daniel` | `profile_almazbek` |

В `app.dart` провайдеры аккаунта создаются внутри `MultiProvider` с `key: ValueKey(account.id)`. Вошёл другой аккаунт → ключ другой → Flutter создаёт провайдеры заново, и они читают с диска ключи уже этого аккаунта. Общий ключ только один: `current_user` (кто сейчас вошёл).

## 8. Где в коде каждый критерий

| № | Критерий | Где смотреть |
|---|---|---|
| 1 | Папки models / providers / screens / widgets / services / theme | `lib/` (дерево выше) |
| 2 | 3+ экранов через `Navigator.push` | [report_card.dart:18](../lib/widgets/report_card.dart), [main_screen.dart:41](../lib/screens/main_screen.dart), [profile_screen.dart:120](../lib/screens/profile_screen.dart) |
| 3 | Hero-анимация (фото обращения) | [report_photo.dart:38](../lib/widgets/report_photo.dart) |
| 4 | Карусель на `PageView` | [home_screen.dart:240](../lib/screens/home_screen.dart) |
| 5 | Pull-to-Refresh (`RefreshIndicator`) | [home_screen.dart:28](../lib/screens/home_screen.dart) |
| 6 | Provider + `ChangeNotifier` | [main.dart:20](../lib/main.dart), [app.dart:38](../lib/app.dart), [reports_provider.dart:13](../lib/providers/reports_provider.dart) и остальные в `providers/` |
| 6 | `watch` в build, `read` в нажатии | [home_screen.dart:24](../lib/screens/home_screen.dart) (watch) и [home_screen.dart:30](../lib/screens/home_screen.dart), [home_screen.dart:65](../lib/screens/home_screen.dart) (read) |
| 7 | Значок (`Badge`) на вкладке «Мои» | [main_screen.dart:168](../lib/screens/main_screen.dart), число берётся в [main_screen.dart:51](../lib/screens/main_screen.dart), считает [my_reports_provider.dart:41](../lib/providers/my_reports_provider.dart) |
| 8 | HTTP GET с таймаутом 10 с | [api_service.dart:38](../lib/services/api_service.dart) |
| 8 | `(json['lat'] as num).toDouble()` | [report.dart:169](../lib/models/report.dart) |
| 9 | Три состояния | [reports_provider.dart:10](../lib/providers/reports_provider.dart) (`LoadStatus`), [home_screen.dart:51–69](../lib/screens/home_screen.dart) (загрузка, ошибка, список) |
| 9 | Понятные ошибки сети | [api_service.dart:40–68](../lib/services/api_service.dart) (код ≠ 200, `SocketException`, `ClientException`, `TimeoutException`, `FormatException`, `TypeError`) |
| 10 | Тема читается до `runApp()` | [main.dart:15](../lib/main.dart) (`StorageService.create()`), [theme_provider.dart:11–12](../lib/providers/theme_provider.dart) |
| 11 | `jsonEncode` на диск | [storage_service.dart:70](../lib/services/storage_service.dart) (обращения), [storage_service.dart:88](../lib/services/storage_service.dart) (поддержанные), [storage_service.dart:107](../lib/services/storage_service.dart) (профиль) |
| 11 | Ключи у каждого аккаунта свои | [storage_service.dart:29](../lib/services/storage_service.dart), [app.dart:39](../lib/app.dart) |
| 12 | Поиск с debounce 400 мс | [reports_provider.dart:80](../lib/providers/reports_provider.dart) |
| 13 | Иконка и экран загрузки | `assets/icon/`, настройки в конце [pubspec.yaml](../pubspec.yaml), рисует [tool/generate_icon.dart](../tool/generate_icon.dart) |
| 14 | Тесты | папка `test/`, запуск `flutter analyze` и `flutter test` |
| 15 | README и документация | [README.md](../README.md), этот файл |
| — | Только камера (защита от фейков) | [camera_service.dart:28](../lib/services/camera_service.dart) |
| — | Проверки: подмена, точность, возраст снимка | [capture_validator.dart:52](../lib/services/capture_validator.dart) (`isMocked`), [capture_validator.dart:58](../lib/services/capture_validator.dart) (точность), [capture_validator.dart:68](../lib/services/capture_validator.dart) (возраст снимка) |
| — | Имитация статусов, `kDemoMode` | [status_simulator.dart:6](../lib/services/status_simulator.dart) |

## 9. Вопросы, которые могут задать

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
`ApiService` ловит `SocketException` и выдаёт «Нет подключения к интернету». Провайдер ставит статус `error`, экран показывает кнопку «Повторить». Падения нет. Свои обращения лежат на телефоне, поэтому они остаются. Если лента уже была загружена, при неудачном обновлении она остаётся на экране.

**Как значок на вкладке «Мои» обновляется сразу?**
`MainScreen` в `build` делает `context.watch<MyReportsProvider>().activeCount`. Когда `add()` добавляет обращение (или таймер меняет статус на «Исправлено»), провайдер вызывает `notifyListeners()`, `MainScreen` перестраивается и `Badge` показывает новое число без перезапуска.

**Почему пароли прямо в коде?**
Это демо-версия. В настоящем приложении номер и пароль проверял бы сервер (с кодом из SMS), а пароль не хранился бы открытым текстом.

**Как работает Kill App & Restart?**
Каждое изменение темы, своих обращений, поддержанных и профиля сразу записывается в SharedPreferences (`jsonEncode`). При следующем запуске провайдеры читают эти значения в конструкторе. Статусы своих обращений при этом пересчитываются по времени.

**Что такое `IndexedStack` в нижнем меню?**
Он держит все вкладки живыми и показывает одну. Поэтому при переключении не сбрасываются прокрутка и введённый текст.

**Почему у статуса есть иконка и светлый бейдж, а не просто цветная карточка?**
Цвет нельзя делать единственным признаком: люди с нарушением цветовосприятия путают красный, оранжевый и зелёный, а цветной фон карточки ещё и «сливается» с самим статусом. Поэтому статус всегда показан бейджем на белой части карточки: светлый фон цвета статуса, тёмный текст того же оттенка (контраст не меньше 4.5:1) и иконка, своя у каждого статуса (письмо, каска, галочка, восклицательный знак). Статус понятен по слову и по иконке даже в чёрно-белом режиме. Все цвета и иконки лежат в одном месте, в перечислении `DisplayStatus` (`lib/models/report.dart`), виджеты своих цветов не заводят. «Просрочено» — не статус сервера, а вычисляется: не исправлено и прошло больше 7 дней.

**Зачем нормализовать номер телефона?**
Один и тот же номер люди пишут по-разному: `+77011234567`, `87011234567`, `7011234567`, `+7 (701) 123-45-67`. Сравнивать такие строки напрямую нельзя. `normalizePhone` (`lib/services/phone_utils.dart`) убирает пробелы, скобки и дефисы, заменяет ведущую 8 на 7 и всегда возвращает 11 цифр вида `77011234567`; если это не мобильный номер Казахстана (`+7 7XX`), возвращает `null` и экран входа показывает подсказку о формате. Аккаунты хранят номер уже в нормализованном виде, поэтому проверка входа сводится к сравнению двух одинаковых строк. Маска в поле (`PhoneInputFormatter`) делает ввод удобнее, но проверка не зависит от неё: нормализуется и вставленный из буфера номер.
