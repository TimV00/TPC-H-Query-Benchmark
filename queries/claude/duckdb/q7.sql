-- Q7: Claude rewrite (DuckDB version)
with
n as (
        select n_nationkey, n_name
        from nation
        where n_name in ('PERU', 'IRAQ')
),
s as (
        select s_suppkey, n_name as supp_nation
        from supplier
        join n on s_nationkey = n_nationkey
),
o as (
        select o_orderkey, n_name as cust_nation
        from orders
        join customer on c_custkey = o_custkey
        join n on c_nationkey = n_nationkey
)
select
        supp_nation,
        cust_nation,
        l_year,
        sum(volume) as revenue
from
        (
                select
                        s.supp_nation,
                        o.cust_nation,
                        strftime(l_shipdate, '%Y') as l_year,
                        l_extendedprice * (1 - l_discount) as volume
                from
                        lineitem
                        join s on s.s_suppkey = l_suppkey
                        join o on o.o_orderkey = l_orderkey
                where
                        l_shipdate between date '1995-01-01' and date '1996-12-31'
                        and (
                                (s.supp_nation = 'PERU' and o.cust_nation = 'IRAQ')
                                or (s.supp_nation = 'IRAQ' and o.cust_nation = 'PERU')
                        )
        ) as shipping
group by
        supp_nation,
        cust_nation,
        l_year
order by
        supp_nation,
        cust_nation,
        l_year;
