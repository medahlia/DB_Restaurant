DROP VIEW IF EXISTS OrderDetails;
--Це представлення містить інформацію про деталі замовлень. 
--Кожен рядок представлення відображає окремий елемент замовлення,
--включаючи ідентифікатор замовлення, інформацію про клієнта, ідентифікатор страви та інші деталі. 

CREATE OR REPLACE VIEW OrderDetails AS
SELECT
    o.ID_order,
    o.client_information,
    d.ID_dish,
    m.name_dish,
    m.price
FROM
    Orders o
    JOIN Dish_cell d ON o.ID_order = d.ID_order
    JOIN Menu m ON d.ID_dish = m.ID_dish;

select * from OrderDetails where id_order = 1;
------------------------------------------------------------
--Кожен рядок представлення включає ідентифікатор працівника, повне ім'я працівника,
--назву його посади та дату прийому на роботу
CREATE OR REPLACE VIEW WorkSchedule AS
SELECT
    w.ID_worker,
    w.full_name,
    p.name_position,
    w.employment_date
FROM
    Workers w
    JOIN Positions p ON w.ID_position = p.ID_position;

select * from WorkSchedule
-------------------------------------------------------------
--Кожен рядок містить ідентифікатор продукту, назву продукту, дату закупівлі,
--повне ім'я та компанію постачальника і його контактний номер
CREATE OR REPLACE VIEW ProductSupplierInfo AS
SELECT
    cp.ID_product,
    cp.name_product,
    cp.purchase_date,
    s.full_name AS supplier_name,
    s.company AS supplier_company,
    s.phone_number AS supplier_phone
FROM
    Composition_products cp
    JOIN Suppliers s ON cp.ID_supplier = s.ID_supplier;

select * from ProductSupplierInfo

