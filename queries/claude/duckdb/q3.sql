-- Q3: Claude rewrite (DuckDB version)
with filtered_orders as (
        select
                o_orderkey,
                o_orderdate,
                o_shippriority
        from
                orders
                join customer on c_custkey = o_custkey
        where
                c_mktsegment = 'MACHINERY'
                and o_orderdate < date '1995-03-21'
)
select
        l_orderkey,
        sum(l_extendedprice * (1 - l_discount)) as revenue,
        o_orderdate,
        o_shippriority
from
        lineitem
        join filtered_orders on l_orderkey = o_orderkey
where
        l_shipdate > date '1995-03-21'
group by
        l_orderkey,
        o_orderdate,
        o_shippriority
order by
        revenue desc,
        o_orderdate;
