-- Q21: ChatGPT rewrite (same SQL for both engines)
WITH order_supplier_summary AS (
    SELECT
        l_orderkey,
        MIN(l_suppkey) AS min_suppkey,
        MAX(l_suppkey) AS max_suppkey,
        MIN(
            CASE
                WHEN l_receiptdate > l_commitdate
                THEN l_suppkey
            END
        ) AS min_late_suppkey,
        MAX(
            CASE
                WHEN l_receiptdate > l_commitdate
                THEN l_suppkey
            END
        ) AS max_late_suppkey
    FROM lineitem
    GROUP BY l_orderkey
    HAVING MIN(l_suppkey) <> MAX(l_suppkey)
)
SELECT
    s.s_name,
    COUNT(*) AS numwait
FROM nation n
JOIN supplier s
    ON s.s_nationkey = n.n_nationkey
JOIN lineitem l1
    ON l1.l_suppkey = s.s_suppkey
JOIN orders o
    ON o.o_orderkey = l1.l_orderkey
JOIN order_supplier_summary oss
    ON oss.l_orderkey = l1.l_orderkey
WHERE
    n.n_name = 'INDIA'
    AND o.o_orderstatus = 'F'
    AND l1.l_receiptdate > l1.l_commitdate
    AND oss.min_late_suppkey = l1.l_suppkey
    AND oss.max_late_suppkey = l1.l_suppkey
GROUP BY
    s.s_name
ORDER BY
    numwait DESC,
    s.s_name;
