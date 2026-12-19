-- 1. Customers
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

-- 2. Sellers
CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

-- 3. Products
CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(150),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);

-- 4. Category Translation
CREATE TABLE category_translation (
    product_category_name VARCHAR(150),
    product_category_name_english VARCHAR(150)
);

-- 5. Geolocation
CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat NUMERIC(12,8),
    geolocation_lng NUMERIC(12,8),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

-- 6. Orders
CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 7. Order Items
CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INTEGER,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2),
    freight_value NUMERIC(12,2),
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (seller_id) REFERENCES sellers(seller_id)
);

-- 8. Order Payments
CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INTEGER,
    payment_type VARCHAR(50),
    payment_installments INTEGER,
    payment_value NUMERIC(12,2),
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 9. Order Reviews
CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);



SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;

SELECT 
	c.customer_id,
	c.customer_city,
	c.customer_state,
	o.order_id,
	o.order_status
FROM customers AS c
INNER JOIN orders AS o
ON c.customer_id = o.customer_id
LIMIT 20;

SELECT
    c.customer_id,
    c.customer_city
FROM customers AS c
LEFT JOIN orders AS o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NOT NULL;



SELECT
	c.customer_id,
	c.customer_city,
	o.order_id,
	o.order_status
FROM customers AS c
INNER JOIN orders AS o
ON c.customer_id = o.customer_id
LIMIT 20;


SELECT 
	p.product_id,
	p.product_category_name,
	oi.price
FROM products AS p
INNER JOIN order_items AS oi
ON  p.product_id = oi.product_id
LIMIT 20;



SELECT 
	c.customer_id,
	c.customer_city
FROM customers c
LEFT JOIN orders AS o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

SELECT 
	c.customer_city,
    o.order_id,
    oi.product_id,
    oi.price
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id;



SELECT 

c.customer_city,
o.order_id,
p.product_id,
p.product_category_name,
oi.price

FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
INNER JOIN products p
    ON oi.product_id = p.product_id
LIMIT 50;




SELECT
    s.seller_id,
    s.seller_city,
    p.product_category_name,
    oi.price
FROM order_items oi
INNER JOIN sellers s
    ON oi.seller_id = s.seller_id
INNER JOIN products p
    ON oi.product_id = p.product_id
LIMIT 50;




SELECT
    p.product_category_name,
    ct.product_category_name_english,
    p.product_id
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
LIMIT 50;





WITH item_totals AS (
    SELECT
        order_id,
        SUM(price) AS product_revenue
    FROM order_items
    GROUP BY order_id
),

payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment
    FROM order_payments
    GROUP BY order_id
)

SELECT
    i.order_id,
    i.product_revenue,
    p.total_payment
FROM item_totals i
LEFT JOIN payment_totals p
    ON i.order_id = p.order_id;



SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS category,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
INNER JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    )
ORDER BY total_revenue DESC;


SELECT
    c.customer_city,
    o.order_id,
    op.payment_type,
    op.payment_value
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN order_payments op
    ON o.order_id = op.order_id
LIMIT 50;


SELECT
    s.seller_city,
    s.seller_state,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
INNER JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_city, s.seller_state
ORDER BY total_revenue DESC
LIMIT 20;




SELECT
    p.product_category_name,
    COUNT(*) AS total_products
FROM products p
GROUP BY p.product_category_name
ORDER BY total_products DESC;

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS sales_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders

FROM orders o

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    DATE_TRUNC('month', o.order_purchase_timestamp)

ORDER BY sales_month;


SELECT
    EXTRACT(YEAR FROM order_purchase_timestamp) AS order_year,
    EXTRACT(MONTH FROM order_purchase_timestamp) AS order_month
FROM orders
LIMIT 20;




SELECT
    EXTRACT(YEAR FROM order_purchase_timestamp) AS order_year,
    EXTRACT(MONTH FROM order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_orders

FROM orders

GROUP BY
    EXTRACT(YEAR FROM order_purchase_timestamp),
    EXTRACT(MONTH FROM order_purchase_timestamp)

ORDER BY order_year, order_month;



SELECT
    TO_CHAR(order_purchase_timestamp, 'Month') AS month_name,
    COUNT(*) AS total_orders
FROM orders
GROUP BY TO_CHAR(order_purchase_timestamp, 'Month');


SELECT *
FROM orders
WHERE order_purchase_timestamp >= DATE '2017-01-01'
  AND order_purchase_timestamp < DATE '2018-01-01';


SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS sales_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM orders o
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY sales_month;












SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date AS sales_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY sales_month;


SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS sales_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM orders o
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= DATE '2017-01-01'
  AND o.order_purchase_timestamp < DATE '2018-01-01'
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY sales_month;




SELECT
    p.product_category_name,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(*) AS total_items_sold

FROM products p

INNER JOIN order_items oi
    ON p.product_id = oi.product_id

GROUP BY p.product_category_name

ORDER BY total_revenue DESC;

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS category,

    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(*) AS total_items_sold

FROM products p

INNER JOIN order_items oi
    ON p.product_id = oi.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    )

ORDER BY total_revenue DESC;


SELECT
    product_id,
    COUNT(*) AS total_units_sold,
    ROUND(SUM(price), 2) AS total_revenue

FROM order_items

GROUP BY product_id

ORDER BY total_units_sold DESC

LIMIT 10;



SELECT
    product_id,
    COUNT(*) AS total_units_sold,
    ROUND(SUM(price), 2) AS total_revenue

FROM order_items

GROUP BY product_id

ORDER BY total_revenue DESC

LIMIT 10;


SELECT
    product_id,
    COUNT(*) AS total_units_sold,
    ROUND(SUM(price), 2) AS total_revenue

FROM order_items

GROUP BY product_id

ORDER BY total_revenue DESC

LIMIT 10;



SELECT
    p.product_category_name,
    ROUND(AVG(oi.price), 2) AS average_product_price,
    COUNT(*) AS total_items_sold

FROM products p

INNER JOIN order_items oi
    ON p.product_id = oi.product_id

GROUP BY p.product_category_name

ORDER BY average_product_price DESC;


SELECT
    product_id,
    COUNT(*) AS total_units_sold

FROM order_items

GROUP BY product_id

HAVING COUNT(*) < 5

ORDER BY total_units_sold ASC LIMIT 30;


SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS category,

    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT o.order_id) AS total_orders

FROM order_items oi

INNER JOIN orders o
    ON oi.order_id = o.order_id

INNER JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    )

ORDER BY total_revenue DESC;


SELECT 
	COUNT(DISTINCT customer_unique_id )AS total_unique_customers
FROM customers;


SELECT 
	c.customer_unique_id,
	COUNT(o.order_id) AS total_orders
FROM customers AS c
INNER JOIN orders AS o
ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
ORDER BY total_orders DESC;





SELECT
    COUNT(*) AS one_time_customers

FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders

    FROM customers c

    INNER JOIN orders o
        ON c.customer_id = o.customer_id

    GROUP BY c.customer_unique_id

    HAVING COUNT(o.order_id) = 1
) AS customer_orders;

SELECT
    COUNT(*) AS repeat_customers

FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders

    FROM customers c

    INNER JOIN orders o
        ON c.customer_id = o.customer_id

    GROUP BY c.customer_unique_id

    HAVING COUNT(o.order_id) > 1
) AS customer_orders;




SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,

    COUNT(*) FILTER (
        WHERE total_orders = 1
    ) AS one_time_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE total_orders > 1
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_percentage

FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders

    FROM customers c

    INNER JOIN orders o
        ON c.customer_id = o.customer_id

    GROUP BY c.customer_unique_id
) AS customer_orders;




SELECT
    total_orders,
    COUNT(*) AS number_of_customers

FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders

    FROM customers c

    INNER JOIN orders o
        ON c.customer_id = o.customer_id

    GROUP BY c.customer_unique_id
) AS customer_orders

GROUP BY total_orders

ORDER BY total_orders;




SELECT
    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(
        SUM(oi.price) / COUNT(DISTINCT oi.order_id),
        2
    ) AS average_order_value

FROM orders o

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered';


SELECT
    ROUND(
        SUM(oi.price + oi.freight_value)
        / COUNT(DISTINCT oi.order_id),
        2
    ) AS average_order_value_with_freight

FROM orders o

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered';



SELECT
    payment_type,
    COUNT(*) AS total_payment_records

FROM order_payments

GROUP BY payment_type

ORDER BY total_payment_records DESC;



SELECT
    payment_type,
    COUNT(*) AS total_payment_records,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS average_payment_value

FROM order_payments

GROUP BY payment_type

ORDER BY total_payment_value DESC;


SELECT
    payment_installments,
    COUNT(DISTINCT order_id) AS total_orders

FROM order_payments

WHERE payment_type = 'credit_card'

GROUP BY payment_installments

ORDER BY payment_installments;



SELECT
    payment_type,

    COUNT(*) AS total_payment_records,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (),
        2
    ) AS payment_percentage

FROM order_payments

GROUP BY payment_type

ORDER BY payment_percentage DESC;


WITH item_totals AS (

    SELECT
        order_id,
        SUM(price) AS product_revenue
    FROM order_items
    GROUP BY order_id

),

payment_totals AS (

    SELECT
        order_id,
        SUM(payment_value) AS total_payment
    FROM order_payments
    GROUP BY order_id

)

SELECT
    i.order_id,
    i.product_revenue,
    p.total_payment

FROM item_totals i

LEFT JOIN payment_totals p
    ON i.order_id = p.order_id;


WITH category_revenue AS (

    SELECT
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name
        ) AS category,

        SUM(oi.price) AS total_revenue

    FROM order_items oi

    INNER JOIN orders o
        ON oi.order_id = o.order_id

    INNER JOIN products p
        ON oi.product_id = p.product_id

    LEFT JOIN category_translation ct
        ON p.product_category_name =
           ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name
        )
)

SELECT
    category,
    ROUND(total_revenue, 2) AS total_revenue,

    DENSE_RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS category_rank

FROM category_revenue

ORDER BY category_rank;

WITH product_revenue AS (

    SELECT
        p.product_category_name,
        oi.product_id,
        SUM(oi.price) AS total_revenue

    FROM order_items oi

    INNER JOIN orders o
        ON oi.order_id = o.order_id

    INNER JOIN products p
        ON oi.product_id = p.product_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        p.product_category_name,
        oi.product_id
),

ranked_products AS (

    SELECT
        product_category_name,
        product_id,
        total_revenue,

        DENSE_RANK() OVER (
            PARTITION BY product_category_name
            ORDER BY total_revenue DESC
        ) AS product_rank

    FROM product_revenue
)

SELECT
    product_category_name,
    product_id,
    ROUND(total_revenue, 2) AS total_revenue,
    product_rank

FROM ranked_products

WHERE product_rank <= 3

ORDER BY product_category_name, product_rank;






WITH monthly_revenue AS (

    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS sales_month,

        SUM(oi.price) AS total_revenue

    FROM orders o

    INNER JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )
)

SELECT
    sales_month,

    ROUND(total_revenue, 2) AS current_month_revenue,

    ROUND(
        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ),
        2
    ) AS previous_month_revenue

FROM monthly_revenue

ORDER BY sales_month;








WITH monthly_revenue AS (

    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS sales_month,

        SUM(oi.price) AS total_revenue

    FROM orders o

    INNER JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )
),

monthly_comparison AS (

    SELECT
        sales_month,
        total_revenue,

        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_revenue
)

SELECT
    sales_month,

    ROUND(total_revenue, 2) AS current_revenue,

    ROUND(previous_month_revenue, 2)
        AS previous_revenue,

    ROUND(
        100.0 * (
            total_revenue - previous_month_revenue
        ) / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_percentage

FROM monthly_comparison

ORDER BY sales_month;



