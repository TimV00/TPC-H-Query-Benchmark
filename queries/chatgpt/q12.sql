-- Q12: ChatGPT rewrite (same SQL for both engines)
SELECT
    l_shipmode,
    SUM(CASE
        WHEN o_orderpriority IN ('1-URGENT', '2-HIGH')
        THEN 1 ELSE 0
    END) AS high_line_count,
    SUM(CASE
        WHEN o_orderpriority NOT IN ('1-URGENT', '2-HIGH')
        THEN 1 ELSE 0
    END) AS low_line_count
FROM (
    SELECT
        l_orderkey,
        l_shipmode
    FROM lineitem
    WHERE l_shipmode IN ('AIR', 'RAIL')
        AND l_receiptdate >= '1994-01-01'
        AND l_receiptdate < '1995-01-01'
        AND l_commitdate < l_receiptdate
        AND l_shipdate < l_commitdate
) AS filtered_lineitem
INNER JOIN orders
    ON o_orderkey = l_orderkey
GROUP BY l_shipmode
ORDER BY l_shipmode;
