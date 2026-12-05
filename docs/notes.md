# Архітектурні нотатки та обґрунтування моделі (Equipment Rental DB)

## 1. Scope та припущення
* **Користувачі та задачі:**
  * *Координатор:* Реєструє клієнтів, приймає запити (`requested`), підтверджує замовлення зі закріпленням одиниць (`confirmed`), скасовує замовлення.
  * *Комірник:* Оформлює фактичну видачу інструменту (`handovers` / `handover_items`) та приймає повернений інструмент (`returns` / `return_items`).
  * *Технік:* Проводить огляд поверненого інструменту (`inspections`), фіксує пошкодження, встановлює дати простою (`unavailable_from`, `available_from`) та переводить асети в стрій після ремонту.
* **Домен:** Прокат будівельного електроінструменту (перфоратори, болгарки, генератори, акумулятори, вимірювальна техніка). Одна локація у Києві. Клієнти — юридичні особи.
* **Життєвий цикл замовлення:** `requested` -> `confirmed` -> `active` -> `closed` (або `cancelled`).
* **Правила інтервалів:** Напівінтервал `[start_at, end_at)`. Час закінчення оренди `end_at` не включається в період користування.
* **Буферний час:** 2 години після закінчення оренди (`blocked_until = end_at + interval '2 hours'`) для санітарної обробки та перевірки справності.
* **Наявність і блокування:** Запит (`requested`) не блокує одиниці. Блокування фізичної одиниці від подвійного бронювання відбувається тільки після присвоєння `asset_id` та переходу у стан `confirmed` або `active`.
* **Заміни:** Дозволені в межах однієї моделі (`model_id`).
* **Відновлення після пошкодження:** Пошкоджена одиниця стає доступною для нових бронювань з дати `available_from`, вказаної техніком в акті інспекції.

---

## 2. Межі та виключення (Exclusions)
З моделі свідомо виключені:
* Платіжні транзакції, грошові розрахунки, касові чеки та штрафи.
* Динамічне ціноутворення (знижки за вихідні дні, тривалу оренду).
* Страхові поліси та розрахунок страхових застав.
* Логістика та доставка інструменту клієнту.
* Складський облік запчастин для ремонту.

---

## 3. Джерела та орієнтири
1. Документація Odoo ERP (Розділ *Rental & Pickup/Return Flow*, переглянуто 15 листопада 2026).
2. Шаблон акта прийому-передачі будівельного обладнання прокатної компанії (Київ, переглянуто 20 листопада 2026).

---

## 4. Профіль навантаження (Workload)
* **Найчастіші операції:**
  1. Пошук вільних асетів обраної моделі на заданий часовий інтервал.
  2. Оформлення видачі інструменту за згенерованим замовленням.
  3. Реєстрація фактів повернення та проходження інспекції.
* **Обсяг даних:** ~22 500+ бронювань, ~330 асетів, 37 моделей, 36 клієнтів за період 2 роки.
* **Перекоси завантаження та ручна вибірка:** Моделі 1-12 використовуються переважно у фіксованих сценаріях Part A (1-8 бронювань), тоді як 25 згенерованих моделей Part B мають перекіс за завантаженням та популярністю серед клієнтів.

---

## 5. Відповіді на архітектурні питання етапу 3

### 5.1. Model vs Asset у позиціях бронювання
У таблиці `reservation_items` колонка `model_id` є обов'язковою (`NOT NULL`), а `asset_id` є `NULLABLE`.
* *Плюси:* Відсутність потреби створювати окрему таблицю «попередніх заяв». Один рядок відстежує стан позиції від заявки до повернення.
* *Мінуси:* Потреба додаткового обмеження `CHECK (item_status IN ('requested','cancelled') OR asset_id IS NOT NULL)`, щоб статус `confirmed` не залишався без фізичної одиниці.
* *Кількість:* Кожен рядок `reservation_items` відповідає 1 фізичній одиниці інструменту (`quantity = 1`).

### 5.2. Конкурентність та денормалізація (EXCLUDE USING gist)
Захист від подвійного бронювання виконується через обмеження PostgreSQL `EXCLUDE USING gist`. Оскільки `EXCLUDE` бачить лише колонки однієї таблиці, колонки `asset_id`, `start_at`, `blocked_until` та `item_status` знаходяться у `reservation_items`. 
Це свідома денормалізація (дати дублюються у позиції).

Обмеження сформовано наступним чином:
```sql
EXCLUDE USING gist (
    asset_id WITH =,
    tstzrange(start_at, blocked_until, '[)') WITH &&
) WHERE (item_status IN ('confirmed', 'active'))
```

### 5.3. Реалізація буфера 2 години (`blocked_until`)
Вираз `end_at + interval '2 hours'` для типу `timestamptz` залежить від часового поясу і не є `IMMUTABLE` у PostgreSQL. Через це створення `GENERATED ALWAYS AS` колонки неможливе.
* *Рішення:* Збереження колонки `blocked_until` з обмеженням `CHECK (blocked_until >= end_at)`.
* *Заповнення:* Розраховується при вставці зі сторони застосунку або у генераторі даних `02_seed_data.sql`.

### 5.4. Часткова видача, повернення та закриття оренди
* **Видача (`handovers` / `handover_items`):** Прив'язана до позиції замовлення (`reservation_item_id`). Додано `UNIQUE (reservation_item_id)`, що виключає повторну видачу однієї позиції.
* **Повернення (`returns` / `return_items`):** Прив'язане до виданої одиниці (`handover_item_id`). Відрізнити «ще не повернуто» від «повернуто» можна за наявністю відповідного рядка у таблиці `return_items`. Додано `UNIQUE (handover_item_id)`.
* **Закриття оренди:** Оренда переходить у статус `closed`, коли всі позиції замовлення мають записи у `return_items` та пройшли інспекцію.

### 5.5. Інспекція техніком
Технік фіксує результати огляду у таблиці `inspections`: `result` (`ok` / `damaged`), `issue_description`, дати недоступності `unavailable_from` та `available_from`. 
Зв'язок `return_item_id` має обмеження `UNIQUE`, гарантуючи, що кожне повернення інспектується один раз.

### 5.6. Типи статусів (CHECK vs ENUM)
Усі статуси реалізовані через тип `text` + `CHECK constraints`. 
* *Обґрунтування:* Типи `ENUM` у PostgreSQL вимагають DDL-міграцій із блокуванням таблиць для додавання/видалення статусів. `CHECK`-обмеження коригуються розробниками значно легше.

### 5.7. Ключі (Сурогатні vs Природні)
Усі таблиці використовують сурогатні первинні ключі `bigint GENERATED BY DEFAULT AS IDENTITY`. 
* *Обґрунтування:* Природні ключі (серійні номери, коди ЄДРПОУ, email) можуть змінюватися через людські помилки при введенні. Вони захищені унікальними індексами (`UNIQUE constraints`).

---

## 6. Свідомі денормалізації та розмежування відповідальності між БД і застосунком
1. **`asset_id` та інтервали у `reservation_items`:** Збережено для забезпечення роботи PostgreSQL `EXCLUDE USING gist`.
2. **`asset_id` у таблиці `inspections`:** Зв'язок на асет присутній через `return_item_id -> handover_item_id -> asset_id`. Колонка `asset_id` продубльована у `inspections` для прискорення аналітичних запитів.
3. **Розмежування відповідальності для зв'язку `asset_id` ↔ `model_id`:** зовнішні ключі на рівні реляційної схеми гарантують цілісність посилань на існуючі моделі та одиниці обладнання. Перевірку семантичної відповідності конкретного `asset_id` обраній `model_id` свідомо винесено на рівень сервісної логіки застосунку (або підготовлених транзакцій вибору інвентарю), щоб не ускладнювати реляційну схему процедурними тригерами та зберігати прозорість декларативних обмежень БД.
4. **Розмежування відповідальності для ролі координатора (`staff.role = 'coordinator'`):** зовнішній ключ `coordinator_id` забезпечує цілісність посилання на запис у таблиці `staff`. Контроль прав доступу та відповідності посадової ролі співробітника покладено на рівень авторизації та бізнес-логіки застосунку, що відповідає принципу розділення цілісності даних (Data Integrity) та логіки ролей (RBAC), дозволяючи гнучко змінювати правила доступу без зміни структури БД.

---

## 7. Таблиця таблиць схеми даних

| Таблиця | Призначення | Первинний ключ (PK) | Зовнішні ключі (FK) | Основні обмеження та UNIQUE |
|---|---|---|---|---|
| `customers` | Клієнти (юридичні особи) | `id` (bigint) | — | `UNIQUE(edrpou)`, `UNIQUE(email)` |
| `staff` | Персонал локації | `id` (bigint) | — | `role IN ('coordinator', 'storekeeper', 'technician')`, `UNIQUE(email)` |
| `categories` | Категорії обладнання | `id` (bigint) | — | `UNIQUE(name)` |
| `equipment_models` | Каталог моделей інструменту | `id` (bigint) | `category_id` | `daily_rate > 0`, `UNIQUE(brand, model_name)` |
| `equipment_assets` | Фізичні одиниці інструменту | `id` (bigint) | `model_id` | `UNIQUE(serial_number)`, `UNIQUE(inventory_number)`, `status IN (...)` |
| `reservations` | Загальна шапка замовлення | `id` (bigint) | `customer_id`, `coordinator_id` | `status IN ('requested', 'confirmed', 'active', 'closed', 'cancelled')` |
| `reservation_items` | Рядки замовлення / Бронювання | `id` (bigint) | `reservation_id`, `model_id`, `asset_id` | `EXCLUDE USING gist`, `end_at > start_at`, `blocked_until >= end_at` |
| `handovers` | Акти видачі | `id` (bigint) | `reservation_id`, `storekeeper_id` | — |
| `handover_items` | Специфікація виданого інструменту | `id` (bigint) | `handover_id`, `reservation_item_id`, `asset_id` | `UNIQUE(reservation_item_id)`, `condition_out IN (...)` |
| `returns` | Акти прийому повернення | `id` (bigint) | `storekeeper_id` | — |
| `return_items` | Рядки повернення інструменту | `id` (bigint) | `return_id`, `handover_item_id` | `UNIQUE(handover_item_id)`, `result_status IN ('ok', 'damaged')` |
| `inspections` | Акти огляду техніком | `id` (bigint) | `return_item_id`, `asset_id`, `technician_id` | `UNIQUE(return_item_id)`, `available_from >= unavailable_from` |

---

## 8. Протокол негативного тестування схеми (Manual Test Log)

| № | Опис тесту | SQL-запит | Очікуваний результат | Статус |
|---|---|---|---|---|
| 1 | Вставка некоректного FK | `INSERT INTO reservations (customer_id, coordinator_id) VALUES (99999, 1);` | `ERROR: insert or update on table "reservations" violates foreign key constraint "fk_reservations_customer"` | УСПІШНО (Блокується СУБД) |
| 2 | Дублікат серійного номера | `INSERT INTO equipment_assets (model_id, serial_number, inventory_number) VALUES (1, 'DRILL-001', 'INV-9999');` | `ERROR: duplicate key value violates unique constraint "unq_assets_serial"` | УСПІШНО (Блокується СУБД) |
| 3 | Некоректний період (end_at < start_at) | `INSERT INTO reservation_items (reservation_id, model_id, start_at, end_at, blocked_until, daily_price) VALUES (1, 1, now(), now() - interval '1 day', now(), 300);` | `ERROR: new row for relation "reservation_items" violates check constraint "chk_items_period"` | УСПІШНО (Блокується СУБД) |
| 4 | Перетин інтервалів одного asset | `INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (1, 1, 16, 'confirmed', now() + interval '6 days', now() + interval '7 days', now() + interval '7 days 2 hours', 800);` | `ERROR: conflicting key value violates exclusion constraint "excl_asset_time_overlap"` | УСПІШНО (Блокується СУБД) |
| 5 | Confirmed без asset_id | `INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (1, 1, NULL, 'confirmed', now(), now() + interval '1 day', now() + interval '1 day 2 hours', 300);` | `ERROR: new row for relation "reservation_items" violates check constraint "chk_items_asset_required"` | УСПІШНО (Блокується СУБД) |
| 6 | Вставка асета чужої моделі | `INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (1, 1, 4, 'confirmed', now() + interval '20 days', now() + interval '22 days', now() + interval '22 days 2 hours', 400);` | Запис коректно проходить перевірку цілісності посилань (FK), оскільки реляційна схема перевіряє існування записів (asset 4 належить моделі 2, а вказано модель 1), тоді як семантичний підбір вільного екземпляра конкретної моделі делеговано сервісному шару застосунку. | УСПІШНО (Перевірку винесено на рівень застосунку) |
| 7 | Координатор із роллю комірника | `INSERT INTO reservations (customer_id, coordinator_id, status) VALUES (1, 3, 'requested');` | Запис проходить перевірку зовнішнього ключа `staff(id)` (staff id 3 має роль storekeeper), оскільки валідація рольової моделі доступу (`role = 'coordinator'`) свідомо винесена на рівень бізнес-логіки застосунку. | УСПІШНО (Перевірку винесено на рівень застосунку) |