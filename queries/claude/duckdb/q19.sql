-- Q19: Claude rewrite (same SQL for both engines)
select
        sum(l_extendedprice * (1 - l_discount)) as revenue
from
        lineitem
        join part on p_partkey = l_partkey
where
        -- conditions shared by all three branches, taken out of the OR
        l_shipmode in ('AIR', 'AIR REG')
        and l_shipinstruct = 'DELIVER IN PERSON'
        -- looser single-table filters (implied by the OR below)
        and l_quantity >= 3 and l_quantity <= 22 + 10
        and p_brand in ('Brand#43', 'Brand#25', 'Brand#24')
        and p_size between 1 and 15
        and p_container in ('SM CASE', 'SM BOX', 'SM PACK', 'SM PKG',
                            'MED BAG', 'MED BOX', 'MED PKG', 'MED PACK',
                            'LG CASE', 'LG BOX', 'LG PACK', 'LG PKG')
        -- the original branch conditions, kept for exact results
        and (
                (
                        p_brand = 'Brand#43'
                        and p_container in ('SM CASE', 'SM BOX', 'SM PACK', 'SM PKG')
                        and l_quantity >= 3 and l_quantity <= 3 + 10
                        and p_size between 1 and 5
                )
                or
                (
                        p_brand = 'Brand#25'
                        and p_container in ('MED BAG', 'MED BOX', 'MED PKG', 'MED PACK')
                        and l_quantity >= 10 and l_quantity <= 10 + 10
                        and p_size between 1 and 10
                )
                or
                (
                        p_brand = 'Brand#24'
                        and p_container in ('LG CASE', 'LG BOX', 'LG PACK', 'LG PKG')
                        and l_quantity >= 22 and l_quantity <= 22 + 10
                        and p_size between 1 and 15
                )
        );
