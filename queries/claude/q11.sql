-- Q11: Claude rewrite (same SQL for both engines)
WITH china_part_value AS MATERIALIZED (
    SELECT
        ps_partkey,
        SUM(ps_supplycost * ps_availqty) AS value
    FROM nation
    JOIN supplier ON s_nationkey = n_nationkey
    JOIN partsupp ON ps_suppkey  = s_suppkey
    WHERE n_name = 'CHINA'
    GROUP BY ps_partkey
)
SELECT
    ps_partkey,
    value
FROM china_part_value
WHERE value > (
    SELECT SUM(value) * 0.0001000000
    FROM china_part_value
)
ORDER BY value DESC;
