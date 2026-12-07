-- Q13: Claude rewrite (same SQL for both engines)
select
        c_orders.c_count,
        count(*) as custdist
from
        (
                select
                        c.c_custkey,
                        cast(coalesce(sum(o.cnt), 0) as bigint) as c_count
                from
                        customer c
                        left outer join (
                                select
                                        o_custkey,
                                        count(o_orderkey) as cnt
                                from
                                        orders
                                where
                                        o_comment not like '%pending%requests%'
                                group by
                                        o_custkey
                        ) o on c.c_custkey = o.o_custkey
                group by
                        c.c_custkey
        ) as c_orders
group by
        c_orders.c_count
order by
        custdist desc,
        c_orders.c_count desc;
