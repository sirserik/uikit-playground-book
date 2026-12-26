# Урок 7. Оживляем: нажатия, данные, второй экран

Экран красивый, но мёртвый: кнопка ничего не делает, а капучино записан
прямо в коде. В этом уроке экран начнёт получать данные снаружи, считать
сумму и возвращать результат. А перед ним появится список напитков.

![Меню, экран напитка и тёмная тема](../images/start/final.png){width=78%}

## У7.1 Данные отдельно от экрана

Сейчас в `configureViews` написано `nameLabel.text = "Капучино"`. Для
второго напитка пришлось бы копировать весь экран. Вынесем данные. Новый файл `Drink.swift` (File → New
→ File from Template… → Swift File):

```swift
struct Drink {
    let name: String
    let price: Int
    let info: String
    let symbolName: String
}

extension Drink {
    static let menu = [
        Drink(name: "Капучино", price: 1200,
              info: "Эспрессо, горячее молоко и плотная молочная пенка.",
              symbolName: "cup.and.saucer.fill"),
        Drink(name: "Холодный кофе", price: 1500,
              info: "Эспрессо со льдом и холодным молоком.",
              symbolName: "takeoutbag.and.cup.and.straw.fill"),
        Drink(name: "Травяной чай", price: 800,
              info: "Мята, чабрец и мелисса. Без кофеина.",
              symbolName: "leaf.fill"),
    ]
}
```

- `struct Drink` — описание напитка: четыре значения. **Структура** похожа
  на класс, но без наследования. Для данных берут её.
- `extension Drink` — добавка к типу. Положили в неё готовое меню.
- `static let menu` — свойство самого типа, а не отдельного напитка.
  Пишется `Drink.menu`.

Обрати внимание: `import UIKit` не нужен. Напиток не знает, что его будут
показывать на экране. Это хороший признак: завтра те же данные придут с
сервера, и экран менять не придётся.

## У7.2 Экран получает напиток через `init`

Может ли экран напитка существовать без напитка? Нет, ему нечего
показать. Значит, напиток нужно требовать **при создании**. Код создания
называется **инициализатор** и пишется словом `init`.

В начало `ProductViewController` добавь:

```swift
    private let drink: Drink
    private var quantity = 1
```

А перед `viewDidLoad`:

```swift
    init(drink: Drink) {
        self.drink = drink
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Экран создаётся только из кода")
    }
```

Порядок внутри `init` важен, и его проверяет компилятор:

1. `self.drink = drink` — сначала заполни **своё**. `self.drink` — свойство
   экрана, просто `drink` — то, что передали в скобках.
2. `super.init(nibName: nil, bundle: nil)` — потом дай родителю,
   `UIViewController`, создать его часть. Два `nil` значат «файла с
   нарисованным экраном нет».

Поменяешь местами — ошибка `property 'self.drink' not initialized at
super.init call`: «свойство не заполнено к моменту вызова `super.init`».

Второй инициализатор, `init?(coder:)`, нужен storyboard. Swift требует его
написать, раз мы добавили свой. Storyboard у нас нет, поэтому внутри
честное «так нельзя». Вызван он не будет никогда.

Теперь в `configureViews` вместо готовых слов подставь напиток:

```swift
        title = drink.name
```

```swift
        photoView.image = UIImage(systemName: drink.symbolName)
```

```swift
        nameLabel.text = drink.name
```

```swift
        priceLabel.text = "\(drink.price) ₸"
```

```swift
        infoLabel.text = drink.info
```

`"\(…)"` внутри кавычек вставляет значение в текст.

Проект сейчас **не соберётся**, и это нормально: в `SceneDelegate` экран
создаётся без напитка. Исправь там строку:

```swift
        let firstScreen = ProductViewController(drink: Drink.menu[0])
```

`Drink.menu[0]` — первый напиток из меню, счёт идёт с нуля. Запусти. Экран
выглядит как раньше, но данные пришли снаружи.

## У7.3 Свой view: количество

Строка «Количество» с плюсом и минусом — тот самый кусок, для которого в
уроке 4 решили завести класс. Вопрос из урока 1: чей он наследник? Его
видно на экране, значит, `UIView`. Новый файл `QuantityView.swift`:

```swift
import UIKit

final class QuantityView: UIView {

    var onChange: ((Int) -> Void)?

    var value = 1 {
        didSet {
            label.text = "Количество: \(value)"
            stepper.value = Double(value)
        }
    }

    private let label = UILabel()
    private let stepper = UIStepper()

    override init(frame: CGRect) {
        super.init(frame: frame)

        label.font = .preferredFont(forTextStyle: .body)
        stepper.minimumValue = 1
        stepper.maximumValue = 10
        stepper.addAction(UIAction { [weak self] _ in
            self?.stepperChanged()
        }, for: .valueChanged)

        let row = UIStackView(arrangedSubviews: [label, stepper])
        row.axis = .horizontal
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor),
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("QuantityView создаётся только из кода")
    }

    private func stepperChanged() {
        value = Int(stepper.value)
        onChange?(value)
    }
}
```

Узнаёшь? Это тот же экран в миниатюре: вид, дерево, правила. Только
наследник `UIView`, поэтому:

- собирают его не в `viewDidLoad` (такого метода у `UIView` нет), а в
  `init(frame:)`;
- пишут `addSubview(row)` без `view.`: он сам и есть комната;
- якоря тоже свои: `topAnchor`, а не `view.topAnchor`.

Новое — две вещи.

**`didSet`** — код, который выполнится каждый раз **после** изменения
свойства. Присвоили `value = 3` — надпись и степпер обновились сами.

**`onChange`** — способ сообщить наружу. Тип `((Int) -> Void)?` читается
справа налево: может быть пустым (`?`), а если нет — это функция, которая
принимает число и ничего не возвращает. `QuantityView` не знает, кто его
слушает и что посчитает. Он говорит: «стало три», а дальше не его дело.
Поэтому его можно поставить на любой экран.

**Замыкание** — функция без имени, записанная прямо в фигурных скобках. Её
можно положить в свойство и вызвать позже. Ты уже видел такую запись у
кнопок. Читается она так:

```text
{ newValue in  print(newValue) }
  что пришло   что с этим сделать
```

Слева от `in` — имя того, что пришло, справа — действия. `_` вместо имени
значит «пришло, но мне не нужно». Приставку `[weak self]` разберём в У7.4.

## У7.4 Нажатия и `render`

В `ProductViewController` добавь свойство
`private let quantityView = QuantityView()`, положи его в столбик после
описания (`contentStack.addArrangedSubview(quantityView)`), а строку с
заголовком кнопки из `configureViews` убери. Заголовок теперь меняется,
и писать его будет один метод, `render()`. Метода `addToCart` пока нет, он
появится в У7.6. Чтобы проект собирался уже сейчас, добавь пустой:

```swift
    private func addToCart() { }
```

Теперь два новых метода:

```swift
    // 4. Что происходит по нажатию
    private func connectActions() {
        quantityView.onChange = { [weak self] newValue in
            self?.quantity = newValue
            self?.render()
        }
        buyButton.addAction(UIAction { [weak self] _ in
            self?.addToCart()
        }, for: .touchUpInside)
    }
```

```swift
    // 5. Показать на экране то, что лежит в свойствах
    private func render() {
        quantityView.value = quantity
        let total = drink.price * quantity
        buyButton.configuration?.title = "В корзину · \(total) ₸"
    }
```

В `viewDidLoad` вызовов стало пять: к трём прежним добавились
`connectActions()` и `render()`. Запусти и понажимай «+»: сумма на кнопке
меняется.

Разберём, что происходит, когда человек нажимает «+»:

| Шаг | Кто | Что делает |
|---|---|---|
| 1 | `UIStepper` | сообщает: значение изменилось |
| 2 | `QuantityView` | пишет «Количество: 2» и вызывает `onChange(2)` |
| 3 | экран | записывает `quantity = 2` |
| 4 | экран | вызывает `render()` |
| 5 | `render` | пишет на кнопке «В корзину · 2400 ₸» |

Главная мысль урока — в шагах 3 и 4: **сначала меняем данные, потом
показываем их**. Экран не хранит правду, он её отображает. Все надписи,
которые зависят от количества, обновляются в одном месте, и забыть одну
из них нельзя.

**Зачем `[weak self]`.** Кнопка хранит своё действие, а экран хранит
кнопку. Если действие тоже крепко держит экран, получится круг: все
держат друг друга, и экран останется в памяти навсегда, даже когда его
закрыли. `weak` значит «помню, но не держу». Поэтому внутри и стоит знак
вопроса, `self?`: экрана может уже не быть. Правило простое: пишешь
`UIAction` внутри экрана — ставь `[weak self]`.

## У7.5 Список: `UITableView`

Меню — длинный список одинаковых строк, по таблице из урока 2 это
`UITableView`. Он наследует `UIScrollView`, поэтому прокрутка уже есть.
Новый файл `MenuViewController.swift`. Он соберётся в конце урока, когда у
экрана напитка появится `onAdd`:

```swift
import UIKit

final class MenuViewController: UIViewController {

    private let drinks = Drink.menu
    private var cartCount = 0
    private let tableView = UITableView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        buildTable()
        render()
    }

    private func buildTable() {
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "drink")
        tableView.dataSource = self
        tableView.delegate = self

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func render() {
        title = "Меню · в корзине \(cartCount)"
    }

    private func open(_ drink: Drink) {
        let screen = ProductViewController(drink: drink)
        screen.onAdd = { [weak self] quantity in
            self?.cartCount += quantity
            self?.render()
        }
        navigationController?.pushViewController(screen, animated: true)
    }
}
```

Собран он так же: положили и прибили за четыре края. Здесь края берём у
самого `view`, а не у безопасной зоны: список должен проезжать под
полосой навигации, отступы он учтёт сам.

Но откуда список узнает, что показывать? Он **спросит**. Свойство
`dataSource` — кто отвечает на вопросы о данных, `delegate` — кому сообщать
о событиях. В обоих случаях это наш экран, `self`. Осталось научить его
отвечать:

```swift
extension MenuViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        drinks.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "drink",
                                                 for: indexPath)
        let drink = drinks[indexPath.row]

        var content = cell.defaultContentConfiguration()
        content.text = drink.name
        content.secondaryText = "\(drink.price) ₸"
        content.image = UIImage(systemName: drink.symbolName)
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }
}

extension MenuViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        open(drinks[indexPath.row])
    }
}
```

Три метода — три разговора:

- «Сколько строк?» — `drinks.count`.
- «Дай строку номер 2» — берём ячейку, заполняем, возвращаем.
- «Нажали строку номер 2» — открываем напиток.

`dequeueReusableCell` — «дай свободную ячейку». Список не создаёт тысячу
ячеек на тысячу напитков. Их столько, сколько помещается на экране;
уехавшая вверх возвращается снизу с новым содержимым. Поэтому каждую
ячейку заполняем **целиком**, иначе на ней останется чужой текст.

`extension MenuViewController: UITableViewDataSource` — «экран обещает
уметь то, что нужно источнику данных». Это не второй родитель: родитель у
класса один, `UIViewController`, а обещаний может быть сколько угодно.

## У7.6 Туда и обратно

Самое интересное — метод `open` в меню:

- **Туда.** `ProductViewController(drink: drink)` — передали напиток при
  создании. `pushViewController` попросил навигацию показать экран.
- **Обратно.** `screen.onAdd = { … }` — оставили экрану «номер телефона»:
  когда добавят в корзину, позвони. Экран напитка звонит и закрывается.

В `ProductViewController` для этого нужны свойство и метод. Пустой
`addToCart` замени настоящим:

```swift
    var onAdd: ((Int) -> Void)?
```

```swift
    private func addToCart() {
        onAdd?(quantity)
        navigationController?.popViewController(animated: true)
    }
```

Экран напитка ничего не знает о меню. Меню знает о напитке. Связь в одну
сторону: завтра этот же экран откроют из поиска, и менять его не надо.

И последнее: первым теперь показываем меню. В `SceneDelegate` замени
одну строку:

```swift
        let firstScreen = MenuViewController()
```

Запусти. Открой капучино, поставь 3, нажми кнопку. Мы проверили этот путь
в симуляторе: на кнопке «В корзину · 3600 ₸», после возврата в заголовке
«Меню · в корзине 3».

**Упражнение 9.** Добавь в меню четвёртый напиток. Сколько файлов
пришлось изменить?

**Упражнение 10.** Что сломается, если в `connectActions` записать новое
количество, но не вызвать `render()`?

## Ответы к упражнениям

**9.** Один, `Drink.swift`. Ни меню, ни экран напитка не знают, сколько
напитков и каких.

**10.** Надпись покажет новое количество: её обновляет сам `QuantityView`. А
сумма на кнопке останется старой, её пишет только `render()`. При этом в
корзину уйдёт правильное количество: данные верны, врёт показ. Ошибку «на экране одно, в заказе другое» ищи именно
здесь.

## Что мы выучили

- Данные — отдельно, в `struct`; экран получает их через `init`.
- В `init`: сначала свои свойства, потом `super.init`.
- Свой view — наследник `UIView`: собирается в `init(frame:)`, наружу
  сообщает через замыкание.
- Нажали — поменяли данные — вызвали `render()`.
- `[weak self]` в действиях, чтобы экран не застрял в памяти.
- Список спрашивает `dataSource` и сообщает `delegate`.
- Вперёд данные идут через `init`, назад — через замыкание.

## Apple Developer Documentation

- [UIAction](https://developer.apple.com/documentation/uikit/uiaction) — действие кнопки.
- [UITableViewDataSource](https://developer.apple.com/documentation/uikit/uitableviewdatasource) — кто отвечает на вопросы списка.
- [pushViewController(_:animated:)](https://developer.apple.com/documentation/uikit/uinavigationcontroller/pushviewcontroller(_:animated:)) — открыть следующий экран.

→ [Урок 8. Сам: экран профиля](./00h-start-practice.md)
