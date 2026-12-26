# Глава 49. Что нового в iOS 18 и iOS 26

В iOS 26 изменился внешний вид системы: панели и кнопки стали стеклянными.
Приложение, собранное в Xcode 26, получает новый вид само. В этой главе —
что сделать руками и как не сломать старые версии.

## 49.1 Новое только под проверкой

Наш проект поддерживает iOS 15. Нового класса там нет, и компилятор не даст
его вызвать просто так. Любая новинка живёт внутри проверки:

```swift
if #available(iOS 26, *) {
    // новый способ
} else {
    // старый способ
}
```

Правило: старая ветка должна **работать**, а не быть пустой.

## 49.2 Стекло

Для кнопки стекло — готовая конфигурация. Для своего view — эффект
`UIGlassEffect` внутри знакомого `UIVisualEffectView` (глава 11).

<!-- file: Deep/GlassScreen.swift -->
```swift
import UIKit

final class GlassScreen: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemTeal

        let stack = UIStackView(arrangedSubviews: [makeButton(), makePanel()])
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    private func makeButton() -> UIButton {
        var config: UIButton.Configuration
        if #available(iOS 26, *) {
            config = .glass()
        } else {
            config = .gray()
        }
        config.title = "Кнопка"
        config.buttonSize = .large
        return UIButton(configuration: config)
    }

    private func makePanel() -> UIVisualEffectView {
        let effect: UIVisualEffect
        if #available(iOS 26, *) {
            effect = UIGlassEffect(style: .regular)
        } else {
            effect = UIBlurEffect(style: .systemMaterial)
        }
        let panel = UIVisualEffectView(effect: effect)
        if #available(iOS 26, *) {
            panel.cornerConfiguration = .capsule()
        } else {
            panel.layer.cornerRadius = 16
            panel.clipsToBounds = true
        }

        let label = UILabel()
        label.text = "Своя панель"
        label.translatesAutoresizingMaskIntoConstraints = false
        panel.contentView.addSubview(label)      // не в сам panel!
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: panel.contentView.topAnchor, constant: 12),
            label.bottomAnchor.constraint(
                equalTo: panel.contentView.bottomAnchor, constant: -12),
            label.leadingAnchor.constraint(
                equalTo: panel.contentView.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(
                equalTo: panel.contentView.trailingAnchor, constant: -24),
        ])
        return panel
    }
}
```

![Стеклянная кнопка и своя панель в iOS 26](../images/deep/glass.png){width=28%}

- Содержимое кладём в `contentView`, а не в сам `UIVisualEffectView`. Это
  правило было и раньше.
- `cornerConfiguration` — новый способ задать скругление. `.capsule()`
  скругляет края полностью при любой высоте.
- Стекло — для того, что **плавает над** содержимым: панели, кнопки поверх
  карты. Карточки в списке стеклянными не делают, их станет трудно читать.

Если панель навигации или вкладок ты красил сам, проверь её в iOS 26. Свой
фон закрывает стекло; чаще всего его лучше убрать.

## 49.3 Вкладки: `UITab` (iOS 18+)

Раньше вкладка была спрятана в экране: `tabBarItem` (глава 20).
Теперь у вкладки есть свой объект.

<!-- file: Deep/TabsScreen.swift -->
```swift
import UIKit

func makeTabs() -> UITabBarController {
    let tabs = UITabBarController()
    if #available(iOS 18, *) {
        tabs.tabs = [
            UITab(title: "Меню", image: UIImage(systemName: "cup.and.saucer"),
                  identifier: "menu") { _ in makeTabRoot("Меню") },
            UITab(title: "Профиль", image: UIImage(systemName: "person"),
                  identifier: "profile") { _ in makeTabRoot("Профиль") },
        ]
    } else {
        let menu = makeTabRoot("Меню")
        menu.tabBarItem = UITabBarItem(
            title: "Меню", image: UIImage(systemName: "cup.and.saucer"), tag: 0)
        let profile = makeTabRoot("Профиль")
        profile.tabBarItem = UITabBarItem(
            title: "Профиль", image: UIImage(systemName: "person"), tag: 1)
        tabs.viewControllers = [menu, profile]
    }
    return tabs
}

private func makeTabRoot(_ title: String) -> UIViewController {
    let screen = UIViewController()
    screen.title = title
    screen.view.backgroundColor = .systemBackground
    return UINavigationController(rootViewController: screen)
}
```

Замыкание в `UITab` создаёт экран. `identifier` — имя вкладки в коде, у
каждой своё. Старый способ с `viewControllers` не сломан: если проект его
использует, спешить некуда.

## 49.4 Экран обновляет себя сам (iOS 26)

В уроке 7 после каждого изменения мы сами обновляли надпись. В iOS 26 UIKit
умеет следить за данными. Нужны две вещи: класс с пометкой `@Observable` и
метод **`updateProperties()`**.

<!-- file: Deep/ObservedScreen.swift -->
```swift
import Observation
import UIKit

@available(iOS 17, *)
@Observable
final class Cart {
    var count = 0
}

@available(iOS 26, *)
final class ObservedScreen: UIViewController {

    let cart = Cart()
    let label = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    override func updateProperties() {
        super.updateProperties()
        label.text = "В корзине: \(cart.count)"
    }
}
```

Теперь `cart.count += 1` в любом месте программы обновит надпись. UIKit
заметил, что внутри `updateProperties()` мы прочитали `cart.count`, и при
изменении позвал метод снова.

Сам `updateProperties()` не вызывай. Если нужно обновить принудительно,
попроси: `setNeedsUpdateProperties()`. Правило то же, что у `draw` и
`layoutSubviews`: **мы просим, UIKit вызывает**.

Пока проект поддерживает iOS 15, пиши как в уроке 7: отдельный метод `render()`, который зовём после изменения. Он работает везде.

**Упражнение 49.1.** Что станет с надписью, если в `updateProperties()`
написать `label.text = "В корзине"`, без числа?

## Ответы к упражнениям

**49.1.** Метод выполнится при появлении экрана и больше при изменении
`cart.count` не позовётся. UIKit следит только за тем, что внутри метода
**прочитали**.

## Что мы выучили

- Новинки — внутри `if #available`, старая ветка рабочая.
- Стекло: `.glass()` для кнопки, `UIGlassEffect` для панели поверх
  содержимого.
- `UITab` — вкладка отдельным объектом с iOS 18.
- `updateProperties()` в iOS 26 вызывается сам, когда меняются прочитанные
  в нём данные.

## Apple Developer Documentation

- [`UIGlassEffect`](https://developer.apple.com/documentation/uikit/uiglasseffect) — стекло для своих view.
- [`UITab`](https://developer.apple.com/documentation/uikit/uitab) — вкладка.
- [`updateProperties()`](https://developer.apple.com/documentation/uikit/uiviewcontroller/updateproperties()) — обновление экрана по данным.

→ [Глава 50. Когда не работает: отладка по шагам](./76-deep-debugging.md)
