-- Q3: ChatGPT rewrite (same SQL for both engines)
WITH filtered_orders AS (
    SELECT
        o_orderkey,
        o_orderdate,
        o_shippriority
    FROM orders
    INNER JOIN customer
        ON o_custkey = c_custkey
    WHERE c_mktsegment = 'MACHINERY'
        AND o_orderdate < '1995-03-21'
)
SELECT
    l_orderkey,
    SUM(l_extendedprice * (1 - l_discount)) AS revenue,
    o_orderdate,
    o_shippriority
FROM filtered_orders
INNER JOIN lineitem
    ON o_orderkey = l_orderkey
WHERE l_shipdate > '1995-03-21'
GROUP BY
    l_orderkey,
    o_orderdate,
    o_shippriority
ORDER BY
    revenue DESC,
    o_orderdate;
