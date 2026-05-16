-- адмін
CREATE ROLE admin_role;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_role;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_role;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO admin_role;

ALTER ROLE admin_role LOGIN;

CREATE USER admin_user WITH PASSWORD 'admin_user_pass';
GRANT admin_role TO admin_user;


--офіціант
CREATE ROLE waiter_role;
GRANT SELECT, INSERT, UPDATE ON Orders, Dish_cell, Account TO waiter_role;
GRANT SELECT ON Discount, Menu, Product_cell TO waiter_role;

ALTER ROLE waiter_role LOGIN;

CREATE USER waiter_user WITH PASSWORD 'waiter_user';
GRANT waiter_role TO waiter_user;

--шеф-кухар
CREATE ROLE head_cook_role;
GRANT SELECT, INSERT, UPDATE ON Suppliers, Composition_products, Product_cell, Menu TO head_cook_role;
GRANT SELECT ON Orders, Dish_cell TO head_cook_role;

ALTER ROLE head_cook_role LOGIN;

CREATE USER head_cook_user WITH PASSWORD 'head_cook_user';
GRANT head_cook_role TO head_cook_user;
