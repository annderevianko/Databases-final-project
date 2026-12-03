-- ============================================================================
-- Equipment Rental DB - process demonstration
-- Файл: sql/05_process_demo.sql
-- Роль: Учасник 3 (Життєвий цикл процесу, транзакції та конкурентний доступ)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Основний сценарій: комплект DRILL-005 (asset 5) + BAT-002 (asset 21)
-- ----------------------------------------------------------------------------

-- 1. Заявка клієнта
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (2, 1, 'requested')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, m.id, now(), now() + interval '2 days', now() + interval '2 days 2 hours', m.daily_rate
FROM new_res
CROSS JOIN equipment_models m
WHERE m.id IN (2, 9);
 
SELECT r.status, ri.model_id, ri.asset_id, ri.item_status
FROM reservations r JOIN reservation_items ri ON ri.reservation_id = r.id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 2) ORDER BY ri.model_id;
 
-- 2. Підтвердження: закріплюємо конкретні одиниці
BEGIN;
UPDATE reservation_items ri
SET asset_id = a.id, item_status = 'confirmed'
FROM equipment_assets a
WHERE ri.reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 2)
  AND a.model_id = ri.model_id
  AND a.id IN (5, 21)
  AND a.status = 'available';
 
UPDATE reservations SET status = 'confirmed' WHERE id = (SELECT max(id) FROM reservations WHERE customer_id = 2);
COMMIT;
 
-- 3. Видача зі складу (handover)
BEGIN;
WITH h AS (
    INSERT INTO handovers (reservation_id, storekeeper_id)
    VALUES ((SELECT max(id) FROM reservations WHERE customer_id = 2), 3)
    RETURNING id, reservation_id
)
INSERT INTO handover_items (handover_id, reservation_item_id, asset_id, condition_out)
SELECT h.id, ri.id, ri.asset_id, 'good'
FROM h JOIN reservation_items ri ON ri.reservation_id = h.reservation_id;
 
UPDATE equipment_assets SET status = 'rented'
WHERE id IN (SELECT asset_id FROM reservation_items WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 2));
 
UPDATE reservation_items SET item_status = 'active' WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 2);
UPDATE reservations SET status = 'active' WHERE id = (SELECT max(id) FROM reservations WHERE customer_id = 2);
COMMIT;
 
SELECT r.status, ri.item_status, a.serial_number, a.status AS asset_status
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 2) ORDER BY a.id;
 
-- 4. Повернення всього комплекту
BEGIN;
WITH ret AS (
    INSERT INTO returns (storekeeper_id) VALUES (3) RETURNING id
)
INSERT INTO return_items (return_id, handover_item_id, result_status)
SELECT ret.id, hi.id, 'ok'
FROM ret
CROSS JOIN handover_items hi
JOIN reservation_items ri ON ri.id = hi.reservation_item_id
WHERE ri.reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 2);
COMMIT;
 
-- 5. Інспекція без пошкоджень
INSERT INTO inspections (return_item_id, asset_id, technician_id, result)
SELECT rti.id, hi.asset_id, 5, 'ok'
FROM return_items rti
JOIN handover_items hi ON hi.id = rti.handover_item_id
JOIN reservation_items ri ON ri.id = hi.reservation_item_id
WHERE ri.reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 2);
 
-- 6. Закриття оренди (тільки якщо всі позиції повернуті та оглянуті)
BEGIN;
UPDATE reservation_items SET item_status = 'completed' WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 2);
 
UPDATE equipment_assets SET status = 'available'
WHERE id IN (SELECT asset_id FROM reservation_items WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 2));
 
UPDATE reservations r SET status = 'closed'
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 2)
  AND NOT EXISTS (
      SELECT 1
      FROM reservation_items ri
      LEFT JOIN handover_items hi ON hi.reservation_item_id = ri.id
      LEFT JOIN return_items rti ON rti.handover_item_id = hi.id
      LEFT JOIN inspections i ON i.return_item_id = rti.id
      WHERE ri.reservation_id = r.id AND i.id IS NULL
  );
COMMIT;
 
-- Підсумок: closed / completed / available
SELECT r.status, ri.item_status, a.serial_number, a.status AS asset_status, i.result AS inspection
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
JOIN handover_items hi ON hi.reservation_item_id = ri.id
JOIN return_items rti ON rti.handover_item_id = hi.id
JOIN inspections i ON i.return_item_id = rti.id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 2) ORDER BY a.id;


-- ----------------------------------------------------------------------------
-- Сценарій А: часткове повернення. DRILL-009 (asset 35) + BAT-003 (asset 22)
-- Дриль повернули, акумулятор ні: оренда лишається active
-- ----------------------------------------------------------------------------
 
-- А1. Заявка
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (3, 1, 'requested')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, m.id, now(), now() + interval '2 days', now() + interval '2 days 2 hours', m.daily_rate
FROM new_res
CROSS JOIN equipment_models m
WHERE m.id IN (2, 9);
 
-- А2. Підтвердження
BEGIN;
UPDATE reservation_items ri
SET asset_id = a.id, item_status = 'confirmed'
FROM equipment_assets a
WHERE ri.reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 3)
  AND a.model_id = ri.model_id
  AND a.id IN (35, 22)
  AND a.status = 'available';
 
UPDATE reservations SET status = 'confirmed' WHERE id = (SELECT max(id) FROM reservations WHERE customer_id = 3);
COMMIT;
 
-- А3. Видача обох одиниць
BEGIN;
WITH h AS (
    INSERT INTO handovers (reservation_id, storekeeper_id)
    VALUES ((SELECT max(id) FROM reservations WHERE customer_id = 3), 3)
    RETURNING id, reservation_id
)
INSERT INTO handover_items (handover_id, reservation_item_id, asset_id, condition_out)
SELECT h.id, ri.id, ri.asset_id, 'good'
FROM h JOIN reservation_items ri ON ri.reservation_id = h.reservation_id;
 
UPDATE equipment_assets SET status = 'rented' WHERE id IN (35, 22);
UPDATE reservation_items SET item_status = 'active' WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 3);
UPDATE reservations SET status = 'active' WHERE id = (SELECT max(id) FROM reservations WHERE customer_id = 3);
COMMIT;
 
-- А4. Повертають тільки дриль, інспекція ok
BEGIN;
WITH ret AS (
    INSERT INTO returns (storekeeper_id) VALUES (3) RETURNING id
)
INSERT INTO return_items (return_id, handover_item_id, result_status)
SELECT ret.id, hi.id, 'ok'
FROM ret CROSS JOIN handover_items hi
WHERE hi.asset_id = 35 AND hi.reservation_item_id IN (SELECT id FROM reservation_items WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 3));
 
INSERT INTO inspections (return_item_id, asset_id, technician_id, result)
SELECT rti.id, hi.asset_id, 5, 'ok'
FROM return_items rti
JOIN handover_items hi ON hi.id = rti.handover_item_id
WHERE hi.asset_id = 35 AND hi.reservation_item_id IN (SELECT id FROM reservation_items WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 3));
 
UPDATE reservation_items SET item_status = 'completed'
WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 3) AND asset_id = 35;
UPDATE equipment_assets SET status = 'available' WHERE id = 35;
COMMIT;
 
-- А5. Спроба закрити оренду: очікуємо UPDATE 0
UPDATE reservations r SET status = 'closed'
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 3)
  AND NOT EXISTS (
      SELECT 1
      FROM reservation_items ri
      LEFT JOIN handover_items hi ON hi.reservation_item_id = ri.id
      LEFT JOIN return_items rti ON rti.handover_item_id = hi.id
      LEFT JOIN inspections i ON i.return_item_id = rti.id
      WHERE ri.reservation_id = r.id AND i.id IS NULL
  );
 
-- Очікуємо: оренда active; дриль completed/available; акумулятор active/rented
SELECT r.status, ri.item_status, a.serial_number, a.status AS asset_status,
       rti.id IS NOT NULL AS returned
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
JOIN handover_items hi ON hi.reservation_item_id = ri.id
LEFT JOIN return_items rti ON rti.handover_item_id = hi.id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 3) ORDER BY a.id DESC;

-- ----------------------------------------------------------------------------
-- Сценарій Б: пошкодження і заміна. DRILL-003 (asset 3) -> DRILL-008 (asset 34)
-- ----------------------------------------------------------------------------
 
-- Б1. Поточна оренда (клієнт 4). Заявку і підтвердження тут об'єднано
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (4, 1, 'confirmed')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, 1, 3, 'confirmed', now(), now() + interval '2 days', now() + interval '2 days 2 hours', 350
FROM new_res;
 
-- Б2. Наступне бронювання тієї ж одиниці (клієнт 5)
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (5, 1, 'confirmed')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, 1, 3, 'confirmed', now() + interval '4 days', now() + interval '6 days', now() + interval '6 days 2 hours', 350
FROM new_res;
 
-- Б3. Видача клієнту 4
BEGIN;
WITH h AS (
    INSERT INTO handovers (reservation_id, storekeeper_id)
    VALUES ((SELECT max(id) FROM reservations WHERE customer_id = 4), 3)
    RETURNING id, reservation_id
)
INSERT INTO handover_items (handover_id, reservation_item_id, asset_id, condition_out)
SELECT h.id, ri.id, ri.asset_id, 'good'
FROM h JOIN reservation_items ri ON ri.reservation_id = h.reservation_id;
 
UPDATE equipment_assets SET status = 'rented' WHERE id = 3;
UPDATE reservation_items SET item_status = 'active' WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 4);
UPDATE reservations SET status = 'active' WHERE id = (SELECT max(id) FROM reservations WHERE customer_id = 4);
COMMIT;
 
-- Б4. Повернення та інспекція: пошкодження, ремонт 7 днів
BEGIN;
WITH ret AS (
    INSERT INTO returns (storekeeper_id) VALUES (3) RETURNING id
)
INSERT INTO return_items (return_id, handover_item_id, result_status)
SELECT ret.id, hi.id, 'damaged'
FROM ret CROSS JOIN handover_items hi
WHERE hi.reservation_item_id IN (SELECT id FROM reservation_items WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 4));
 
INSERT INTO inspections (return_item_id, asset_id, technician_id, result, issue_description, unavailable_from, available_from)
SELECT rti.id, hi.asset_id, 5, 'damaged', 'Тріснув корпус', now(), now() + interval '7 days'
FROM return_items rti
JOIN handover_items hi ON hi.id = rti.handover_item_id
WHERE hi.reservation_item_id IN (SELECT id FROM reservation_items WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 4));
 
UPDATE equipment_assets SET status = 'damaged' WHERE id = 3;
UPDATE reservation_items SET item_status = 'completed' WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 4);
UPDATE reservations SET status = 'closed' WHERE id = (SELECT max(id) FROM reservations WHERE customer_id = 4);
COMMIT;
 
-- Б5. Які бронювання зачіпає ремонт (очікуємо бронювання клієнта 5)
SELECT ri.reservation_id, a.serial_number, ri.start_at, i.available_from
FROM inspections i
JOIN equipment_assets a ON a.id = i.asset_id
JOIN reservation_items ri ON ri.asset_id = i.asset_id
WHERE i.asset_id = 3
  AND i.result = 'damaged'
  AND ri.item_status = 'confirmed'
  AND ri.start_at < i.available_from;
 
-- Б6. Заміна на вільну справну одиницю тієї ж моделі
UPDATE reservation_items ri
SET asset_id = (
    SELECT a.id
    FROM equipment_assets a
    WHERE a.model_id = ri.model_id
      AND a.status = 'available'
      AND NOT EXISTS (
          SELECT 1 FROM reservation_items o
          WHERE o.asset_id = a.id
            AND o.item_status IN ('confirmed', 'active')
            AND tstzrange(o.start_at, o.blocked_until) && tstzrange(ri.start_at, ri.blocked_until)
      )
    ORDER BY a.id DESC
    LIMIT 1
)
WHERE ri.reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 5);
 
-- Очікуємо: DRILL-003 damaged, клієнт 5 тепер має DRILL-008
SELECT r.customer_id, r.status, ri.item_status, a.serial_number, a.status AS asset_status
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
WHERE r.id IN ((SELECT max(id) FROM reservations WHERE customer_id = 4), (SELECT max(id) FROM reservations WHERE customer_id = 5))
ORDER BY r.customer_id;