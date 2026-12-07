-- Q16: Claude rewrite (same SQL for both engines)
SELECT
    p_brand,
    p_type,
    p_size,
    COUNT(DISTINCT ps_suppkey) AS supplier_cnt
FROM (
    SELECT p_partkey, p_brand, p_type, p_size
    FROM part
    WHERE p_size IN (39, 26, 18, 45, 19, 1, 3, 9)
      AND p_brand <> 'Brand#15'
      AND p_type NOT LIKE 'MEDIUM BURNISHED%'
) AS p
JOIN partsupp AS ps
  ON ps.ps_partkey = p.p_partkey
WHERE ps.ps_suppkey NOT IN (
    SELECT s_suppkey
    FROM supplier
    WHERE s_comment LIKE '%Customer%Complaints%'
)
GROUP BY p_brand, p_type, p_size
ORDER BY supplier_cnt DESC, p_brand, p_type, p_size;
