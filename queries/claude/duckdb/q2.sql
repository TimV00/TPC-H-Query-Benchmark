-- Q2: Claude rewrite (same SQL for both engines)
with candidates as (
        select
                s.s_acctbal,
                s.s_name,
                n.n_name,
                p.p_partkey,
                p.p_mfgr,
                s.s_address,
                s.s_phone,
                s.s_comment,
                ps.ps_supplycost,
                min(ps.ps_supplycost) over (partition by p.p_partkey) as min_cost
        from
                part p
                join partsupp ps on ps.ps_partkey = p.p_partkey
                join supplier s on s.s_suppkey = ps.ps_suppkey
                join nation n on n.n_nationkey = s.s_nationkey
                join region r on r.r_regionkey = n.n_regionkey
        where
                p.p_size = 15
                and p.p_type like '%BRASS'
                and r.r_name = 'EUROPE'
)
select
        s_acctbal,
        s_name,
        n_name,
        p_partkey,
        p_mfgr,
        s_address,
        s_phone,
        s_comment
from
        candidates
where
        ps_supplycost = min_cost
order by
        s_acctbal desc,
        n_name,
        s_name,
        p_partkey;
