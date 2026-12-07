-- Q13: ChatGPT rewrite (same SQL for both engines)
WITH order_counts AS (
    SELECT
        o_custkey,
        COUNT(o_orderkey) AS c_count
    FROM orders
    WHERE o_comment NOT LIKE '%pending%requests%'
    GROUP BY o_custkey
),
customer_counts AS (
    SELECT
        c.c_custkey,
        COALESCE(oc.c_count, 0) * COUNT(*) AS c_count
    FROM customer AS c
    LEFT JOIN order_counts AS oc
        ON c.c_custkey = oc.o_custkey
    GROUP BY c.c_custkey, oc.c_count
)
SELECT
    c_count,
    COUNT(*) AS custdist
FROM customer_counts
GROUP BY c_count
ORDER BY
    custdist DESC,
    c_count DESC;
