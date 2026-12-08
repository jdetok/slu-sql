    select spriden_id, spriden_last_name || ', ' || spriden_first_name as name, saradap_admt_code
    from saradap a
    join spriden on spriden_pidm = a.saradap_pidm and spriden_change_ind is null
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    left join sorlfos on sorlfos_pidm = a.saradap_pidm 
        and sorlfos_term_code = a.saradap_term_code_entry
        and sorlfos_majr_code = a.saradap_majr_code_1
    where a.saradap_styp_code in ('1', 'T', 'F')
    and a.saradap_camp_code = 'FR'
    and b.sarappd_apdc_code = 'AT'
    and a.saradap_admt_code not in ('DA', 'AD')
    and a.saradap_term_code_entry = '202810'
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

;
select * from saradap;