-- Q18: ChatGPT rewrite (same SQL for both engines)
WITH qualifying_orders AS (
    SELECT
        l_orderkey,
        SUM(l_quantity) AS total_quantity
    FROM
        lineitem
    GROUP BY
        l_orderkey
    HAVING
        SUM(l_quantity) > 313
)
SELECT
    c.c_name,
    c.c_custkey,
    o.o_orderkey,
    o.o_orderdate,
    o.o_totalprice,
    q.total_quantity AS "sum(l_quantity)"
FROM
    qualifying_orders q
    JOIN orders o ON q.l_orderkey = o.o_orderkey
    JOIN customer c ON o.o_custkey = c.c_custkey
ORDER BY
    o.o_totalprice DESC,
    o.o_orderdate;
