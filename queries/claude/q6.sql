-- Q6: Claude rewrite (same SQL for both engines)
select
        sum(l_extendedprice * l_discount) as revenue
from
        lineitem
where
        l_quantity < 24
        and l_discount between 0.06 and 0.08
        and l_shipdate >= '1997-01-01'
        and l_shipdate < '1998-01-01';
