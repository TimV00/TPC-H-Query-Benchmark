-- Q8: Claude rewrite (SQLite version)
select
        o_year,
        sum(case
                when nation = 'IRAQ' then volume
                else 0
        end) / sum(volume) as mkt_share
from
        (
                select
                        strftime('%Y', o_orderdate) as o_year,
                        l_extendedprice * (1 - l_discount) as volume,
                        n2.n_name as nation
                from
                        lineitem
                        cross join orders
                        cross join customer
                        cross join supplier
                        cross join nation n2
                where
                        l_partkey in (
                                select p_partkey
                                from part
                                where p_type = 'STANDARD ANODIZED BRASS'
                        )
                        and o_orderkey = l_orderkey
                        and o_orderdate between date ('1995-01-01') and date ('1996-12-31')
                        and c_custkey = o_custkey
                        and c_nationkey in (
                                select n1.n_nationkey
                                from nation n1, region
                                where n1.n_regionkey = r_regionkey
                                  and r_name = 'MIDDLE EAST'
                        )
                        and s_suppkey = l_suppkey
                        and n2.n_nationkey = s_nationkey
        ) as all_nations
group by
        o_year
order by
        o_year;
