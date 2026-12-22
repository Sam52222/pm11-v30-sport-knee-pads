USE pm11_v30;

CREATE TABLE category (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE subcategory (
  subcategory_id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  UNIQUE (category_id, name),
  CONSTRAINT fk_subcat_cat FOREIGN KEY (category_id)
    REFERENCES category(category_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE manufacturer (
  manufacturer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE size (
  size_id INT AUTO_INCREMENT PRIMARY KEY,
  label VARCHAR(20) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE product (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  subcategory_id INT NOT NULL,
  manufacturer_id INT NOT NULL,
  name VARCHAR(200) NOT NULL,
  image_path VARCHAR(500) DEFAULT '',
  description TEXT,
  composition VARCHAR(200),
  price DECIMAL(12,2) NOT NULL CHECK (price > 0),
  UNIQUE (name, manufacturer_id),
  CONSTRAINT fk_prod_subcat FOREIGN KEY (subcategory_id)
    REFERENCES subcategory(subcategory_id) ON DELETE RESTRICT,
  CONSTRAINT fk_prod_manuf FOREIGN KEY (manufacturer_id)
    REFERENCES manufacturer(manufacturer_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE stock_item (
  item_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  size_id INT NOT NULL,
  available INT NOT NULL CHECK (available >= 0),
  UNIQUE (product_id, size_id),
  CONSTRAINT fk_stock_prod FOREIGN KEY (product_id)
    REFERENCES product(product_id) ON DELETE RESTRICT,
  CONSTRAINT fk_stock_size FOREIGN KEY (size_id)
    REFERENCES size(size_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE app_role (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE customer (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  login VARCHAR(100) NOT NULL UNIQUE,
  last_name VARCHAR(100) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  patronymic VARCHAR(100) DEFAULT '',
  role_id INT NOT NULL,
  CONSTRAINT fk_cust_role FOREIGN KEY (role_id)
    REFERENCES app_role(role_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE sales_order (
  order_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  ordered_at DATETIME NOT NULL,
  CONSTRAINT fk_order_cust FOREIGN KEY (customer_id)
    REFERENCES customer(customer_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE order_line (
  order_id INT NOT NULL,
  item_id INT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price > 0),
  PRIMARY KEY (order_id, item_id),
  CONSTRAINT fk_line_order FOREIGN KEY (order_id)
    REFERENCES sales_order(order_id) ON DELETE CASCADE,
  CONSTRAINT fk_line_item FOREIGN KEY (item_id)
    REFERENCES stock_item(item_id) ON DELETE RESTRICT
) ENGINE=InnoDB;