-- Q7: ChatGPT rewrite (SQLite version)
SELECT
    n1.n_name AS supp_nation,
    n2.n_name AS cust_nation,
    strftime('%Y', l.l_shipdate) AS l_year,
    SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
FROM lineitem l
JOIN supplier s ON s.s_suppkey = l.l_suppkey
JOIN nation n1 ON n1.n_nationkey = s.s_nationkey
JOIN orders o ON o.o_orderkey = l.l_orderkey
JOIN customer c ON c.c_custkey = o.o_custkey
JOIN nation n2 ON n2.n_nationkey = c.c_nationkey
WHERE
    n1.n_name IN ('PERU', 'IRAQ')
    AND n2.n_name IN ('PERU', 'IRAQ')
    AND n1.n_name <> n2.n_name
    AND l.l_shipdate BETWEEN date('1995-01-01')
                         AND date('1996-12-31')
GROUP BY
    n1.n_name,
    n2.n_name,
    strftime('%Y', l.l_shipdate)
ORDER BY
    supp_nation,
    cust_nation,
    l_year;
