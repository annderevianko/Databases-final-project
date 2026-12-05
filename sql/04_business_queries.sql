-- ============================================================================
-- Equipment Rental DB - business and analytical queries
-- Файл: sql/04_business_queries.sql
-- Роль: Учасник 2 (Бізнес-правила та аналітичні запити)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Запит 1: Популярність та середня тривалість оренди різних моделей обладнання
-- Бізнес-питання: Які моделі інструментів користуються найбільшим попитом (за кількістю
-- орендованих одиниць і кількістю замовлень) та скільки складає їхня середня тривалість оренди?
-- ----------------------------------------------------------------------------
SELECT
	c.name AS category_name,
	e.brand,
	e.model_name,
	e.daily_rate,
	COUNT(r.id) AS total_item_lines,
	COUNT(DISTINCT r.reservation_id) AS distinct_reservations,
	CASE
		WHEN COUNT(r.id) = 0 THEN 0
		ELSE ROUND((EXTRACT(EPOCH FROM AVG(r.end_at - r.start_at)) / 3600.0)::numeric, 1)
	END AS avg_rental_hours
FROM equipment_models AS e
JOIN categories AS c
	ON e.category_id = c.id
LEFT JOIN reservation_items AS r
	ON r.model_id = e.id
GROUP BY
	c.name,
	e.brand,
	e.model_name,
	e.daily_rate
ORDER BY
	total_item_lines DESC,
	e.brand,
	e.model_name;

-- ----------------------------------------------------------------------------
-- Запит 2: Прострочені активні позиції оренди та хто їх орендує
-- Бізнес-питання: Які активні позиції обладнання зараз перебувають в оренді з
-- простроченим плановим часом повернення (end_at < NOW()), інформація про клієнтів
-- (хто їх орендував, контактна інформація) і на скільки годин уже затримано повернення?

-- Перевірка: Перед цим я зробила перевірку розподілу статусів. Завдяки цьому я переконалась,
-- що актуальний стан оренди відображають одночасно r.status = 'active' та ri.item_status = 'active',
-- і саме в цій групі треба шукати позиції з ri.end_at < NOW() та клієнтів, які не повернули товар

--SELECT
--	r.status AS reservation_status,
--	ri.item_status,
--	COUNT(*) AS items_count,
--	COUNT(*) FILTER (WHERE ri.end_at < NOW()) AS past_end_at_count
--FROM reservation_items AS ri
--JOIN reservations AS r
--	ON ri.reservation_id = r.id
--GROUP BY
--	r.status,
--	ri.item_status
--ORDER BY
--	items_count DESC;
-- ----------------------------------------------------------------------------
SELECT
	c.company_name,
	c.contact_person,
	c.phone,
	r.id AS reservation_id,
	ri.id AS reservation_item_id,
	e.brand,
	e.model_name,
	ri.start_at,
	ri.end_at,
	ROUND((EXTRACT(EPOCH FROM (NOW() - ri.end_at)) / 3600.0)::numeric, 1) AS overdue_hours
FROM reservation_items AS ri
JOIN reservations AS r
	ON ri.reservation_id = r.id
JOIN customers AS c
	ON r.customer_id = c.id
JOIN equipment_models AS e
	ON ri.model_id = e.id
WHERE r.status = 'active'
	AND ri.item_status = 'active'
	AND ri.end_at < NOW()
ORDER BY
	overdue_hours DESC,
	ri.end_at;

-- ----------------------------------------------------------------------------
-- Запит 3: Активність та приблизна виручка корпоративних клієнтів
-- Бізнес-питання: Які компанії-клієнти зробили найбільше закінчених/активних замовлень
-- ('closed' та 'active'), скільки позицій обладнання орендували, яку сумарну виручку
-- згенерували та коли робили останнє замовлення?
-- ----------------------------------------------------------------------------
SELECT
	c.id AS customer_id,
	c.company_name,
	c.edrpou,
	COUNT(DISTINCT r.id) AS completed_or_active_reservations,
	COUNT(ri.id) AS total_rented_items,
	COALESCE(
		ROUND(SUM(ri.daily_price * CASE
			WHEN (ri.end_at::date - ri.start_at::date) < 1
				THEN 1
			ELSE (ri.end_at::date - ri.start_at::date)
			END)::numeric,2),0.00) AS total_rental_revenue,
	MAX(r.created_at) AS last_reservation_at
FROM customers AS c
LEFT JOIN reservations AS r
	ON r.customer_id = c.id
	AND r.status IN ('closed', 'active')
LEFT JOIN reservation_items AS ri
	ON ri.reservation_id = r.id
	AND ri.item_status != 'cancelled'
GROUP BY
	c.id,
	c.company_name,
	c.edrpou
ORDER BY
	total_rental_revenue DESC,
	completed_or_active_reservations DESC;

-- ----------------------------------------------------------------------------
-- Запит 4: Стан обладнання по категоріях
-- Бізнес-питання: Скільки всього фізичних одиниць техніки (equipment_assets)
-- налічується в кожній категорії та скільки з них зараз доступні для видачі,
-- скільки зараз орендовані, пошкоджені або на обслуговуванні?

-- Перевірка: для початку я виконала перевірку, щоб переглянути, які є статуси

--SELECT
--	status,
--	COUNT(*) AS assets_count
--FROM equipment_assets
--GROUP BY
--	status
--ORDER BY
--	assets_count DESC;
-- ----------------------------------------------------------------------------
SELECT
	c.id AS category_id,
	c.name AS category_name,
	COUNT(ea.id) AS total_assets,
	SUM(CASE WHEN ea.status = 'available' THEN 1 ELSE 0 END) AS available_assets,
	SUM(CASE WHEN ea.status = 'rented' THEN 1 ELSE 0 END) AS rented_assets,
	SUM(CASE WHEN ea.status = 'damaged' THEN 1 ELSE 0 END) AS damaged_assets,
	SUM(CASE WHEN ea.status = 'maintenance' THEN 1 ELSE 0 END) AS maintenance_assets
FROM categories AS c
LEFT JOIN equipment_models AS em
	ON em.category_id = c.id
LEFT JOIN equipment_assets AS ea
	ON ea.model_id = em.id
GROUP BY
	c.id,
	c.name
ORDER BY
	total_assets DESC;