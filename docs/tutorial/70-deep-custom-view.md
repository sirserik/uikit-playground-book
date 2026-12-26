# Глава 44. Свой view и свой контрол

До сих пор мы собирали экраны из готовых классов. Иногда готового нет:
нужен рейтинг звёздами, круговая диаграмма, необычный переключатель. Тогда
пишут свой класс.

В этой главе сделаем две вещи: диаграмму, которая рисует себя сама, и
рейтинг из пяти звёзд, который сообщает о нажатии, как настоящая кнопка.

**Куда писать код части VI.** Он не зависит от большого проекта. Положи его
в проект `Kofe` из уроков «Старт», в новую папку `Deep`: один класс — один
файл. Чтобы увидеть экран главы, поставь его первым в `SceneDelegate`:

```swift
        let firstScreen = CustomViewScreen()
```

В главах 46 и 49 две функции возвращают готовый контейнер:
`makeSplitScreen()` и `makeTabs()`. Их результат ставь прямо в
`window.rootViewController`, без `UINavigationController`.

## 44.1 От кого наследоваться

Вспомни лестницу из урока 1: `UIButton : UIControl : UIView`. Чем выше
ступень, тем меньше умеет класс. Бери самую верхнюю, которой хватает.

| Что нужно | Родитель |
|---|---|
| собрать вместе несколько готовых view | `UIView` |
| нарисовать фигуру | `UIView` |
| сообщать о нажатии или новом значении | `UIControl` |
| кнопка с необычным видом | готовая `UIButton` с `configuration` |

Последняя строка важна. Наследовать `UIButton` ради цвета и скругления не
нужно: это делает `UIButton.Configuration` (глава 0).

## 44.2 View, который рисует себя

Диаграмма показывает долю: серый круг и цветной сектор поверх.

<!-- file: Deep/PieView.swift -->
```swift
import UIKit

final class PieView: UIView {

    var fraction: CGFloat = 0 {          // от 0 до 1
        didSet { setNeedsDisplay() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        contentMode = .redraw
    }

    required init?(coder: NSCoder) { fatalError("Создаётся только из кода") }

    override func draw(_ rect: CGRect) {
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2

        UIColor.systemGray5.setFill()
        UIBezierPath(arcCenter: center, radius: radius,
                     startAngle: 0, endAngle: 2 * .pi, clockwise: true).fill()

        let start = -CGFloat.pi / 2      // 12 часов
        let slice = UIBezierPath()
        slice.move(to: center)
        slice.addArc(withCenter: center, radius: radius,
                     startAngle: start,
                     endAngle: start + 2 * .pi * fraction,
                     clockwise: true)
        slice.close()
        tintColor.setFill()
        slice.fill()
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: 120, height: 120)
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        setNeedsDisplay()
    }
}
```

Читаем по частям.

- **`draw(_:)`** — метод, в котором view рисует своё содержимое. Ты его
  только переписываешь. **Вызывать самому нельзя**: его зовёт UIKit, когда
  view пора перерисовать.
- **`setNeedsDisplay()`** — просьба: «я изменился, перерисуй». Рисование
  случится чуть позже, один раз, даже если попросить десять раз подряд.
  Поэтому просьба стоит в `didSet` у `fraction`.
- **`UIBezierPath`** — контур. Сначала ведём перо (`move`, `addArc`,
  `close`), потом заливаем (`fill`).
- **Углы.** Ноль — это «3 часа», дальше по часовой стрелке. Полный круг —
  `2 * .pi`. Чтобы начать с 12 часов, отнимаем четверть круга: `-.pi / 2`.
  Четверть (0,25) займёт `2 * .pi * 0.25`, то есть от 12 до 3 часов.
- **`contentMode = .redraw`** — «размер изменился — нарисуй заново». По
  умолчанию UIKit растягивает старый рисунок, и круг стал бы овалом.
- **`intrinsicContentSize`** — собственный размер (урок 5). Благодаря ему
  диаграмму можно положить в стек и не задавать ширину с высотой.
- **`tintColorDidChange()`** — цвет акцента сменился, перерисовываем.

Фон `.clear` обязателен: view, который рисует себя в `draw`, без него
получит чёрный прямоугольник вокруг круга.

> **Когда рисовать, а когда нет.** Прямоугольник, скругление, рамка, тень
> рисования не требуют: хватает `backgroundColor` и `layer`. Если фигуру
> нужно плавно анимировать, бери `CAShapeLayer` (глава 36): `draw` на
> каждый кадр рисовал бы всё заново.

**Упражнение 44.1.** Что нарисуется при `fraction = 1.5`? Исправь класс,
чтобы лишнее не проходило.

## 44.3 Контрол, который сообщает о нажатии

Рейтинг — пять звёзд. Нажал на третью — оценка 3. Экран должен об этом
узнать так же, как узнаёт о `UISwitch`: через событие `.valueChanged`.
Значит, родитель — `UIControl`.

<!-- file: Deep/RatingControl.swift -->
```swift
import UIKit

final class RatingControl: UIControl {

    var value = 0 {
        didSet { updateStars() }
    }

    private let stack = UIStackView()
    private var stars: [UIImageView] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        for _ in 1...5 {
            let star = UIImageView()
            star.contentMode = .center
            stars.append(star)
            stack.addArrangedSubview(star)
        }
        stack.distribution = .fillEqually
        stack.isUserInteractionEnabled = false     // касания ловим мы
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
        isAccessibilityElement = true
        accessibilityLabel = "Оценка"
        accessibilityTraits = .adjustable
        updateStars()
    }

    required init?(coder: NSCoder) { fatalError("Создаётся только из кода") }

    override var intrinsicContentSize: CGSize {
        CGSize(width: 220, height: 44)
    }

    private func updateStars() {
        for (index, star) in stars.enumerated() {
            let name = index < value ? "star.fill" : "star"
            star.image = UIImage(systemName: name)
        }
        accessibilityValue = "\(value) из 5"
    }
}
```

Пока это картинка: звёзды видны, нажатий нет. Обрати внимание на
`addSubview(stack)`. Во view controller мы писали `view.addSubview`, а
здесь просто `addSubview`: класс **сам** и есть view (урок 2).

Теперь касания. У `UIControl` для них есть четыре метода: начали, ведём,
закончили, отменили. Нам хватит первых двух.

<!-- file: Deep/RatingControl+Touch.swift -->
```swift
import UIKit

extension RatingControl {

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        pick(at: touch.location(in: self).x)
        return true                      // да, следим за пальцем дальше
    }

    override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        pick(at: touch.location(in: self).x)
        return true
    }

    private func pick(at x: CGFloat) {
        let starWidth = bounds.width / 5
        let number = Int(x / starWidth) + 1
        setByUser(min(max(number, 1), 5))
    }

    private func setByUser(_ newValue: Int) {
        guard newValue != value else { return }
        value = newValue
        sendActions(for: .valueChanged)  // сообщаем всем, кто подписан
    }

    // VoiceOver: свайп вверх и вниз по контролу
    override func accessibilityIncrement() { setByUser(min(value + 1, 5)) }
    override func accessibilityDecrement() { setByUser(max(value - 1, 1)) }
}
```

Посчитаем `pick` на числах. Ширина контрола 220, звезда занимает
220 / 5 = 44 точки. Палец на `x = 100`: 100 / 44 = 2,27, целая часть 2,
плюс 1 — третья звезда. Верно: она занимает место от 88 до 132.

Палец можно увести за край: `x = 230` дал бы шестую звезду. Для этого
`min` и `max` держат номер от 1 до 5.

**`sendActions(for: .valueChanged)`** — главная строка. Метод достался от
`UIControl`. Он вызывает всё, что подписано через `addAction`. Зовём его
только при действии **человека**. Если экран сам присвоит `value = 4`,
события не будет — так ведут себя все контролы Apple.

**`isUserInteractionEnabled = false`** у стека нужен, чтобы касание
доставалось контролу. Иначе оно ушло бы в стек, лежащий сверху (как ищут
view под пальцем — глава 0).

## 44.4 Пользуемся как готовым

<!-- file: Deep/CustomViewScreen.swift -->
```swift
import UIKit

final class CustomViewScreen: UIViewController {

    private let pie = PieView()
    private let rating = RatingControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Свои view"
        view.backgroundColor = .systemBackground

        rating.tintColor = .systemOrange
        rating.addAction(UIAction { [weak self] _ in
            self?.showRating()
        }, for: .valueChanged)

        let stack = UIStackView(arrangedSubviews: [pie, rating])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 32
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])

        rating.value = 3
        showRating()
    }

    private func showRating() {
        pie.fraction = CGFloat(rating.value) / 5
    }
}
```

![Диаграмма и рейтинг](../images/deep/custom-view.png){width=28%}

Экран не знает, что внутри рейтинга. Он пишет `addAction` и `value` — те же
слова, что для `UISwitch`. Ради этого мы и наследовали `UIControl`.

**Упражнение 44.2.** Убери `sendActions` и нажми на звезду. Что изменится
на экране, а что нет? Почему?

## Ответы к упражнениям

**44.1.** Полтора оборота закрасят весь круг, и доля 1,5 станет неотличима
от 1. Ограничь значение перед рисованием:
`let part = min(max(fraction, 0), 1)` — и дальше используй `part`.

**44.2.** Звёзды закрасятся: их обновляет `didSet` внутри контрола.
Диаграмма останется прежней: экран о нажатии не узнает, ведь сообщить ему
больше некому.

## Что мы выучили

- Рисуешь или собираешь — наследуй `UIView`. Сообщаешь о действии —
  `UIControl`.
- `draw(_:)` пишем, но не вызываем. Просим через `setNeedsDisplay()`.
- `intrinsicContentSize` даёт своему view собственный размер.
- `sendActions(for: .valueChanged)` — только на действие человека.
- Свой контрол обязан работать с VoiceOver: подпись, значение, `.adjustable`.

## Apple Developer Documentation

- [`draw(_:)`](https://developer.apple.com/documentation/uikit/uiview/draw(_:)) — рисование содержимого view.
- [`UIBezierPath`](https://developer.apple.com/documentation/uikit/uibezierpath) — контуры.
- [`UIControl`](https://developer.apple.com/documentation/uikit/uicontrol) — события и слежение за касанием.

→ [Глава 45. Список на `UICollectionView`](./71-deep-collection-list.md)
