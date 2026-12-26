# Глава 47. UIKit и SwiftUI вместе

В вакансиях часто стоят оба слова. SwiftUI — другой набор Apple для
интерфейса, моложе UIKit. Выбирать один на всю жизнь не нужно: их кладут
друг в друга. В этой главе — как это сделать, чтобы не потеряться.

## 47.1 В чём разница

В UIKit ты **командуешь**: создай надпись, положи сюда, поменяй текст.
В SwiftUI **описываешь**: «при таком значении экран выглядит так», а
обновляет он себя сам.

```swift
// UIKit
label.text = "Нажато: \(count)"      // не забудь вызвать после изменения

// SwiftUI
Text("Нажато: \(count)")             // обновится само
```

Ещё одно отличие важно для этой книги. Экран SwiftUI — **структура**, а не
класс. Лестницы наследования, как `UIButton : UIControl : UIView`, у него
нет.

## 47.2 SwiftUI внутри UIKit

Возьмём экран на SwiftUI:

<!-- file: Deep/CounterView.swift -->
```swift
import SwiftUI

struct CounterView: View {

    let onDone: (Int) -> Void
    @State private var count = 0

    var body: some View {
        VStack(spacing: 16) {
            Text("Нажато: \(count)")
                .font(.title2)
            Button("Прибавить") { count += 1 }
                .buttonStyle(.borderedProminent)
            Button("Готово") { onDone(count) }
        }
        .padding()
    }
}
```

- `body` описывает экран. `VStack` — столбик, как вертикальный `UIStackView`.
- `@State` значит «при изменении перерисуй».
- `onDone` — замыкание. Так экран сообщает результат наружу, ровно как в
  уроке 7.

`UINavigationController` принимает только view controller'ы, а
`CounterView` — структура. Нужен переходник: **`UIHostingController`**. Это
наследник `UIViewController`, внутри которого живёт SwiftUI.

<!-- file: Deep/HostingScreen.swift -->
```swift
import SwiftUI
import UIKit

final class HostingScreen: UIViewController {

    private let label = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIKit"
        view.backgroundColor = .systemBackground
        label.text = "Счёт: 0"
        let button = UIButton(configuration: .filled(), primaryAction:
            UIAction(title: "Открыть SwiftUI") { [weak self] _ in
                self?.openCounter()
            })
        let stack = UIStackView(arrangedSubviews: [label, button])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    func openCounter() {
        let counter = CounterView { [weak self] result in
            self?.label.text = "Счёт: \(result)"
            self?.navigationController?.popViewController(animated: true)
        }
        let screen = UIHostingController(rootView: counter)
        screen.title = "SwiftUI"
        navigationController?.pushViewController(screen, animated: true)
    }
}
```

Дальше `screen` — обычный экран: его можно открыть через `push` или
`present`, сделать вкладкой.

![Экран UIKit и открытый из него экран SwiftUI](../images/deep/swiftui.png){width=58%}

## 47.3 Кусочек SwiftUI на экране UIKit

Нужен не весь экран, а карточка. Тогда hosting controller кладём **внутрь**
своего экрана как дочерний. Это три шага, и порядок важен:

```swift
let child = UIHostingController(rootView: CounterView { _ in })

addChild(child)                       // 1. я твой родитель
view.addSubview(child.view)           // 2. кладу твой view к себе
// здесь constraints для child.view
child.didMove(toParent: self)         // 3. готово, ты на месте
```

Забудешь `addChild` — картинка появится, но экран не получит события о
появлении и повороте. Почему так, разобрано в главе 6.

Для ячейки есть путь короче — с iOS 16:

```swift
cell.contentConfiguration = UIHostingConfiguration {
    Label("Уведомления", systemImage: "bell")
}
```

## 47.4 UIKit внутри SwiftUI

Обратная задача: экран на SwiftUI, а нужен наш `RatingControl` из главы 44.
Переходник называется **`UIViewRepresentable`**.

<!-- file: Deep/RatingView.swift -->
```swift
import SwiftUI
import UIKit

struct RatingView: UIViewRepresentable {

    @Binding var value: Int

    func makeUIView(context: Context) -> RatingControl {
        let control = RatingControl()
        control.addAction(UIAction { action in
            guard let control = action.sender as? RatingControl else { return }
            value = control.value               // из UIKit в SwiftUI
        }, for: .valueChanged)
        return control
    }

    func updateUIView(_ control: RatingControl, context: Context) {
        control.value = value                   // из SwiftUI в UIKit
    }
}
```

- **`makeUIView`** вызывается один раз: создай и настрой.
- **`updateUIView`** вызывается при каждом изменении: перенеси новые
  значения. Создавать здесь ничего нельзя.
- **`@Binding`** — ссылка на чужое значение: и прочитать, и поменять.

**Упражнение 47.1.** Почему из `updateUIView` нельзя вызвать
`sendActions(for: .valueChanged)`?

## 47.5 Что выбрать

| Ситуация | Выбор |
|---|---|
| новый проект с iOS 17+ | чаще SwiftUI, сложные места на UIKit |
| большой старый проект | UIKit, новые экраны можно на SwiftUI |
| виджеты | только SwiftUI (глава 42) |
| нужен полный контроль над списком, текстом, жестами | UIKit |

UIKit не пропадёт: на нём миллионы строк рабочего кода, и он нужен там,
где SwiftUI не хватает.

## Ответы к упражнениям

**47.1.** `updateUIView` работает, пока SwiftUI обновляет экран. Событие в этот
момент попробует записать `value` обратно, а менять состояние во время
обновления нельзя: SwiftUI выдаст предупреждение. И по смыслу событие значит
«человек нажал», а здесь значение пришло из программы.

## Что мы выучили

- `UIHostingController` кладёт SwiftUI в UIKit.
- `UIViewRepresentable` кладёт UIKit в SwiftUI.
- Дочерний экран: `addChild`, `addSubview`, `didMove(toParent:)`.
- Результат наружу отдаём замыканием или через `@Binding`.

## Apple Developer Documentation

- [`UIHostingController`](https://developer.apple.com/documentation/swiftui/uihostingcontroller) — SwiftUI внутри view controller.
- [`UIHostingConfiguration`](https://developer.apple.com/documentation/swiftui/uihostingconfiguration) — SwiftUI внутри ячейки.
- [`UIViewRepresentable`](https://developer.apple.com/documentation/swiftui/uiviewrepresentable) — UIKit внутри SwiftUI.

→ [Глава 48. Сайт, файлы, календарь, перетаскивание](./74-deep-system-screens.md)
