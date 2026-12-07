-- Q10: Claude rewrite (DuckDB version)
with cust_rev as (
        select
                o_custkey,
                sum(l_extendedprice * (1 - l_discount)) as rev
        from
                orders
                join lineitem on l_orderkey = o_orderkey
        where
                o_orderdate >= date '1993-12-01'
                and o_orderdate < date '1993-12-01' + interval '3 months'
                and l_returnflag = 'R'
        group by
                o_custkey
)
select
        c_custkey,
        c_name,
        sum(cr.rev) as revenue,
        c_acctbal,
        n_name,
        c_address,
        c_phone,
        c_comment
from
        cust_rev cr
        join customer on c_custkey = cr.o_custkey
        join nation on n_nationkey = c_nationkey
group by
        c_custkey,
        c_name,
        c_acctbal,
        c_phone,
        n_name,
        c_address,
        c_comment
order by
        revenue desc;
