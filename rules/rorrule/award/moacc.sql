SELECT RORSTAT_PIDM
  FROM RCRAPP1, RCRAPP2, RCRAPP3, RORSTAT
WHERE RCRAPP1_CURR_REC_IND = 'Y'
   AND RCRAPP1_INFC_CODE = 'EDE'
   AND RCRAPP1_RCPT_DATE <= '01-APR-2023'
   AND RCRAPP1_AIDY_CODE = :AIDY             
   AND ((RCRAPP2_MODEL_CDE = 'D' 
   AND (RCRAPP1_PAR_STAT_CODE_RES = 'MO') AND RCRAPP1_STAT_CODE_RES = 'MO')
    OR (RCRAPP2_MODEL_CDE = 'I' 
   AND RCRAPP1_STAT_CODE_RES = 'MO')) 
   AND NVL(RCRAPP1_YR_IN_COLL,1) NOT IN ('7','0')
   AND RCRAPP1_CITZ_IND IN ('1','2')    
   AND RCRAPP3_DEGREE_TYPE NOT IN ('2','7')
   AND RORSTAT_TGRP_CODE NOT IN ('NODEGR','VISIT')
   AND (RORSTAT_BGRP_CODE LIKE 'UND%' OR 
            RORSTAT_BGRP_CODE LIKE 'SPS%' OR 
            RORSTAT_BGRP_CODE LIKE 'NRN%' OR
            RORSTAT_BGRP_CODE LIKE 'USA%' OR
            RORSTAT_BGRP_CODE LIKE 'UMA%') 
   AND RORSTAT_PGRP_CODE <> 'UG-PL'
   AND (NOT EXISTS
          (SELECT 'X'
  FROM SORLFOS A 
WHERE A.SORLFOS_PIDM = RORSTAT_PIDM
   AND (A.SORLFOS_MAJR_CODE = 'THEO')
   AND A.SORLFOS_LFST_CODE = 'MAJOR'
   AND A. SORLFOS_CACT_CODE  = 'ACTIVE'
   AND A.SORLFOS_TERM_CODE = 
    (SELECT MAX(B.SORLFOS_TERM_CODE) 
       FROM SORLFOS B
      WHERE B.SORLFOS_PIDM = A.SORLFOS_PIDM)))
   AND RCRAPP1_AIDY_CODE = RCRAPP2_AIDY_CODE
   AND RCRAPP1_PIDM = RCRAPP2_PIDM
   AND RCRAPP1_INFC_CODE = RCRAPP2_INFC_CODE
   AND RCRAPP1_SEQ_NO = RCRAPP2_SEQ_NO
   AND RCRAPP1_AIDY_CODE = RCRAPP3_AIDY_CODE
   AND RCRAPP1_PIDM = RCRAPP3_PIDM
   AND RCRAPP1_INFC_CODE = RCRAPP3_INFC_CODE
   AND RCRAPP1_SEQ_NO = RCRAPP3_SEQ_NO
   AND RCRAPP1_AIDY_CODE = RORSTAT_AIDY_CODE
   AND RCRAPP1_PIDM = RORSTAT_PIDM
--    AND RORSTAT_PIDM    =:PIDM                                                
   AND RORSTAT_AIDY_CODE = :AIDY
   ;
-- rewrite
-- join spriden on spriden_pidm = rorstat_pidm and spriden_change_ind is null
-- select rorstat_pidm, spriden_id from rorstat
select rorstat_pidm from rorstat
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
join rcrapp1 a on a.rcrapp1_pidm = rorstat_pidm
    and a.rcrapp1_aidy_code = rorstat_aidy_code
    and a.rcrapp1_curr_rec_ind = 'Y'
    and a.rcrapp1_infc_code = 'EDE'
join rcrapp2 b on b.rcrapp2_pidm = a.rcrapp1_pidm
    and b.rcrapp2_aidy_code = a.rcrapp1_aidy_code
    and b.rcrapp2_infc_code = a.rcrapp1_infc_code
    and b.rcrapp2_seq_no = a.rcrapp1_seq_no
where rorstat_aidy_code = :AIDY
and rorstat_pidm = :PIDM
and rorstat_tgrp_code not in ('NODEGR', 'VISIT')
and rorstat_pgrp_code not in ('2NDEGR', 'PR', 'UG-PL', 'UG-PLC')
and a.rcrapp1_rcpt_date <= to_date('02/01/' || robinst_aidy_start_year, 'MM/DD/YYYY')
and a.rcrapp1_stat_code_res = 'MO'
and (
    b.rcrapp2_model_cde = 'I'
    or (
        b.rcrapp2_model_cde = 'D'
        and a.rcrapp1_par_stat_code_res = 'MO'
    )
)
and nvl(a.rcrapp1_yr_in_coll, 'X') <> '4'
and a.rcrapp1_citz_ind in ('1', '2')
and exists (
    select 1 from rbrapbg
    where rbrapbg_pidm = rorstat_pidm
    and rbrapbg_aidy_code = rorstat_aidy_code
    and rbrapbg_run_name = 'ACTUAL'
    and rbrapbg_pbgp_code in ('UG', 'MR')
)
and not exists (
    select 1 from sorlfos x
    where x.sorlfos_pidm = rorstat_pidm
    and x.sorlfos_majr_code = 'THEO'
    and x.sorlfos_lfst_code = 'MAJOR'
    and x.sorlfos_cact_code = 'ACTIVE'
    and x.sorlfos_term_code = (
        select max(z.sorlfos_term_code) from sorlfos z
        where z.sorlfos_pidm = x.sorlfos_pidm
    )
)
;

select * from sorlfos where sorlfos_term_code = '202510';

select * from sgbstdn where sgbstdn_pidm = 1544921;
select * from saradap where saradap_pidm = 1544921;