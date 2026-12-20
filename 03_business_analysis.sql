-- =====================================================================
-- Script 03: business analysis (Task 2) + supporting queries for Task 4
-- Revenue definition: gross revenue = SUM(orders.price_usd), i.e. before refunds.
-- Net revenue = gross revenue - refunds.
-- Data covers 19 Mar 2012 to 19 Mar 2015 (March 2012 and March 2015 are part months).
-- =====================================================================

-- Q1. Total number of unique orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders;

-- Q2. Total revenue generated (gross, net of refunds, and gross margin)
SELECT ROUND(SUM(price_usd), 2)                       AS gross_revenue_usd,
       ROUND(SUM(cogs_usd), 2)                        AS cogs_usd,
       ROUND(SUM(price_usd - cogs_usd), 2)            AS gross_margin_usd,
       ROUND(SUM(price_usd) - (SELECT SUM(refund_amount_usd) FROM order_item_refunds), 2) AS net_revenue_usd
FROM orders;

-- Q3. Top five products by revenue (item level, so bundled add-ons are counted)
-- Note: the catalogue only has four products, so the query returns four rows.
SELECT p.product_name,
       COUNT(*)                         AS units_sold,
       ROUND(SUM(i.price_usd), 2)       AS revenue_usd,
       ROUND(100.0 * SUM(i.price_usd) / SUM(SUM(i.price_usd)) OVER (), 1) AS pct_of_revenue
FROM order_items i
JOIN products p ON p.product_id = i.product_id
GROUP BY p.product_name
ORDER BY revenue_usd DESC
LIMIT 5;

-- Q4. Product performance by type: primary item vs add-on (cross-sell), per product
-- The data has no product category field, so product and role in the basket are the
-- closest available "type".
SELECT p.product_name,
       CASE WHEN i.is_primary_item = 1 THEN 'Primary item' ELSE 'Add-on item' END AS item_role,
       COUNT(*)                        AS units,
       ROUND(SUM(i.price_usd), 2)      AS revenue_usd,
       ROUND(SUM(i.price_usd - i.cogs_usd), 2) AS gross_margin_usd,
       ROUND(100.0 * SUM(i.price_usd - i.cogs_usd) / SUM(i.price_usd), 1) AS margin_pct
FROM order_items i
JOIN products p ON p.product_id = i.product_id
GROUP BY p.product_name, i.is_primary_item
ORDER BY p.product_name, i.is_primary_item DESC;

-- Q5. Marketing sources ranked by sessions (untagged traffic shown as '(none)')
SELECT utm_source_clean                  AS marketing_source,
       COUNT(*)                          AS sessions,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_sessions
FROM website_sessions
GROUP BY utm_source_clean
ORDER BY sessions DESC;

-- Q5b. Same question at channel level (source + campaign), with conversion
SELECT s.traffic_channel,
       COUNT(*)                                    AS sessions,
       COUNT(o.order_id)                           AS orders,
       ROUND(100.0 * COUNT(o.order_id) / COUNT(*), 2) AS conversion_rate_pct
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY s.traffic_channel
ORDER BY sessions DESC;

-- Q6. Traffic by device type
SELECT device_type,
       COUNT(*)                          AS sessions,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_sessions
FROM website_sessions
GROUP BY device_type
ORDER BY sessions DESC;

-- Q7. Session-to-order conversion rate (overall)
SELECT COUNT(DISTINCT s.website_session_id)                        AS sessions,
       COUNT(DISTINCT o.order_id)                                  AS orders,
       ROUND(100.0 * COUNT(DISTINCT o.order_id)
             / COUNT(DISTINCT s.website_session_id), 2)            AS conversion_rate_pct
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id;

-- Q8. Refunds: number and value
SELECT COUNT(*)                              AS refunded_items,
       COUNT(DISTINCT order_id)              AS orders_with_a_refund,
       ROUND(SUM(refund_amount_usd), 2)      AS total_refund_usd,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM order_items), 2) AS refund_rate_items_pct,
       ROUND(100.0 * SUM(refund_amount_usd) / (SELECT SUM(price_usd) FROM orders), 2) AS refund_pct_of_revenue
FROM order_item_refunds;

-- Q9. Monthly revenue, with the highest and lowest months flagged
WITH monthly AS (
    SELECT DATE_TRUNC('month', created_at)::date AS month_start,
           COUNT(*)                              AS orders,
           ROUND(SUM(price_usd), 2)              AS revenue_usd
    FROM orders
    GROUP BY 1
)
SELECT TO_CHAR(month_start, 'YYYY-MM') AS month,
       orders,
       revenue_usd,
       CASE WHEN revenue_usd = (SELECT MAX(revenue_usd) FROM monthly) THEN 'HIGHEST'
            WHEN revenue_usd = (SELECT MIN(revenue_usd) FROM monthly) THEN 'LOWEST (part month)'
       END AS flag
FROM monthly
ORDER BY month_start;

-- Q9b. Lowest month once the two part months (Mar 2012, Mar 2015) are excluded
SELECT TO_CHAR(DATE_TRUNC('month', created_at), 'YYYY-MM') AS month,
       ROUND(SUM(price_usd), 2) AS revenue_usd
FROM orders
WHERE created_at >= '2012-04-01' AND created_at < '2015-03-01'
GROUP BY 1
ORDER BY revenue_usd ASC
LIMIT 1;

-- Q10. Average order value
SELECT ROUND(AVG(price_usd), 2)                AS avg_order_value_usd,
       ROUND(SUM(price_usd) / COUNT(*), 2)     AS check_revenue_div_orders,
       ROUND(AVG(items_purchased), 3)          AS avg_items_per_order
FROM orders;

-- =====================================================================
-- Supporting queries used for the report and dashboard
-- =====================================================================

-- S1. Yearly summary (calendar years; 2012 and 2015 are part years)
SELECT EXTRACT(YEAR FROM s.created_at)::int AS yr,
       COUNT(DISTINCT s.website_session_id)  AS sessions,
       COUNT(o.order_id)                      AS orders,
       ROUND(100.0 * COUNT(o.order_id) / COUNT(DISTINCT s.website_session_id), 2) AS conv_rate_pct,
       ROUND(SUM(o.price_usd), 2)             AS revenue_usd,
       ROUND(AVG(o.price_usd), 2)             AS aov_usd,
       ROUND(SUM(o.price_usd - o.cogs_usd), 2) AS gross_margin_usd
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY 1 ORDER BY 1;

-- S2. Conversion by device
SELECT s.device_type,
       COUNT(*) AS sessions, COUNT(o.order_id) AS orders,
       ROUND(100.0 * COUNT(o.order_id) / COUNT(*), 2) AS conv_rate_pct,
       ROUND(SUM(o.price_usd) / COUNT(*), 2)          AS revenue_per_session_usd
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY s.device_type;

-- S3. New vs repeat sessions
SELECT s.session_type,
       COUNT(*) AS sessions, COUNT(o.order_id) AS orders,
       ROUND(100.0 * COUNT(o.order_id) / COUNT(*), 2) AS conv_rate_pct,
       ROUND(AVG(o.price_usd), 2)                      AS aov_usd
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY s.session_type;

-- S4. Refund rate by product (item level)
SELECT i.product_name,
       COUNT(*)                              AS items_sold,
       SUM(i.is_refunded)                    AS items_refunded,
       ROUND(100.0 * SUM(i.is_refunded) / COUNT(*), 2) AS refund_rate_pct,
       ROUND(SUM(i.refund_amount_usd), 2)    AS refund_usd
FROM order_items i
GROUP BY i.product_name
ORDER BY refund_rate_pct DESC;

-- S5. Refund rate for the original product by quarter (shows the quality-issue window)
WITH q AS (
    SELECT EXTRACT(YEAR FROM created_at)::int || '-Q' || EXTRACT(QUARTER FROM created_at)::int AS quarter,
           DATE_TRUNC('quarter', created_at) AS q_start,
           is_refunded
    FROM order_items
    WHERE product_id = 1
)
SELECT quarter,
       COUNT(*) AS items_sold,
       ROUND(100.0 * SUM(is_refunded) / COUNT(*), 2) AS refund_rate_pct
FROM q
GROUP BY quarter, q_start
ORDER BY q_start;

-- S6. Basket mix over time: share of orders with 2 items
SELECT EXTRACT(YEAR FROM created_at)::int AS yr,
       ROUND(100.0 * SUM(CASE WHEN items_purchased = 2 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_two_item_orders,
       ROUND(AVG(price_usd), 2) AS aov_usd
FROM orders GROUP BY 1 ORDER BY 1;

-- S7. Seasonality: revenue by calendar month number (full years 2013 and 2014)
SELECT EXTRACT(MONTH FROM created_at)::int AS month_no,
       ROUND(SUM(price_usd), 0) AS revenue_usd
FROM orders
WHERE created_at >= '2013-01-01' AND created_at < '2015-01-01'
GROUP BY 1 ORDER BY 1;

-- S8. Website funnel. website_pageviews.csv is cut off at 1,048,575 rows (the Excel row
-- limit), so only sessions before 17 Jan 2015 have complete page history. Load that table
-- as website_pageviews(website_pageview_id, created_at, website_session_id, pageview_url)
-- before running this query.
WITH sess AS (
    SELECT website_session_id,
           MAX(CASE WHEN pageview_url LIKE '/lander-%' OR pageview_url = '/home' THEN 1 ELSE 0 END) AS landed,
           MAX(CASE WHEN pageview_url = '/products' THEN 1 ELSE 0 END) AS products,
           MAX(CASE WHEN pageview_url IN ('/the-original-mr-fuzzy','/the-forever-love-bear',
                                          '/the-birthday-sugar-panda','/the-hudson-river-mini-bear') THEN 1 ELSE 0 END) AS product_page,
           MAX(CASE WHEN pageview_url = '/cart' THEN 1 ELSE 0 END) AS cart,
           MAX(CASE WHEN pageview_url = '/shipping' THEN 1 ELSE 0 END) AS shipping,
           MAX(CASE WHEN pageview_url IN ('/billing','/billing-2') THEN 1 ELSE 0 END) AS billing,
           MAX(CASE WHEN pageview_url = '/thank-you-for-your-order' THEN 1 ELSE 0 END) AS thank_you
    FROM website_pageviews
    WHERE website_session_id <= (SELECT MAX(website_session_id) FROM website_pageviews) - 200
    GROUP BY website_session_id
)
SELECT SUM(landed) AS sessions, SUM(products) AS to_products, SUM(product_page) AS to_product_page,
       SUM(cart) AS to_cart, SUM(shipping) AS to_shipping, SUM(billing) AS to_billing,
       SUM(thank_you) AS to_order
FROM sess;
