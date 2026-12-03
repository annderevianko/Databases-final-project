-- ============================================================================
-- Equipment Rental DB - transactions
-- Файл: sql/06_transactions.sql
-- Роль: Учасник 3 (Життєвий цикл процесу, транзакції та конкурентний доступ)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. COMMIT: DRILL-006 (asset 6) + BAT-006 (asset 25), клієнт 6
-- ----------------------------------------------------------------------------
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (6, 1, 'confirmed')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, v.model_id, v.asset_id, 'confirmed', now(), now() + interval '2 days', now() + interval '2 days 2 hours', v.price
FROM new_res
CROSS JOIN (VALUES (3, 6, 420), (10, 25, 200)) AS v(model_id, asset_id, price);
 
-- ДО: confirmed / available / 0 актів
SELECT r.status, ri.item_status, a.serial_number, a.status AS asset_status,
       (SELECT count(*) FROM handovers h WHERE h.reservation_id = r.id) AS handovers
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 6)
ORDER BY a.id;
 
BEGIN;
-- Крок 1: акт видачі та його позиції
WITH h AS (
    INSERT INTO handovers (reservation_id, storekeeper_id)
    VALUES ((SELECT max(id) FROM reservations WHERE customer_id = 6), 3)
    RETURNING id, reservation_id
)
INSERT INTO handover_items (handover_id, reservation_item_id, asset_id, condition_out)
SELECT h.id, ri.id, ri.asset_id, 'good'
FROM h JOIN reservation_items ri ON ri.reservation_id = h.reservation_id;
 
-- Перевірка: блокуємо рядки одиниць і дивимось статус
SELECT serial_number, status FROM equipment_assets WHERE id IN (6, 25) FOR UPDATE;
 
-- Крок 2: одиниці -> rented
UPDATE equipment_assets SET status = 'rented' WHERE id IN (6, 25);
 
-- Крок 3: бронювання та позиції -> active
UPDATE reservation_items SET item_status = 'active' WHERE reservation_id = (SELECT max(id) FROM reservations WHERE customer_id = 6);
UPDATE reservations SET status = 'active' WHERE id = (SELECT max(id) FROM reservations WHERE customer_id = 6);
COMMIT;
 
-- ПІСЛЯ: active / rented / 1 акт
SELECT r.status, ri.item_status, a.serial_number, a.status AS asset_status,
       (SELECT count(*) FROM handovers h WHERE h.reservation_id = r.id) AS handovers
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 6)
ORDER BY a.id;
 
-- ----------------------------------------------------------------------------
-- 2. ROLLBACK: GRIND-001 (asset 8) + BAT-007 (asset 26), клієнт 1
-- ----------------------------------------------------------------------------
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (1, 1, 'confirmed')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, v.model_id, v.asset_id, 'confirmed', now(), now() + interval '2 days', now() + interval '2 days 2 hours', v.price
FROM new_res
CROSS JOIN (VALUES (4, 8, 220), (10, 26, 200)) AS v(model_id, asset_id, price);
 
-- Після підтвердження, але до видачі, болгарку визнано пошкодженою
UPDATE equipment_assets SET status = 'damaged' WHERE id = 8;
 
-- ДО: confirmed / damaged і available / 0 актів
SELECT r.status, ri.item_status, a.serial_number, a.status AS asset_status,
       (SELECT count(*) FROM handovers h WHERE h.reservation_id = r.id) AS handovers
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 1)
ORDER BY a.id;
 
BEGIN;
-- Крок 1: акт видачі та його позиції
WITH h AS (
    INSERT INTO handovers (reservation_id, storekeeper_id)
    VALUES ((SELECT max(id) FROM reservations WHERE customer_id = 1), 3)
    RETURNING id, reservation_id
)
INSERT INTO handover_items (handover_id, reservation_item_id, asset_id, condition_out)
SELECT h.id, ri.id, ri.asset_id, 'good'
FROM h JOIN reservation_items ri ON ri.reservation_id = h.reservation_id;
 
-- Перевірка: блокуємо рядки одиниць і дивимось статус
SELECT serial_number, status FROM equipment_assets WHERE id IN (8, 26) FOR UPDATE;
 
-- GRIND-001 damaged: видачу скасовуємо
ROLLBACK;
 
-- ПІСЛЯ: те саме, що ДО (акт із кроку 1 теж скасований)
SELECT r.status, ri.item_status, a.serial_number, a.status AS asset_status,
       (SELECT count(*) FROM handovers h WHERE h.reservation_id = r.id) AS handovers
FROM reservations r
JOIN reservation_items ri ON ri.reservation_id = r.id
JOIN equipment_assets a ON a.id = ri.asset_id
WHERE r.id = (SELECT max(id) FROM reservations WHERE customer_id = 1)
ORDER BY a.id;