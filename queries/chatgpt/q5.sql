-- Q5: ChatGPT rewrite (same SQL for both engines)
WITH regional_suppliers AS (
    SELECT
        s.s_suppkey,
        s.s_nationkey,
        n.n_name
    FROM region r
    JOIN nation n
        ON n.n_regionkey = r.r_regionkey
    JOIN supplier s
        ON s.s_nationkey = n.n_nationkey
    WHERE r.r_name = 'EUROPE'
),
filtered_orders AS (
    SELECT
        o_orderkey,
        o_custkey
    FROM orders
    WHERE o_orderdate >= '1997-01-01'
      AND o_orderdate < '1998-01-01'
)
SELECT
    rs.n_name,
    SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
FROM filtered_orders o
JOIN customer c
    ON c.c_custkey = o.o_custkey
JOIN lineitem l
    ON l.l_orderkey = o.o_orderkey
JOIN regional_suppliers rs
    ON rs.s_suppkey = l.l_suppkey
    AND rs.s_nationkey = c.c_nationkey
GROUP BY
    rs.n_name
ORDER BY
    revenue DESC;
