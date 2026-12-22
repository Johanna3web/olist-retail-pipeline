CREATE SCHEMA IF NOT EXISTS clean;

CREATE TABLE clean.customers AS
SELECT customer_id, customer_unique_id,
       customer_zip_code_prefix AS zip_code_prefix,
       initcap(trim(customer_city)) AS city,
       upper(trim(customer_state)) AS state
FROM raw.customers;

CREATE TABLE clean.sellers AS
SELECT seller_id,
       seller_zip_code_prefix AS zip_code_prefix,
       initcap(trim(seller_city)) AS city,
       upper(trim(seller_state)) AS state
FROM raw.sellers;

CREATE TABLE clean.geolocation AS
SELECT geolocation_zip_code_prefix AS zip_code_prefix,
       avg(geolocation_lat::numeric) AS lat,
       avg(geolocation_lng::numeric) AS lng
FROM raw.geolocation
GROUP BY geolocation_zip_code_prefix;

CREATE TABLE clean.orders AS
SELECT order_id, customer_id, order_status,
       NULLIF(order_purchase_timestamp,'')::timestamp AS purchased_at,
       NULLIF(order_approved_at,'')::timestamp AS approved_at,
       NULLIF(order_delivered_carrier_date,'')::timestamp AS shipped_at,
       NULLIF(order_delivered_customer_date,'')::timestamp AS delivered_at,
       NULLIF(order_estimated_delivery_date,'')::timestamp AS estimated_delivery_at
FROM raw.orders;

CREATE TABLE clean.order_items AS
SELECT order_id,
       order_item_id::int AS item_number,
       product_id, seller_id,
       NULLIF(shipping_limit_date,'')::timestamp AS shipping_limit_at,
       price::numeric(10,2) AS price,
       freight_value::numeric(10,2) AS freight_value
FROM raw.order_items;

CREATE TABLE clean.order_payments AS
SELECT order_id,
       payment_sequential::int AS payment_sequential,
       payment_type,
       payment_installments::int AS installments,
       payment_value::numeric(10,2) AS payment_value
FROM raw.order_payments;

CREATE TABLE clean.order_reviews AS
SELECT review_id, order_id,
       review_score::int AS review_score,
       review_comment_title, review_comment_message,
       NULLIF(review_creation_date,'')::timestamp AS created_at,
       NULLIF(review_answer_timestamp,'')::timestamp AS answered_at
FROM raw.order_reviews;

CREATE TABLE clean.products AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english,
                p.product_category_name, 'unknown') AS category,
       NULLIF(p.product_name_lenght,'')::int AS name_length,
       NULLIF(p.product_description_lenght,'')::int AS description_length,
       NULLIF(p.product_photos_qty,'')::int AS photos_qty,
       NULLIF(p.product_weight_g,'')::numeric AS weight_g,
       NULLIF(p.product_length_cm,'')::numeric AS length_cm,
       NULLIF(p.product_height_cm,'')::numeric AS height_cm,
       NULLIF(p.product_width_cm,'')::numeric AS width_cm
FROM raw.products p
LEFT JOIN raw.category_translation t
       ON p.product_category_name = t.product_category_name;

ALTER TABLE clean.customers ADD PRIMARY KEY (customer_id);
ALTER TABLE clean.sellers ADD PRIMARY KEY (seller_id);
ALTER TABLE clean.orders ADD PRIMARY KEY (order_id);
ALTER TABLE clean.products ADD PRIMARY KEY (product_id);
ALTER TABLE clean.geolocation ADD PRIMARY KEY (zip_code_prefix);