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