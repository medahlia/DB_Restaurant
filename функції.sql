-- середня ціна продуктів у вказаного постачальника
DROP FUNCTION IF EXISTS calculate_average_price(integer);

CREATE OR REPLACE FUNCTION calculate_average_price(
    supplier_id INTEGER
) RETURNS NUMERIC(10,4) AS $$
DECLARE
    total_price NUMERIC(10,4) := 0;
    total_weight NUMERIC(10,4) := 0;
    average_price NUMERIC(10,4);
BEGIN
    SELECT SUM(cp.price::NUMERIC / cp.weight), COUNT(cp.ID_product)
    INTO total_price, total_weight
    FROM Composition_products cp
    WHERE cp.ID_supplier = supplier_id;

    IF total_weight > 0 THEN
        average_price := CAST(total_price / total_weight AS NUMERIC(10,4));
    ELSE
        average_price := 0;
    END IF;

    RETURN average_price;
END;
$$ LANGUAGE plpgsql;

SELECT calculate_average_price(1); -- Replace 1 with the actual ID of the supplier you're interested in

-----------------------------------------------------------------------
DROP FUNCTION IF EXISTS compare_unit_prices(VARCHAR(225));

--порівняння варторсті одиниці вказаного продукта у різних постачальників
CREATE OR REPLACE FUNCTION compare_unit_prices(
    product_name VARCHAR(225)
) RETURNS TABLE (
    supplier_id INTEGER,
    supplier_name VARCHAR(225),
    company_name VARCHAR(225),
    unit_price NUMERIC(10,4)
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        cp.ID_supplier,
        s.full_name AS supplier_name,
        s.company AS company_name,
        ROUND((cp.price::NUMERIC / cp.weight)::NUMERIC, 4) AS unit_price
    FROM
        Composition_products cp
    JOIN
        Suppliers s ON cp.ID_supplier = s.ID_supplier
    WHERE
        cp.name_product = product_name;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM compare_unit_prices('Juice - Pineapple, 341 Ml');

--------------------------------------------------
--який офіціант прийняв найбільшу кількість замовлень за вказаний місяць
CREATE OR REPLACE PROCEDURE find_top_waiter(IN target_year INT, IN target_month INT)
AS $$
DECLARE
    waiter_id INT;
    waiter_name VARCHAR(225);
    order_count INT;
BEGIN
    SELECT
        w.ID_worker,
        w.full_name,
        COUNT(o.ID_order) AS order_count
    INTO
        waiter_id,
        waiter_name,
        order_count
    FROM
        Workers w
    JOIN
        Orders o ON w.ID_worker = o.ID_worker
    WHERE
        EXTRACT(YEAR FROM o.order_date) = target_year
        AND EXTRACT(MONTH FROM o.order_date) = target_month
    GROUP BY
        w.ID_worker
    ORDER BY
        order_count DESC
    LIMIT 1;

    IF order_count IS NOT NULL THEN
        RAISE NOTICE 'Top waiter for year % and month %: ID: %, Name: %, Order Count: %', target_year, target_month, waiter_id, waiter_name, order_count;
    ELSE
        RAISE NOTICE 'No orders for the specified year and month.';
    END IF;

    RETURN;
END;
$$ LANGUAGE plpgsql;

CALL find_top_waiter(target_year => 2023, target_month => 12);

-------------------------------------------------------------------------
DROP FUNCTION IF EXISTS expired_products();
--у яких продуктів закінчився термін придатності
CREATE OR REPLACE FUNCTION expired_products()
RETURNS TABLE (
    product_name VARCHAR(225),
    purchase_date DATE,
    shelf_life DATE
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        cp.name_product,
        cp.purchase_date,
        cp.shelf_life
    FROM
        Composition_products cp
    WHERE
        cp.shelf_life < CURRENT_DATE;

END;
$$ LANGUAGE plpgsql;

SELECT * FROM expired_products();
-----------------------------------------------------------------------------
--скільки замовлень отримали знижку за вказаною назвою знижки 
CREATE OR REPLACE PROCEDURE orders_with_discount(IN discount_name VARCHAR(225))
LANGUAGE plpgsql
AS $$
DECLARE
    discount_id INT;
    orders_count INT;
BEGIN
    -- Знаходимо ID знижки за назвою
    SELECT ID_discount INTO discount_id
    FROM Discount
    WHERE name_discount = discount_name;

    -- Перевіряємо чи знайдена знижка існує
    IF discount_id IS NOT NULL THEN
        -- Рахуємо кількість замовлень з даною знижкою
        SELECT COUNT(dc.ID_account) INTO orders_count
        FROM Discount_cell dc
        WHERE dc.ID_discount = discount_id;

        -- Виводимо повідомлення
        RAISE NOTICE 'Замовлень зі знижкою "%", отримали: %', discount_name, orders_count;
    ELSE
        -- Якщо знижка не знайдена, виводимо повідомлення
        RAISE NOTICE 'Знижка "%s" не знайдена.', discount_name;
    END IF;
END;
$$;

call orders_with_discount('happy day');
--------------------------------------------------------------------------
--проміжок часу (наприклад, 9:00:00-9:59:59) і кількість прийнятих замовлень за цей час. виводить також загальну кількість замовлень за вказаний день
CREATE OR REPLACE PROCEDURE orders_by_time_period(IN specified_date DATE)
AS $$
DECLARE
    current_hour INT := 9; 
    current_period_start TIME;
    current_period_end TIME;
    orders_count INT := 0;
BEGIN
    WHILE current_hour < 23 LOOP
        current_period_start := make_time(current_hour, 0, 0);
        current_period_end := make_time(current_hour, 59, 59);

        SELECT COUNT(ID_order)
        INTO orders_count
        FROM Orders
        WHERE order_date = specified_date
              AND order_time BETWEEN current_period_start AND current_period_end;

        RAISE NOTICE 'Orders count for period % - %: %', current_period_start, current_period_end, orders_count;

        current_hour := current_hour + 1;
    END LOOP;

    SELECT COUNT(ID_order)
    INTO orders_count
    FROM Orders
    WHERE order_date = specified_date;

    RAISE NOTICE 'Total orders count for %: %', specified_date, orders_count;
END;
$$ LANGUAGE plpgsql;

call orders_by_time_period(DATE '2023-11-06');

SELECT *
FROM Orders
WHERE order_date = DATE '2023-11-06';
-----------------------------------------------------------------------------------
DROP FUNCTION IF EXISTS days_worked_by_employee();
--скільки днів працює кожен працівник
CREATE OR REPLACE FUNCTION days_worked_by_employee()
RETURNS TABLE (
    ID_worker INT,
    full_name VARCHAR(225),
    employment_date DATE,
    days_worked INT
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        w.ID_worker,
        w.full_name,
        w.employment_date,
        EXTRACT(DAY FROM current_date - w.employment_date) AS days_worked
    FROM
        Workers w;
END;
$$ LANGUAGE plpgsql;

select * from days_worked_by_employee();

SELECT *
FROM workers
WHERE id_worker = 19;
----------------------------------------------------------------------------------------
--скільки сумарно витрачається грошей на кожну посаду
CREATE OR REPLACE FUNCTION employee_expenses_by_position()
RETURNS TABLE (
    position_name VARCHAR(225),
    salary MONEY,
    num_employees INT,
    total_expenses MONEY
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        p.name_position,
        p.salary,
        CAST(COUNT(w.ID_worker) AS INT) AS num_employees,
        COUNT(w.ID_worker) * p.salary AS total_expenses
    FROM
        Positions p
    LEFT JOIN
        Workers w ON p.ID_position = w.ID_position
    GROUP BY
        p.ID_position, p.name_position, p.salary;
END;
$$ LANGUAGE plpgsql;

select * from employee_expenses_by_position();
----------------------------------------------------------------------------------------
--який столик найпопулярніший
CREATE OR REPLACE PROCEDURE find_most_popular_table()
AS $$
DECLARE
    popular_table_number SMALLINT;
    total_orders INT;
BEGIN
    SELECT
        table_number,
        COUNT(*) INTO popular_table_number, total_orders
    FROM
        Orders
    WHERE
        table_number IS NOT NULL
    GROUP BY
        table_number
    ORDER BY
        total_orders DESC
    LIMIT 1;

    RAISE NOTICE 'The most popular table is Table % with % orders.', popular_table_number, total_orders;
END;
$$ LANGUAGE plpgsql;

call find_most_popular_table();

select *
from orders
where table_number = 29;
---------------------------------------------------------------------------------------------
--загальна сума, що витрачена на закупку продуктів у вказаному місяці
CREATE OR REPLACE PROCEDURE total_spent_on_products(in_month INT, in_year INT)
AS $$
DECLARE
    total_money_spent MONEY;
BEGIN
    SELECT
        SUM(cp.price) INTO total_money_spent
    FROM
        Composition_products cp
    JOIN
        Orders o ON cp.ID_product = o.ID_order
    WHERE
        EXTRACT(MONTH FROM o.order_date) = in_month
        AND EXTRACT(YEAR FROM o.order_date) = in_year;

    RAISE NOTICE 'Загальна сума витрачена на продукти в %-%: %', in_year, in_month, total_money_spent;
END;
$$ LANGUAGE plpgsql;

CALL total_spent_on_products(12, 2023);
-----------------------------------------------------------------------------------------------













select * from discount_cell



select * from orders


select * from menu


select * from suppliers
select * from Composition_products