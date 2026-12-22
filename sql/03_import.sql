USE pm11_v30;
START TRANSACTION;

-- 1. Справочники
INSERT INTO category (name)
SELECT DISTINCT category FROM stg_products WHERE category IS NOT NULL AND category <> '';

INSERT INTO subcategory (category_id, name)
SELECT DISTINCT c.category_id, s.subcategory
FROM stg_products s
JOIN category c ON c.name = s.category
WHERE s.subcategory IS NOT NULL AND s.subcategory <> '';

INSERT INTO manufacturer (name)
SELECT DISTINCT manufacturer FROM stg_products WHERE manufacturer IS NOT NULL AND manufacturer <> '';

INSERT INTO size (label)
SELECT DISTINCT label FROM stg_sizes WHERE label IS NOT NULL AND label <> '';

INSERT INTO app_role (name)
SELECT DISTINCT role FROM stg_users WHERE role IS NOT NULL AND role <> '';

-- 2. product
INSERT INTO product (subcategory_id, manufacturer_id, name, image_path, description, composition, price)
SELECT
  sc.subcategory_id,
  m.manufacturer_id,
  s.name,
  COALESCE(s.image_path, ''),
  s.description,
  s.composition,
  CAST(s.price AS DECIMAL(12,2))
FROM stg_products s
JOIN subcategory sc ON sc.name = s.subcategory
JOIN category c ON c.category_id = sc.category_id AND c.name = s.category
JOIN manufacturer m ON m.name = s.manufacturer;

-- 3. stock_item
INSERT INTO stock_item (product_id, size_id, available)
SELECT
  p.product_id,
  sz.size_id,
  CAST(st.available AS SIGNED)
FROM stg_stock st
JOIN product p ON p.name = st.name
JOIN manufacturer m ON m.manufacturer_id = p.manufacturer_id AND m.name = st.manufacturer
JOIN size sz ON sz.label = st.size;

-- 4. customer
INSERT INTO customer (login, last_name, first_name, patronymic, role_id)
SELECT
  u.login, u.last_name, u.first_name, COALESCE(u.patronymic, ''), r.role_id
FROM stg_users u
JOIN app_role r ON r.name = u.role;

-- 5. sales_order
INSERT INTO sales_order (order_id, customer_id, ordered_at)
SELECT
  CAST(o.order_id AS SIGNED),
  c.customer_id,
  CAST(o.ordered_at AS DATETIME)
FROM stg_orders o
JOIN customer c ON CONCAT(c.last_name, ' ', c.first_name, ' ', c.patronymic) = o.full_name
GROUP BY o.order_id, c.customer_id, o.ordered_at;

-- 6. order_line
INSERT INTO order_line (order_id, item_id, quantity, unit_price)
SELECT
  CAST(o.order_id AS SIGNED),
  si.item_id,
  CAST(o.quantity AS SIGNED),
  CAST(o.unit_price AS DECIMAL(12,2))
FROM stg_orders o
JOIN product p ON p.name = o.name
JOIN manufacturer m ON m.manufacturer_id = p.manufacturer_id AND m.name = o.manufacturer
JOIN stock_item si ON si.product_id = p.product_id
JOIN size sz ON sz.size_id = si.size_id AND sz.label = o.size;

COMMIT;