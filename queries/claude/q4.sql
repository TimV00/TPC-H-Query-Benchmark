-- Q4: Claude rewrite (SQLite version)
select
        o_orderpriority,
        count(*) as order_count
from
        orders
where
        o_orderdate >= date ('1996-03-01')
        and o_orderdate < date ('1996-03-01', '+3 months')
        and o_orderkey in (
                select
                        l_orderkey
                from
                        lineitem
                where
                        l_commitdate < l_receiptdate
                        and l_orderkey in (
                                select
                                        o_orderkey
                                from
                                        orders
                                where
                                        o_orderdate >= date ('1996-03-01')
                                        and o_orderdate < date ('1996-03-01', '+3 months')
                        )
        )
group by
        o_orderpriority
order by
        o_orderpriority;
