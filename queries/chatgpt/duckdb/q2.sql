-- Q2: ChatGPT rewrite (same SQL for both engines)
WITH eligible_suppliers AS (
    SELECT
        s_suppkey,
        s_acctbal,
        s_name,
        n_name,
        s_address,
        s_phone,
        s_comment
    FROM supplier
    JOIN nation ON s_nationkey = n_nationkey
    JOIN region ON n_regionkey = r_regionkey
    WHERE r_name = 'EUROPE'
),
ranked_suppliers AS (
    SELECT
        s_acctbal,
        s_name,
        n_name,
        p_partkey,
        p_mfgr,
        s_address,
        s_phone,
        s_comment,
        ps_supplycost,
        MIN(ps_supplycost) OVER (
            PARTITION BY p_partkey
        ) AS min_supplycost
    FROM part
    JOIN partsupp ON p_partkey = ps_partkey
    JOIN eligible_suppliers ON ps_suppkey = s_suppkey
    WHERE p_size = 15
        AND p_type LIKE '%BRASS'
)
SELECT
    s_acctbal,
    s_name,
    n_name,
    p_partkey,
    p_mfgr,
    s_address,
    s_phone,
    s_comment
FROM ranked_suppliers
WHERE ps_supplycost = min_supplycost
ORDER BY
    s_acctbal DESC,
    n_name,
    s_name,
    p_partkey;
