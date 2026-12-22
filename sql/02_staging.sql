USE pm11_v30;

CREATE TABLE stg_products (
  source_file VARCHAR(100),
  source_row INT,
  category TEXT, subcategory TEXT, image_path TEXT,
  name TEXT, manufacturer TEXT, description TEXT,
  composition TEXT, price TEXT
) ENGINE=InnoDB;

CREATE TABLE stg_sizes (
  source_file VARCHAR(100),
  source_row INT,
  label TEXT
) ENGINE=InnoDB;

CREATE TABLE stg_stock (
  source_file VARCHAR(100),
  source_row INT,
  name TEXT, manufacturer TEXT, size TEXT, available TEXT
) ENGINE=InnoDB;

CREATE TABLE stg_users (
  source_file VARCHAR(100),
  source_row INT,
  last_name TEXT, first_name TEXT, patronymic TEXT,
  login TEXT, role TEXT
) ENGINE=InnoDB;

CREATE TABLE stg_orders (
  source_file VARCHAR(100),
  source_row INT,
  order_id TEXT, ordered_at TEXT, full_name TEXT,
  category TEXT, name TEXT, manufacturer TEXT,
  size TEXT, quantity TEXT, unit_price TEXT
) ENGINE=InnoDB;

CREATE TABLE import_issue (
  issue_id INT AUTO_INCREMENT PRIMARY KEY,
  source_file VARCHAR(100),
  source_row INT,
  issue_code VARCHAR(50),
  reason TEXT,
  disposition VARCHAR(50),
  old_value TEXT,
  new_value TEXT
) ENGINE=InnoDB;