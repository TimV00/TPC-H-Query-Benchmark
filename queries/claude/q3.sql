-- Q3: Claude rewrite (SQLite version)
with filtered_orders as materialized (
        select
                o_orderkey,
                o_orderdate,
                o_shippriority
        from
                orders
                cross join customer
        where
                c_custkey = o_custkey
                and c_mktsegment = 'MACHINERY'
                and o_orderdate < date ('1995-03-21')
)
select
        l_orderkey,
        sum(l_extendedprice * (1 - l_discount)) as revenue,
        o_orderdate,
        o_shippriority
from
        lineitem
        cross join filtered_orders
where
        l_orderkey = o_orderkey
        and l_shipdate > date ('1995-03-21')
group by
        l_orderkey,
        o_orderdate,
        o_shippriority
order by
        revenue desc,
        o_orderdate;
