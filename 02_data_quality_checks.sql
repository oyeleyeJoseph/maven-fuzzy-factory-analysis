-- =====================================================================
-- Script 02: data quality and relationship checks (Task 1)
-- Every check should return 0 unless the comment says otherwise.
-- =====================================================================

-- 1. Row counts
SELECT 'products' AS tbl, COUNT(*) AS n FROM products
UNION ALL SELECT 'website_sessions', COUNT(*) FROM website_sessions
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_item_refunds', COUNT(*) FROM order_item_refunds;

-- 2. Duplicate primary keys
SELECT 'orders' AS tbl, COUNT(*) - COUNT(DISTINCT order_id) AS dup_keys FROM orders
UNION ALL SELECT 'order_items', COUNT(*) - COUNT(DISTINCT order_item_id) FROM order_items
UNION ALL SELECT 'website_sessions', COUNT(*) - COUNT(DISTINCT website_session_id) FROM website_sessions
UNION ALL SELECT 'order_item_refunds', COUNT(*) - COUNT(DISTINCT order_item_refund_id) FROM order_item_refunds;

-- 3. Orphan records (foreign keys that point nowhere)
SELECT 'orders without a session' AS check_name, COUNT(*) AS n
FROM orders o LEFT JOIN website_sessions s ON s.website_session_id = o.website_session_id
WHERE s.website_session_id IS NULL
UNION ALL
SELECT 'order_items without an order', COUNT(*)
FROM order_items i LEFT JOIN orders o ON o.order_id = i.order_id WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_items without a product', COUNT(*)
FROM order_items i LEFT JOIN products p ON p.product_id = i.product_id WHERE p.product_id IS NULL
UNION ALL
SELECT 'refunds without an order item', COUNT(*)
FROM order_item_refunds r LEFT JOIN order_items i ON i.order_item_id = r.order_item_id
WHERE i.order_item_id IS NULL;

-- 4. Orders vs order_items reconcile (price, cost, item count)
SELECT COUNT(*) AS orders_that_do_not_reconcile
FROM orders o
JOIN (SELECT order_id, SUM(price_usd) p, SUM(cogs_usd) c, COUNT(*) n
      FROM order_items GROUP BY order_id) i ON i.order_id = o.order_id
WHERE ABS(o.price_usd - i.p) > 0.005 OR ABS(o.cogs_usd - i.c) > 0.005 OR o.items_purchased <> i.n;

-- 5. One session should produce at most one order
SELECT COUNT(*) AS sessions_with_multiple_orders
FROM (SELECT website_session_id FROM orders
      GROUP BY website_session_id HAVING COUNT(*) > 1) x;

-- 6. Refund amount should match the price of the refunded item
SELECT COUNT(*) AS refunds_not_matching_item_price
FROM order_item_refunds r JOIN order_items i ON i.order_item_id = r.order_item_id
WHERE ABS(r.refund_amount_usd - i.price_usd) > 0.005;

-- 7. An order should never be earlier than its own session
SELECT COUNT(*) AS orders_before_session
FROM orders o JOIN website_sessions s ON s.website_session_id = o.website_session_id
WHERE o.created_at < s.created_at;

-- 8. Missing values in the sessions table (expected: 83,328 sessions without UTM tags)
SELECT SUM(CASE WHEN utm_source   IS NULL THEN 1 ELSE 0 END) AS null_utm_source,
       SUM(CASE WHEN http_referer IS NULL THEN 1 ELSE 0 END) AS null_http_referer
FROM website_sessions;

-- 9. Untagged sessions split: with a referer = organic search, without = direct
SELECT traffic_channel, COUNT(*) AS sessions
FROM website_sessions
WHERE utm_source IS NULL
GROUP BY traffic_channel;
