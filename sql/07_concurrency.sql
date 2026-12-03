-- ============================================================================
-- Equipment Rental DB - concurrency
-- Файл: sql/06_concurrency.sql
-- Роль: Учасник 3 (Життєвий цикл процесу, транзакції та конкурентний доступ)
-- ============================================================================
 
-- Крок 1. Термінал T1 (координатор Олексій)
BEGIN;
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (1, 1, 'confirmed')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, 7, 16, 'confirmed', now() + interval '20 days', now() + interval '22 days', now() + interval '22 days 2 hours', 800
FROM new_res;

-- Крок 2. Термінал T2 (координатор Олена): INSERT зависає, чекає на T1
BEGIN;
WITH new_res AS (
    INSERT INTO reservations (customer_id, coordinator_id, status)
    VALUES (2, 2, 'confirmed')
    RETURNING id
)
INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
SELECT new_res.id, 7, 16, 'confirmed', now() + interval '20 days', now() + interval '22 days', now() + interval '22 days 2 hours', 800
FROM new_res;
 
-- Крок 3. T1
COMMIT;
 
-- Крок 4. T2 одразу отримує ERROR (excl_asset_time_overlap)
ROLLBACK;
 
-- Крок 5. Перевірка: на ці дати лише одне бронювання (клієнт 1)
SELECT r.id, r.customer_id, r.coordinator_id, ri.item_status, ri.start_at, ri.end_at
FROM reservation_items ri
JOIN reservations r ON r.id = ri.reservation_id
WHERE ri.asset_id = 16
  AND ri.start_at > now() + interval '15 days';