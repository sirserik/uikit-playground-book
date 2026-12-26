# Глава 48. Сайт, файлы, календарь, перетаскивание

У iOS много готовых экранов и элементов. Здесь — четыре, которые просят
чаще всего: показать веб-страницу, выбрать файл, показать календарь с
отметками, перетащить картинку.

## 48.1 Показать сайт

Сначала реши, чей это сайт.

- **Чужая ссылка** (новость, документ) — `SFSafariViewController`. Готовый
  экран с адресом и кнопкой «Готово». Две строки кода.
- **Своя страница внутри приложения** — `WKWebView`. Это обычный view, без
  панелей, всё вокруг делаешь сам.

```swift
import SafariServices

let safari = SFSafariViewController(url: url)
present(safari, animated: true)
```

Свой вариант:

<!-- file: Deep/WebScreen.swift -->
```swift
import UIKit
import WebKit

final class WebScreen: UIViewController {

    private let url: URL
    private let webView = WKWebView()
    private let spinner = UIActivityIndicatorView(style: .large)

    init(url: URL) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("Создаётся только из кода") }

    override func loadView() {
        view = webView               // вся комната — это веб-страница
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        webView.navigationDelegate = self
        spinner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
        spinner.startAnimating()
        webView.load(URLRequest(url: url))
    }
}

extension WebScreen: WKNavigationDelegate {

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        spinner.stopAnimating()
        title = webView.title
    }

    func webView(_ webView: WKWebView,
                 didFailProvisionalNavigation navigation: WKNavigation!,
                 withError error: any Error) {
        spinner.stopAnimating()
        title = "Не удалось открыть"
    }

    func webView(_ webView: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: any Error) {
        spinner.stopAnimating()
    }
}
```

**`loadView()`** — новый для нас метод. В нём view controller получает свой
корневой `view`. Обычно мы его не трогаем, и UIKit даёт пустой `UIView`.
Здесь хотим, чтобы корнем сразу была веб-страница. `super.loadView()` в
таком случае **не** вызывают: иначе создастся лишний view.

Методов ошибки два. `didFailProvisionalNavigation` — страница не начала
открываться: нет сети или адрес не найден. `didFail` — связь оборвалась на
середине. Пиши оба, иначе спиннер будет крутиться вечно.

Страницы по `http://` iOS не откроет: нужен `https://`.

## 48.2 Выбрать файл

<!-- file: Deep/FileScreen.swift -->
```swift
import UIKit
import UniformTypeIdentifiers

final class FileScreen: UIViewController {

    let label = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Файл"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Открыть",
            primaryAction: UIAction { [weak self] _ in self?.pickFile() })

        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            label.leadingAnchor.constraint(
                equalTo: safe.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(
                equalTo: safe.trailingAnchor, constant: -16),
        ])
    }

    func pickFile() {
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: [.plainText])
        picker.delegate = self
        present(picker, animated: true)
    }
}

extension FileScreen: UIDocumentPickerDelegate {

    func documentPicker(_ controller: UIDocumentPickerViewController,
                        didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        let opened = url.startAccessingSecurityScopedResource()
        defer { if opened { url.stopAccessingSecurityScopedResource() } }
        do {
            label.text = try String(contentsOf: url, encoding: .utf8)
        } catch {
            label.text = "Не удалось прочитать файл"
        }
    }
}
```

Файл лежит вне приложения, и доступ к нему временный. Поэтому вокруг чтения
стоят две строки: `startAccessing…` — «впусти меня», `stopAccessing…` —
«я закончил». `defer` выполнит вторую при любом выходе из метода, даже при
ошибке. Забудешь первую — чтение не удастся, хотя адрес верный.

Разрешений спрашивать не нужно: человек сам выбрал файл.

## 48.3 Календарь с отметками (iOS 16+)

`UIDatePicker` выбирает дату, но точку под днём не поставит.
Это умеет `UICalendarView`.

<!-- file: Deep/CalendarScreen.swift -->
```swift
import UIKit

@available(iOS 16, *)
final class CalendarScreen: UIViewController {

    private let calendarView = UICalendarView()
    private let busyDays: Set<Int> = [5, 12, 19]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Занятия"
        view.backgroundColor = .systemBackground
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2                  // неделя с понедельника
        calendarView.calendar = calendar
        calendarView.locale = Locale(identifier: "ru_RU")
        calendarView.delegate = self
        calendarView.selectionBehavior = UICalendarSelectionSingleDate(delegate: self)
        calendarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(calendarView)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            calendarView.topAnchor.constraint(equalTo: safe.topAnchor),
            calendarView.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            calendarView.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
        ])
    }
}

@available(iOS 16, *)
extension CalendarScreen: UICalendarViewDelegate, UICalendarSelectionSingleDateDelegate {

    func calendarView(_ calendarView: UICalendarView,
                      decorationFor dateComponents: DateComponents)
        -> UICalendarView.Decoration? {
        guard let day = dateComponents.day, busyDays.contains(day) else { return nil }
        return .default(color: .systemRed)
    }

    func dateSelection(_ selection: UICalendarSelectionSingleDate,
                       didSelectDate dateComponents: DateComponents?) {
        guard let day = dateComponents?.day else { return }
        title = busyDays.contains(day) ? "Занято" : "Свободно"
    }
}
```

![Календарь с отметками](../images/deep/calendar.png){width=28%}

Календарь сам спрашивает делегата про каждый видимый день: «есть отметка?»
Дата приходит не как `Date`, а как `DateComponents` — год, месяц, число
отдельно. Поменялись данные — попроси перерисовать дни методом
`reloadDecorations(forDateComponents:animated:)`.

## 48.4 Перетаскивание

Человек удерживает картинку и тащит её: в другое место экрана или, на iPad,
в другое приложение. Участников двое: **откуда** тащат и **куда** бросают.

<!-- file: Deep/DragScreen.swift -->
```swift
import UIKit

final class DragScreen: UIViewController {

    private let source = UIImageView(image: UIImage(systemName: "star.fill"))
    private let target = UIImageView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        source.isUserInteractionEnabled = true     // у картинки выключено
        let drag = UIDragInteraction(delegate: self)
        drag.isEnabled = true        // на старых iPhone бывает выключено
        source.addInteraction(drag)

        target.isUserInteractionEnabled = true
        target.backgroundColor = .secondarySystemBackground
        target.addInteraction(UIDropInteraction(delegate: self))

        let stack = UIStackView(arrangedSubviews: [source, target])
        stack.axis = .vertical
        stack.spacing = 40
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            source.widthAnchor.constraint(equalToConstant: 120),
            source.heightAnchor.constraint(equalToConstant: 120),
        ])
    }
}

extension DragScreen: UIDragInteractionDelegate {

    // Что взяли? Пустой список — тащить нельзя.
    func dragInteraction(_ interaction: UIDragInteraction,
                         itemsForBeginning session: any UIDragSession) -> [UIDragItem] {
        guard let image = source.image else { return [] }
        return [UIDragItem(itemProvider: NSItemProvider(object: image))]
    }
}

extension DragScreen: UIDropInteractionDelegate {

    func dropInteraction(_ interaction: UIDropInteraction,
                         canHandle session: any UIDropSession) -> Bool {
        session.canLoadObjects(ofClass: UIImage.self)
    }

    func dropInteraction(_ interaction: UIDropInteraction,
                         sessionDidUpdate session: any UIDropSession) -> UIDropProposal {
        UIDropProposal(operation: .copy)
    }

    func dropInteraction(_ interaction: UIDropInteraction,
                         performDrop session: any UIDropSession) {
        _ = session.loadObjects(ofClass: UIImage.self) { [weak self] items in
            self?.target.image = items.first as? UIImage
        }
    }
}
```

Куда бросают, отвечает на три вопроса: «могу принять?», «что сделаю —
скопирую или перенесу?», «бросили, забирай». Без второго метода картинка
покажет значок запрета, и бросить не выйдет.

В таблице и коллекции для этого есть свои делегаты: `dragDelegate` и
`dropDelegate`.

**Упражнение 48.1.** Убери `isUserInteractionEnabled = true` у `source`. Что
случится? Почему у `UIView` эта строка не нужна, а у `UIImageView` нужна?

## Ответы к упражнениям

**48.1.** Картинка перестанет браться. У `UIImageView` и `UILabel` касания
выключены с самого начала: Apple считает их «только для показа». У
остальных view они включены.

## Что мы выучили

- Чужая ссылка — `SFSafariViewController`, своя страница — `WKWebView`.
- `loadView()` задаёт корневой `view`, `super` там не вызываем.
- Чужой файл читаем между `startAccessing…` и `stopAccessing…`.
- `UICalendarView` спрашивает отметки у делегата.
- Перетаскивание — пара: `UIDragInteraction` и `UIDropInteraction`.

## Apple Developer Documentation

- [`WKWebView`](https://developer.apple.com/documentation/webkit/wkwebview) — веб-страница как view.
- [`UIDocumentPickerViewController`](https://developer.apple.com/documentation/uikit/uidocumentpickerviewcontroller) — выбор файла.
- [`UICalendarView`](https://developer.apple.com/documentation/uikit/uicalendarview) — календарь с отметками.
- [`UIDragInteraction`](https://developer.apple.com/documentation/uikit/uidraginteraction) — начало перетаскивания.

→ [Глава 49. Что нового в iOS 18 и iOS 26](./75-deep-ios26.md)
