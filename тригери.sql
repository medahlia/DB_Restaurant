--додавання продукту у якого вже минув термін придатності
CREATE OR REPLACE FUNCTION check_shelf_life()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.shelf_life <= CURRENT_DATE THEN
        RAISE EXCEPTION 'Неможливо додати продукт з минулим терміном придатності.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_shelf_life_trigger
BEFORE INSERT ON Composition_products
FOR EACH ROW
EXECUTE FUNCTION check_shelf_life();

-- Успішне додавання
INSERT INTO Composition_products (id_product, name_product, purchase_date, shelf_life, price, weight, ID_supplier)
VALUES (1006, 'Молоко', '2023-12-31', '2024-02-01', 10.99, 1.0, 1);


-- Генерує виняток через тригер
INSERT INTO Composition_products (id_product, name_product, purchase_date, shelf_life, price, weight, ID_supplier)
VALUES (1002, 'Хліб', '2023-12-31', '2022-12-01', 5.99, 0.5, 1);
---------------------------------------------------------------------------------------------------------------------
--додавання працівника, вік якого більше за 18
CREATE OR REPLACE FUNCTION check_age()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.birthdate > current_date - interval '18 years' THEN
        RAISE EXCEPTION 'Працівник повинен мати щонайменше 18 років.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_age_trigger
BEFORE INSERT ON Workers
FOR EACH ROW
EXECUTE FUNCTION check_age();

--змінювати ід, номер телефону і емейл
-- Спроба додати працівника з неправильним віком
INSERT INTO Workers (full_name, birthdate, employment_date, phone_number, email, bank_card_number, ID_position)
VALUES ('Іван Іванов', '2006-01-01', '2023-01-01', '1234567890', 'ivan@example.com', 1234567890123456, 1);

-- Спроба додати працівника з правильним віком
INSERT INTO Workers (id_worker, full_name, birthdate, employment_date, phone_number, email, bank_card_number, ID_position)
VALUES (1005, 'Петро Петров', '1990-01-01', '2023-01-01', '98765432', 'petr@example.com', 98765432101234, 2);
--------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION delete_workers_on_position_delete()
RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM Workers
    WHERE ID_position = OLD.ID_position;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_delete_workers_on_position_delete
BEFORE DELETE ON Positions
FOR EACH ROW
EXECUTE FUNCTION delete_workers_on_position_delete();
 

SELECT * FROM Positions;
SELECT * FROM Workers;

DELETE FROM Positions WHERE ID_position = 30;


-- Додати нову посаду з ім'ям "Офіціант" і зарплатою 1000
INSERT INTO Positions (ID_position, name_position, salary) 
VALUES (30, 'Психолог', 500);

INSERT INTO Workers (ID_worker, full_name, birthdate, employment_date, address, phone_number, email, bank_card_number, ID_position)
VALUES
	(1001, 'Clemens Tolchar', '1976-12-13',	'2016-08-01', '28686 Bluejay Street', '601-890-2558', 'ctolchar0@fotki.com', 3585883291422760, 30),
	(1002, 'Stefania Bonds', '1977-08-01',	'2017-09-06', '01010 Kinsman Court', '815-951-6067', 'sbonds1@nhs.uk', 3564652925287062, 30),
	(1006, 'Lonee Lode', '1998-10-06',	'2019-05-22', '7 Iowa Street', '606-374-6369', 'llode2@joomla.org', 5602232142179647, 30);
-------------------------------------------------------------------------------------------------------
--Знижка повинна бути в межах від 0 до 1 (включно)
CREATE OR REPLACE FUNCTION validate_discount()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.percentage < 0 OR NEW.percentage > 1 THEN
        RAISE EXCEPTION 'Знижка повинна бути в межах від 0 до 1 (включно)';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_discount
BEFORE INSERT OR UPDATE
ON Discount
FOR EACH ROW
EXECUTE FUNCTION validate_discount();

-- Вставимо коректну знижку
INSERT INTO Discount (id_discount, name_discount, percentage) VALUES (1001, 'Знижка 1', 0.2);

-- Оновимо знижку на коректне значення
UPDATE Discount SET percentage = 0.1 WHERE name_discount = 'Знижка 1';

UPDATE Discount SET percentage = 5 WHERE name_discount = 'Знижка 1';

-- Спробуємо вставити неприпустиму знижку (менше 0)
INSERT INTO Discount (name_discount, percentage) VALUES ('Знижка 2', -0.1);

-- Спробуємо вставити неприпустиму знижку (більше 1)
INSERT INTO Discount (name_discount, percentage) VALUES ('Знижка 3', 1.5);
-----------------------------------------------------------------------------------------
DROP FUNCTION IF EXISTS validate_order_position();

CREATE OR REPLACE FUNCTION check_waiter_position()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.ID_worker IS NOT NULL THEN
        IF NOT EXISTS (
            SELECT 1
            FROM Workers w
            WHERE w.ID_worker = NEW.ID_worker
              AND w.ID_position IN (11, 15)
        ) THEN
            RAISE EXCEPTION 'Тільки офіціанти або головні офіціанти можуть створювати нові замовлення';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS check_order_position ON Orders;

CREATE TRIGGER before_insert_order
BEFORE INSERT
ON Orders
FOR EACH ROW
EXECUTE FUNCTION check_waiter_position();

-- Приклад вставки замовлення для офіціанта
INSERT INTO Orders (id_order, table_number, order_time, client_information, ID_worker, order_date) 
VALUES (1006, 1, '12:00:00', 'Клієнт 1', 500, '2023-01-01');

select * from workers

