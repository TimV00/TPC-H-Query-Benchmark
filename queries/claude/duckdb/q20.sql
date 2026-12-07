-- Q20: Claude rewrite (DuckDB version)
with lime_parts as (
        select p_partkey
        from part
        where p_name like 'lime%'
),
vn_suppliers as (
        select s_suppkey
        from supplier, nation
        where s_nationkey = n_nationkey
          and n_name = 'VIETNAM'
),
shipped_qty as (
        select
                l_partkey,
                l_suppkey,
                0.5 * sum(l_quantity) as half_qty
        from lineitem
        where l_partkey in (select p_partkey from lime_parts)
          and l_suppkey in (select s_suppkey from vn_suppliers)
          and l_shipdate >= date '1994-01-01'
          and l_shipdate < date '1994-01-01' + interval '1 years'
        group by l_partkey, l_suppkey
)
select
        s_name,
        s_address
from
        supplier,
        nation
where
        s_suppkey in (
                select ps_suppkey
                from partsupp, shipped_qty
                where ps_partkey = l_partkey
                  and ps_suppkey = l_suppkey
                  and ps_availqty > half_qty
        )
        and s_nationkey = n_nationkey
        and n_name = 'VIETNAM'
order by
        s_name;
