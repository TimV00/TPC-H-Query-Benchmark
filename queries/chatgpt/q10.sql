-- Q10: ChatGPT rewrite (same SQL for both engines)
WITH customer_revenue AS (
    SELECT
        o_custkey,
        SUM(l_extendedprice * (1 - l_discount)) AS revenue
    FROM orders
    JOIN lineitem
        ON l_orderkey = o_orderkey
    WHERE o_orderdate >= '1993-12-01'
        AND o_orderdate < '1994-03-01'
        AND l_returnflag = 'R'
    GROUP BY o_custkey
)
SELECT
    c_custkey,
    c_name,
    revenue,
    c_acctbal,
    n_name,
    c_address,
    c_phone,
    c_comment
FROM customer_revenue
JOIN customer
    ON c_custkey = o_custkey
JOIN nation
    ON c_nationkey = n_nationkey
ORDER BY revenue DESC;
