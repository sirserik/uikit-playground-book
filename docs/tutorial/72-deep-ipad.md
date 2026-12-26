# Глава 46. iPad: два экрана рядом, клавиатура, указатель

Приложение для iPhone на iPad запустится, но будет выглядеть растянутым:
строка списка шириной в целый планшет. Кроме того, у iPad часто есть
клавиатура и трекпад. Разберём, что с этим делать.

## 46.1 Спрашивай про ширину, а не про устройство

Первая мысль — написать «если это iPad». Не пиши. На iPad человек может
сузить окно, и оно станет шириной с телефон. Правильный вопрос: **сколько
сейчас места?**

UIKit отвечает на него **size class** («класс размера»):

- `.compact` — тесно: телефон, узкое окно на iPad;
- `.regular` — просторно: iPad во весь экран.

```swift
if traitCollection.horizontalSizeClass == .regular {
    // места хватит на две колонки
}
```

Часто даже это условие писать не придётся: его проверяет готовый контейнер.

## 46.2 `UISplitViewController`: список и подробности

На телефоне список и подробности сменяют друг друга. На iPad им хватает
места рядом. `UISplitViewController` — контейнер, как
`UINavigationController`. Он держит два экрана и сам решает, показать их
рядом или по очереди.

Список слева:

<!-- file: Deep/CityList.swift -->
```swift
import UIKit

final class CityList: UITableViewController {

    var onPick: ((String) -> Void)?
    private let cities = ["Алматы", "Астана", "Шымкент"]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Города"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "City")
    }

    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {
        cities.count
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "City", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = cities[indexPath.row]
        cell.contentConfiguration = content
        return cell
    }

    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        onPick?(cities[indexPath.row])
    }
}
```

Подробности справа и сам контейнер:

<!-- file: Deep/SplitScreen.swift -->
```swift
import UIKit

final class CityScreen: UIViewController {

    private let label = UILabel()

    func show(_ city: String) {
        title = city
        label.text = "Погода: \(city)"
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        label.font = .preferredFont(forTextStyle: .title2)
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
}

func makeSplitScreen() -> UISplitViewController {
    let list = CityList(style: .insetGrouped)
    let city = CityScreen()
    city.show("Алматы")

    let split = UISplitViewController(style: .doubleColumn)
    split.setViewController(list, for: .primary)       // слева
    split.setViewController(city, for: .secondary)     // справа
    split.preferredDisplayMode = .oneBesideSecondary   // рядом, если влезают

    list.onPick = { [weak split, weak city] name in
        city?.show(name)
        split?.show(.secondary)      // в узком окне — перейти к подробностям
    }
    return split
}
```

![Один и тот же код на iPad и на iPhone](../images/deep/split.png){width=75%}

- **`.primary`** — боковая колонка, **`.secondary`** — главная.
  Навигационные контроллеры split создаёт сам, заворачивать экраны не нужно.
- **`show(.secondary)`** в широком окне ничего не меняет: колонка и так
  видна. В узком — открывает подробности поверх списка.
- Надпись стоит по центру **`safeAreaLayoutGuide`**, а не `view`. В
  iOS 26 боковая колонка плавает поверх правого экрана, и `view` заходит
  под неё. Мы проверили: с центром по `view` колонка закрывала край
  надписи.
- `weak` нужен потому, что split держит список, а список держит замыкание.
  Сильная ссылка замкнула бы кольцо.

На телефоне при запуске split покажет **подробности**, а не список. Если
нужен список, скажи об этом делегату:

<!-- file: Deep/SplitStart.swift -->
```swift
import UIKit

final class SplitStart: NSObject, UISplitViewControllerDelegate {

    func splitViewController(
        _ svc: UISplitViewController,
        topColumnForCollapsingToProposedTopColumn
            proposedTopColumn: UISplitViewController.Column
    ) -> UISplitViewController.Column {
        .primary
    }
}
```

Назначают его в `SceneDelegate`. Первая строка — свойство класса, остальные
идут в `scene(_:willConnectTo:options:)`:

```swift
private let splitStart = SplitStart()
```

```swift
let split = makeSplitScreen()
split.delegate = splitStart              // до показа окна
window.rootViewController = split
```

`delegate` у split — слабая ссылка. Храни объект `SplitStart` в свойстве,
например в `SceneDelegate`. Создашь его прямо в строке присваивания — он тут
же исчезнет.

**Упражнение 46.1.** Сделай экран корневым на симуляторе iPad. Потом сузь
окно до ширины телефона: потяни за его правый нижний угол. Что произошло и какой код это сделал?

## 46.3 Горячие клавиши

К iPad подключают клавиатуру, и человек ждёт, что ⌘N создаст запись.

<!-- file: Deep/KeysScreen.swift -->
```swift
import UIKit

final class KeysScreen: UIViewController {

    private(set) var count = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let command = UIKeyCommand(title: "Новая запись",
                                   action: #selector(addNote),
                                   input: "n",
                                   modifierFlags: .command)
        addKeyCommand(command)
    }

    override var canBecomeFirstResponder: Bool { true }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()           // клавиши — мне
    }

    @objc private func addNote() {
        count += 1
        title = "Записей: \(count)"
    }
}
```

`title` увидит человек, если подержит клавишу ⌘: iPad покажет список
доступных сочетаний.

Нажатия клавиш получает **first responder** — «первый, кто отвечает»
(ступень `UIResponder` из урока 1). Обычно это поле ввода. Полей на экране
нет, поэтому экран называет первым себя: `canBecomeFirstResponder` —
«я могу», `becomeFirstResponder()` — «беру».

## 46.4 Указатель

К кнопке подводят мышь, и она должна отозваться:

```swift
button.isPointerInteractionEnabled = true
```

Для своего view:

```swift
card.addInteraction(UIPointerInteraction())   // подсветка по форме view
```

Без этих строк всё работает, но человек с мышью не понимает, что элемент
нажимается. Кнопки панели навигации подсвечиваются сами.

## 46.5 Мелочи, которые ломаются на iPad

- **Меню `.actionSheet` упадёт**, если не сказать, откуда оно растёт. Задай
  `popoverPresentationController?.sourceView` (глава 28).
- **Строка текста во всю ширину** плохо читается. Привяжи текст к
  `view.readableContentGuide` вместо `safeAreaLayoutGuide`.
- **Числа вроде `width: 390`** на iPad выглядят странно. Привязывай к краям.

## Ответы к упражнениям

**46.1.** Две колонки сложились в одну, появилась стрелка «назад». Код
писать не пришлось: `UISplitViewController` следит за size class сам.

## Что мы выучили

- Спрашивай «сколько места», а не «какое устройство».
- `UISplitViewController` держит список и подробности: рядом или по очереди.
- `UIKeyCommand` даёт горячие клавиши, `UIPointerInteraction` — отклик на мышь.
- Меню `.actionSheet` на iPad обязано знать, откуда расти.

## Apple Developer Documentation

- [`UISplitViewController`](https://developer.apple.com/documentation/uikit/uisplitviewcontroller) — контейнер с колонками.
- [`UIKeyCommand`](https://developer.apple.com/documentation/uikit/uikeycommand) — сочетания клавиш.
- [`UIPointerInteraction`](https://developer.apple.com/documentation/uikit/uipointerinteraction) — отклик на указатель.

→ [Глава 47. UIKit и SwiftUI вместе](./73-deep-swiftui.md)
