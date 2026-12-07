-- Q5: Claude rewrite (SQLite version)
WITH eu_nation AS MATERIALIZED (
    SELECT n_nationkey, n_name
    FROM nation, region
    WHERE n_regionkey = r_regionkey
      AND r_name = 'EUROPE'
),
eu_supp AS MATERIALIZED (
    SELECT s_suppkey, s_nationkey, n_name
    FROM supplier, eu_nation
    WHERE s_nationkey = n_nationkey
),
eu_orders AS MATERIALIZED (
    SELECT o_orderkey, c_nationkey
    FROM orders, customer
    WHERE c_custkey = o_custkey
      AND o_orderdate >= date('1997-01-01')
      AND o_orderdate < date('1997-01-01', '+1 years')
      AND c_nationkey IN (SELECT n_nationkey FROM eu_nation)
)
SELECT
    es.n_name,
    sum(l_extendedprice * (1 - l_discount)) AS revenue
FROM lineitem
CROSS JOIN eu_orders AS eo
CROSS JOIN eu_supp AS es
WHERE l_orderkey = eo.o_orderkey
  AND l_suppkey = es.s_suppkey
  AND eo.c_nationkey = es.s_nationkey
GROUP BY es.n_name
ORDER BY revenue DESC;
