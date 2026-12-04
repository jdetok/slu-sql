select
    spriden_id as bid,
    spriden_last_name || ', ' || spriden_first_name as name,
    nvl((
        select sum(rpratrm_paid_amt) from rpratrm
        where rpratrm_pidm = a.sgbstdn_pidm
        and rpratrm_term_code >= a.sgbstdn_term_code_admit
        and (
            rpratrm_fund_code like 'DL%L'
            or rpratrm_fund_code = 'ALTERN'
        )
    ), 0) as debt
from sgbstdn a
join spriden on spriden_change_ind is null and spriden_pidm = a.sgbstdn_pidm
where a.sgbstdn_levl_code = 'PM'
and a.sgbstdn_degc_code_1 = 'MD'
and a.sgbstdn_stst_code = 'CG'
and a.sgbstdn_term_code_eff = (
    select max(z.sgbstdn_term_code_eff) from sgbstdn z
    where z.sgbstdn_pidm = a.sgbstdn_pidm
)
and exists (
    select 1 from shrdgmr
    where shrdgmr_pidm = a.sgbstdn_pidm
    and shrdgmr_levl_code = a.sgbstdn_levl_code
    and shrdgmr_degc_code = a.sgbstdn_degc_code_1
    and shrdgmr_degs_code = 'AW'
    and shrdgmr_acyr_code = '2026'
)
;

select * from shrdgmr where shrdgmr_degc_code = 'MD' order by shrdgmr_term_code_grad desc;
select * from rfrbase;

select * from rpratrm where rpratrm_pidm = 637861;