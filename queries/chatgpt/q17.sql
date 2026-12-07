-- Q17: ChatGPT rewrite (same SQL for both engines)
WITH filtered_parts AS (
    SELECT p_partkey
    FROM part
    WHERE p_brand = 'Brand#52'
      AND p_container = 'JUMBO CAN'
),
quantity_thresholds AS (
    SELECT
        l_partkey,
        0.2 * AVG(l_quantity) AS quantity_threshold
    FROM lineitem
    WHERE l_partkey IN (
        SELECT p_partkey
        FROM filtered_parts
    )
    GROUP BY l_partkey
)
SELECT
    SUM(l.l_extendedprice) / 7.0 AS avg_yearly
FROM lineitem AS l
JOIN filtered_parts AS p
    ON l.l_partkey = p.p_partkey
JOIN quantity_thresholds AS q
    ON l.l_partkey = q.l_partkey
WHERE l.l_quantity < q.quantity_threshold;
