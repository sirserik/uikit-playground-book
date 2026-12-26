# UIKit Playground

Книга-практикум по UIKit: 10+ полноценных мини-приложений, разобранных
от LaunchScreen до App Store, плюс каталог UI-паттернов на 60+ позиций.
Весь код приведён в главах целиком: проект собирается из листингов книги.

> **Стек.** Swift 6 + Default Actor Isolation = MainActor + Approachable
> Concurrency (Xcode 26+; язык в новом проекте переключаем с Swift 5 на 6),
> **UIKit + Storyboard для LaunchScreen, остальное — кодом**, iOS 15+.
> Книга про UIKit; SwiftUI — только глава 47, о том, как их соединить. Современные API (`@Observable`,
> `Sheet detents .custom`, `UISheetPresentationController`) — с явными
> `@available`.

## Чем эта книга отличается

Есть старшая книга «ShopApp Beginner»
— линейная история «строим один e-commerce от Hello World до App Store».
Эта — **каталог-практикум**: каждое мини-приложение самодостаточно,
читай в любом порядке, бери куски в свои проекты.

## Что внутри

### Старт. Восемь уроков с нуля

- Класс, объект, наследование — на примере UIKit
- Две иерархии: «кем является» и «где лежит»; экран и view
- Приложение без storyboard: зачем, как, что делать с чёрным экраном
- С чего начать по макету: список, классы, коробки, код
- Auto Layout для одного элемента, стеки, кто растянется и кто сожмётся
- Сборка экрана, нажатия и данные, второй экран; самостоятельное задание

### Глава 0. Карта UIKit

- Кто от кого наследуется: `UIButton : UIControl : UIView : UIResponder : NSObject`
- Что даёт каждая ступень: события и responder chain, геометрия и слой,
  Auto Layout, target-action; `UIViewController` — не view;
  что не view вовсе (`CALayer`, жесты, `UIBarButtonItem`)
- Карта снята с симулятора, а не по памяти; как распечатать её самому

### Часть I. Фундамент playground'а

- LaunchScreen vs AnimatedSplash — два экрана, оба «splash»
- `PlaygroundWindow` — `UIWindow` подкласс с shake-detect
- `AppManifest` — конфиг одного мини-приложения
- `BootCoordinator` — оркестратор гейтов запуска
- Lifecycle App → Scene → ViewController, `@MainActor` под капотом

### Часть II. Launch-гейты «полноценного» приложения

- Onboarding (UIPageViewController с dots indicator)
- Permission primer (показываем «зачем» **до** системного алерта)
- Auth gate (Login/Register/Forgot/SMS-code/Biometric)
- Force-update / Maintenance gates (серверный конфиг)
- Region / Language picker
- Age gate
- Privacy blur при сворачивании, биометрия при возврате

### Часть III. 10 mini-приложений

| # | Mini-app | Что разбираем |
|---|---|---|
| 1 | **Список дел** | UITableView, custom cell, UserDefaults+Codable, dummyjson seed |
| 2 | **Заметки** | UITextView, файловое хранилище, UISearchController |
| 3 | **Калькулятор** | UIStackView grid, state machine, haptics |
| 4 | **Погода** | URLSession, pull-to-refresh, skeleton, offline, RelativeDateTimeFormatter |
| 5 | **Галерея** | UICollectionView compositional layout, pagination, photo viewer |
| 6 | **Музыкальный плеер** | AVAudioPlayer, custom slider, mini-player → full-screen |
| 7 | **Чат** | TableView с двумя стилями, keyboard avoidance, reactions |
| 8 | **Профиль / Настройки** | insetGrouped с разными cell-стилями, biometric prompt |
| 9 | **Custom Tab Bar** | Свой контейнер вместо UITabBarController |
| 10 | **Сложные экраны** | Stretchy header, sticky sections, parallax, многоуровневый scroll |
| **\*** | **Anatomy of a real app** | Тур по всем launch-гейтам с тумблерами |

### Часть IV. UI Cookbook (60+ паттернов)

- Загрузка: pull-to-refresh, infinite scroll, skeleton, button spinners, progressive images
- Empty / Error / Offline states — 4 эмпти, 3 эррора, баннер offline
- Search: UISearchController, scope buttons, recent searches, chips, sort sheet
- Навигация: large titles, tab bar badges, step indicators, breadcrumbs, custom transitions
- Variety cells: switch, stepper, slider, disclosure, value, multi-line, segmented, picker, inline edit
- Модалки: half/full/page/form sheet, action sheet, alert+textfield, toast, banner, HUD
- Жесты: UIContextMenu, swipe actions, drag-and-drop, pinch-zoom, edge-swipe
- Формы: real-time валидация, auto-format, password strength, wizard, save-as-draft
- Дата/время/деньги: DatePicker styles, RelativeDateTimeFormatter, currency, число-анимация
- Анимации: spring, hero, cell-appearance, SF Symbol анимация
- Haptic feedback (Notification / Impact / Selection)
- Доступность: VoiceOver, Dynamic Type, Reduce Motion, hit targets, контраст
- Темы: dark/light, semantic colors, custom palettes, traitCollection observer
- Status indicators: online dot, typing, badges, page control, progress bars
- Photo viewer: full-screen с zoom/pan/swipe-to-dismiss

### Часть V. Production checklist

- Screenshots для App Store (1290×2796, 6.5"-страт)
- App Privacy анкета и Privacy Manifest (`PrivacyInfo.xcprivacy`)
- Account deletion flow (REQUIRED Apple)
- Push notifications + Deep links + Universal Links
- WidgetKit и App Intents в двух словах
- Accessibility audit перед релизом

### Часть VI. UIKit глубже

- Свой view (`draw`) и свой контрол (`UIControl`)
- Список и сетка на `UICollectionView`
- iPad: `UISplitViewController`, горячие клавиши, указатель
- UIKit и SwiftUI вместе
- `WKWebView`, выбор файла, `UICalendarView`, перетаскивание
- iOS 18 и 26: `UITab`, стекло, `updateProperties()`
- Отладка по шагам и первый тест

## Сборка PDF

```bash
bash build/build-pdf.sh
```

Pandoc → xelatex × 3. Результат — `UIKit-Playground-Book.pdf` в корне.
Стиль/pipeline согласованы с `ShopApp-Book-Beginner`.

## Проверка кода

Каждый листинг проверен `swiftc -typecheck` под iOS Simulator SDK с
target iOS 15.0 (так ловятся API новее iOS 15 без `@available`) в Swift 6
и Swift 5 с MainActor по умолчанию. Фундамент и мини-приложения собраны
`xcodebuild` в настоящие проекты, фундамент запущен на симуляторе.
Требования App Store сверены с App Review Guidelines (редакция июня 2026).
В конце книги — словарь терминов.

## Как пользоваться книгой

- **Старт** — начни отсюда, если ещё не собирал экраны сам.
- **Глава 0** — прочитай до главы 1: без неё объяснения «это `UIControl`, поэтому…» повисают в воздухе.
- **Часть I и II** — читай по порядку, они закладывают boot-слой.
- **Часть III** — выбирай mini-app, который интересен сейчас.
- **Часть IV (Cookbook)** — справочник, заглядывай когда нужен конкретный паттерн.
- **Часть V** — перед своим первым релизом.
- **Часть VI** — когда готовых классов стало мало. Главу 50 об отладке прочти сразу после «Старта».
- **Не списывай.** Печатай каждый кусок кода руками — пальцы запоминают.

## Условные обозначения

> **Подсказка.** Самое важное из раздела — в цитатах.

```swift
let example = "это код, который можно (и нужно) набрать"
```

**Упражнение.** Маленькое задание после раздела. Делай до того, как читать дальше.
Ответы — в конце главы, в разделе «Ответы к упражнениям».

**Что мы выучили.** Краткий список фактов в конце главы.
