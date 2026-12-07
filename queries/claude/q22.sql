-- Q22: Claude rewrite (same SQL for both engines)
with cand as (
        select
                c_custkey,
                substr(c_phone, 1, 2) as cntrycode,
                c_acctbal
        from
                customer
        where
                substr(c_phone, 1, 2) in
                        ('41', '28', '39', '21', '24', '29', '44')
                and c_acctbal > 0.00
),
avgbal as (
        select
                avg(c_acctbal) as avg_bal
        from
                cand
)
select
        c.cntrycode,
        count(*) as numcust,
        sum(c.c_acctbal) as totacctbal
from
        cand c
        cross join avgbal a
        left join orders o
                on o.o_custkey = c.c_custkey
where
        c.c_acctbal > a.avg_bal
        and o.o_custkey is null
group by
        c.cntrycode
order by
        c.cntrycode;
