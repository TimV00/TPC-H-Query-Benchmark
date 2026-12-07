-- Q4: ChatGPT rewrite (same SQL for both engines)
SELECT
    o_orderpriority,
    COUNT(*) AS order_count
FROM
    orders
WHERE
    o_orderdate >= '1996-03-01'
    AND o_orderdate < '1996-06-01'
    AND o_orderkey IN (
        SELECT
            l_orderkey
        FROM
            lineitem
        WHERE
            l_commitdate < l_receiptdate
    )
GROUP BY
    o_orderpriority
ORDER BY
    o_orderpriority;
