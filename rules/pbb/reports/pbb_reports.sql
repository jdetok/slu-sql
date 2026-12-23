-- 3hsm_6liv
select 
    spriden_id, spriden_last_name || ', ' || spriden_first_name as name,
    b.rorstat_aidy_code, b.rorstat_tgrp_code as tgrp, b.rorstat_pgrp_code as pgrp
from rbrapbg a
join rorstat b on b.rorstat_pidm = a.rbrapbg_pidm
join spriden on spriden_pidm = a.rbrapbg_pidm and spriden_change_ind is null
join robinst on robinst_aidy_code = b.rorstat_aidy_code
where a.rbrapbg_run_name = 'ACTUAL'
-- and b.rorstat_aidy_code = :aidy
and b.rorstat_aidy_code = '" & aidy & "'
and a.rbrapbg_period <= robinst_aidy_end_year || '20'
and exists (
    select 1
    from rbrapbc
    where rbrapbc_pidm = a.rbrapbg_pidm
    and rbrapbc_period = a.rbrapbg_period
    and rbrapbc_pbcp_code = '3HSM'
    and rbrapbc_pbtp_code = 'CAMP'
    and rbrapbc_run_name = 'ACTUAL'
    and rbrapbc_amt > 0
)
and exists (
    select 1
    from rbrapbc
    where rbrapbc_pidm = a.rbrapbg_pidm
    and rbrapbc_period = a.rbrapbg_period
    and rbrapbc_pbcp_code = '6LIV'
    and rbrapbc_pbtp_code = 'CAMP'
	  and rbrapbc_run_name = 'ACTUAL'
    and rbrapbc_amt > 0
)
group by spriden_id, 
    spriden_last_name || ', ' || spriden_first_name, b.rorstat_aidy_code,
    b.rorstat_tgrp_code, b.rorstat_pgrp_code
;

-- zero/missing
with aidy as (
    select '" & aidy & "' as ay from dual
    -- select :aidy as ay from dual
), cmp as (
    select '" & component & "' as cmp from dual
    -- select :component as cmp from dual
), stu_rec as (
    select 
        sgbstdn_pidm as pidm,
        sgbstdn_levl_code as levl,
        sgbstdn_coll_code_1 as coll,
        sgbstdn_program_1 as prog
    from sgbstdn a
    where a.sgbstdn_term_code_eff = (
        select max(sgbstdn_term_code_eff)
        from sgbstdn where sgbstdn_pidm = a.sgbstdn_pidm
    )
), stu_app as (
    select
        a.saradap_pidm as pidm,
        a.saradap_levl_code as levl,
        a.saradap_coll_code_1 as coll,
        a.saradap_program_1 as prog
    from saradap a
    join sarappd b on b.sarappd_pidm = a.saradap_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_inst_acc_ind = 'Y'
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_stdn_acc_ind = 'Y'
    join robinst r on r.robinst_aidy_code = (select ay from aidy)
    where a.saradap_term_code_entry = (
        select max(saradap_term_code_entry)
        from saradap 
        where saradap_pidm = a.saradap_pidm
        and saradap_term_code_entry <= r.robinst_aidy_end_year || '20'
    )
    and b.sarappd_seq_no = (
        select max(sarappd_seq_no)
        from sarappd
        where sarappd_pidm = b.sarappd_pidm
        and sarappd_appl_no = b.sarappd_appl_no
        and sarappd_term_code_entry = b.sarappd_term_code_entry
    )
)
select 
    spriden_id, 
    spriden_last_name || ', ' || spriden_first_name as name, 
    (select cmp from cmp) as component,
    (select ay from aidy) as aidy,
    rbrapbg_period as period,
    r.rorstat_tgrp_code as tgrp,
    r.rorstat_pgrp_code as pgrp,
    rbrapbg_pbgp_code as pbgp,
    nvl(nvl(a.levl, b.levl), '-') as levl,
    nvl(nvl(a.coll, b.coll), '-') as coll,
    nvl(nvl(a.prog, b.prog), '-') as prog,
    (
        select sum(rbrapbc_amt)
        from rbrapbc
        where rbrapbc_pidm = rbrapbg_pidm
        and rbrapbc_period = rbrapbg_period
    ) as total_budget
from rbrapbg
join spriden on spriden_pidm = rbrapbg_pidm and spriden_change_ind is null
join rorstat r on r.rorstat_pidm = rbrapbg_pidm and r.rorstat_aidy_code = (select ay from aidy)
left join stu_rec a on a.pidm = rbrapbg_pidm
left join stu_app b on b.pidm = rbrapbg_pidm
where rbrapbg_run_name = 'ACTUAL'
and not exists (
    select 1
    from rbrapbc
    where rbrapbc_pidm = rbrapbg_pidm
    and rbrapbc_period = rbrapbg_period
    and rbrapbc_pbcp_code = (select cmp from cmp)
    and rbrapbc_amt > 0
)
;

-- components
select rtvpbcp_code as component from rtvpbcp where rtvpbcp_code in ('1TUI', '2FEE', '3HSM', '6LIV', '7BS', '8TRS', '9MIS');