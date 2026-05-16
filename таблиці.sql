CREATE TABLE IF NOT EXISTS Suppliers (
	ID_supplier SERIAL PRIMARY KEY,
	full_name VARCHAR(225) NOT NULL,
	company VARCHAR(225),
	phone_number VARCHAR(20) UNIQUE NOT NULL,
	email VARCHAR(225) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS Composition_products (
    ID_product SERIAL PRIMARY KEY,
    name_product VARCHAR(225) NOT NULL,
    purchase_date DATE CHECK (purchase_date >= '2015-01-01'::DATE) NOT NULL,
    shelf_life DATE NOT NULL,
    price MONEY NOT NULL,
    weight REAL NOT NULL,
    ID_supplier SERIAL, 
    FOREIGN KEY (ID_supplier) REFERENCES Suppliers(ID_supplier)
);

CREATE TABLE IF NOT EXISTS Menu (
    ID_dish SERIAL PRIMARY KEY,
    name_dish VARCHAR(225) NOT NULL,
    cooking_time INTERVAL CHECK (cooking_time <= '03:00:00'::INTERVAL),
    price MONEY NOT NULL,
    weight REAL NOT NULL,
    energy_value_kJ REAL 
);

CREATE TABLE IF NOT EXISTS Product_cell (
	ID_dish SERIAL,
    ID_product SERIAL, 
    PRIMARY KEY (ID_dish, ID_product),
    FOREIGN KEY (ID_dish) REFERENCES Menu(ID_dish),
    FOREIGN KEY (ID_product) REFERENCES Composition_products(ID_product)
);

CREATE TABLE IF NOT EXISTS Positions (
	ID_position SERIAL PRIMARY KEY,
	name_position VARCHAR(225) NOT NULL,
	salary MONEY NOT NULL
);

CREATE TABLE IF NOT EXISTS Workers (
	ID_worker SERIAL PRIMARY KEY,
	full_name VARCHAR(225) NOT NULL,
	birthdate DATE NOT NULL,
	employment_date DATE CHECK (employment_date >= '2015-01-01'::DATE) NOT NULL,
	address VARCHAR(225),
	phone_number VARCHAR(20) UNIQUE NOT NULL,
	email VARCHAR(225) UNIQUE NOT NULL,
	bank_card_number BIGINT UNIQUE NOT NULL,
	ID_position SERIAL, 
	FOREIGN KEY (ID_position) REFERENCES Positions(ID_position)
);

CREATE TABLE IF NOT EXISTS Orders (
	ID_order SERIAL PRIMARY KEY,
	table_number SMALLINT CHECK (table_number <= 30),
	order_time TIME NOT NULL,
	client_information VARCHAR(225),
	ID_worker SERIAL,--офіціанти
	FOREIGN KEY (ID_worker) REFERENCES Workers(ID_worker),
	order_date DATE CHECK (order_date >= '2015-01-01'::DATE) not null
);

CREATE TABLE IF NOT EXISTS Dish_cell (
	ID_order SERIAL,
    ID_dish SERIAL, 
    PRIMARY KEY (ID_order, ID_dish),
    FOREIGN KEY (ID_order) REFERENCES Orders(ID_order),
    FOREIGN KEY (ID_dish) REFERENCES Menu(ID_dish)
);

CREATE TABLE IF NOT EXISTS Account (
	ID_account SERIAL PRIMARY KEY,
	ID_order SERIAL UNIQUE, 
	FOREIGN KEY (ID_order) REFERENCES Orders(ID_order),
	total_price MONEY NOT NULL
);

CREATE TABLE IF NOT EXISTS Discount (
	ID_discount SERIAL PRIMARY KEY,
	name_discount VARCHAR(225) NOT NULL, 
	percentage REAL NOT NULL
);


CREATE TABLE IF NOT EXISTS Discount_cell (
	ID_account SERIAL, 
    ID_discount SERIAL, 
    PRIMARY KEY (ID_account, ID_discount),
    FOREIGN KEY (ID_account) REFERENCES Account(ID_account),
    FOREIGN KEY (ID_discount) REFERENCES Discount(ID_discount)
);




