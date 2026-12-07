-- Q18: Claude rewrite (same SQL for both engines)
WITH big_orders AS (
    SELECT
        l_orderkey,
        sum(l_quantity) AS sum_qty
    FROM
        lineitem
    GROUP BY
        l_orderkey
    HAVING
        sum(l_quantity) > 313
)
SELECT
    c_name,
    c_custkey,
    o_orderkey,
    o_orderdate,
    o_totalprice,
    sum(b.sum_qty) AS "sum(l_quantity)"
FROM
    big_orders b
    JOIN orders   ON o_orderkey = b.l_orderkey
    JOIN customer ON c_custkey  = o_custkey
GROUP BY
    c_name,
    c_custkey,
    o_orderkey,
    o_orderdate,
    o_totalprice
ORDER BY
    o_totalprice DESC,
    o_orderdate;
