-- Sizwe Coffee SQL Assignment

-- Task 1: Channel performance
SELECT o.channel,
       ROUND(SUM(CASE WHEN o.order_date <= '2024-06-30' THEN l.line_revenue ELSE 0 END), 2) AS fy2024,
       ROUND(SUM(CASE WHEN o.order_date > '2024-06-30' THEN l.line_revenue ELSE 0 END), 2) AS fy2025,
       ROUND((SUM(CASE WHEN o.order_date > '2024-06-30' THEN l.line_revenue ELSE 0 END)
            - SUM(CASE WHEN o.order_date <= '2024-06-30' THEN l.line_revenue ELSE 0 END)) * 100.0
            / SUM(CASE WHEN o.order_date <= '2024-06-30' THEN l.line_revenue ELSE 0 END), 1) AS growth_pct
FROM sales_orders o
JOIN sales_lines l ON o.order_id = l.order_id
GROUP BY o.channel;
-- Answer: Both channels grew by 8.8%. Wholesale is still the bigger channel, with about 70% of revenue.

-- Task 2: Where the profit comes from
SELECT p.product_line,
       ROUND(SUM(l.line_revenue), 2) AS revenue,
       ROUND(SUM(l.cogs), 2) AS cost_of_goods,
       ROUND(SUM(l.line_revenue) - SUM(l.cogs), 2) AS gross_profit,
       ROUND((SUM(l.line_revenue) - SUM(l.cogs)) * 100.0 / SUM(l.line_revenue), 1) AS margin_pct
FROM sales_lines l
JOIN products p ON l.sku = p.sku
GROUP BY p.product_line
ORDER BY gross_profit DESC;
-- Answer: House Blend makes the most profit (R107.1m). It is not the highest margin line, that is Single Origin (44.3%).

-- Task 3: Collections
SELECT c.channel,
       COUNT(*) AS invoices,
       COUNT(a.settlement_date) AS settled,
       COUNT(*) - COUNT(a.settlement_date) AS still_open,
       ROUND(AVG(a.settlement_date - a.invoice_date), 1) AS avg_days_to_settle,
       ROUND(SUM(a.invoice_amount - a.amount_settled), 2) AS outstanding
FROM ar_ledger a
JOIN customers c ON a.customer_id = c.customer_id
GROUP BY c.channel;
-- Answer: I would look at Wholesale first. It has R87.8m outstanding and takes 68.7 days to pay,
-- while Subscription takes only 3.8 days.

-- Extra check for Task 3: Wholesale days to pay by financial year
SELECT CASE WHEN a.invoice_date <= '2024-06-30' THEN 'FY2024' ELSE 'FY2025' END AS fin_year,
       ROUND(AVG(a.settlement_date - a.invoice_date), 1) AS avg_days_to_settle
FROM ar_ledger a
JOIN customers c ON a.customer_id = c.customer_id
WHERE c.channel = 'Wholesale'
GROUP BY fin_year
ORDER BY fin_year;
-- Answer: It went up from 56.9 to 84.1 days. Payment terms also got longer, which explains some of it.

-- Task 4: Top 10 customers in FY2025
SELECT c.trading_name, c.segment, c.province, r.rep_name,
       ROUND(SUM(l.line_revenue), 2) AS revenue
FROM customers c
JOIN sales_orders o ON c.customer_id = o.customer_id
JOIN sales_lines l ON o.order_id = l.order_id
LEFT JOIN reps r ON c.rep_id = r.rep_id
WHERE o.order_date > '2024-06-30'
GROUP BY c.customer_id, c.trading_name, c.segment, c.province, r.rep_name
ORDER BY revenue DESC
LIMIT 10;
-- Answer: Halvane Retail Group is by far the biggest customer at R38.4m. The next one is only R3.4m.

-- Task 5: Wholesale customers with no trade promotions
SELECT c.trading_name, c.segment, c.province,
       ROUND(SUM(l.line_revenue), 2) AS revenue
FROM customers c
JOIN sales_orders o ON c.customer_id = o.customer_id
JOIN sales_lines l ON o.order_id = l.order_id
WHERE c.channel = 'Wholesale'
  AND c.customer_id NOT IN (SELECT customer_id FROM trade_promotions)
GROUP BY c.customer_id, c.trading_name, c.segment, c.province
ORDER BY revenue DESC
LIMIT 15;
-- Answer: I would offer the top three a small promotion as a trial and see if their sales go up.

-- Task 6: Sales reps vs target
WITH rep_sales AS (
    SELECT o.rep_id, SUM(l.line_revenue) AS revenue
    FROM sales_orders o
    JOIN sales_lines l ON o.order_id = l.order_id
    WHERE o.order_date > '2024-06-30'
    GROUP BY o.rep_id
)
SELECT r.rep_name, r.territory, r.target_monthly,
       ROUND(COALESCE(s.revenue, 0) / 12, 2) AS monthly_avg,
       ROUND(COALESCE(s.revenue, 0) / 12 * 100.0 / r.target_monthly, 1) AS pct_of_target
FROM reps r
LEFT JOIN rep_sales s ON r.rep_id = s.rep_id
ORDER BY pct_of_target DESC;
-- Answer: 16 of the 18 reps are above target. The targets might be too low.

-- Task 7: Monthly revenue
WITH monthly AS (
    SELECT DATE_TRUNC('month', o.order_date) AS month,
           SUM(l.line_revenue) AS revenue
    FROM sales_orders o
    JOIN sales_lines l ON o.order_id = l.order_id
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) * 100.0
             / LAG(revenue) OVER (ORDER BY month), 1) AS pct_change,
       ROUND(AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS rolling_3m_avg
FROM monthly
ORDER BY month;
-- Answer: Yes, sales are high around June and July and drop towards December.
-- December is the quietest month in both years. (The first two rolling averages use fewer than 3 months.)

-- Task 8: Why has the margin moved?
WITH line_sales AS (
    SELECT p.product_line,
           CASE WHEN o.order_date <= '2024-06-30' THEN 'FY2024' ELSE 'FY2025' END AS fin_year,
           SUM(l.line_revenue) AS revenue,
           SUM(l.cogs) AS cost
    FROM sales_orders o
    JOIN sales_lines l ON o.order_id = l.order_id
    JOIN products p ON l.sku = p.sku
    GROUP BY p.product_line, fin_year
)
SELECT product_line, fin_year,
       ROUND(revenue, 2) AS revenue,
       ROUND((revenue - cost) * 100.0 / revenue, 1) AS margin_pct,
       ROUND(revenue * 100.0 / SUM(revenue) OVER (PARTITION BY fin_year), 1) AS revenue_share_pct
FROM line_sales
ORDER BY product_line, fin_year;
-- Answer: The margin dropped because we sold a lot more Bulk Commercial, which has the lowest margin (19.9%).
-- Its share of revenue went from 25.0% to 33.6%. The margin of each product line stayed about the same.
