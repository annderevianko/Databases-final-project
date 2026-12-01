-- ============================================================================
-- Equipment Rental DB - Seed & Bulk Data Generator
-- Файл: sql/02_seed_data.sql
-- Роль: Учасник 1 (Архітектор моделі та генератор даних)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- ЧАСТИНА А: Точні детерміновані сценарії (35 асетів, 12 моделей, 6 клієнтів)
-- ----------------------------------------------------------------------------

-- Категорії (5)
INSERT INTO categories (id, name, description) VALUES
(1, 'Перфоратори та Дрилі', 'Електроінструмент для свердління та буріння у бетоні й цеглі'),
(2, 'Кутові шліфмашини', 'Болгарки різного діаметру диска та потужності'),
(3, 'Генератори', 'Бензинові та дизельні генератори від 2.2 до 7.5 кВт'),
(4, 'Акумулятори та ЗП', 'Акумуляторні блоки 18V/40V та швидкі зарядні станції'),
(5, 'Вимірювальна техніка', 'Лазерні нівеліри, дальноміри та тепловізори');

-- Моделі (12)
INSERT INTO equipment_models (id, category_id, brand, model_name, power_specs, daily_rate) VALUES
(1, 1, 'Bosch', 'GBH 2-28 F', '880 W, SDS-Plus, 3.2 J', 350.00),
(2, 1, 'Makita', 'DHR242Z', '18V Li-Ion, SDS-Plus, 2.0 J', 400.00),
(3, 1, 'DeWalt', 'DCH273N', '18V XR Brushless, 2.1 J', 420.00),
(4, 2, 'Bosch', 'GWS 9-125', '900 W, круг 125 мм', 220.00),
(5, 2, 'Makita', 'GA9020', '2200 W, круг 230 мм', 280.00),
(6, 2, 'DeWalt', 'DCG405N', '18V XR, круг 125 мм', 310.00),
(7, 3, 'Honda', 'EU22i', '2.2 kW, Inverter 230V', 800.00),
(8, 3, 'Honda', 'EG 5500', '5.5 kW, Бензин, 230V', 1100.00),
(9, 4, 'Makita', 'BL1850B', '18V, 5.0 Ah Li-Ion', 150.00),
(10, 4, 'Bosch', 'ProCORE18V', '18V, 8.0 Ah Li-Ion', 200.00),
(11, 5, 'Leica', 'LINO L2P5G', 'Зелений промінь, 30 м', 450.00),
(12, 5, 'Bosch', 'GTC 400 C', 'Тепловізор -10°C...+400°C', 750.00);

-- Асети (35 фізичних одиниць)
INSERT INTO equipment_assets (id, model_id, serial_number, inventory_number, status) VALUES
(1, 1, 'DRILL-001', 'INV-1001', 'available'),
(2, 1, 'DRILL-002', 'INV-1002', 'damaged'),
(3, 1, 'DRILL-003', 'INV-1003', 'available'),
(4, 2, 'DRILL-004', 'INV-1004', 'rented'),
(5, 2, 'DRILL-005', 'INV-1005', 'available'),
(6, 3, 'DRILL-006', 'INV-1006', 'available'),
(7, 3, 'DRILL-007', 'INV-1007', 'available'),
(8, 4, 'GRIND-001', 'INV-2001', 'available'),
(9, 4, 'GRIND-002', 'INV-2002', 'available'),
(10, 5, 'GRIND-003', 'INV-2003', 'available'),
(11, 5, 'GRIND-004', 'INV-2004', 'available'),
(12, 5, 'GRIND-005', 'INV-2005', 'maintenance'),
(13, 6, 'GRIND-006', 'INV-2006', 'available'),
(14, 6, 'GRIND-007', 'INV-2007', 'available'),
(15, 7, 'GEN-001', 'INV-3001', 'rented'),
(16, 7, 'GEN-002', 'INV-3002', 'available'),
(17, 7, 'GEN-003', 'INV-3003', 'maintenance'),
(18, 8, 'GEN-004', 'INV-3004', 'available'),
(19, 8, 'GEN-005', 'INV-3005', 'available'),
(20, 9, 'BAT-001', 'INV-4001', 'rented'),
(21, 9, 'BAT-002', 'INV-4002', 'available'),
(22, 9, 'BAT-003', 'INV-4003', 'available'),
(23, 9, 'BAT-004', 'INV-4004', 'available'),
(24, 9, 'BAT-005', 'INV-4005', 'available'),
(25, 10, 'BAT-006', 'INV-4006', 'available'),
(26, 10, 'BAT-007', 'INV-4007', 'available'),
(27, 10, 'BAT-008', 'INV-4008', 'available'),
(28, 11, 'MEAS-001', 'INV-5001', 'available'),
(29, 11, 'MEAS-002', 'INV-5002', 'available'),
(30, 11, 'MEAS-003', 'INV-5003', 'available'),
(31, 12, 'MEAS-004', 'INV-5004', 'available'),
(32, 12, 'MEAS-005', 'INV-5005', 'available'),
(33, 12, 'MEAS-006', 'INV-5006', 'available'),
(34, 1, 'DRILL-008', 'INV-1008', 'available'),
(35, 2, 'DRILL-009', 'INV-1009', 'available');

-- Клієнти (6 організацій)
INSERT INTO customers (id, company_name, edrpou, contact_person, phone, email) VALUES
(1, 'ТОВ БудМастер Київ', '38492011', 'Іван Коваленко', '+380442001122', 'info@budmaster.kyiv.ua'),
(2, 'ПП Синергія Буд', '40192833', 'Олена Мельник', '+380503334455', 'office@synergy-bud.ua'),
(3, 'ТОВ ІнфраСтруктура', '31294055', 'Сергій Бондаренко', '+380674445566', 'contact@infra.com.ua'),
(4, 'ТОВ Київ Житло Буд', '39102944', 'Микола Ткаченко', '+380509998877', 'admin@kyiv-zhytlo.com.ua'),
(5, 'ПП Столиця Ремонт', '41203955', 'Оксана Ковальчук', '+380631112244', 'stolytcya@remont.kyiv.ua'),
(6, 'ТОВ УкрБуд Монтаж', '37482911', 'Андрій Шевченко', '+380672223355', 'montazh@ukrbud.com.ua');

-- Персонал (6 співробітників)
INSERT INTO staff (id, full_name, role, phone, email) VALUES
(1, 'Олексій Координатор', 'coordinator', '+380501112233', 'coord1@rental.ua'),
(2, 'Олена Координатор', 'coordinator', '+380501112244', 'coord2@rental.ua'),
(3, 'Василь Комірник', 'storekeeper', '+380502223344', 'store1@rental.ua'),
(4, 'Петро Комірник', 'storekeeper', '+380502223355', 'store2@rental.ua'),
(5, 'Дмитро Технік', 'technician', '+380503334455', 'tech1@rental.ua'),
(6, 'Артем Технік', 'technician', '+380503334466', 'tech2@rental.ua');

-- ----------------------------------------------------------------------------
-- Сценарії Частини A
-- ----------------------------------------------------------------------------

-- Сценарій 1: Завершене бронювання
INSERT INTO reservations (id, customer_id, coordinator_id, status, created_at) VALUES (1, 1, 1, 'closed', now() - interval '10 days');
INSERT INTO reservation_items (id, reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (1, 1, 1, 1, 'completed', now() - interval '9 days', now() - interval '7 days', now() - interval '7 days' + interval '2 hours', 350.00);
INSERT INTO handovers (id, reservation_id, storekeeper_id, handover_at) VALUES (1, 1, 3, now() - interval '9 days');
INSERT INTO handover_items (id, handover_id, reservation_item_id, asset_id, condition_out) VALUES (1, 1, 1, 1, 'good');
INSERT INTO returns (id, storekeeper_id, returned_at) VALUES (1, 3, now() - interval '7 days');
INSERT INTO return_items (id, return_id, handover_item_id, result_status) VALUES (1, 1, 1, 'ok');
INSERT INTO inspections (id, return_item_id, asset_id, technician_id, result, created_at) VALUES (1, 1, 1, 5, 'ok', now() - interval '7 days');

-- Сценарій 2: Комплект «Дриль + Акумулятор»
INSERT INTO reservations (id, customer_id, coordinator_id, status, created_at) VALUES (2, 2, 1, 'active', now() - interval '2 days');
INSERT INTO reservation_items (id, reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES
(2, 2, 2, 4, 'active', now() - interval '1 day', now() + interval '2 days', now() + interval '2 days' + interval '2 hours', 400.00),
(3, 2, 9, 20, 'active', now() - interval '1 day', now() + interval '2 days', now() + interval '2 days' + interval '2 hours', 150.00);
INSERT INTO handovers (id, reservation_id, storekeeper_id, handover_at) VALUES (2, 2, 3, now() - interval '1 day');
INSERT INTO handover_items (id, handover_id, reservation_item_id, asset_id, condition_out) VALUES (2, 2, 2, 4, 'good'), (3, 2, 3, 20, 'good');

-- Сценарій 3: Пошкоджена одиниця (DRILL-002)
INSERT INTO reservations (id, customer_id, coordinator_id, status, created_at) VALUES (3, 3, 2, 'closed', now() - interval '15 days');
INSERT INTO reservation_items (id, reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (4, 3, 1, 2, 'completed', now() - interval '14 days', now() - interval '12 days', now() - interval '12 days' + interval '2 hours', 350.00);
INSERT INTO handovers (id, reservation_id, storekeeper_id, handover_at) VALUES (3, 3, 4, now() - interval '14 days');
INSERT INTO handover_items (id, handover_id, reservation_item_id, asset_id, condition_out) VALUES (4, 3, 4, 2, 'good');
INSERT INTO returns (id, storekeeper_id, returned_at) VALUES (2, 4, now() - interval '12 days');
INSERT INTO return_items (id, return_id, handover_item_id, result_status) VALUES (2, 2, 4, 'damaged');
INSERT INTO inspections (id, return_item_id, asset_id, technician_id, result, issue_description, unavailable_from, available_from, created_at) VALUES (2, 2, 2, 5, 'damaged', 'Зламано ударний механізм патрона SDS-Plus', now() - interval '12 days', now() + interval '5 days', now() - interval '12 days');

-- Сценарій 4: Прострочена активна оренда
INSERT INTO reservations (id, customer_id, coordinator_id, status, created_at) VALUES (4, 4, 1, 'active', now() - interval '5 days');
INSERT INTO reservation_items (id, reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (5, 4, 7, 15, 'active', now() - interval '4 days', now() - interval '1 day', now() - interval '1 day' + interval '2 hours', 800.00);
INSERT INTO handovers (id, reservation_id, storekeeper_id, handover_at) VALUES (4, 4, 3, now() - interval '4 days');
INSERT INTO handover_items (id, handover_id, reservation_item_id, asset_id, condition_out) VALUES (5, 4, 5, 15, 'good');

-- Сценарій 5: Запит (requested)
INSERT INTO reservations (id, customer_id, coordinator_id, status, created_at) VALUES (5, 5, 2, 'requested', now() - interval '3 hours');
INSERT INTO reservation_items (id, reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (6, 5, 12, NULL, 'requested', now() + interval '1 day', now() + interval '3 days', now() + interval '3 days' + interval '2 hours', 750.00);

-- Сценарій 6: Скасовано (cancelled)
INSERT INTO reservations (id, customer_id, coordinator_id, status, created_at) VALUES (6, 6, 1, 'cancelled', now() - interval '2 days');
INSERT INTO reservation_items (id, reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (7, 6, 5, NULL, 'cancelled', now() + interval '2 days', now() + interval '4 days', now() + interval '4 days' + interval '2 hours', 280.00);

-- Сценарій 7: Майбутнє підтверджене бронювання на єдиний вільний генератор (asset 16)
INSERT INTO reservations (id, customer_id, coordinator_id, status, created_at) VALUES (7, 1, 2, 'confirmed', now() - interval '1 day');
INSERT INTO reservation_items (id, reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price) VALUES (8, 7, 7, 16, 'confirmed', now() + interval '5 days', now() + interval '8 days', now() + interval '8 days' + interval '2 hours', 800.00);

-- Скидання послідовностей ID для Part A
SELECT setval(pg_get_serial_sequence('categories', 'id'), (SELECT max(id) FROM categories));
SELECT setval(pg_get_serial_sequence('equipment_models', 'id'), (SELECT max(id) FROM equipment_models));
SELECT setval(pg_get_serial_sequence('equipment_assets', 'id'), (SELECT max(id) FROM equipment_assets));
SELECT setval(pg_get_serial_sequence('customers', 'id'), (SELECT max(id) FROM customers));
SELECT setval(pg_get_serial_sequence('staff', 'id'), (SELECT max(id) FROM staff));
SELECT setval(pg_get_serial_sequence('reservations', 'id'), (SELECT max(id) FROM reservations));
SELECT setval(pg_get_serial_sequence('reservation_items', 'id'), (SELECT max(id) FROM reservation_items));
SELECT setval(pg_get_serial_sequence('handovers', 'id'), (SELECT max(id) FROM handovers));
SELECT setval(pg_get_serial_sequence('handover_items', 'id'), (SELECT max(id) FROM handover_items));
SELECT setval(pg_get_serial_sequence('returns', 'id'), (SELECT max(id) FROM returns));
SELECT setval(pg_get_serial_sequence('return_items', 'id'), (SELECT max(id) FROM return_items));
SELECT setval(pg_get_serial_sequence('inspections', 'id'), (SELECT max(id) FROM inspections));


-- ----------------------------------------------------------------------------
-- ЧАСТИНА В: Масовий синтетичний генератор
-- ----------------------------------------------------------------------------

SELECT setseed(0.42);

DO $$
DECLARE
    v_model_count int := 25;
    v_cust_count int := 30;

    v_model_id bigint;
    v_assets_in_model int;
    v_asset RECORD;
    v_curr_time timestamptz;
    v_end_time timestamptz;
    v_block_time timestamptz;

    v_res_id bigint;
    v_res_item_id bigint;
    v_handover_id bigint;
    v_handover_item_id bigint;
    v_return_id bigint;
    v_return_item_id bigint;

    v_cust_id bigint;
    v_coord_id bigint;
    v_store_id bigint;
    v_tech_id bigint;

    v_rent_days int;
    v_idle_hours int;
    v_is_damaged boolean;
    v_daily_rate numeric(12,2);
    v_brand text;
    v_status_rand float;
    v_total_customers int;
BEGIN
    -- 1. Додавання нових клієнтів
    FOR i IN 7..(6 + v_cust_count) LOOP
        INSERT INTO customers (company_name, edrpou, contact_person, phone, email)
        VALUES (
            'Будівельна компанія №' || i,
            (20000000 + i)::text,
            'Менеджер ' || i,
            '+38044' || (5000000 + i)::text,
            'corp' || i || '@builder-group.kyiv.ua'
        );
    END LOOP;

    -- 2. Додавання моделей із перекосом за кількістю асетів
    FOR m IN 13..(12 + v_model_count) LOOP
        v_brand := CASE WHEN m % 3 = 0 THEN 'Makita' WHEN m % 3 = 1 THEN 'Bosch' ELSE 'DeWalt' END;

        INSERT INTO equipment_models (category_id, brand, model_name, power_specs, daily_rate)
        VALUES (
            (m % 5) + 1,
            v_brand,
            'Industrial Line ' || m,
            (1000 + m * 50)::text || ' W',
            250.00 + ((m % 10) * 60)
        ) RETURNING id INTO v_model_id;

        v_assets_in_model := 3 + floor(power(random(), 2.0) * 20)::int;

        FOR a IN 1..v_assets_in_model LOOP
            INSERT INTO equipment_assets (model_id, serial_number, inventory_number, status)
            VALUES (
                v_model_id,
                'BULK-SN-' || m || '-' || a || '-' || floor(random()*8999 + 1000)::int,
                'INV-B-' || m || '-' || a,
                'available'
            );
        END LOOP;
    END LOOP;

    SELECT count(*) INTO v_total_customers FROM customers;

    -- 3. Хронологічний цикл оренди по згенерованих асетах (id > 35)
    FOR v_asset IN SELECT id, model_id FROM equipment_assets WHERE id > 35 ORDER BY id LOOP

        v_curr_time := now() - interval '700 days' + (random() * interval '3 days');
        SELECT daily_rate INTO v_daily_rate FROM equipment_models WHERE id = v_asset.model_id;

        WHILE v_curr_time < (now() + interval '10 days') LOOP

            v_rent_days := 1 + floor(power(random(), 1.5) * 13)::int;
            v_idle_hours := floor(power(random(), 1.8) * 240)::int;

            v_curr_time := v_curr_time + (v_idle_hours || ' hours')::interval;
            v_end_time := v_curr_time + (v_rent_days || ' days')::interval;
            v_block_time := v_end_time + interval '2 hours';

            SELECT id INTO v_cust_id FROM customers ORDER BY id
            OFFSET floor(power(random(), 2.0) * v_total_customers) LIMIT 1;

            SELECT id INTO v_coord_id FROM staff WHERE role = 'coordinator' ORDER BY random() LIMIT 1;
            SELECT id INTO v_store_id FROM staff WHERE role = 'storekeeper' ORDER BY random() LIMIT 1;
            SELECT id INTO v_tech_id FROM staff WHERE role = 'technician' ORDER BY random() LIMIT 1;

            v_status_rand := random();

            IF v_end_time < now() THEN
                -- Слоти у минулому: ТІЛЬКИ closed (97%) або cancelled (3%). Жодних requested у минулому!
                IF v_status_rand < 0.03 THEN
                    INSERT INTO reservations (customer_id, coordinator_id, status, created_at)
                    VALUES (v_cust_id, v_coord_id, 'cancelled', v_curr_time) RETURNING id INTO v_res_id;

                    INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
                    VALUES (v_res_id, v_asset.model_id, NULL, 'cancelled', v_curr_time, v_end_time, v_block_time, v_daily_rate);
                ELSE
                    INSERT INTO reservations (customer_id, coordinator_id, status, created_at)
                    VALUES (v_cust_id, v_coord_id, 'closed', v_curr_time - interval '2 hours') RETURNING id INTO v_res_id;

                    INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
                    VALUES (v_res_id, v_asset.model_id, v_asset.id, 'completed', v_curr_time, v_end_time, v_block_time, v_daily_rate) RETURNING id INTO v_res_item_id;

                    INSERT INTO handovers (reservation_id, storekeeper_id, handover_at)
                    VALUES (v_res_id, v_store_id, v_curr_time) RETURNING id INTO v_handover_id;

                    INSERT INTO handover_items (handover_id, reservation_item_id, asset_id, condition_out)
                    VALUES (v_handover_id, v_res_item_id, v_asset.id, 'good') RETURNING id INTO v_handover_item_id;

                    INSERT INTO returns (storekeeper_id, returned_at)
                    VALUES (v_store_id, v_end_time) RETURNING id INTO v_return_id;

                    v_is_damaged := (random() < 0.039);

                    INSERT INTO return_items (return_id, handover_item_id, result_status)
                    VALUES (v_return_id, v_handover_item_id, CASE WHEN v_is_damaged THEN 'damaged' ELSE 'ok' END) RETURNING id INTO v_return_item_id;

                    INSERT INTO inspections (return_item_id, asset_id, technician_id, result, issue_description, unavailable_from, available_from, created_at)
                    VALUES (
                        v_return_item_id, v_asset.id, v_tech_id,
                        CASE WHEN v_is_damaged THEN 'damaged' ELSE 'ok' END,
                        CASE WHEN v_is_damaged THEN 'Знос механічних вузлів' ELSE NULL END,
                        CASE WHEN v_is_damaged THEN v_end_time ELSE NULL END,
                        CASE WHEN v_is_damaged THEN v_end_time + interval '4 days' ELSE NULL END,
                        v_end_time + interval '45 minutes'
                    );

                    IF v_is_damaged THEN
                        v_curr_time := v_end_time + interval '4 days';
                    ELSE
                        v_curr_time := v_block_time;
                    END IF;
                END IF;

            ELSIF v_curr_time <= now() AND v_end_time >= now() THEN
                -- Поточна активна оренда
                INSERT INTO reservations (customer_id, coordinator_id, status, created_at)
                VALUES (v_cust_id, v_coord_id, 'active', v_curr_time - interval '1 hour') RETURNING id INTO v_res_id;

                INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
                VALUES (v_res_id, v_asset.model_id, v_asset.id, 'active', v_curr_time, v_end_time, v_block_time, v_daily_rate) RETURNING id INTO v_res_item_id;

                INSERT INTO handovers (reservation_id, storekeeper_id, handover_at)
                VALUES (v_res_id, v_store_id, v_curr_time) RETURNING id INTO v_handover_id;

                INSERT INTO handover_items (handover_id, reservation_item_id, asset_id, condition_out)
                VALUES (v_handover_id, v_res_item_id, v_asset.id, 'good');

                UPDATE equipment_assets SET status = 'rented' WHERE id = v_asset.id;
                v_curr_time := v_block_time;

            ELSE
                -- Майбутні слоти: створення СВІЖИХ необроблених requested або підтверджених confirmed
                IF v_status_rand < 0.25 THEN
                    -- Свіжа необроблена заявка, створена протягом останніх 3 днів
                    INSERT INTO reservations (customer_id, coordinator_id, status, created_at)
                    VALUES (v_cust_id, v_coord_id, 'requested', now() - (random() * interval '3 days')) RETURNING id INTO v_res_id;

                    INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
                    VALUES (v_res_id, v_asset.model_id, NULL, 'requested', v_curr_time, v_end_time, v_block_time, v_daily_rate);
                ELSE
                    -- Майбутнє підтверджене бронювання (confirmed)
                    INSERT INTO reservations (customer_id, coordinator_id, status, created_at)
                    VALUES (v_cust_id, v_coord_id, 'confirmed', now()) RETURNING id INTO v_res_id;

                    INSERT INTO reservation_items (reservation_id, model_id, asset_id, item_status, start_at, end_at, blocked_until, daily_price)
                    VALUES (v_res_id, v_asset.model_id, v_asset.id, 'confirmed', v_curr_time, v_end_time, v_block_time, v_daily_rate);
                END IF;

                v_curr_time := v_block_time;
            END IF;

        END LOOP;
    END LOOP;

    -- 4. Оновлення статусів пошкоджених асетів
    UPDATE equipment_assets a
    SET status = 'damaged'
    FROM inspections i
    WHERE i.asset_id = a.id
      AND i.result = 'damaged'
      AND i.available_from > now()
      AND a.status = 'available';

    -- 5. Фінальне скидання послідовностей
    PERFORM setval(pg_get_serial_sequence('categories', 'id'), (SELECT max(id) FROM categories));
    PERFORM setval(pg_get_serial_sequence('equipment_models', 'id'), (SELECT max(id) FROM equipment_models));
    PERFORM setval(pg_get_serial_sequence('equipment_assets', 'id'), (SELECT max(id) FROM equipment_assets));
    PERFORM setval(pg_get_serial_sequence('customers', 'id'), (SELECT max(id) FROM customers));
    PERFORM setval(pg_get_serial_sequence('reservations', 'id'), (SELECT max(id) FROM reservations));
    PERFORM setval(pg_get_serial_sequence('reservation_items', 'id'), (SELECT max(id) FROM reservation_items));
    PERFORM setval(pg_get_serial_sequence('handovers', 'id'), (SELECT max(id) FROM handovers));
    PERFORM setval(pg_get_serial_sequence('handover_items', 'id'), (SELECT max(id) FROM handover_items));
    PERFORM setval(pg_get_serial_sequence('returns', 'id'), (SELECT max(id) FROM returns));
    PERFORM setval(pg_get_serial_sequence('return_items', 'id'), (SELECT max(id) FROM return_items));
    PERFORM setval(pg_get_serial_sequence('inspections', 'id'), (SELECT max(id) FROM inspections));

END $$;

ANALYZE;