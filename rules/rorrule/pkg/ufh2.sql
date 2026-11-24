SELECT DISTINCT(RCRAPP1_PIDM)
  FROM RCRAPP1,  RCRAPP3, ROBNYUD, SARADAP, STVAPDC, RNVAND0, RBRAPBG
  WHERE RCRAPP1_AIDY_CODE = :AIDY                            
        -- AND RCRAPP1_PIDM = :PIDM                           
        AND RCRAPP1_CURR_REC_IND = 'Y'
        AND RCRAPP1_INFC_CODE = 'EDE'
        AND RBRAPBG_PBGP_CODE = 'UG'
        AND  RBRAPBG_RUN_NAME = 'ACTUAL'
        AND RCRAPP1_PIDM = RBRAPBG_PIDM
        AND RCRAPP1_AIDY_CODE = RBRAPBG_AIDY_CODE
--
        AND RCRAPP3_PIDM = RCRAPP1_PIDM
        AND RCRAPP3_AIDY_CODE = RCRAPP1_AIDY_CODE
        AND RCRAPP3_INFC_CODE = RCRAPP1_INFC_CODE
        AND RCRAPP3_SEQ_NO = RCRAPP1_SEQ_NO
        AND RCRAPP3_OFFL_UNOFFL_IND = '1'
        AND NVL(RCRAPP3_YR_IN_COLL_2,'X') NOT IN ('4')
        AND NVL(RCRAPP3_GRAD_OR_PROF,'X') <> '1'
--
        AND RNVAND0_PIDM = RCRAPP1_PIDM
        AND RNVAND0_AIDY_CODE = RCRAPP1_AIDY_CODE
        AND RNVAND0_GROSS_NEED < 1
--
        AND ROBNYUD_PIDM =  rcrapp1_pidm                              
        AND SUBSTR(ROBNYUD_VALUE_27,0,4) = '20' || SUBSTR(RCRAPP1_AIDY_CODE, 3, 2) 
        AND SARADAP_PIDM =  rcrapp1_pidm                       
        AND SARADAP_STYP_CODE IN ('1','F')
        AND (SUBSTR(SARADAP_TERM_CODE_ENTRY,0,4) = '20' || SUBSTR(RCRAPP1_AIDY_CODE, 3, 2)
          OR SUBSTR(SARADAP_TERM_CODE_ENTRY,3,4) = SUBSTR(RCRAPP1_AIDY_CODE, 3,2) || '00')

;

-- rework
select x.rcrapp1_pidm
from (
    select rcrapp1_pidm, rcrapp1_aidy_code
    from rcrapp1
    join rcrapp3 on rcrapp3_pidm = rcrapp1_pidm
        and rcrapp3_aidy_code = rcrapp1_aidy_code
        and rcrapp3_seq_no = rcrapp1_seq_no
        and rcrapp3_infc_code = rcrapp1_infc_code
        and rcrapp3_offl_unoffl_ind = '1'
        AND nvl(rcrapp3_yr_in_coll_2, 'x') <> '4'
        and nvl(rcrapp3_grad_or_prof, 'x') <> '1'
    join robinst on robinst_status_ind = 'A' and robinst_aidy_code = rcrapp1_aidy_code
    join robnyud on robnyud_pidm = rcrapp1_pidm
        and substr(robnyud_value_27, 0, 4) = robinst_aidy_end_year
    where rcrapp1_aidy_code = :AIDY
    and rcrapp1_pidm = :PIDM
    and rcrapp1_curr_rec_ind = 'Y'
    and rcrapp1_infc_code = 'EDE'
    and exists (
        select 1 from rbrapbg
        where rbrapbg_pidm = rcrapp1_pidm
        and rbrapbg_aidy_code = rcrapp1_aidy_code
        and rbrapbg_run_name = 'ACTUAL'
        and rbrapbg_pbgp_code = 'UG'
    )
    and exists (
        select 1 from saradap a
        join sarappd b on a.saradap_pidm = b.sarappd_pidm
            and b.sarappd_appl_no = a.saradap_appl_no
            and b.sarappd_term_code_entry = a.saradap_term_code_entry
        join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
            and c.stvapdc_signf_ind = 'Y'
            and c.stvapdc_inst_acc_ind = 'Y'
        join robinst on robinst_status_ind = 'A' and robinst_aidy_code = rcrapp1_aidy_code
        where a.saradap_pidm = rcrapp1_pidm
        and a.saradap_levl_code = 'UG'
        and a.saradap_styp_code in ('F', '1')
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
    -- necessary for speed - forces optimizer to execute function call last
    and rownum > 0 
) x
where rnkneed.f_calc_gross_need(rcrapp1_pidm, rcrapp1_aidy_code) < 1

;

-- rework 2 - no ANSI joins (RORGRPS fails on rules with 6+ INNER JOINs)
select x.rcrapp1_pidm
from (
    select rcrapp1_pidm, rcrapp1_aidy_code
    from rcrapp1, rcrapp3, robinst, robnyud
    where rcrapp1_aidy_code = :AIDY
    and rcrapp1_pidm = :PIDM
    and rcrapp1_curr_rec_ind = 'Y'
    and rcrapp1_infc_code = 'EDE'
    and rcrapp3_pidm = rcrapp1_pidm
    and rcrapp3_aidy_code = rcrapp1_aidy_code
    and rcrapp3_seq_no = rcrapp1_seq_no
    and rcrapp3_infc_code = rcrapp1_infc_code
    and rcrapp3_offl_unoffl_ind = '1'
    and nvl(rcrapp3_yr_in_coll_2, 'x') <> '4'
    and nvl(rcrapp3_grad_or_prof, 'x') <> '1'
    and robinst_status_ind = 'A'
    and robinst_aidy_code = rcrapp1_aidy_code
    and robnyud_pidm = rcrapp1_pidm
    and substr(robnyud_value_27, 0, 4) = robinst_aidy_end_year
    and exists (
        select 1 from rbrapbg
        where rbrapbg_pidm = rcrapp1_pidm
        and rbrapbg_aidy_code = rcrapp1_aidy_code
        and rbrapbg_run_name = 'ACTUAL'
        and rbrapbg_pbgp_code = 'UG'
    )
    and exists (
        select 1 from saradap a, sarappd b, stvapdc c
        where a.saradap_pidm = rcrapp1_pidm
        and b.sarappd_pidm = a.saradap_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
        and c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
        and a.saradap_levl_code = 'UG'
        and a.saradap_styp_code in ('F', '1')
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
    -- necessary for speed - forces optimizer to execute function call last
    and rownum > 0 
) x
where rnkneed.f_calc_gross_need(rcrapp1_pidm, rcrapp1_aidy_code) < 1
where (
    select rnvand0_gross_need
    from rnvand0
    where rnvand0_pidm = rcrapp1_pidm
) < 1
;


-- rework 3 - flat, first WHERE in main query, no inline view, no joins
select rcrapp1_pidm
from rcrapp1, rcrapp3, robinst, robnyud
where rcrapp1_aidy_code = :AIDY
-- and rcrapp1_pidm = :PIDM
and rcrapp1_curr_rec_ind = 'Y'
and rcrapp1_infc_code = 'EDE'
and rcrapp3_pidm = rcrapp1_pidm
and rcrapp3_aidy_code = rcrapp1_aidy_code
and rcrapp3_seq_no = rcrapp1_seq_no
and rcrapp3_infc_code = rcrapp1_infc_code
and rcrapp3_offl_unoffl_ind = '1'
and nvl(rcrapp3_yr_in_coll_2, 'x') <> '4'
and nvl(rcrapp3_grad_or_prof, 'x') <> '1'
and robinst_status_ind = 'A'
and robinst_aidy_code = rcrapp1_aidy_code
and robnyud_pidm = rcrapp1_pidm
and substr(robnyud_value_27, 0, 4) = robinst_aidy_end_year
and exists (
    select 1 from rbrapbg
    where rbrapbg_pidm = rcrapp1_pidm
    and rbrapbg_aidy_code = rcrapp1_aidy_code
    and rbrapbg_run_name = 'ACTUAL'
    and rbrapbg_pbgp_code = 'UG'
)
and exists (
    select 1 from saradap a, sarappd b, stvapdc c
    where a.saradap_pidm = rcrapp1_pidm
    and b.sarappd_pidm = a.saradap_pidm
    and b.sarappd_appl_no = a.saradap_appl_no
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
    and c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_signf_ind = 'Y'
    and c.stvapdc_inst_acc_ind = 'Y'
    and a.saradap_levl_code = 'UG'
    and a.saradap_styp_code in ('F', '1')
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
-- and rnkneed.f_calc_gross_need(rcrapp1_pidm, rcrapp1_aidy_code) < 1
and (
    select rnvand0_gross_need
    from rnvand0
    where rnvand0_pidm = rcrapp1_pidm
    and rnvand0_aidy_code = rcrapp1_aidy_code
) < 1
;
