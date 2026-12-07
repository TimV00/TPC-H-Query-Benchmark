-- Q17: Claude rewrite (same SQL for both engines)
select
        sum(l_extendedprice) / 7.0 as avg_yearly
from (
        select
                l_extendedprice,
                l_quantity,
                avg(l_quantity) over (partition by l_partkey) as avg_qty
        from
                lineitem
                join part on p_partkey = l_partkey
        where
                p_brand = 'Brand#52'
                and p_container = 'JUMBO CAN'
) t
where
        l_quantity < 0.2 * avg_qty;
