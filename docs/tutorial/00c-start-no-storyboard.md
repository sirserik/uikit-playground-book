# Урок 3. Приложение без storyboard

Короткий ответ на главный вопрос: **да, без storyboard можно**, и для
этого нужно две вещи — сказать iOS, что storyboard нет, и самому создать
окно с первым экраном. Второе — это четыре строки кода.

## У3.1 Что такое storyboard и что он делал за тебя

**Storyboard** (`Main.storyboard`) — файл, в котором экран рисуют мышкой:
перетащил кнопку, потянул за край. Внутри это обычный текстовый файл с
описанием: «на экране такая-то кнопка, такого-то цвета». При запуске
UIKit читает его и **создаёт те же самые объекты**, что создал бы твой
код: `UIButton`, `UILabel`, `UIViewController`.

То есть storyboard не волшебный. Он пишет `UIButton()` вместо тебя.

| | Storyboard | Код |
|---|---|---|
| Быстро накидать первый экран | да | дольше |
| Видно без запуска | да | нет, нужно запустить |
| Понятно, почему элемент стоит именно тут | искать в панелях | прочитать строку |
| Опечатка в имени | падение во время работы | ошибка до запуска |
| Двое правят один экран | конфликты, которые трудно разобрать | обычное слияние кода |
| Передать данные в экран | после создания, через свойства | сразу при создании, в скобках (урок 7) |

В книге выбран код по одной причине: в нём **видно всё**. Ничего не
происходит «само», и если экран пустой, причину можно найти глазами.
Когда поймёшь, что делает код, storyboard прочитаешь без труда. Наоборот —
не выходит.

Один storyboard останется — `LaunchScreen`. Это заставка, которую iOS
показывает, пока программа ещё не запустилась. Твой код в этот момент не
работает, поэтому нарисовать её кодом нельзя (подробно — в главе 1).

## У3.2 Создаём проект

Создай отдельный проект с именем `Kofe`. Все щелчки описаны во введении,
раздел В.1, шаги 1–4: шаблон App, интерфейс Storyboard, затем удалить
`Main.storyboard` и две записи о нём. Здесь — **зачем** каждый шаг.

- *Интерфейс Storyboard, хотя он нам не нужен.* Второй вариант, SwiftUI, —
  это другой способ делать интерфейс, без `UIViewController`. Шаблона «UIKit
  без storyboard» в Xcode нет, поэтому берём ближайший и убираем лишнее.
- *Удалить `Main.storyboard`.* Чтобы экран не рисовался в двух местах.
- *Удалить две записи о нём.* Файла нет, а записка «прочитай
  `Main.storyboard`» осталась. iOS пойдёт по записке, не найдёт файл, и
  приложение упадёт на старте.

В проекте нам важны три файла: `AppDelegate.swift`, `SceneDelegate.swift` и
экран. Файл `ViewController.swift` из шаблона удали, вместо него создадим
свой.

## У3.3 Что происходит от нажатия на иконку

![Кто что делает при запуске](../images/start/launch.png){width=90%}

Оранжевое — твоя работа, серое iOS делает сама. Твоих места два: создать
окно и наполнить экран.

Слово **делегат** в именах `AppDelegate` и `SceneDelegate` значит
«помощник, которому сообщают». У приложения есть события («я
запустилось»), у сцены — свои («я появилась»). UIKit не знает, что ты
хочешь сделать в эти моменты, поэтому вызывает методы твоего помощника.

## У3.4 `AppDelegate`

Открой `AppDelegate.swift`, сотри всё и напиши это. Остальные методы из
шаблона Xcode не нужны:

```swift
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration",
                             sessionRole: session.role)
    }
}
```

- `@main` — «программа начинается отсюда». Такая пометка в проекте одна.
- После двоеточия два имени, и они разные по смыслу. `UIResponder` —
  **родитель** (урок 1), он всегда первый и только один.
  `UIApplicationDelegate` — **протокол**: список методов, которые умеет
  помощник приложения. Протокол — не чертёж, а перечень обещаний: «если
  меня позовут таким методом, я отвечу».
- Метод отвечает iOS на вопрос «по какому описанию создавать сцену?». Мы
  называем имя описания из `Info.plist`. В нём записано, что помощник
  сцены — наш `SceneDelegate`.

Этот файл почти не меняется. Пойми, что он есть и зачем, и иди дальше.

## У3.5 `SceneDelegate`: четыре строки вместо storyboard

В `SceneDelegate.swift` то же самое: сотри всё и напиши так:

```swift
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let firstScreen = ProductViewController()
        let navigation = UINavigationController(rootViewController: firstScreen)

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        self.window = window
    }
}
```

Читаем сверху вниз.

`var window: UIWindow?` — свойство для окна. Вопрос после типа значит «здесь
может быть пусто». Пустота в Swift называется `nil`. Пока приложение не
запустилось, окна нет.

`guard let windowScene = scene as? UIWindowScene else { return }`. Сцена
пришла к нам с типом `UIScene` — это родитель. Нам нужны умения
наследника, `UIWindowScene`. Запись `as?` ничего не превращает, она
спрашивает: «этот объект на самом деле `UIWindowScene`?». Да — получаем
его под нужным типом. Нет — выходим.

`let firstScreen = ProductViewController()` — создали первый экран. Те самые
скобки из урока 1: чертёж стал объектом.

`UINavigationController(rootViewController: firstScreen)` — завернули экран в
навигацию. Она рисует полосу с заголовком сверху и умеет открывать
следующий экран со стрелкой «назад».

И четыре строки, ради которых всё затевалось:

1. `UIWindow(windowScene: windowScene)` — создали окно для этой сцены.
2. `window.rootViewController = navigation` — сказали, какой экран в нём
   показать. `addSubview` не нужен: окно само возьмёт у экрана `view` и
   растянет на весь размер.
3. `window.makeKeyAndVisible()` — показали. Новое окно спрятано.
4. `self.window = window` — **запомнили**. Объект в Swift живёт, пока на
   него кто-то ссылается. Без этой строки окно исчезнет, как только метод
   закончится.

## У3.6 Первый экран

Новый файл: File → New → File from Template… → Swift File, имя
`ProductViewController`.

```swift
import UIKit

final class ProductViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Кофейня"
        view.backgroundColor = .systemBackground
    }
}
```

`viewDidLoad` переводится «view загрузился». UIKit вызывает его, когда
комната уже есть, но ещё пустая и её ещё не показали. Лучшего места
расставить мебель не найти, поэтому весь код сборки экрана пишут здесь.

Запусти: ⌘R. Белый экран с заголовком «Кофейня» — это победа: вся цепочка
от иконки до твоего кода работает.

## У3.7 Если экран чёрный

Сделай эти поломки нарочно, по одной. Так запомнишь быстрее. Мы проверили
каждую в симуляторе.

| Что убрать | Что увидишь | Почему |
|---|---|---|
| `self.window = window` | всё чёрное | окно создано и тут же уничтожено |
| `window.makeKeyAndVisible()` | всё чёрное | окно есть, но спрятано |
| `view.backgroundColor = …` | чёрный фон | `view` прозрачный, сквозь него видно окно |
| не удалить запись о `Main.storyboard` | падение на старте | iOS ищет файл, которого нет |

**Упражнение 4.** Поменяй цвет фона на `.systemYellow`, а заголовок — на
имя своей кофейни. В каком файле ты это сделал и почему не в
`SceneDelegate`?

## Ответ к упражнению

**4.** В `ProductViewController`. Цвет и заголовок — дело конкретного
экрана. `SceneDelegate` только решает, **какой** экран показать первым.

## Что мы выучили

- Storyboard создаёт те же объекты, что и код. Без него можно.
- Без storyboard ты сам делаешь четыре вещи: окно, первый экран в нём,
  показать, запомнить.
- `AppDelegate` — помощник приложения, `SceneDelegate` — помощник сцены;
  окно создают в `SceneDelegate`.
- Содержимое экрана собирают в `viewDidLoad`, вызывает его UIKit.
- Чёрный экран: проверь `self.window`, `makeKeyAndVisible` и фон.

## Apple Developer Documentation

- [UIWindowSceneDelegate](https://developer.apple.com/documentation/uikit/uiwindowscenedelegate) — помощник сцены.
- [UIWindow](https://developer.apple.com/documentation/uikit/uiwindow) — окно.
- [viewDidLoad()](https://developer.apple.com/documentation/uikit/uiviewcontroller/viewdidload()) — когда собирать экран.

→ [Урок 4. С чего начать: читаем макет](./00d-start-mockup.md)
