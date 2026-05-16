select * from composition_products;
select * from dish_cell;

DELETE FROM workers
WHERE id_worker BETWEEN 501 AND 1000;

delete from dish_cell


INSERT INTO Positions (name_position, salary)
VALUES 
	('Manager', 24000),
	('Administrator', 50000),
	('Executive Director', 75000),
	('Head of Kitchen', 50000),
	('Sous-Chef', 80000),
	('Station Cook', 30000),
	('Chef', 100000),
	('Cook', 50000),
	('Assistant Chef', 24000),
	('Cleaning team', 8000),
	('Head Waiter', 15000),
	('Reception', 24000),
	('Sommelier', 30000),
	('Bartender', 15000),
	('Waiter', 10000);
	

CREATE TABLE IF NOT EXISTS Positions (
	ID_position SERIAL PRIMARY KEY,
	name_position VARCHAR(225) NOT NULL,
	salary MONEY NOT NULL
);

select * from account
select * from composition_products
select * from discount
select * from discount_cell
select * from dish_cell
select * from menu
select * from orders
select * from positions
select * from product_cell
select * from suppliers
select * from workers


ALTER TABLE discount_cell
ADD CONSTRAINT id_account UNIQUE (id_account);

ALTER TABLE Orders
ADD CONSTRAINT order_date_not_null CHECK (order_date IS NOT NULL);


select * from Account
alter table Orders
add column order_date date;


-----------------
SELECT * FROM Composition_products WHERE shelf_life <= '2023-12-31';

--1
explain analyze SELECT * FROM Composition_products WHERE shelf_life <= '2023-12-31';

create index product_index on Composition_products(shelf_life);

--2
create index worker_index on workers(ID_worker);

--3
create index order_index on orders(ID_order);

--3
create index dish_index on menu(ID_dish);


