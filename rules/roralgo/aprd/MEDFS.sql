-- before 674 0.6
-- 676 0.5
select 'MEDFS', a.rorstat_pidm
from rorstat a
inner join robinst b on b.robinst_aidy_code = :aidy
where a.rorstat_aidy_code = :aidy
-- and a.rorstat_pidm = :pidm
and (
    exists (
        select 1
        from sgbstdn z
        where z.sgbstdn_pidm = a.rorstat_pidm
        and z.sgbstdn_levl_code = 'PM'
        and z.sgbstdn_stst_code in ('AS', 'IL')
        and z.sgbstdn_term_code_eff = (
            select max(y.sgbstdn_term_code_eff)
            from sgbstdn y
            where y.sgbstdn_pidm = z.sgbstdn_pidm
            and y.sgbstdn_term_code_eff <= b.robinst_aidy_end_year || '20'
        )
    ) or exists ( 
        select 1
        from saradap z
        inner join sarappd y on y.sarappd_pidm = z.saradap_pidm
            and y.sarappd_term_code_entry = z.saradap_term_code_entry
            and y.sarappd_appl_no = z.saradap_appl_no
        inner join stvapdc x on x.stvapdc_code = y.sarappd_apdc_code
            and x.stvapdc_inst_acc_ind = 'Y'
            and x.stvapdc_signf_ind = 'Y'
        where z.saradap_pidm = a.rorstat_aidy_code
        and z.saradap_levl_code = 'PM'
        and z.saradap_term_code_entry = (
            select max(w.saradap_term_code_entry)
            from saradap w
            where w.saradap_pidm = z.saradap_pidm
            and w.saradap_term_code_entry <= b.robinst_aidy_end_year || '20'
        )
        and y.sarappd_seq_no = (
            select max(v.sarappd_seq_no)
            from sarappd v
            where v.sarappd_pidm = y.sarappd_pidm
            and v.sarappd_term_code_entry = y.sarappd_term_code_entry
            and v.sarappd_appl_no = y.sarappd_appl_no
        )
    )
)
;
select 'MEDFS', rorstat_pidm
from rorstat
join robinst on robinst_aidy_code = rorstat_aidy_code
where rorstat_pidm in ((
        select a.saradap_pidm as pidm from saradap a
        join sarappd b on a.saradap_pidm = b.sarappd_pidm
            and b.sarappd_appl_no = a.saradap_appl_no
            and b.sarappd_term_code_entry = a.saradap_term_code_entry
        join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
            and c.stvapdc_signf_ind = 'Y'
            and c.stvapdc_inst_acc_ind = 'Y'
        where a.saradap_levl_code = 'PM'
        and a.saradap_term_code_entry = (
            select max(z.saradap_term_code_entry) from saradap z
            where z.saradap_pidm = a.saradap_pidm
            and substr(z.saradap_term_code_entry, 0 , 4) = robinst_aidy_end_year
        )
        and a.saradap_appl_no = (
            select max(z.saradap_appl_no) from saradap z
            where z.saradap_pidm = a.saradap_pidm
            and z.saradap_term_code_entry = a.saradap_term_code_entry
        )
        and b.sarappd_seq_no = (
            select max(z.sarappd_seq_no) from sarappd z
            where z.sarappd_pidm = b.sarappd_pidm
            and z.sarappd_term_code_entry = b.sarappd_term_code_entry
            and z.sarappd_appl_no = b.sarappd_appl_no
        )
    ) union ( 
        select a.sgbstdn_pidm as pidm from sgbstdn a
        where a.sgbstdn_stst_code in ('AS', 'P1', 'IL')
        and a.sgbstdn_levl_code = 'PM'
        and a.sgbstdn_term_code_eff = (
            select max(z.sgbstdn_term_code_eff) from sgbstdn z
            where z.sgbstdn_pidm = a.sgbstdn_pidm
            and substr(z.sgbstdn_term_code_eff, 0, 4) <= robinst_aidy_end_year
        )
    )
)
and rorstat_aidy_code = :AIDY
and rorstat_pidm = :PIDM
;