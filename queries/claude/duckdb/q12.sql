-- Q12: Claude rewrite (DuckDB version)
with fl as materialized (
         select
                 l_orderkey,
                 l_shipmode
         from
                 lineitem
         where
                 l_receiptdate >= date '1994-01-01'
                 and l_receiptdate < date '1994-01-01' + interval '1 years'
                 and l_shipmode in ('AIR', 'RAIL')
                 and l_commitdate < l_receiptdate
                 and l_shipdate < l_commitdate
)
select
         l_shipmode,
         sum(case
                 when o_orderpriority in ('1-URGENT', '2-HIGH') then 1
                 else 0
         end) as high_line_count,
         sum(case
                 when o_orderpriority not in ('1-URGENT', '2-HIGH') then 1
                 else 0
         end) as low_line_count
from
         fl,
         orders
where
         o_orderkey = l_orderkey
group by
         l_shipmode
order by
         l_shipmode;
