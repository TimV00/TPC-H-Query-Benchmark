-- Q21: Claude rewrite (same SQL for both engines)
WITH order_supp AS (
    SELECT l_orderkey AS agg_orderkey
    FROM lineitem
    GROUP BY l_orderkey
    HAVING MIN(l_suppkey) < MAX(l_suppkey)
       AND MIN(CASE WHEN l_receiptdate > l_commitdate THEN l_suppkey END)
         = MAX(CASE WHEN l_receiptdate > l_commitdate THEN l_suppkey END)
)
SELECT s_name, COUNT(*) AS numwait
FROM nation
JOIN supplier    ON s_nationkey = n_nationkey
JOIN lineitem l1 ON l1.l_suppkey = s_suppkey
JOIN orders      ON o_orderkey = l1.l_orderkey
JOIN order_supp  ON agg_orderkey = l1.l_orderkey
WHERE n_name = 'INDIA'
  AND o_orderstatus = 'F'
  AND l1.l_receiptdate > l1.l_commitdate
GROUP BY s_name
ORDER BY numwait DESC, s_name;
