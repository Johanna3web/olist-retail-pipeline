-- Q1. Monthly revenue and orders (delivered orders only)
SELECT date_trunc('month', o.purchased_at)::date AS month,
       count(DISTINCT o.order_id) AS orders,
       round(sum(i.price), 2) AS revenue
FROM clean.orders o
JOIN clean.order_items i USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY 1 ORDER BY 1;

-- Q2. Month-over-month revenue growth
WITH monthly AS (
  SELECT date_trunc('month', o.purchased_at)::date AS month,
         sum(i.price) AS revenue
  FROM clean.orders o
  JOIN clean.order_items i USING (order_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1)
SELECT month, round(revenue, 2) AS revenue,
       round(100.0 * (revenue - lag(revenue) OVER (ORDER BY month))
             / lag(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly ORDER BY month;

-- Q3. Top 10 product categories by revenue
SELECT p.category,
       count(DISTINCT i.order_id) AS orders,
       round(sum(i.price), 2) AS revenue
FROM clean.order_items i
JOIN clean.products p USING (product_id)
JOIN clean.orders o USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY 1 ORDER BY revenue DESC LIMIT 10;

-- Q4. Revenue and average order value by customer state
SELECT c.state,
       count(DISTINCT o.order_id) AS orders,
       round(sum(i.price), 2) AS revenue,
       round(sum(i.price) / count(DISTINCT o.order_id), 2) AS avg_order_value
FROM clean.orders o
JOIN clean.customers c USING (customer_id)
JOIN clean.order_items i USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY 1 ORDER BY revenue DESC;

-- Q5. Delivery speed and late-delivery rate by state
SELECT c.state,
       round((avg(extract(epoch FROM (o.delivered_at - o.purchased_at)) / 86400))::numeric, 1) AS avg_delivery_days,
       round(100.0 * avg((o.delivered_at > o.estimated_delivery_at)::int), 1) AS pct_late
FROM clean.orders o
JOIN clean.customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.delivered_at IS NOT NULL
GROUP BY 1 ORDER BY avg_delivery_days DESC;

-- Q6. Do late deliveries get worse reviews?
SELECT CASE WHEN o.delivered_at > o.estimated_delivery_at
            THEN 'Late' ELSE 'On time' END AS delivery,
       round(avg(r.review_score), 2) AS avg_review_score,
       count(*) AS reviews
FROM clean.orders o
JOIN clean.order_reviews r USING (order_id)
WHERE o.order_status = 'delivered' AND o.delivered_at IS NOT NULL
GROUP BY 1;

-- Q7. Payment methods
SELECT payment_type,
       count(DISTINCT order_id) AS orders,
       round(sum(payment_value), 2) AS total_value,
       round(avg(installments), 1) AS avg_installments
FROM clean.order_payments
GROUP BY 1 ORDER BY total_value DESC;

-- Q8. Top 10 sellers by revenue
SELECT s.seller_id, s.city, s.state,
       count(DISTINCT i.order_id) AS orders,
       round(sum(i.price), 2) AS revenue
FROM clean.order_items i
JOIN clean.sellers s USING (seller_id)
GROUP BY 1, 2, 3 ORDER BY revenue DESC LIMIT 10;

-- Q9. Repeat customer rate
WITH per_customer AS (
  SELECT c.customer_unique_id, count(DISTINCT o.order_id) AS orders
  FROM clean.orders o
  JOIN clean.customers c USING (customer_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1)
SELECT count(*) AS customers,
       count(*) FILTER (WHERE orders > 1) AS repeat_customers,
       round(100.0 * count(*) FILTER (WHERE orders > 1) / count(*), 2) AS repeat_rate_pct
FROM per_customer;

-- Q10. Order status breakdown
SELECT order_status,
       count(*) AS orders,
       round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS pct
FROM clean.orders
GROUP BY 1 ORDER BY orders DESC;