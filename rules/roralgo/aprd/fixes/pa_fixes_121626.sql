SELECT 'PA3', RORSTAT_PIDM FROM RORSTAT
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
where exists (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_pidm = rorstat_pidm
    and a.saradap_levl_code = 'GR'
    and a.saradap_majr_code_1 = 'PA'
    and a.saradap_program_1 <> 'PA21'
    and a.saradap_term_code_entry = (robinst_aidy_end_year - 2) || '10'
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
)
AND RORSTAT_AIDY_CODE = :AIDY
-- AND RORSTAT_PIDM = :PIDM
;
SELECT 'PA2', RORSTAT_PIDM FROM RORSTAT
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
where exists (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_pidm = rorstat_pidm
    and a.saradap_levl_code = 'GR'
    and a.saradap_majr_code_1 = 'PA'
    -- and a.saradap_program_1 <> 'PA21'
    and a.saradap_term_code_entry = (robinst_aidy_end_year - 1) || '10'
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
)
AND RORSTAT_AIDY_CODE = :AIDY
-- AND RORSTAT_PIDM = :PIDM
;

SELECT 'PA', RORSTAT_PIDM FROM RORSTAT
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
where exists (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_pidm = rorstat_pidm
    and a.saradap_levl_code = 'GR'
    and a.saradap_majr_code_1 = 'PA'
    and a.saradap_program_1 <> 'PA21'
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
)
AND RORSTAT_AIDY_CODE = :AIDY
-- AND RORSTAT_PIDM = :PIDM
;