# Урок 8. Сам: экран профиля

Чужой экран собирать легко. Проверь себя на новом макете: пройди семь
шагов сам, а потом сверься. Не подглядывай, пока не запустишь свой
вариант, даже кривой.

## У8.1 Задание

![Макет: профиль](../images/start/profile.png){width=28%}

Что просит дизайнер:

- аватар, имя и почта по центру;
- строка «Уведомления» с переключателем справа;
- под ней серая подсказка. Включено: «Мы сообщим, когда заказ будет
  готов.» Выключено: «О готовности заказа придётся узнавать самому.»;
- кнопка «Выйти» всегда внизу. Нажатие пока ничего не делает.

Создай файл `ProfileViewController.swift` и покажи его первым в
`SceneDelegate`.

## У8.2 Памятка «новый экран»

Вырежи её и повесь над столом. Она годится для любого экрана. Это те же
семь шагов из урока 4, только подробнее: «вид» разделён на свойства и
`configureViews`, «действия и данные» — на `connectActions` и `render`, а в
конце добавлена проверка.

1. **Список.** Что вижу на макете, сверху вниз?
2. **Классы.** Показ — `UILabel`, `UIImageView`. Нажатие — наследник
   `UIControl`. Много строк — `UITableView`.
3. **Коробки.** Рядом или друг под другом — `UIStackView`. Может не
   влезть — `UIScrollView`. Видно всегда — отдельно.
4. **Свойства.** Каждый элемент — `private let` вверху класса.
5. **`configureViews`.** Текст, шрифт и цвет по роли.
6. **`buildTree`.** `addArrangedSubview` в стек, `addSubview` в `view`.
7. **`activateConstraints`.** `translates… = false`, потом четыре вопроса.
8. **`connectActions`.** `addAction`, внутри `[weak self]`.
9. **`render`.** Показать данные; вызывать после каждого их изменения.
10. **Проверка.** Крупный шрифт, длинный текст, тёмная тема.

## У8.3 Подсказки, если застрял

Открывай по одной.

- *Коробки.* Снаружи два соседа: общий столбик и кнопка «Выйти». В
  столбике три этажа: шапка, строка, подсказка.
- *Как поставить шапку по центру.* Шапка — тоже столбик, с
  `alignment = .center`. По умолчанию стек растягивает содержимое на всю
  ширину, а нам нужно посередине.
- *Аватар огромный или крошечный.* Ответь на вопросы 3 и 4: задай ширину
  и высоту числом, 96 на 96.
- *Подсказка не меняется.* Кто вызывает `render()` после переключения?

## У8.4 Решение

План:

```
view экрана
    contentStack              столбик
        headerStack           столбик по центру
            avatarView
            nameLabel
            emailLabel
        notifyRow             строка
            notifyLabel
            notifySwitch
        statusLabel
    logoutButton
```

Код:

```swift
import UIKit

final class ProfileViewController: UIViewController {

    private var notificationsOn = true

    private let avatarView = UIImageView()
    private let nameLabel = UILabel()
    private let emailLabel = UILabel()
    private let notifyLabel = UILabel()
    private let notifySwitch = UISwitch()
    private let statusLabel = UILabel()
    private let logoutButton = UIButton(configuration: .gray())

    private let headerStack = UIStackView()
    private let notifyRow = UIStackView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureViews()
        buildTree()
        activateConstraints()
        connectActions()
        render()
    }

    private func configureViews() {
        title = "Профиль"
        view.backgroundColor = .systemBackground

        avatarView.image = UIImage(systemName: "person.crop.circle.fill")
        avatarView.tintColor = .systemGray
        avatarView.contentMode = .scaleAspectFit

        nameLabel.text = "Айгерим Садыкова"
        nameLabel.font = .preferredFont(forTextStyle: .title2)

        emailLabel.text = "aigerim@example.com"
        emailLabel.font = .preferredFont(forTextStyle: .body)
        emailLabel.textColor = .secondaryLabel

        notifyLabel.text = "Уведомления"
        notifyLabel.font = .preferredFont(forTextStyle: .body)

        statusLabel.font = .preferredFont(forTextStyle: .footnote)
        statusLabel.textColor = .secondaryLabel
        statusLabel.numberOfLines = 0

        logoutButton.configuration?.title = "Выйти"
        logoutButton.configuration?.buttonSize = .large
        logoutButton.configuration?.baseForegroundColor = .systemRed
    }

    private func buildTree() {
        headerStack.axis = .vertical
        headerStack.alignment = .center
        headerStack.spacing = 8
        headerStack.addArrangedSubview(avatarView)
        headerStack.addArrangedSubview(nameLabel)
        headerStack.addArrangedSubview(emailLabel)

        notifyRow.axis = .horizontal
        notifyRow.alignment = .center
        notifyRow.addArrangedSubview(notifyLabel)
        notifyRow.addArrangedSubview(notifySwitch)

        contentStack.axis = .vertical
        contentStack.spacing = 24
        contentStack.addArrangedSubview(headerStack)
        contentStack.addArrangedSubview(notifyRow)
        contentStack.addArrangedSubview(statusLabel)

        view.addSubview(contentStack)
        view.addSubview(logoutButton)
    }

    private func activateConstraints() {
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        logoutButton.translatesAutoresizingMaskIntoConstraints = false
        let safe = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([
            avatarView.widthAnchor.constraint(equalToConstant: 96),
            avatarView.heightAnchor.constraint(equalToConstant: 96),

            contentStack.topAnchor.constraint(
                equalTo: safe.topAnchor, constant: 24),
            contentStack.leadingAnchor.constraint(
                equalTo: safe.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(
                equalTo: safe.trailingAnchor, constant: -16),

            logoutButton.leadingAnchor.constraint(
                equalTo: safe.leadingAnchor, constant: 16),
            logoutButton.trailingAnchor.constraint(
                equalTo: safe.trailingAnchor, constant: -16),
            logoutButton.bottomAnchor.constraint(
                equalTo: safe.bottomAnchor, constant: -16),
        ])
    }

    private func connectActions() {
        notifySwitch.addAction(UIAction { [weak self] _ in
            self?.switchChanged()
        }, for: .valueChanged)
    }

    private func switchChanged() {
        notificationsOn = notifySwitch.isOn
        render()
    }

    private func render() {
        notifySwitch.isOn = notificationsOn
        statusLabel.text = notificationsOn
            ? "Мы сообщим, когда заказ будет готов."
            : "О готовности заказа придётся узнавать самому."
    }
}
```

Прокрутки здесь нет намеренно, чтобы решение было короче. По пункту 10
памятки она нужна: с крупным шрифтом столбик доедет до кнопки. Добавь её
сам по образцу раздела У6.7.

Отличается от твоего? Это нормально. Верных вариантов много. Проверь
три вещи: у всех элементов есть место, подсказка меняется вместе с
переключателем, длинное имя не ломает экран.

## У8.5 Куда дальше

Теперь у тебя есть опора, на которую ляжет всё остальное:

- **Глава 0** — полная карта классов UIKit. После этих уроков она
  читается как справочник: узнаешь знакомых и увидишь их соседей.
- **Главы 1–5** — большой учебный проект, в котором живут десять
  мини-приложений. Там будет больше кода, но каждый экран собран по той
  же памятке.
- **Часть III** — готовые приложения: список дел, заметки, погода. Бери
  любое.
- **Часть IV** — рецепты: загрузка, поиск, формы, анимации.

Если в какой-то главе потеряешься, задай коду три вопроса из этих
уроков: **чей это наследник, в чём он лежит и кто ставит его на место.**

## Что мы выучили

- Семь шагов работают на любом макете.
- Экран по центру, строка с переключателем, кнопка внизу — это одни и те
  же стеки с разными настройками.
- Незнакомый экран в чужом коде читают тем же порядком: свойства, вид,
  дерево, правила, действия.

→ [Глава 0. Карта UIKit](./00-uikit-map.md)
