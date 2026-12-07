-- Q15: Claude rewrite (DuckDB version)
select
        s_suppkey,
        s_name,
        s_address,
        s_phone,
        top.total_revenue
from
        (select
                supplier_no,
                total_revenue
         from
                (select
                        supplier_no,
                        total_revenue,
                        max(total_revenue) over () as max_revenue
                 from
                        (select
                                l_suppkey as supplier_no,
                                sum(l_extendedprice * (1 - l_discount)) as total_revenue
                         from
                                lineitem
                         where
                                l_shipdate >= date '1995-06-01'
                                and l_shipdate < date '1995-06-01' + interval '3 months'
                         group by
                                l_suppkey) revenue0
                ) ranked
         where
                total_revenue = max_revenue
        ) top
        join supplier on s_suppkey = top.supplier_no
order by
        s_suppkey;
