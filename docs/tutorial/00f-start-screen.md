# Урок 6. Собираем экран по плану

План из урока 4 лежит рядом, правила из урока 5 понятны. Переводим план в
код по шагам. После каждого шага запускай приложение: ошибку в десяти
новых строках найти легко, в двухстах — нет.

## У6.1 Скелет экрана

Сотри в `ProductViewController` всё, что пробовали в прошлом уроке, и
начни так:

```swift
import UIKit

final class ProductViewController: UIViewController {

    private let photoView = UIImageView()
    private let nameLabel = UILabel()
    private let priceLabel = UILabel()
    private let infoLabel = UILabel()
    private let titleRow = UIStackView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureViews()
        buildTree()
        activateConstraints()
    }
```

Сверху — список элементов и коробок, слово в слово из плана. В
`viewDidLoad` — три шага: **вид, дерево, правила**. Каждый станет
отдельным методом.

Имена `configureViews`, `buildTree` и `activateConstraints` придумали мы,
UIKit о них не знает. Можно было свалить всё в `viewDidLoad`, но тогда
через неделю ты будешь искать цвет цены среди отступов. А так вопрос
сразу ведёт в нужное место: не тот цвет — в `configureViews`, не там
стоит — в `activateConstraints`, вообще не видно — в `buildTree`.

## У6.2 Вид: как выглядит каждый элемент

```swift
    // 1. Как выглядит каждый элемент
    private func configureViews() {
        title = "Кофейня"
        view.backgroundColor = .systemBackground

        photoView.image = UIImage(systemName: "cup.and.saucer.fill")
        photoView.tintColor = .systemBrown
        photoView.backgroundColor = .secondarySystemBackground
        photoView.contentMode = .center
        photoView.layer.cornerRadius = 16
        photoView.preferredSymbolConfiguration = .init(pointSize: 80)

        nameLabel.text = "Капучино"
        nameLabel.font = .preferredFont(forTextStyle: .title2)
        nameLabel.numberOfLines = 0

        priceLabel.text = "1200 ₸"
        priceLabel.font = .preferredFont(forTextStyle: .title2)
        priceLabel.textColor = .systemBrown

        infoLabel.text = "Эспрессо, горячее молоко и плотная молочная пенка."
        infoLabel.font = .preferredFont(forTextStyle: .body)
        infoLabel.textColor = .secondaryLabel
        infoLabel.numberOfLines = 0
    }
```

Что тут нового:

- `UIImage(systemName:)` — значок из набора Apple (SF Symbols), рисовать
  ничего не нужно. `UIImage` — сама картинка, `UIImageView` — прямоугольник,
  который её показывает. Картинка не view: положить её на экран без
  `UIImageView` нельзя.
- `tintColor` — цвет значка, `backgroundColor` — цвет подложки под ним.
  Свойство фона досталось от `UIView`, поэтому оно есть и у картинки, и у
  надписи.
- `contentMode = .center` — не растягивать значок, поставить посередине.
- `preferredFont(forTextStyle:)` — шрифт по роли: `.title2` заголовок,
  `.body` обычный текст. Он учитывает размер, который человек выбрал в
  настройках телефона. Число вроде `systemFont(ofSize: 22)` не учтёт.
- `.systemBackground`, `.secondaryLabel` — цвета по роли. В тёмной теме они
  поменяются сами. С `.white` и `.gray` так не выйдет.

Запускать рано: элементы настроены, но никуда не положены.

## У6.3 Дерево: кто в ком лежит

```swift
    // 2. Кто в ком лежит
    private func buildTree() {
        titleRow.axis = .horizontal
        titleRow.spacing = 12
        titleRow.alignment = .firstBaseline
        titleRow.addArrangedSubview(nameLabel)
        titleRow.addArrangedSubview(priceLabel)

        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.addArrangedSubview(photoView)
        contentStack.addArrangedSubview(titleRow)
        contentStack.addArrangedSubview(infoLabel)

        view.addSubview(contentStack)
    }
```

Сверь с планом: каждый отступ стал одной строкой. Порядок вызовов
`addArrangedSubview` — это порядок на экране сверху вниз. Поменяй местами
картинку и описание — поменяются и на экране.

`alignment = .firstBaseline` ставит название и цену на одну линию письма,
как слова в строке.

## У6.4 Правила: где стоит столбик

```swift
    // 3. Где что стоит
    private func activateConstraints() {
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(
                equalTo: safe.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(
                equalTo: safe.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(
                equalTo: safe.trailingAnchor, constant: -16),
            photoView.heightAnchor.constraint(equalToConstant: 240),
        ])
    }
}
```

Проверим столбик четырьмя вопросами. По горизонтали: левый край задан. По
вертикали: верх задан. Ширина: есть и правый край, значит, получится сама.
Высота: сложится из содержимого, поэтому низ **не** задаём.

Картинке нужна своя высота: значок маленький, а подложку мы хотим
большую. Ширину ей даст столбик.

> Если напечатаешь `photoView.frame`, увидишь высоту 231, а не 240. Это
> не ошибка: у значков SF Symbols есть невидимые поля, и правило меряет
> картинку вместе с ними. У обычных фотографий числа совпадут.

Запусти. На экране почти весь макет, только цена прилипла к названию.

## У6.5 Кнопка и подсказка для цены

Добавь свойство рядом с остальными:

```swift
    private let buyButton = UIButton(configuration: .filled())
```

`configuration: .filled()` — готовый вид «залитая кнопка». В конец
`configureViews`:

```swift
        priceLabel.setContentHuggingPriority(.required, for: .horizontal)
        priceLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        buyButton.configuration?.title = "В корзину"
        buyButton.configuration?.buttonSize = .large
```

`configuration?.title` со знаком вопроса читается так: «если вид у кнопки
задан, поменяй в нём заголовок».

В конец `buildTree` — кнопка лежит в экране, а не в столбике, так решено в
плане:

```swift
        view.addSubview(buyButton)
```

И в `activateConstraints` прибиваем её к низу. Первую строку поставь рядом с
такой же для `contentStack`, а три правила — внутрь скобок `activate([ … ])`,
после правила для `photoView`:

```swift
        buyButton.translatesAutoresizingMaskIntoConstraints = false
```

```swift
            buyButton.leadingAnchor.constraint(
                equalTo: safe.leadingAnchor, constant: 16),
            buyButton.trailingAnchor.constraint(
                equalTo: safe.trailingAnchor, constant: -16),
            buyButton.bottomAnchor.constraint(
                equalTo: safe.bottomAnchor, constant: -16),
```

Запусти: экран совпал с макетом. Но он ещё не готов.

## У6.6 Проверка крупным шрифтом

Пока приложение работает в симуляторе, открой в Xcode внизу Environment
Overrides (значок с ползунками), включи Text и сдвинь размер вправо. Слева
то, что получится:

![Крупный шрифт: без прокрутки и с прокруткой](../images/start/big-text.png){width=52%}

Описание уехало под кнопку, и прочитать его нельзя. Ровно для этого в
плане была коробка A. Заведём прокрутку:

```swift
    private let scrollView = UIScrollView()
```

В `buildTree` столбик теперь кладём в неё, а её — в экран. Две старые строки,
`view.addSubview(contentStack)` и `view.addSubview(buyButton)`, замени на три:

```swift
        scrollView.addSubview(contentStack)
        view.addSubview(scrollView)
        view.addSubview(buyButton)
```

## У6.7 Правила для прокрутки

Прокрутка — единственный элемент, у которого **два** размера, поэтому она
путает всех. Представь окно в стене и длинную картину за ним:

- **окно** — сколько видно сразу. Его края — `frameLayoutGuide`, или просто
  края самого `scrollView`;
- **картина** — сколько всего содержимого. Её края — `contentLayoutGuide`.

Если картина выше окна, её можно двигать. Правила нужны обоим:

```swift
    // 3. Где что стоит
    private func activateConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        buyButton.translatesAutoresizingMaskIntoConstraints = false

        let safe = view.safeAreaLayoutGuide
        let content = scrollView.contentLayoutGuide
        let visible = scrollView.frameLayoutGuide

        NSLayoutConstraint.activate([
            // окошко прокрутки: от верха экрана до кнопки
            scrollView.topAnchor.constraint(equalTo: safe.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            scrollView.bottomAnchor.constraint(
                equalTo: buyButton.topAnchor, constant: -16),

            // содержимое: все четыре края и ширина
            contentStack.topAnchor.constraint(
                equalTo: content.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(
                equalTo: content.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(
                equalTo: content.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(
                equalTo: content.bottomAnchor, constant: -16),
            contentStack.widthAnchor.constraint(
                equalTo: visible.widthAnchor, constant: -32),

            photoView.heightAnchor.constraint(equalToConstant: 240),

            buyButton.leadingAnchor.constraint(
                equalTo: safe.leadingAnchor, constant: 16),
            buyButton.trailingAnchor.constraint(
                equalTo: safe.trailingAnchor, constant: -16),
            buyButton.bottomAnchor.constraint(
                equalTo: safe.bottomAnchor, constant: -16),
        ])
    }
}
```

- Окошко занимает место от верха до кнопки. Все четыре края заданы, на
  все четыре вопроса есть ответ.
- Столбик привязан к картине **всеми четырьмя** краями. Так прокрутка
  узнаёт, какой картина высоты: ровно по содержимому. Забудешь нижний
  край — прокручиваться не будет.
- Ширина столбика равна ширине окошка минус 32 (по 16 с каждой стороны).
  Без этой строки описание вытянулось бы в одну длинную строку вбок.

Запусти с крупным шрифтом: описание прокручивается, кнопка на месте.
Верни обычный размер — всё как в макете. Там же, в Environment Overrides,
включи Appearance → Dark. Тёмная тема работает, хотя мы не написали для
неё ни строчки: помогли цвета по роли.

Последняя проверка — длинный текст. Впиши в `infoLabel.text` описание на
десять строк. Оно прокручивается, кнопка стоит.

## У6.8 Что мы сейчас сделали

Посмотри на готовый файл. В нём почти нет «программирования»: ни циклов,
ни расчётов. Есть три списка — что, в чём и где. Поэтому собрать экран
кодом может и тот, кто программирует недавно. Главная работа была
сделана на бумаге, в уроке 4.

**Упражнение 8.** Дизайнер просит добавить под описанием серую мелкую
строку «Объём 300 мл». Какие методы изменятся? Сколько правил Auto Layout
добавится?

## Ответ к упражнению

**8.** Новое свойство `volumeLabel`; в `configureViews` — текст, шрифт
`.footnote` и цвет `.secondaryLabel`; в `buildTree` — одна строка
`contentStack.addArrangedSubview(volumeLabel)` после `infoLabel`. Новых
правил ноль: место даст столбик.

## Что мы выучили

- Экран собирают тремя методами: вид, дерево, правила. Запускают после
  каждого изменения.
- Цвета и шрифты бери по роли, тогда тёмная тема и крупный текст
  заработают сами.
- Высоту столбика не задают, она складывается из содержимого.
- У прокрутки два размера: окошко и содержимое. Содержимое привязывают
  всеми четырьмя краями и задают ему ширину окошка.
- Экран не готов, пока не проверен крупным шрифтом и длинным текстом.

## Apple Developer Documentation

- [contentLayoutGuide](https://developer.apple.com/documentation/uikit/uiscrollview/contentlayoutguide) и [frameLayoutGuide](https://developer.apple.com/documentation/uikit/uiscrollview/framelayoutguide) — содержимое и окошко прокрутки.
- [UIButton.Configuration](https://developer.apple.com/documentation/uikit/uibutton/configuration-swift.struct) — готовые виды кнопок.
- [UIFont.TextStyle](https://developer.apple.com/documentation/uikit/uifont/textstyle) — шрифты по роли.

→ [Урок 7. Оживляем: нажатия, данные, второй экран](./00g-start-actions.md)
