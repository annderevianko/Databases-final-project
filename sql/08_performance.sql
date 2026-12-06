-- ============================================================================
-- Equipment Rental DB - Performance & Integration
-- Файл: sql/08_performance.sql
-- Роль: Учасник 4 (Продуктивність та інтеграція)
-- Опис: Перевірка індексів, порівняння планів виконання та впливу на запис даних.
-- ============================================================================





-- Apex Rentals. Перевірка індексів (учасник 4).
-- Запускати після 01_schema.sql та 02_seed_data.sql.
-- Скрипт розрахований на локальну тестову базу: він видаляє та створює лише індекси з цих
-- експериментів, не змінюючи дані таблиць. Час виконання може відрізнятися між запусками через
-- кеш і навантаження. Результати вимірювань та плани запитів збережені в окремих CSV-файлах.
-- EXPLAIN ANALYZE показує реальний план і час виконання, а BUFFERS — роботу з буферами.

-- Прибираємо тестові індекси, щоб порівняння починалося зі стану базової схеми.
DROP INDEX IF EXISTS public.idx_ri_active_end_at;
DROP INDEX IF EXISTS public.idx_assets_model_status;
DROP INDEX IF EXISTS public.idx_reservations_customer_date;

-- Q1. Пошук прострочених активних оренд.
-- Медіана часу: 18.126 мс до індексу, 24.864 мс після.
-- Індекс точніше відбирає рядки, але весь запит швидше працювати не став.
-- JOIN з’єднує бронювання з даними клієнта та конкретної одиниці обладнання.
-- У WHERE залишаємо лише активні оренди, у яких дата повернення вже минула.
-- План до створення індексу.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    r.id AS reservation_id,
    c.company_name,
    c.phone,
    a.serial_number,
    ri.end_at
FROM reservation_items AS ri
JOIN reservations AS r ON ri.reservation_id = r.id
JOIN customers AS c ON r.customer_id = c.id
JOIN equipment_assets AS a ON ri.asset_id = a.id
WHERE ri.item_status = 'active'
  AND ri.end_at < now()
ORDER BY ri.end_at;

-- Частковий індекс: зберігає end_at лише для активних оренд,
-- бо саме їх перевіряємо на прострочення.
CREATE INDEX idx_ri_active_end_at
    ON public.reservation_items (end_at)
    WHERE item_status = 'active';

-- План після створення індексу.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    r.id AS reservation_id,
    c.company_name,
    c.phone,
    a.serial_number,
    ri.end_at
FROM reservation_items AS ri
JOIN reservations AS r ON ri.reservation_id = r.id
JOIN customers AS c ON r.customer_id = c.id
JOIN equipment_assets AS a ON ri.asset_id = a.id
WHERE ri.item_status = 'active'
  AND ri.end_at < now()
ORDER BY ri.end_at;

-- Q2. Пошук доступного обладнання певної моделі на вибраний період.
-- Медіана часу: 0.797 мс до індексу, 2.409 мс після.
-- На невеликій таблиці цей індекс не дав помітної користі.
-- NOT EXISTS виключає одиниці, для яких уже є бронювання з перетином дат.
-- tstzrange задає період часу, а && перевіряє, чи періоди перетинаються.
-- Позначення '[)' означає: початок входить у період, кінець — ні.
-- План до створення індексу.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    a.id AS asset_id,
    a.serial_number,
    e.brand,
    e.model_name,
    a.status
FROM equipment_assets AS a
JOIN equipment_models AS e ON e.id = a.model_id
WHERE a.model_id = 2
  AND a.status NOT IN ('damaged', 'maintenance')
  AND NOT EXISTS (
      SELECT 1
      FROM reservation_items AS ri
      WHERE ri.asset_id = a.id
        AND ri.item_status IN ('confirmed', 'active')
        AND tstzrange(ri.start_at, ri.blocked_until, '[)') &&
            tstzrange(now() + interval '1 day', now() + interval '3 days', '[)')
  )
ORDER BY a.id;

-- Перевіряємо, чи допоможе індекс одночасно по моделі та статусу обладнання.
CREATE INDEX idx_assets_model_status
    ON public.equipment_assets (model_id, status);

-- План після створення індексу.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    a.id AS asset_id,
    a.serial_number,
    e.brand,
    e.model_name,
    a.status
FROM equipment_assets AS a
JOIN equipment_models AS e ON e.id = a.model_id
WHERE a.model_id = 2
  AND a.status NOT IN ('damaged', 'maintenance')
  AND NOT EXISTS (
      SELECT 1
      FROM reservation_items AS ri
      WHERE ri.asset_id = a.id
        AND ri.item_status IN ('confirmed', 'active')
        AND tstzrange(ri.start_at, ri.blocked_until, '[)') &&
            tstzrange(now() + interval '1 day', now() + interval '3 days', '[)')
  )
ORDER BY a.id;

-- Видаляємо індекс Q2, оскільки результати не виправдовують його використання.
DROP INDEX public.idx_assets_model_status;

-- Q3. Останні 20 бронювань одного клієнта.
-- Медіана часу: 18.121 мс до індексу, 0.120 мс після (приблизно у 151 раз швидше).
-- Складений індекс шукає бронювання потрібного клієнта й одразу
-- повертає їх від новіших до старіших. Тому окреме сортування не потрібне.
-- LIMIT 20 дозволяє зупинитися після перших 20 відповідних записів.
-- План до створення індексу.
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, customer_id, status, created_at
FROM reservations
WHERE customer_id = 5
ORDER BY created_at DESC
LIMIT 20;

CREATE INDEX idx_reservations_customer_date
    ON public.reservations (customer_id, created_at DESC);

-- План після створення індексу.
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, customer_id, status, created_at
FROM reservations
WHERE customer_id = 5
ORDER BY created_at DESC
LIMIT 20;

-- Q4. Перевірка витрат на INSERT та UPDATE.
-- Порівнюємо дві копії reservations: в обох є первинний ключ,
-- але додатковий індекс (customer_id, created_at DESC) є лише в одній.
-- Працюємо з тимчасовими таблицями, щоб не змінювати справжні бронювання.
-- Після повторного запуску скрипту старі тестові таблиці буде прибрано.
DROP TABLE IF EXISTS pg_temp.q4_without_index;
DROP TABLE IF EXISTS pg_temp.q4_with_index;

CREATE TEMP TABLE q4_without_index AS
SELECT id, customer_id, status, created_at
FROM public.reservations;

CREATE TEMP TABLE q4_with_index AS
SELECT id, customer_id, status, created_at
FROM public.reservations;

-- Первинний ключ залишаємо в обох копіях для однакових умов порівняння.
ALTER TABLE q4_without_index ADD PRIMARY KEY (id);
ALTER TABLE q4_with_index ADD PRIMARY KEY (id);

-- Тільки друга копія отримує індекс, який перевіряли в Q3.
CREATE INDEX q4_customer_date_idx
    ON q4_with_index (customer_id, created_at DESC);

-- INSERT: перша партія з 10 000 записів без додаткового індексу.
-- generate_series створює тестові номери, а великий початковий id запобігає збігам з існуючими.
-- EXPLAIN ANALYZE справді виконує INSERT, але тільки в тимчасову таблицю.
EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO q4_without_index (id, customer_id, status, created_at)
SELECT
    1000000000 + n,
    5,
    (SELECT status FROM public.reservations ORDER BY id LIMIT 1),
    now() - n * interval '1 second'
FROM generate_series(1, 10000) AS n;

-- INSERT: така сама партія з додатковим індексом.
EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO q4_with_index (id, customer_id, status, created_at)
SELECT
    1000000000 + n,
    5,
    (SELECT status FROM public.reservations ORDER BY id LIMIT 1),
    now() - n * interval '1 second'
FROM generate_series(1, 10000) AS n;

-- INSERT: друга партія записів для повторного вимірювання.
EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO q4_without_index (id, customer_id, status, created_at)
SELECT
    1000000000 + n,
    5,
    (SELECT status FROM public.reservations ORDER BY id LIMIT 1),
    now() - n * interval '1 second'
FROM generate_series(10001, 20000) AS n;

EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO q4_with_index (id, customer_id, status, created_at)
SELECT
    1000000000 + n,
    5,
    (SELECT status FROM public.reservations ORDER BY id LIMIT 1),
    now() - n * interval '1 second'
FROM generate_series(10001, 20000) AS n;

-- UPDATE: змінюємо created_at, тобто поле, яке входить до додаткового індексу.
-- BETWEEN обмежує оновлення потрібною партією тестових записів.
-- Перша партія — 10 000 записів, доданих під час першого INSERT.
EXPLAIN (ANALYZE, BUFFERS)
UPDATE q4_without_index
SET created_at = created_at + interval '1 second'
WHERE id BETWEEN 1000000001 AND 1000010000;

EXPLAIN (ANALYZE, BUFFERS)
UPDATE q4_with_index
SET created_at = created_at + interval '1 second'
WHERE id BETWEEN 1000000001 AND 1000010000;

-- UPDATE: ще 10 000 записів із другої партії.
EXPLAIN (ANALYZE, BUFFERS)
UPDATE q4_without_index
SET created_at = created_at + interval '1 second'
WHERE id BETWEEN 1000010001 AND 1000020000;

EXPLAIN (ANALYZE, BUFFERS)
UPDATE q4_with_index
SET created_at = created_at + interval '1 second'
WHERE id BETWEEN 1000010001 AND 1000020000;

-- Результати Q4 (мс, два запуски для кожного варіанта):
-- INSERT без індексу: 35.320, 42.508; з індексом: 116.538, 116.945.
-- UPDATE без індексу: 75.296, 92.485; з індексом: 173.941, 169.074.
-- У цих тестах додатковий індекс збільшував час операцій запису.
-- Це вимірювання на тестових копіях, тому для іншого навантаження числа можуть змінитися.

-- Перевіряємо, які індекси залишилися в основних таблицях і їхній розмір.
-- Q1 поки залишаємо (16 КБ), Q3 залишаємо (704 КБ), Q2 видалили.
-- Тимчасовий індекс Q4 не додається до постійної схеми.
SELECT
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(format('%I.%I', schemaname, indexname)::regclass)) AS index_size
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN (
      'idx_ri_active_end_at',
      'idx_assets_model_status',
      'idx_reservations_customer_date'
  )
ORDER BY indexname;
