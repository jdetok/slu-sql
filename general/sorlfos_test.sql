select 
    a.saradap_pidm,
    a.saradap_term_code_entry,
    a.saradap_levl_code,
    a.saradap_majr_code_1,
    a.saradap_degc_code_1,
    sorlfos.*
from saradap a
join sarappd b on a.saradap_pidm = b.sarappd_pidm
    and b.sarappd_appl_no = a.saradap_appl_no
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_signf_ind = 'Y'
    and c.stvapdc_inst_acc_ind = 'Y'
left join sorlfos on sorlfos_pidm = a.saradap_pidm 
    and sorlfos_term_code = a.saradap_term_code_entry
    and sorlfos_majr_code = a.saradap_majr_code_1
where a.saradap_term_code_entry = (
    select max(z.saradap_term_code_entry) from saradap z
    where z.saradap_pidm = a.saradap_pidm
    and substr(z.saradap_term_code_entry, 0 , 4) = '2028'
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
and not exists (select 1 from sgbstdn where sgbstdn_pidm = a.saradap_pidm)
;