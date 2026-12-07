-- Q20: ChatGPT rewrite (same SQL for both engines)
WITH vietnam_suppliers AS (
    SELECT s_suppkey, s_name, s_address
    FROM supplier
    JOIN nation ON s_nationkey = n_nationkey
    WHERE n_name = 'VIETNAM'
),
lime_parts AS (
    SELECT p_partkey
    FROM part
    WHERE p_name LIKE 'lime%'
),
shipped_quantities AS (
    SELECT
        l_partkey,
        l_suppkey,
        0.5 * SUM(l_quantity) AS quantity_threshold
    FROM lineitem
    WHERE l_shipdate >= '1994-01-01'
      AND l_shipdate < '1995-01-01'
      AND l_partkey IN (
          SELECT p_partkey
          FROM lime_parts
      )
      AND l_suppkey IN (
          SELECT s_suppkey
          FROM vietnam_suppliers
      )
    GROUP BY l_partkey, l_suppkey
)
SELECT
    s_name,
    s_address
FROM vietnam_suppliers
WHERE s_suppkey IN (
    SELECT ps.ps_suppkey
    FROM partsupp ps
    JOIN shipped_quantities sq
        ON ps.ps_partkey = sq.l_partkey
        AND ps.ps_suppkey = sq.l_suppkey
    WHERE ps.ps_availqty > sq.quantity_threshold
)
ORDER BY s_name;
