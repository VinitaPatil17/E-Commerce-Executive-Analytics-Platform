-- ============================================================
-- E-COMMERCE EXECUTIVE ANALYTICS — SQL ANALYSIS
-- ============================================================

-- Q1: What are our headline KPIs — sales, profit, margin, order/customer counts?
SELECT
    ROUND(SUM(Sales),0) AS total_sales,
    ROUND(SUM(Profit),0) AS total_profit,
    ROUND(100.0*SUM(Profit)/SUM(Sales),2) AS profit_margin_pct,
    COUNT(DISTINCT [Order ID]) AS total_orders,
    COUNT(DISTINCT [Customer ID]) AS total_customers,
    ROUND(SUM(Sales)/COUNT(DISTINCT [Order ID]),2) AS avg_order_value
FROM orders;

-- Q2: How is the business trending year over year?
SELECT
    [Order Year],
    ROUND(SUM(Sales),0) AS sales,
    ROUND(SUM(Profit),0) AS profit,
    ROUND(100.0*SUM(Profit)/SUM(Sales),2) AS margin_pct,
    COUNT(DISTINCT [Order ID]) AS orders
FROM orders
GROUP BY [Order Year]
ORDER BY [Order Year];

-- Q3: Which product category and sub-category drive sales vs. profit (are they the same)?
SELECT
    Category, [Sub-Category],
    ROUND(SUM(Sales),0) AS sales,
    ROUND(SUM(Profit),0) AS profit,
    ROUND(100.0*SUM(Profit)/SUM(Sales),2) AS margin_pct
FROM orders
GROUP BY Category, [Sub-Category]
ORDER BY profit ASC
LIMIT 10;  -- worst-margin sub-categories first

-- Q4: Which regions/markets are most profitable vs. losing money?
SELECT
    Market, Region,
    ROUND(SUM(Sales),0) AS sales,
    ROUND(SUM(Profit),0) AS profit,
    ROUND(100.0*SUM(Profit)/SUM(Sales),2) AS margin_pct
FROM orders
GROUP BY Market, Region
ORDER BY profit ASC
LIMIT 10;

-- Q5: Does discounting kill profit? (discount vs margin relationship)
SELECT
    CASE
        WHEN Discount = 0 THEN '0% (no discount)'
        WHEN Discount <= 0.2 THEN '1-20%'
        WHEN Discount <= 0.4 THEN '21-40%'
        ELSE '40%+'
    END AS discount_band,
    COUNT(*) AS line_items,
    ROUND(SUM(Sales),0) AS sales,
    ROUND(SUM(Profit),0) AS profit,
    ROUND(100.0*SUM(Profit)/SUM(Sales),2) AS margin_pct
FROM orders
GROUP BY discount_band
ORDER BY margin_pct DESC;

-- Q6: Who are our top 10 customers by profit (VIP identification)?
SELECT
    [Customer Name], Segment, Country,
    ROUND(SUM(Sales),0) AS total_sales,
    ROUND(SUM(Profit),0) AS total_profit,
    COUNT(DISTINCT [Order ID]) AS num_orders
FROM orders
GROUP BY [Customer ID], [Customer Name]
ORDER BY total_profit DESC
LIMIT 10;

-- Q7: Which customer segment is most valuable (Consumer/Corporate/Home Office)?
SELECT
    Segment,
    COUNT(DISTINCT [Customer ID]) AS customers,
    COUNT(DISTINCT [Order ID]) AS orders,
    ROUND(SUM(Sales),0) AS sales,
    ROUND(SUM(Profit),0) AS profit,
    ROUND(SUM(Sales)/COUNT(DISTINCT [Order ID]),2) AS avg_order_value,
    ROUND(1.0*COUNT(DISTINCT [Order ID])/COUNT(DISTINCT [Customer ID]),2) AS orders_per_customer
FROM orders
GROUP BY Segment
ORDER BY profit DESC;

-- Q8: Does shipping mode affect profitability (faster shipping = lower margin)?
SELECT
    [Ship Mode],
    COUNT(*) AS line_items,
    ROUND(AVG([Shipping Days]),1) AS avg_shipping_days,
    ROUND(AVG([Shipping Cost]),2) AS avg_shipping_cost,
    ROUND(100.0*SUM(Profit)/SUM(Sales),2) AS margin_pct
FROM orders
GROUP BY [Ship Mode]
ORDER BY margin_pct DESC;

-- Q9: What % of line items and total dollar value are we actually losing money on?
SELECT
    [Is Loss],
    COUNT(*) AS line_items,
    ROUND(100.0*COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS pct_of_items,
    ROUND(SUM(Sales),0) AS sales_involved,
    ROUND(SUM(Profit),0) AS profit_impact
FROM orders
GROUP BY [Is Loss];

-- Q10: Top 5 worst loss-making products (candidates to discontinue or re-price)
SELECT
    [Product Name], Category, [Sub-Category],
    COUNT(*) AS times_sold,
    ROUND(SUM(Sales),0) AS sales,
    ROUND(SUM(Profit),0) AS total_loss,
    ROUND(AVG(Discount)*100,1) AS avg_discount_pct
FROM orders
WHERE Profit < 0
GROUP BY [Product Name]
ORDER BY total_loss ASC
LIMIT 10;
