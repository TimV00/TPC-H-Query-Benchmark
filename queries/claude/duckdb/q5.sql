-- Q5: Claude rewrite (DuckDB version)
WITH eu_nation AS (
    SELECT n_nationkey, n_name
    FROM nation, region
    WHERE n_regionkey = r_regionkey
      AND r_name = 'EUROPE'
),
eu_supp AS (
    SELECT s_suppkey, s_nationkey, n_name
    FROM supplier, eu_nation
    WHERE s_nationkey = n_nationkey
),
eu_orders AS (
    SELECT o_orderkey, c_nationkey
    FROM orders, customer
    WHERE c_custkey = o_custkey
      AND o_orderdate >= date '1997-01-01'
      AND o_orderdate < date '1997-01-01' + interval '1 years'
      AND c_nationkey IN (SELECT n_nationkey FROM eu_nation)
)
SELECT
    es.n_name,
    sum(l_extendedprice * (1 - l_discount)) AS revenue
FROM lineitem
JOIN eu_orders AS eo ON l_orderkey = eo.o_orderkey
JOIN eu_supp   AS es ON l_suppkey = es.s_suppkey
                    AND eo.c_nationkey = es.s_nationkey
GROUP BY es.n_name
ORDER BY revenue DESC;
