-- Q11: ChatGPT rewrite (same SQL for both engines)
WITH part_values AS (
    SELECT
        ps_partkey,
        SUM(ps_supplycost * ps_availqty) AS value
    FROM partsupp
    JOIN supplier ON ps_suppkey = s_suppkey
    JOIN nation ON s_nationkey = n_nationkey
    WHERE n_name = 'CHINA'
    GROUP BY ps_partkey
),
part_totals AS (
    SELECT
        ps_partkey,
        value,
        SUM(value) OVER () * 0.0001000000 AS threshold
    FROM part_values
)
SELECT
    ps_partkey,
    value
FROM part_totals
WHERE value > threshold
ORDER BY value DESC;
