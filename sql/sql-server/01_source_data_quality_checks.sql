/*
Project: Enterprise Retail Data Platform
Source system: SQL Server / RetailDB
Script: 01_source_data_quality_checks.sql

Purpose:
Run read-only business-level checks against the seeded source data.
These checks identify conditions worth reviewing before downstream ingestion.
No data is inserted, updated, or deleted by this script.
*/

USE RetailDB;
GO

-- 1. Orders that have no order lines
SELECT
    o.OrderID,
    o.CustomerID,
    o.OrderDate,
    o.OrderStatus
FROM sales.Orders AS o
LEFT JOIN sales.OrderDetails AS od
    ON od.OrderID = o.OrderID
WHERE od.OrderID IS NULL;


-- 2. Order line totals compared with recorded payment totals
-- A difference may be valid for partial payments, refunds, discounts,
-- taxes or shipping; this is a review query, not an automatic failure.
WITH OrderTotals AS
(
    SELECT
        OrderID,
        SUM(Quantity * UnitPrice) AS OrderLineTotal
    FROM sales.OrderDetails
    GROUP BY OrderID
),
PaymentTotals AS
(
    SELECT
        OrderID,
        SUM(Amount) AS PaymentTotal
    FROM finance.Payments
    WHERE PaymentStatus = 'Completed'
    GROUP BY OrderID
)
SELECT
    o.OrderID,
    COALESCE(ot.OrderLineTotal, 0) AS OrderLineTotal,
    COALESCE(pt.PaymentTotal, 0) AS CompletedPaymentTotal,
    COALESCE(pt.PaymentTotal, 0) - COALESCE(ot.OrderLineTotal, 0) AS Difference
FROM sales.Orders AS o
LEFT JOIN OrderTotals AS ot
    ON ot.OrderID = o.OrderID
LEFT JOIN PaymentTotals AS pt
    ON pt.OrderID = o.OrderID
WHERE COALESCE(pt.PaymentTotal, 0) <> COALESCE(ot.OrderLineTotal, 0)
ORDER BY o.OrderID;


-- 3. Products whose stock is at or below the reorder level
SELECT
    w.WarehouseName,
    p.ProductName,
    s.QuantityOnHand,
    s.ReorderLevel
FROM inventory.Stock AS s
INNER JOIN inventory.Warehouses AS w
    ON w.WarehouseID = s.WarehouseID
INNER JOIN inventory.Products AS p
    ON p.ProductID = s.ProductID
WHERE s.QuantityOnHand <= s.ReorderLevel
ORDER BY w.WarehouseName, p.ProductName;


-- 4. Customers who have not placed an order
SELECT
    c.CustomerID,
    c.CustomerName,
    c.City
FROM sales.Customers AS c
LEFT JOIN sales.Orders AS o
    ON o.CustomerID = c.CustomerID
WHERE o.OrderID IS NULL;


-- 5. Orders whose header status does not match the latest delivery event
-- This is a review list: operational status definitions may differ.
WITH LatestDeliveryEvent AS
(
    SELECT
        OrderID,
        EventStatus,
        EventDate,
        ROW_NUMBER() OVER
        (
            PARTITION BY OrderID
            ORDER BY EventDate DESC, DeliveryEventID DESC
        ) AS rn
    FROM sales.DeliveryEvents
)
SELECT
    o.OrderID,
    o.OrderStatus,
    d.EventStatus AS LatestDeliveryEventStatus,
    d.EventDate
FROM sales.Orders AS o
INNER JOIN LatestDeliveryEvent AS d
    ON d.OrderID = o.OrderID
   AND d.rn = 1
WHERE o.OrderStatus <> d.EventStatus
ORDER BY o.OrderID;

-- 2b. Orders with pending payments: distinguish outstanding amounts from
-- completed-payment reconciliation differences.
SELECT
    o.OrderID,
    SUM(od.Quantity * od.UnitPrice) AS OrderLineTotal,
    SUM(CASE WHEN p.PaymentStatus = 'Completed' THEN p.Amount ELSE 0 END)
        AS CompletedPaymentTotal,
    SUM(CASE WHEN p.PaymentStatus = 'Pending' THEN p.Amount ELSE 0 END)
        AS PendingPaymentTotal,
    SUM(CASE WHEN p.PaymentStatus NOT IN ('Completed', 'Pending')
              OR p.PaymentStatus IS NULL THEN p.Amount ELSE 0 END)
        AS OtherStatusPaymentTotal
FROM sales.Orders AS o
INNER JOIN sales.OrderDetails AS od
    ON od.OrderID = o.OrderID
INNER JOIN finance.Payments AS p
    ON p.OrderID = o.OrderID
GROUP BY o.OrderID
HAVING SUM(CASE WHEN p.PaymentStatus = 'Pending' THEN p.Amount ELSE 0 END) > 0
ORDER BY o.OrderID;
