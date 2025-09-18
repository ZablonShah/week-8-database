-- restaurant_db.sql
-- Restaurant Reservation & Ordering System


CREATE DATABASE restaurant_db
  CHARACTER SET = 'utf8mb4'
  COLLATE = 'utf8mb4_general_ci';
USE restaurant_db;


-- Roles for staff (lookup table)
CREATE TABLE roles (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  role_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Staff members
CREATE TABLE staff (
  staff_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(30),
  role_id INT NOT NULL,
  is_active TINYINT(1) DEFAULT 1,
  FOREIGN KEY (role_id) REFERENCES roles(role_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Customers
CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(30),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Physical dining tables in the restaurant
CREATE TABLE dining_tables (
  table_id INT AUTO_INCREMENT PRIMARY KEY,
  table_label VARCHAR(50) NOT NULL UNIQUE, -- e.g., T1, Window-1
  capacity INT NOT NULL DEFAULT 2,
  location VARCHAR(100), -- e.g., "Patio", "Main floor"
  is_available TINYINT(1) DEFAULT 1
) ENGINE=InnoDB;

-- Reservations (One customer can have many reservations; one reservation reserves one table)
CREATE TABLE reservations (
  reservation_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  table_id INT NOT NULL,
  reservation_datetime DATETIME NOT NULL,
  party_size INT NOT NULL,
  status ENUM('booked','seated','completed','cancelled') NOT NULL DEFAULT 'booked',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  notes TEXT,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (table_id) REFERENCES dining_tables(table_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  -- ensure a table isn't double-booked at the exact same datetime (coarse control)
  UNIQUE KEY uniq_table_time (table_id, reservation_datetime)
) ENGINE=InnoDB;

-- Menu items (dishes)
CREATE TABLE menu_items (
  menu_item_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  is_available TINYINT(1) DEFAULT 1,
  category VARCHAR(100), -- e.g., "Starters", "Main", "Dessert"
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_name_category (name, category)
) ENGINE=InnoDB;

-- Orders placed by customers (One customer can have many orders)
CREATE TABLE orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT, -- can be NULL for walk-ins
  table_id INT,    -- optional: which table placed the order
  order_status ENUM('pending','preparing','served','completed','cancelled') NOT NULL DEFAULT 'pending',
  order_type ENUM('dine-in','takeaway','delivery') NOT NULL DEFAULT 'dine-in',
  total_amount DECIMAL(10,2) DEFAULT 0.00,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  notes TEXT,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  FOREIGN KEY (table_id) REFERENCES dining_tables(table_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Many-to-Many: orders <-> menu_items (line items)
CREATE TABLE order_items (
  order_item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  menu_item_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
  subtotal DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
  notes VARCHAR(255),
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (menu_item_id) REFERENCES menu_items(menu_item_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  UNIQUE KEY uniq_order_menu (order_id, menu_item_id)
) ENGINE=InnoDB;

-- Helpful indexes
CREATE INDEX idx_reservation_datetime ON reservations (reservation_datetime);
CREATE INDEX idx_menu_category ON menu_items (category);
CREATE INDEX idx_orders_created_at ON orders (created_at);

 INSERT INTO roles (role_name) VALUES ('Manager'), ('Chef'), ('Waiter'), ('Host');
 INSERT INTO staff (first_name, last_name, email, phone, role_id) VALUES
   ('Asha','Mwangi','asha@example.com','+254700000001',1),
   ('John','Karanja','john@example.com','+254700000002',2);
 INSERT INTO customers (first_name, last_name, email, phone) VALUES
   ('James','Owuor','james@example.com','+254700000003'),
   ('Sarah','Njoki','sarah@example.com','+254700000004');
 INSERT INTO dining_tables (table_label, capacity, location) VALUES
   ('T1',2,'Window'),('T2',4,'Main'),('T3',6,'Patio');
 INSERT INTO menu_items (name, description, price, category) VALUES
   ('Margherita Pizza','Classic cheese & tomato',1200.00,'Main'),
   ('Beef Burger','Grilled beef patty with chips',350.00,'Main'),
   ('Caesar Salad','Crisp lettuce, parmesan',600.00,'Starters');


