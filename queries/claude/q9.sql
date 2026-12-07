-- Q9: Claude rewrite (SQLite version)
with antique_parts as (
        select p_partkey
        from part
        where p_name like '%antique%'
),
supp_nation as (
        select s_suppkey, n_name
        from supplier
        join nation on s_nationkey = n_nationkey
)
select
        nation,
        o_year,
        sum(amount) as sum_profit
from
        (
                select
                        sn.n_name as nation,
                        strftime('%Y', o.o_orderdate) as o_year,
                        l.l_extendedprice * (1 - l.l_discount) - ps.ps_supplycost * l.l_quantity as amount
                from
                        lineitem l
                        join partsupp ps
                                on ps.ps_partkey = l.l_partkey
                               and ps.ps_suppkey = l.l_suppkey
                        join supp_nation sn
                                on sn.s_suppkey = l.l_suppkey
                        join orders o
                                on o.o_orderkey = l.l_orderkey
                where
                        l.l_partkey in (select p_partkey from antique_parts)
                        and ps.ps_partkey in (select p_partkey from antique_parts)
        ) as profit
group by
        nation,
        o_year
order by
        nation,
        o_year desc;
