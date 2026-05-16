--1 Виведення всіх продуктів та їхніх постачальників:
SELECT cp.name_product, cp.price, s.full_name AS supplier_name
FROM Composition_products cp
JOIN Suppliers s ON cp.ID_supplier = s.ID_supplier;

--2 Кількість замовлень для кожного працівника:
SELECT w.full_name, p.name_position, COUNT(o.ID_order) AS order_count
FROM Workers w
LEFT JOIN Orders o ON w.ID_worker = o.ID_worker
JOIN Positions p ON w.ID_position = p.ID_position
GROUP BY w.full_name, p.name_position;

--3 Список страв, які містять певний продукт:
SELECT m.name_dish, cp.name_product
FROM Menu m
JOIN Product_cell pc ON m.ID_dish = pc.ID_dish
JOIN Composition_products cp ON pc.ID_product = cp.ID_product
WHERE cp.name_product = 'Помідор';

select * from product_cell

--4 Загальна вартість продуктів в замовленні:
SELECT o.ID_order, SUM(cp.price) AS total_product_cost
FROM Orders o
JOIN Dish_cell dc ON o.ID_order = dc.ID_order
JOIN Menu m ON dc.ID_dish = m.ID_dish
JOIN Product_cell pc ON m.ID_dish = pc.ID_dish
JOIN Composition_products cp ON pc.ID_product = cp.ID_product
GROUP BY o.ID_order;

--5 Знайти кількість продуктів у кожному замовленні:
SELECT o.ID_order, COUNT(pc.ID_product) AS product_count
FROM Orders o
LEFT JOIN Dish_cell dc ON o.ID_order = dc.ID_order
LEFT JOIN Menu m ON dc.ID_dish = m.ID_dish
LEFT JOIN Product_cell pc ON m.ID_dish = pc.ID_dish
GROUP BY o.ID_order;

--6 Отримати список страв та їхнього енергетичного вмісту (кількості кілоджоулів):
SELECT o.ID_order, SUM(m.energy_value_kJ) AS total_energy
FROM Orders o
JOIN Dish_cell dc ON o.ID_order = dc.ID_order
JOIN Menu m ON dc.ID_dish = m.ID_dish
GROUP BY o.ID_order;

--7 отримати постачальників, у яких поле "company" має значення NULL, і вивести продукти, які вони завезли
SELECT s.full_name AS supplier_name, cp.name_product AS product_name
FROM Suppliers s
LEFT JOIN Composition_products cp ON s.ID_supplier = cp.ID_supplier
WHERE s.company IS NULL;

--8 Запит для визначення загальної вартості замовлення та його знижки:
SELECT o.ID_order, o.order_date, a.total_price,
       (SELECT d.name_discount FROM Discount_cell dc JOIN Discount d ON dc.ID_discount = d.ID_discount WHERE dc.ID_account = a.ID_account) AS discount_name
FROM Orders o
JOIN Account a ON o.ID_order = a.ID_order;

--9 Запит для виведення працівників, які виконують посади з вказаного списку
SELECT w.full_name AS worker_name, p.name_position
FROM Workers w
JOIN Positions p ON w.ID_position = p.ID_position
WHERE p.name_position IN ('Waiter', 'Chef', 'Bartender');

--10 Запит для виведення працівників та їхніх посад з найменшими зарплатами:
SELECT w.full_name AS worker_name, p.name_position, p.salary
FROM Workers w
JOIN Positions p ON w.ID_position = p.ID_position
ORDER BY p.salary
LIMIT 5;

--11 запит, який виводить рахунки зі знижкою менше за 0.5:
SELECT a.ID_account, a.total_price, d.name_discount, d.percentage
FROM Account a
JOIN Discount_cell dc ON a.ID_account = dc.ID_account
JOIN Discount d ON dc.ID_discount = d.ID_discount
WHERE d.percentage < 0.5;

--12 запит який виводить замовлення, у яких вказана інформація про клієнта, і офіціанта (працівника), який приймав це замовлення
SELECT o.ID_order, o.order_date, o.client_information, w.full_name AS waiter_name
FROM Orders o
LEFT JOIN Workers w ON o.ID_worker = w.ID_worker
WHERE o.client_information IS NOT NULL;

--13 запит який виводить страви, у яких використовується більше одного продукту
SELECT m.name_dish, COUNT(pc.ID_product) AS product_count
FROM Menu m
JOIN Dish_cell dc ON m.ID_dish = dc.ID_dish
JOIN Product_cell pc ON dc.ID_dish = pc.ID_dish
GROUP BY m.name_dish
HAVING COUNT(pc.ID_product) > 1;

--14 запит, який виводить імена офіціантів та їхні емейли, які приймали замовлення в листопаді 2023 року
SELECT w.full_name, w.email
FROM Workers w
JOIN Orders o ON w.ID_worker = o.ID_worker
WHERE EXTRACT(YEAR FROM o.order_date) = 2023 AND EXTRACT(MONTH FROM o.order_date) = 11;

--15 запит який виводить номера столів, за якими було здійснено на суму від 100
SELECT DISTINCT o.table_number
FROM Orders o
JOIN Account a ON o.ID_order = a.ID_order
WHERE a.total_price >= '100'::money;

--16 вивести страви, у яких термін придатності продуктів проходить в 2023-12
SELECT m.name_dish, cp.name_product, cp.shelf_life
FROM Menu m
JOIN Composition_products cp ON m.ID_dish = cp.ID_product
WHERE cp.shelf_life >= '2023-12-01' and cp.shelf_life <= '2023-12-31';

--17 запит який виводить офіціантів, які приймали замовлення '2023-12-20' в проміжок часу '21:00:00' і до '23:00:00'
select * from orders

SELECT w.full_name, o.order_time
FROM Workers w
JOIN Orders o ON w.ID_worker = o.ID_worker
WHERE o.order_date = '2023-12-20' AND o.order_time BETWEEN '21:00:00' AND '23:00:00';

--18 запит, який виводить імена працівників, їхню посаду і значення зарплати
SELECT w.full_name, p.name_position, p.salary
FROM Workers w
JOIN Positions p ON w.ID_position = p.ID_position;

--19 запит який виводить час страви які замовили 2023-11-06 і їхній час приготування
SELECT m.name_dish, m.cooking_time
FROM Menu m
JOIN Dish_cell dc ON m.ID_dish = dc.ID_dish
JOIN Orders o ON dc.ID_order = o.ID_order
WHERE o.order_date = '2023-11-06';

--20 запит який виводить інформацію про офіціанта (працівника, де посада ід 15), який працює з 2015 року і його зарплату
SELECT w.full_name, w.employment_date, p.salary
FROM Workers w
JOIN Positions p ON w.ID_position = p.ID_position
WHERE w.ID_position = 15 AND w.employment_date >= '2015-01-01' and w.employment_date <= '2015-12-31';











