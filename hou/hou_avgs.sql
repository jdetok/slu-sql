with hou_sums as (
    select 
        tbraccd_term_code as term, 
        spriden_id as bid, 
        tbbdetc_desc detc_desc,
        case when exists (
            select 1 from sfrstcr
            where sfrstcr_pidm = tbraccd_pidm
            and sfrstcr_term_code = tbraccd_term_code
            and not regexp_like(sfrstcr_rsts_code, '^D.|^W.')
            and sfrstcr_bill_hr > 0
        ) then 'Y' else 'N' end as regd,
        sum(tbraccd_amount) as amt
    from tbraccd
    join rorstat on rorstat_pidm = tbraccd_pidm 
        and rorstat_aidy_code = substr(tbraccd_term_code, 3, 2) - 1 || substr(tbraccd_term_code, 3, 2)
        and rorstat_tgrp_code not in ('WITHDR', 'NAT')
    join spriden on spriden_pidm = tbraccd_pidm and spriden_change_ind is null
    join tbbdetc on tbbdetc_detail_code = tbraccd_detail_code
        and tbbdetc_type_ind = 'C'
        and tbbdetc_dcat_code = 'HOU'
    where tbraccd_term_code = '202710'
    and tbraccd_detail_code not in ('RLAF', 'RLCB')
    group by spriden_id, tbraccd_pidm, tbraccd_term_code, tbbdetc_desc, rorstat_pgrp_code
    having sum(tbraccd_amount) > 0
)
select * from hou_sums
-- select round(avg(amt), 2) as avg_hou from hou_sums
-- select detc_desc, count(bid) as count, round(avg(amt), 2) as avg_hou from hou_sums group by detc_desc

;
select tbraccd_detail_code from tbraccd
join tbbdetc on tbbdetc_detail_code = tbraccd_detail_code
        and tbbdetc_type_ind = 'C'
        and tbbdetc_dcat_code = 'HOU'
where tbraccd_detail_code not in ('RLAF', 'HCBF', 'HCBS', 'HFVL', 'RLCB')
group by tbraccd_detail_code;

select tbbdetc_dcat_code from tbbdetc group by tbbdetc_dcat_code;

select 
    tbraccd_term_code as term, 
    spriden_id as bid, 
    tbbdetc_desc detc_desc,
    case when exists (
        select 1 from sfrstcr
        where sfrstcr_pidm = tbraccd_pidm
        and sfrstcr_term_code = tbraccd_term_code
        and not regexp_like(sfrstcr_rsts_code, '^D.|^W.')
        and sfrstcr_bill_hr > 0
    ) then 'Y' else 'N' end as regd,
    sum(tbraccd_amount) as amt
from tbraccd
join rorstat on rorstat_pidm = tbraccd_pidm 
    and rorstat_aidy_code = substr(tbraccd_term_code, 3, 2) - 1 || substr(tbraccd_term_code, 3, 2)
    and rorstat_tgrp_code not in ('WITHDR', 'NAT')
join spriden on spriden_pidm = tbraccd_pidm and spriden_change_ind is null
join tbbdetc on tbbdetc_detail_code = tbraccd_detail_code
    and tbbdetc_type_ind = 'C'
    and tbbdetc_dcat_code = 'MEA'
where tbraccd_term_code = '202710'
and tbraccd_detail_code not in ('RLAF', 'HCBF', 'HCBS', 'HFVL')
group by spriden_id, tbraccd_pidm, tbraccd_term_code, tbbdetc_desc, rorstat_pgrp_code
having sum(tbraccd_amount) > 0
;