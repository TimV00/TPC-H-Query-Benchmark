-- Q15: ChatGPT rewrite (same SQL for both engines)
WITH revenue0 AS (
    SELECT
        l_suppkey AS supplier_no,
        SUM(l_extendedprice * (1 - l_discount)) AS total_revenue
    FROM lineitem
    WHERE l_shipdate >= '1995-06-01'
      AND l_shipdate < '1995-09-01'
    GROUP BY l_suppkey
),
ranked_revenue AS (
    SELECT
        supplier_no,
        total_revenue,
        MAX(total_revenue) OVER () AS max_revenue
    FROM revenue0
)
SELECT
    s_suppkey,
    s_name,
    s_address,
    s_phone,
    total_revenue
FROM ranked_revenue
JOIN supplier
    ON s_suppkey = supplier_no
WHERE total_revenue = max_revenue
ORDER BY s_suppkey;
