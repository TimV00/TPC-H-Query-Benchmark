-- Q16: ChatGPT rewrite (same SQL for both engines)
WITH filtered_parts AS (
    SELECT
        p_partkey,
        p_brand,
        p_type,
        p_size
    FROM part
    WHERE p_size IN (39, 26, 18, 45, 19, 1, 3, 9)
        AND p_brand <> 'Brand#15'
        AND p_type NOT LIKE 'MEDIUM BURNISHED%'
),
excluded_suppliers AS (
    SELECT s_suppkey
    FROM supplier
    WHERE s_comment LIKE '%Customer%Complaints%'
)
SELECT
    p.p_brand,
    p.p_type,
    p.p_size,
    COUNT(DISTINCT ps.ps_suppkey) AS supplier_cnt
FROM filtered_parts p
JOIN partsupp ps
    ON p.p_partkey = ps.ps_partkey
WHERE ps.ps_suppkey NOT IN (
    SELECT s_suppkey
    FROM excluded_suppliers
)
GROUP BY
    p.p_brand,
    p.p_type,
    p.p_size
ORDER BY
    supplier_cnt DESC,
    p.p_brand,
    p.p_type,
    p.p_size;
