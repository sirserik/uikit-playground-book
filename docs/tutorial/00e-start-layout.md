# Урок 5. Где стоит элемент: Auto Layout

План экрана готов. Прежде чем собирать его целиком, поставим на экран
**одну** надпись и разберёмся, как UIKit решает, где ей быть. Кто понял
одну надпись, поставит и двадцать.

## У5.1 Надпись есть, а на экране пусто

Добавим название в `ProductViewController`:

```swift
final class ProductViewController: UIViewController {

    private let nameLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Кофейня"
        view.backgroundColor = .systemBackground

        nameLabel.text = "Капучино"
        view.addSubview(nameLabel)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print(nameLabel.frame)
    }
}
```

`private let nameLabel = UILabel()` — надпись создаётся вместе с экраном и
хранится в его свойстве, чтобы до неё можно было дотянуться из любого
метода. `private` — «видно только внутри этого класса».

Запусти. Экран пуст, хотя надпись создана и положена. Причину напечатал
`print`:

```
(0.0, 0.0, 0.0, 0.0)
```

**`frame`** — место и размер внутри внешнего view: отступ слева, отступ
сверху, ширина, высота. У нас четыре нуля. Мы сказали, **в чём** лежит
надпись, но не сказали **где**.

![Пустой экран, надпись без места, надпись на месте](../images/start/steps-1-3.png){width=78%}

## У5.2 Правила вместо чисел

Можно написать числа: `nameLabel.frame = CGRect(x: 16, y: 129, …)`. Они
подойдут ровно одному телефону. На другом экране, при повороте, при
крупном шрифте всё поедет.

Поэтому пишут не числа, а **правила**: «верх надписи — на 16 ниже верха
экрана». Числа UIKit посчитает сам, для каждого телефона свои. Это и есть
**Auto Layout**, «автоматическая раскладка». Одно правило называется
**constraint** (констрейнт, ограничение).

```swift
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(
                equalTo: safe.leadingAnchor, constant: 16),
        ])
```

Добавь это в конец `viewDidLoad` и запусти снова. Надпись на месте, а
`print` показывает `(16.0, 129.0, 76.66666666666667, 20.333333333333332)`,
то есть примерно 77 на 20 точек.

По одной строке:

- **`translatesAutoresizingMaskIntoConstraints = false`** — длинное имя с
  простым смыслом: «правила для этого view напишу я, свои не добавляй».
  Без этой строки UIKit считает, что место уже задано через `frame`, то
  есть нулями, и надпись не появится. Мы проверили: снова
  `(0, 0, 0, 0)`.
- **`safeAreaLayoutGuide`** — «безопасная зона»: часть экрана, которую не
  закрывают вырез камеры, полоса навигации и линия Home внизу. Отступы
  меряй от неё, а не от края `view`.
- **`topAnchor`, `leadingAnchor`** — якоря, то есть края. `top` — верх,
  `bottom` — низ, `leading` — начало строки, `trailing` — конец.
- **`activate([...])`** — включить правила. Написанное, но не включённое
  правило ничего не делает.

Одно правило читается как предложение:

| `nameLabel.topAnchor` | `.constraint(equalTo:` | `safe.topAnchor` | `constant: 16)` |
|---|---|---|---|
| верх надписи | равен | верху безопасной зоны | плюс 16 |

> **Почему `leading`, а не `left`.** В русском и английском начало строки
> слева, в арабском и иврите — справа. С `leading` экран для них
> перевернётся сам.

## У5.3 Почему отступ справа — с минусом

С этого места и до конца урока код только читаем, набирать его не нужно. В
нём имена из плана урока 4, а сами элементы создадим в уроке 6.

Числа растут **вправо и вниз**. Левый край «плюс 16» — это на 16 правее,
то есть внутрь экрана. А правый край внутрь — это левее, значит минус:

```swift
contentStack.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
contentStack.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
```

То же с низом: `bottomAnchor … constant: -16`. Забыл минус — элемент
вылезет за край на 16 точек. Самая частая опечатка в Auto Layout.

## У5.4 Четыре вопроса к каждому элементу

UIKit должен знать про каждый элемент четыре числа. Спрашивай себя:

1. Где он **по горизонтали**?
2. Где он **по вертикали**?
3. Какой он **ширины**?
4. Какой он **высоты**?

Для надписи мы ответили только на первые два. Почему хватило? Потому что
надпись **сама знает свой размер**: столько, сколько занимает текст.
Такой «собственный размер» (`intrinsicContentSize`) есть не у всех:

| Знает свой размер | Не знает, скажи сам |
|---|---|
| `UILabel`, `UIButton`, `UISwitch`, `UIStepper` | пустой `UIView`, `UIScrollView`, `UITableView` |
| `UIImageView` — по размеру картинки | `UIImageView` без картинки |
| `UITextField` — высоту; ширину задай сам | |

На вопросы 3 и 4 отвечают по-разному:

- числом: `heightAnchor.constraint(equalToConstant: 240)`;
- двумя краями: заданы и левый, и правый — ширина получится сама;
- никак, если элемент знает размер сам.

Больше ничего в Auto Layout для простых экранов не нужно. Элемент пропал
или стоит не там — пройди по четырём вопросам. На один из них нет ответа.

## У5.5 `UIStackView` отвечает на вопросы за тебя

Писать по четыре ответа для каждой из шести надписей утомительно. Для
этого и нужны коробки из урока 4. Стек сам ставит правила для всего, что
в нём лежит, и вопросы остаются только к самому стеку.

```swift
contentStack.axis = .vertical
contentStack.spacing = 16
contentStack.addArrangedSubview(photoView)
contentStack.addArrangedSubview(titleRow)
```

- `axis` — направление: `.vertical` столбик, `.horizontal` строка.
- `spacing` — промежуток между соседями.
- `alignment` — как прижать **поперёк** направления. По умолчанию `.fill`:
  в столбике все растянуты на полную ширину.
- `addArrangedSubview` — «положи и расставь». Именно он, а не `addSubview`:
  второй положит элемент, но расставлять не станет.

Для содержимого стека `translatesAutoresizingMaskIntoConstraints = false`
писать не нужно, он сделает это сам. А вот для самого стека — нужно: его
место задаёшь ты.

## У5.6 Кто растянется, а кто сожмётся

В строке лежат название и цена. Ширина строки 361 точка, текстам нужно
меньше. Кому достанется лишнее? А если название длинное и места не
хватает — кого обрезать?

![Без подсказки: цена прилипла к названию, а рядом с длинным названием обрезана](../images/start/steps-4.png){width=52%}

Обе надписи для UIKit равны, и он решает сам. Выходит плохо: слева цена
стоит вплотную к названию вместо правого края, справа от неё осталась
одна цифра. Нужно подсказать, кто важнее. Для этого у каждого view есть
две «силы» от 1 до 1000:

- **content hugging** — «не растягивай меня». Чем больше число, тем
  крепче элемент обнимает своё содержимое. Обычно 250.
- **content compression resistance** — «не сжимай меня». Чем больше
  число, тем сильнее он сопротивляется. Обычно 750.

Цена должна занимать ровно столько, сколько нужно, и не ужиматься
никогда:

```swift
        priceLabel.setContentHuggingPriority(.required, for: .horizontal)
        priceLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
```

`.required` — это 1000, «обязательно». `for: .horizontal` — речь только о
ширине. Теперь лишнее место достаётся названию, а длинное название
переносится на вторую строку, потому что у него `numberOfLines = 0`
(«сколько угодно строк»; по умолчанию строка одна).

![С подсказкой: цена справа и всегда видна целиком](../images/start/steps-5.png){width=52%}

Запомни вопросом: **«кто в этой строке должен остаться своего
размера?»** Ему и ставь обе силы повыше. Обычно это цена, значок, кнопка,
переключатель.

## У5.7 Три поломки, которые увидишь первыми

**Приложение упало на `activate`.** В консоли — длинный текст, в нём
ключевые слова `no common ancestor`:

```
Unable to activate constraint with anchors … because they have no
common ancestor. Does the constraint or its anchors reference items
in different view hierarchies? That's illegal.
```

«У них нет общего предка». Слово «предок» здесь — про вложенность, а не
про наследование. Правило связывает надпись с экраном, а надпись в экран
ещё не положили. Вот почему в уроке 4 дерево идёт раньше правил: сначала
`addSubview`, потом `activate`.

**`Unable to simultaneously satisfy constraints`** — «не могу выполнить все
правила сразу». Правила спорят: одно велит ширину 100, другое 200.
Приложение не падает, UIKit выбросит одно из них и продолжит. Внизу
сообщения, после слов `Will attempt to recover by breaking constraint`,
написано, какое именно. Найди спорящую пару и убери лишнее. Частая
причина — забытое `translatesAutoresizingMaskIntoConstraints = false`.

**Элемента не видно, ошибок нет.** Проверь по порядку: положен ли он
(`addSubview`), отвечено ли на четыре вопроса, не белый ли он на белом.
Увидеть всё дерево можно в Xcode: запусти приложение и нажми кнопку Debug
View Hierarchy в нижней панели. Экран разложится на слои, как стопка
листов.

**Упражнение 6.** Поставь надпись точно в центр экрана. Подсказка: есть
якоря `centerXAnchor` и `centerYAnchor`. Сколько правил нужно и почему
столько?

**Упражнение 7.** Цветной квадрат: `UIView` с фоном `.systemOrange`, 100 на
100, по центру экрана. Сколько правил теперь?

## Ответы к упражнениям

**6.** Два: `nameLabel.centerXAnchor` равен `view.centerXAnchor`,
`nameLabel.centerYAnchor` равен `view.centerYAnchor`. Ширину и высоту
надпись знает сама.

**7.** Четыре: центр по горизонтали, центр по вертикали, ширина 100,
высота 100. Пустой `UIView` своего размера не знает.

```swift
let box = UIView()
box.backgroundColor = .systemOrange
box.translatesAutoresizingMaskIntoConstraints = false
view.addSubview(box)
NSLayoutConstraint.activate([
    box.centerXAnchor.constraint(equalTo: view.centerXAnchor),
    box.centerYAnchor.constraint(equalTo: view.centerYAnchor),
    box.widthAnchor.constraint(equalToConstant: 100),
    box.heightAnchor.constraint(equalToConstant: 100),
])
```

## Что мы выучили

- `addSubview` говорит, **в чём** лежит элемент, правила — **где** он
  стоит.
- Порядок: `translates… = false`, `addSubview`, `activate`.
- У каждого элемента четыре вопроса: место по горизонтали, по вертикали,
  ширина, высота. Надпись и кнопка последние два знают сами.
- Отступ справа и снизу пишется с минусом.
- Стек расставляет содержимое сам; добавляй через `addArrangedSubview`.
- Hugging — «не растягивай», compression resistance — «не сжимай».

## Apple Developer Documentation

- [NSLayoutConstraint](https://developer.apple.com/documentation/uikit/nslayoutconstraint) — правило раскладки.
- [safeAreaLayoutGuide](https://developer.apple.com/documentation/uikit/uiview/safearealayoutguide) — безопасная зона.
- [setContentHuggingPriority(_:for:)](https://developer.apple.com/documentation/uikit/uiview/setcontenthuggingpriority(_:for:)) — «не растягивай меня».

→ [Урок 6. Собираем экран по плану](./00f-start-screen.md)
