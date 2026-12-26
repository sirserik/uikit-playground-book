# Глава 45. Список на `UICollectionView`

Списки в книге сделаны на `UITableView`. Он простой, и в старых проектах
встречается везде. Но с iOS 14 такой же список умеет строить
`UICollectionView`, и новое Apple добавляет именно туда. Разберём, как он
устроен, на примере «Настроек».

## 45.1 Таблица или коллекция

Оба класса — наследники `UIScrollView`, между собой они «братья».

| Вопрос | `UITableView` | `UICollectionView` |
|---|---|---|
| что умеет | одна колонка строк | строки, сетка, карусель |
| кто решает, где стоит ячейка | сама таблица | отдельный объект — layout |
| когда брать | простой список | сетка, разные секции, новый проект |

Переписывать готовые таблицы не нужно: они не устарели.

Слово **layout** («раскладка») здесь ключевое. Коллекция сама не знает,
где стоят ячейки. Она спрашивает у layout. Поменял его — те же данные
стали сеткой вместо списка.

## 45.2 Четыре детали

1. **Layout** — где стоят ячейки.
2. **Регистрация ячейки** — как заполнить одну ячейку данными.
3. **Data source** («источник данных») — какую ячейку дать для элемента.
4. **Snapshot** («снимок») — список того, что показать сейчас.

Пишем данные и экран:

<!-- file: Deep/ListScreen.swift -->
```swift
import UIKit

nonisolated struct SettingRow: Hashable {
    let title: String
    let symbolName: String
}

final class ListScreen: UIViewController {

    nonisolated enum Section { case main, more }

    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, SettingRow>!

    private var mainRows = [
        SettingRow(title: "Уведомления", symbolName: "bell"),
        SettingRow(title: "Оформление", symbolName: "paintbrush"),
        SettingRow(title: "Память", symbolName: "internaldrive"),
    ]
    private let moreRows = [
        SettingRow(title: "О приложении", symbolName: "info.circle"),
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Настройки"
        makeCollectionView()     // деталь 1
        makeDataSource()         // детали 2 и 3
        showRows(animated: false) // деталь 4
    }
}
```

`nonisolated` значит «не привязан к главному потоку». Снимки разрешено
собирать и в фоне, поэтому data source принимает только такие типы. Без
этого слова Swift 6 выдаст ошибку. Запомни просто: данные для снимка —
`nonisolated`.

`Hashable` у `SettingRow` обязателен: data source отличает строки друг от
друга по их значению. Две одинаковые строки в одном снимке уронят
приложение. В настоящих данных для этого есть `id`.

Восклицательный знак в `UICollectionView!` значит «сейчас пусто, но к
моменту использования будет заполнено». Заполняем в `viewDidLoad`, раньше
эти свойства никто не трогает.

**Деталь 1. Layout.**

<!-- file: Deep/ListScreen+Layout.swift -->
```swift
import UIKit

extension ListScreen {

    func makeLayout() -> UICollectionViewLayout {
        var config = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        config.trailingSwipeActionsConfigurationProvider = { [weak self] indexPath in
            self?.swipeActions(at: indexPath)
        }
        return UICollectionViewCompositionalLayout.list(using: config)
    }

    func swipeActions(at indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard indexPath.section == 0 else { return nil }
        let delete = UIContextualAction(style: .destructive, title: "Удалить") {
            [weak self] _, _, done in
            self?.deleteRow(at: indexPath)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
```

`.insetGrouped` — тот же вид, что у таблицы: скруглённые группы с
отступами. Свайп у таблицы задавал делегат, а здесь его задаёт layout.

**Детали 2–4.** Добавь в класс `ListScreen`:

<!-- file: Deep/ListScreen.swift class -->
```swift
    private func makeCollectionView() {
        collectionView = UICollectionView(frame: view.bounds,
                                          collectionViewLayout: makeLayout())
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.delegate = self
        view.addSubview(collectionView)
    }

    private func makeDataSource() {
        let registration = UICollectionView
            .CellRegistration<UICollectionViewListCell, SettingRow> { cell, _, row in
                var content = cell.defaultContentConfiguration()
                content.text = row.title
                content.image = UIImage(systemName: row.symbolName)
                cell.contentConfiguration = content
                cell.accessories = [.disclosureIndicator()]
            }

        dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView) {
            collectionView, indexPath, row in
            collectionView.dequeueConfiguredReusableCell(
                using: registration, for: indexPath, item: row)
        }
    }

    private func showRows(animated: Bool) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, SettingRow>()
        snapshot.appendSections([.main, .more])
        snapshot.appendItems(mainRows, toSection: .main)
        snapshot.appendItems(moreRows, toSection: .more)
        dataSource.apply(snapshot, animatingDifferences: animated)
    }

    func deleteRow(at indexPath: IndexPath) {
        mainRows.remove(at: indexPath.item)
        showRows(animated: true)
    }
```

- `frame: view.bounds` вместе с `autoresizingMask` — короткая запись «займи
  весь экран и растягивайся вместе с ним». Можно и четырьмя правилами, как
  список в уроке 7.
- **`CellRegistration`** заменяет строковый идентификатор `"Cell"`. Ошибиться
  в имени теперь нельзя: тип ячейки и тип данных проверяет компилятор.
- Регистрацию создаём **один раз**, снаружи замыкания data source. Создашь
  внутри — на каждую ячейку будет новая, и приложение упадёт.
- **`UICollectionViewListCell`** — готовая ячейка-строка. Содержимое
  описываем через `contentConfiguration`, как у таблицы (глава 27).
- **`accessories`** — значки справа. `.disclosureIndicator()` — стрелка.
- **`showRows`** каждый раз собирает снимок целиком: «вот что должно быть на
  экране». Разницу со старым считает data source и сам анимирует.

Удаление — две строки: убрали из массива, показали новый снимок. Говорить
коллекции «удали строку номер 2» не нужно.

Нажатие на строку приходит делегату:

<!-- file: Deep/ListScreen+Tap.swift -->
```swift
import UIKit

extension ListScreen: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let row = row(at: indexPath) else { return }
        let next = UIViewController()
        next.title = row.title
        next.view.backgroundColor = .systemBackground
        navigationController?.pushViewController(next, animated: true)
    }
}
```

И маленький помощник в классе. Строку берём у data source, а не из массива:
он точно знает, что сейчас на экране.

<!-- file: Deep/ListScreen.swift class -->
```swift
    func row(at indexPath: IndexPath) -> SettingRow? {
        dataSource.itemIdentifier(for: indexPath)
    }
```

![Список, а справа те же данные сеткой](../images/deep/list.png){width=58%}

**Упражнение 45.1.** Поменяй `.insetGrouped` на `.plain`. Какие ещё строки
пришлось изменить?

## 45.3 Тот же список становится сеткой

<!-- file: Deep/GridLayout.swift -->
```swift
import UIKit

func makeGridLayout() -> UICollectionViewLayout {
    // ячейка: половина ширины группы
    let item = NSCollectionLayoutItem(layoutSize: .init(
        widthDimension: .fractionalWidth(0.5),
        heightDimension: .fractionalHeight(1)))
    item.contentInsets = .init(top: 4, leading: 4, bottom: 4, trailing: 4)

    // группа: ряд во всю ширину высотой 100
    let row = NSCollectionLayoutGroup.horizontal(
        layoutSize: .init(widthDimension: .fractionalWidth(1),
                          heightDimension: .absolute(100)),
        subitems: [item])

    return UICollectionViewCompositionalLayout(
        section: NSCollectionLayoutSection(group: row))
}
```

Читается изнутри наружу: ячейка лежит в ряду, ряды складываются в секцию.
`collectionView.setCollectionViewLayout(makeGridLayout(), animated: true)`
— и строки перестроятся в две колонки. Данные и data source не меняются.
Подробно о сетках — глава 16.

## Ответы к упражнениям

**45.1.** Ни одной. За вид отвечает только layout.

## Что мы выучили

- `UICollectionView` спрашивает у layout, где стоят ячейки.
- `UICollectionLayoutListConfiguration` даёт список, как у таблицы.
- Регистрацию ячейки создаём один раз, вне замыкания data source.
- Изменил данные — собери новый снимок и вызови `apply`.

## Apple Developer Documentation

- [`UICollectionLayoutListConfiguration`](https://developer.apple.com/documentation/uikit/uicollectionlayoutlistconfiguration-swift.struct) — вид списка.
- [`UICollectionView.CellRegistration`](https://developer.apple.com/documentation/uikit/uicollectionview/cellregistration) — регистрация ячейки.
- [`UICollectionViewDiffableDataSource`](https://developer.apple.com/documentation/uikit/uicollectionviewdiffabledatasource-9tqpa) — источник данных на снимках.

→ [Глава 46. iPad: два экрана рядом](./72-deep-ipad.md)
