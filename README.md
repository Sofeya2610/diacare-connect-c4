# DiaCare Connect — модель C4 (ЛР № 8)

Островська Софія, ОІ-31. Файл `workspace.dsl` — єдине джерело моделі: з нього будуються всі п'ять діаграм.

## Вміст

| Шлях | Що це |
|---|---|
| `workspace.dsl` | Модель і подання Structurizr DSL (з автоматичним розташуванням) |
| `workspace_manual_layout.dsl` | Те саме без `autoLayout`: у ньому блоки можна перетягувати вручну |
| `diagrams/structurizr_png/` | Експорт зі Structurizr playground з ручним розташуванням (основа рисунків 1-5 звіту) |
| `diagrams/png/` | Діаграми з назвою, типом, масштабом і умовними позначеннями (автоматичне розташування, запасний варіант) |
| `diagrams/svg/` | Ті самі діаграми у векторному форматі |
| `diagrams/plantuml/` | Експорт Structurizr у PlantUML (джерело зображень) |
| `docs/` | Архітектурні рішення ADR-01…ADR-05 |

## Подання (views)

`Context` (контекст), `Containers` (контейнери), `Components` (компоненти «Сервер DiaCare»), `UC05` (динамічна, 11 кроків), `Deployment` (Production).

## Як відкрити в Structurizr (методичка, розділ 3.2)

1. Запустіть Docker і виконайте: `docker pull structurizr/structurizr`
2. Покладіть `workspace.dsl` у порожній каталог (наприклад `D:\pis\c4`) і запустіть:

   `docker run -it --rm -p 8080:8080 -v D:\pis\c4:/usr/local/structurizr structurizr/structurizr local`

   (для Linux/macOS: `-v $(pwd):/usr/local/structurizr`).
3. Відкрийте http://localhost:8080 — там п'ять діаграм. Після змін у файлі оновіть сторінку.
4. Експорт зображень: кнопка **Export** на кожній діаграмі.

## Онлайн-варіант без Docker

1. Відкрийте https://playground.structurizr.com
2. Замініть вміст лівого вікна вмістом `workspace.dsl` і натисніть **Render**.
3. Опис і дату під діаграмою вимкнено властивостями `structurizr.description` та `structurizr.metadata` у блоці `views`. Щоб прибрати ще й назву, додайте туди ж `"structurizr.title" "false"`.
4. Розташування блоків після перетягування не зберігається: після кожного редагування DSL розставте блоки заново й одразу експортуйте діаграму (значок зображення внизу праворуч).

## Перевірка синтаксису

`docker run -it --rm -v D:\pis\c4:/usr/local/structurizr structurizr/structurizr validate -workspace /usr/local/structurizr/workspace.dsl`

## Примітки

- Зображення відтворено через PlantUML з експорту Structurizr, тому вигляд блоків трохи відрізняється від нативного рендерингу Structurizr (зміст, підписи й зв'язки ті самі).
- Файл перевірено засобом structurizr-cli 2025.05.28 (`validate`, `export`) без помилок.
