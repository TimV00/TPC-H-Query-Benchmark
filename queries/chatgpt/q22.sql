-- Q22: ChatGPT rewrite (same SQL for both engines)
WITH eligible_customers AS (
    SELECT
        c_custkey,
        SUBSTR(c_phone, 1, 2) AS cntrycode,
        c_acctbal
    FROM customer
    WHERE SUBSTR(c_phone, 1, 2) IN
        ('41', '28', '39', '21', '24', '29', '44')
),
average_balance AS (
    SELECT AVG(c_acctbal) AS avg_balance
    FROM eligible_customers
    WHERE c_acctbal > 0.00
),
ordered_customers AS (
    SELECT DISTINCT o_custkey
    FROM orders
    WHERE o_custkey IS NOT NULL
)
SELECT
    c.cntrycode,
    COUNT(*) AS numcust,
    SUM(c.c_acctbal) AS totacctbal
FROM eligible_customers AS c
CROSS JOIN average_balance AS a
LEFT JOIN ordered_customers AS o
    ON o.o_custkey = c.c_custkey
WHERE c.c_acctbal > a.avg_balance
    AND o.o_custkey IS NULL
GROUP BY c.cntrycode
ORDER BY c.cntrycode;
