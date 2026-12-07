-- Q9: ChatGPT rewrite (SQLite version)
WITH filtered_partsupp AS MATERIALIZED (
    SELECT
        ps_partkey,
        ps_suppkey,
        ps_supplycost
    FROM part
    JOIN partsupp
        ON p_partkey = ps_partkey
    WHERE p_name LIKE '%antique%'
)
SELECT
    n_name AS nation,
    strftime('%Y', o_orderdate) AS o_year,
    SUM(
        l_extendedprice * (1 - l_discount)
        - ps_supplycost * l_quantity
    ) AS sum_profit
FROM filtered_partsupp
JOIN lineitem
    ON ps_partkey = l_partkey
    AND ps_suppkey = l_suppkey
JOIN orders
    ON o_orderkey = l_orderkey
JOIN supplier
    ON s_suppkey = l_suppkey
JOIN nation
    ON s_nationkey = n_nationkey
GROUP BY
    n_name,
    strftime('%Y', o_orderdate)
ORDER BY
    nation,
    o_year DESC;
