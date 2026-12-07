-- Q8: ChatGPT rewrite (SQLite version)
WITH filtered_parts AS MATERIALIZED (
    SELECT p_partkey
    FROM part
    WHERE p_type = 'STANDARD ANODIZED BRASS'
),
filtered_customers AS MATERIALIZED (
    SELECT c.c_custkey
    FROM customer c
    JOIN nation n1
        ON c.c_nationkey = n1.n_nationkey
    JOIN region r
        ON n1.n_regionkey = r.r_regionkey
    WHERE r.r_name = 'MIDDLE EAST'
),
filtered_orders AS MATERIALIZED (
    SELECT
        o.o_orderkey,
        strftime('%Y', o.o_orderdate) AS o_year
    FROM orders o
    JOIN filtered_customers c
        ON o.o_custkey = c.c_custkey
    WHERE o.o_orderdate BETWEEN date('1995-01-01')
                            AND date('1996-12-31')
),
supplier_nations AS MATERIALIZED (
    SELECT
        s.s_suppkey,
        n2.n_name AS nation
    FROM supplier s
    JOIN nation n2
        ON s.s_nationkey = n2.n_nationkey
)
SELECT
    o.o_year,
    SUM(
        CASE
            WHEN s.nation = 'IRAQ'
            THEN l.l_extendedprice * (1 - l.l_discount)
            ELSE 0
        END
    ) / SUM(l.l_extendedprice * (1 - l.l_discount)) AS mkt_share
FROM lineitem l
JOIN filtered_parts p
    ON l.l_partkey = p.p_partkey
JOIN filtered_orders o
    ON l.l_orderkey = o.o_orderkey
JOIN supplier_nations s
    ON l.l_suppkey = s.s_suppkey
GROUP BY o.o_year
ORDER BY o.o_year;
