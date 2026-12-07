-- Q14: ChatGPT rewrite (same SQL for both engines)
SELECT
    100.00 * SUM(
        CASE
            WHEN p_type LIKE 'PROMO%'
            THEN l_extendedprice * (1 - l_discount)
            ELSE 0
        END
    ) / SUM(l_extendedprice * (1 - l_discount)) AS promo_revenue
FROM lineitem
JOIN part
    ON l_partkey = p_partkey
WHERE l_shipdate >= '1994-12-01'
    AND l_shipdate < '1995-01-01';
