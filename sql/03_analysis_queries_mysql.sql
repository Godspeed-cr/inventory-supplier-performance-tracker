-- =====================================================================
-- ANALYSIS QUERIES: MySQL 8.0 version
-- In MySQL Workbench: put the cursor inside ONE query and press Ctrl+Enter to run just that query.
-- "Today" is fixed at 2026-12-12 so results are reproducible.
-- =====================================================================
USE supply_chain;

-- ---------- SECTION 0: DATA VALIDATION (each should return 0 rows) ----------

-- [0.1] Orders received before they were placed
SELECT * FROM purchase_orders WHERE received_date < order_date;

-- [0.2] Products with no supplier
SELECT * FROM products WHERE supplier_id IS NULL;

-- [0.3] Duplicate product names
SELECT name, COUNT(*) AS n FROM products GROUP BY name HAVING COUNT(*) > 1;

-- [0.4] POs whose supplier differs from the product's supplier
SELECT po.po_id, po.supplier_id AS po_supplier, p.supplier_id AS product_supplier
FROM purchase_orders po JOIN products p ON p.product_id = po.product_id
WHERE po.supplier_id <> p.supplier_id;

-- [0.5] Row counts per table
SELECT 'suppliers' AS tbl, COUNT(*) AS n FROM suppliers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'inventory', COUNT(*) FROM inventory
UNION ALL SELECT 'purchase_orders', COUNT(*) FROM purchase_orders;

-- ---------- SECTION 1: INVENTORY HEALTH ----------

-- [1.1] Products below reorder level (stockout risk)
SELECT p.product_id, p.name, s.name AS supplier,
       SUM(i.quantity_on_hand) AS total_stock,
       p.reorder_level,
       ROUND(100.0 * SUM(i.quantity_on_hand) / p.reorder_level, 0) AS pct_of_reorder_level
FROM products p
JOIN inventory i ON i.product_id = p.product_id
JOIN suppliers s ON s.supplier_id = p.supplier_id
GROUP BY p.product_id, p.name, s.name, p.reorder_level
HAVING total_stock < p.reorder_level
ORDER BY pct_of_reorder_level ASC;

-- [1.2] Inventory value by warehouse, with share of total
SELECT i.warehouse,
       ROUND(SUM(i.quantity_on_hand * p.unit_cost), 2) AS inventory_value,
       ROUND(100.0 * SUM(i.quantity_on_hand * p.unit_cost)
             / SUM(SUM(i.quantity_on_hand * p.unit_cost)) OVER (), 1) AS pct_of_total
FROM inventory i JOIN products p ON p.product_id = i.product_id
GROUP BY i.warehouse
ORDER BY inventory_value DESC;

-- [1.3] Inventory value by category
SELECT p.category,
       SUM(i.quantity_on_hand) AS units,
       ROUND(SUM(i.quantity_on_hand * p.unit_cost), 2) AS inventory_value
FROM inventory i JOIN products p ON p.product_id = i.product_id
GROUP BY p.category
ORDER BY inventory_value DESC;

-- ---------- SECTION 2: SUPPLIER PERFORMANCE ----------

-- [2.1] Supplier scorecard
SELECT s.name AS supplier, s.country, s.lead_time_days AS promised_lead_time,
       COUNT(po.po_id) AS total_pos,
       SUM(po.received_date IS NOT NULL) AS delivered,
       ROUND(100.0 * AVG(CASE WHEN po.received_date IS NULL THEN NULL
                              WHEN po.received_date <= po.expected_date THEN 1 ELSE 0 END), 1) AS on_time_pct,
       ROUND(AVG(DATEDIFF(po.received_date, po.expected_date)), 1) AS avg_delay_days,
       ROUND(AVG(DATEDIFF(po.received_date, po.order_date)), 1) AS actual_lead_time
FROM suppliers s
JOIN purchase_orders po ON po.supplier_id = s.supplier_id
GROUP BY s.supplier_id, s.name, s.country, s.lead_time_days
ORDER BY on_time_pct ASC;

-- [2.2] Open POs that are already overdue
SELECT po.po_id, p.name AS product, s.name AS supplier, po.quantity,
       po.expected_date,
       DATEDIFF('2026-12-12', po.expected_date) AS days_overdue
FROM purchase_orders po
JOIN products p ON p.product_id = po.product_id
JOIN suppliers s ON s.supplier_id = po.supplier_id
WHERE po.received_date IS NULL AND po.expected_date < '2026-12-12'
ORDER BY days_overdue DESC, po.po_id;

-- [2.3] Rank suppliers by average delay (window function)
WITH delays AS (
    SELECT s.name, AVG(DATEDIFF(po.received_date, po.expected_date)) AS avg_delay
    FROM purchase_orders po JOIN suppliers s ON s.supplier_id = po.supplier_id
    WHERE po.received_date IS NOT NULL
    GROUP BY s.supplier_id, s.name
)
SELECT name, ROUND(avg_delay, 1) AS avg_delay_days,
       RANK() OVER (ORDER BY avg_delay DESC) AS delay_rank
FROM delays;

-- [2.4] Supplier risk exposure: below-reorder products per supplier
WITH stock AS (
    SELECT product_id, SUM(quantity_on_hand) AS total_stock FROM inventory GROUP BY product_id
)
SELECT s.name AS supplier,
       COUNT(*) AS products_supplied,
       SUM(st.total_stock < p.reorder_level) AS products_below_reorder
FROM products p
JOIN stock st ON st.product_id = p.product_id
JOIN suppliers s ON s.supplier_id = p.supplier_id
GROUP BY s.supplier_id, s.name
ORDER BY products_below_reorder DESC, supplier;

-- ---------- SECTION 3: ADVANCED ANALYSIS ----------

-- [3.1] Dead stock: no PO in the last 90 days AND stock >= 3x reorder level
SELECT p.name, p.category,
       SUM(i.quantity_on_hand) AS units_on_hand,
       ROUND(SUM(i.quantity_on_hand) / p.reorder_level, 1) AS x_reorder_level,
       ROUND(SUM(i.quantity_on_hand * p.unit_cost), 2) AS cash_tied_up,
       (SELECT MAX(order_date) FROM purchase_orders WHERE product_id = p.product_id) AS last_ordered
FROM products p
JOIN inventory i ON i.product_id = p.product_id
GROUP BY p.product_id, p.name, p.category, p.reorder_level
HAVING x_reorder_level >= 3
   AND (last_ordered IS NULL OR last_ordered < DATE_SUB('2026-12-12', INTERVAL 90 DAY))
ORDER BY cash_tied_up DESC;

-- [3.2] Monthly purchasing trend with running total of spend
SELECT DATE_FORMAT(po.order_date, '%Y-%m') AS order_month,
       COUNT(*) AS pos_placed,
       SUM(po.quantity) AS units_ordered,
       ROUND(SUM(po.quantity * p.unit_cost), 2) AS spend,
       ROUND(SUM(SUM(po.quantity * p.unit_cost)) OVER (ORDER BY DATE_FORMAT(po.order_date, '%Y-%m')), 2) AS running_spend
FROM purchase_orders po JOIN products p ON p.product_id = po.product_id
GROUP BY DATE_FORMAT(po.order_date, '%Y-%m')
ORDER BY order_month;

-- [3.3] ABC classification of inventory by value (Pareto)
WITH val AS (
    SELECT p.product_id, p.name, SUM(i.quantity_on_hand * p.unit_cost) AS inv_value
    FROM products p JOIN inventory i ON i.product_id = p.product_id
    GROUP BY p.product_id, p.name
),
ranked AS (
    SELECT val.*, SUM(inv_value) OVER (ORDER BY inv_value DESC, product_id) AS running_value,
                  SUM(inv_value) OVER () AS total_value
    FROM val
)
SELECT name, ROUND(inv_value, 2) AS inventory_value,
       ROUND(100.0 * running_value / total_value, 1) AS cumulative_pct,
       CASE WHEN 100.0 * running_value / total_value <= 80 THEN 'A'
            WHEN 100.0 * running_value / total_value <= 95 THEN 'B'
            ELSE 'C' END AS abc_class
FROM ranked
ORDER BY inv_value DESC;

-- [3.4] ABC class summary
WITH val AS (
    SELECT p.product_id, SUM(i.quantity_on_hand * p.unit_cost) AS inv_value
    FROM products p JOIN inventory i ON i.product_id = p.product_id
    GROUP BY p.product_id
),
ranked AS (
    SELECT val.*, SUM(inv_value) OVER (ORDER BY inv_value DESC, product_id) AS running_value,
                  SUM(inv_value) OVER () AS total_value
    FROM val
),
classed AS (
    SELECT ranked.*, CASE WHEN 100.0 * running_value / total_value <= 80 THEN 'A'
                          WHEN 100.0 * running_value / total_value <= 95 THEN 'B' ELSE 'C' END AS abc_class
    FROM ranked
)
SELECT abc_class, COUNT(*) AS products, ROUND(100.0 * SUM(inv_value) / MAX(total_value), 1) AS pct_of_value
FROM classed GROUP BY abc_class ORDER BY abc_class;

-- ---------- SECTION 4: ACTIONABLE REORDER REPORT ----------

-- [4.1] What to buy this week, how much, from whom, and when it will really arrive
WITH stock AS (
    SELECT product_id, SUM(quantity_on_hand) AS total_stock FROM inventory GROUP BY product_id
),
perf AS (
    SELECT supplier_id,
           GREATEST(ROUND(AVG(DATEDIFF(received_date, expected_date)), 0), 0) AS avg_delay
    FROM purchase_orders WHERE received_date IS NOT NULL GROUP BY supplier_id
),
open_po AS (
    SELECT product_id, SUM(quantity) AS qty_on_order
    FROM purchase_orders WHERE received_date IS NULL GROUP BY product_id
),
calc AS (
    SELECT p.product_id, p.name AS product, s.name AS supplier, p.unit_cost,
           st.total_stock, p.reorder_level,
           COALESCE(o.qty_on_order, 0) AS already_on_order,
           GREATEST(p.reorder_level * 2 - st.total_stock - COALESCE(o.qty_on_order, 0), 0) AS suggested_order_qty,
           CAST(s.lead_time_days + pf.avg_delay AS SIGNED) AS realistic_lead_days
    FROM products p
    JOIN stock st ON st.product_id = p.product_id
    JOIN suppliers s ON s.supplier_id = p.supplier_id
    JOIN perf pf ON pf.supplier_id = p.supplier_id
    LEFT JOIN open_po o ON o.product_id = p.product_id
    WHERE st.total_stock < p.reorder_level
)
SELECT product, supplier, total_stock, reorder_level, already_on_order, suggested_order_qty,
       ROUND(suggested_order_qty * unit_cost, 2) AS est_cost,
       realistic_lead_days,
       DATE_ADD('2026-12-12', INTERVAL realistic_lead_days DAY) AS realistic_arrival,
       CASE WHEN suggested_order_qty > 0 THEN 'ORDER NOW'
            ELSE 'COVERED BY OPEN PO - MONITOR' END AS action
FROM calc
ORDER BY (suggested_order_qty > 0) DESC, realistic_lead_days DESC;
