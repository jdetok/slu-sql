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
join rorprst r on r.rorprst_pidm = rorstat_pidm
    and r.rorprst_period = (
        select max(z.rorprst_period) from rorprst z
        where z.rorprst_pidm = r.rorprst_pidm
        and substr(z.rorprst_period, 0 , 4) = robinst_aidy_end_year 
    )
    and r.rorprst_xes = '1'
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

-- ACCESS MISSOURI (ROBUSDF_VALUE_170)
SELECT DISTINCT RORSTAT_PIDM
FROM RORSTAT A
INNER JOIN ROBINST R ON R.ROBINST_AIDY_CODE = A.RORSTAT_AIDY_CODE
INNER JOIN RORPRST B ON B.RORPRST_PIDM = A.RORSTAT_PIDM
    AND B.RORPRST_PERIOD BETWEEN R.ROBINST_AIDY_END_YEAR || '10' 
        AND R.ROBINST_AIDY_END_YEAR || '20'
    AND B.RORPRST_XES = '1'
INNER JOIN ROBNYUD C ON C.ROBNYUD_PIDM = A.RORSTAT_PIDM
    AND C.ROBNYUD_VALUE_38 IS NULL
INNER JOIN ROBUSDF D ON D.ROBUSDF_PIDM = A.RORSTAT_PIDM
    AND D.ROBUSDF_VALUE_170 IS NOT NULL
INNER JOIN RCRAPP1 E ON E.RCRAPP1_PIDM = A.RORSTAT_PIDM
    AND E.RCRAPP1_CURR_REC_IND = 'Y'
    AND E.RCRAPP1_INFC_CODE = 'EDE'
    AND E.RCRAPP1_AIDY_CODE = A.RORSTAT_AIDY_CODE
    AND E.RCRAPP1_RCPT_DATE <= TO_DATE(('04/01/' || R.ROBINST_AIDY_START_YEAR), 'MM/DD/YYYY')
    AND (E.RCRAPP1_ORIG_COMP_DATE <= TO_DATE(('07/31/' || R.ROBINST_AIDY_START_YEAR), 'MM/DD/YYYY')
      OR D.ROBUSDF_VALUE_170 IS NOT NULL)
WHERE A.RORSTAT_AIDY_CODE = :AIDY                
-- AND A.RORSTAT_PIDM = :PIDM                
AND (
    A.RORSTAT_PGRP_CODE LIKE 'U%' 
    OR A.RORSTAT_PGRP_CODE LIKE 'FULL%' 
    OR A.RORSTAT_PGRP_CODE LIKE 'MAD%'
) AND A.RORSTAT_PGRP_CODE NOT IN ('UG-PL', 'UG-PLC') 
AND A.RORSTAT_PIDM NOT IN (
    SELECT SARADAP_PIDM
    FROM SARADAP
    INNER JOIN SARAPPD 
        ON SARAPPD_PIDM = SARADAP_PIDM 
        AND SARAPPD_APPL_NO = SARADAP_APPL_NO
        AND SARAPPD_TERM_CODE_ENTRY = SARADAP_TERM_CODE_ENTRY
        AND SARAPPD_SEQ_NO = (
            SELECT MAX(Y.SARAPPD_SEQ_NO)
            FROM SARAPPD Y
            WHERE Y.SARAPPD_SEQ_NO < 99
            AND Y.SARAPPD_TERM_CODE_ENTRY = SARAPPD_TERM_CODE_ENTRY
            AND Y.SARAPPD_APPL_NO = SARADAP_APPL_NO
        )
    INNER JOIN ROBINST X ON X.ROBINST_AIDY_CODE = :AIDY                
    WHERE SARADAP_MAJR_CODE_1 = 'THEO' 
    AND SARADAP_TERM_CODE_ENTRY = (
        SELECT MAX(Z.SARADAP_TERM_CODE_ENTRY)
        FROM SARADAP Z
        WHERE Z.SARADAP_PIDM = SARADAP_PIDM
        AND Z.SARADAP_TERM_CODE_ENTRY BETWEEN X.ROBINST_AIDY_END_YEAR || '10' 
            AND X.ROBINST_AIDY_END_YEAR || '20'
    )
) AND A.RORSTAT_PIDM NOT IN (
    SELECT SGBSTDN_PIDM
    FROM SGBSTDN
    INNER JOIN ROBINST V ON V.ROBINST_AIDY_CODE = :AIDY                
    WHERE SGBSTDN_MAJR_CODE_1 = 'THEO' 
    AND SGBSTDN_TERM_CODE_EFF = (
        SELECT MAX(W.SGBSTDN_TERM_CODE_EFF)
        FROM SGBSTDN W
        WHERE W.SGBSTDN_PIDM = SGBSTDN_PIDM
        AND W.SGBSTDN_TERM_CODE_EFF BETWEEN V.ROBINST_AIDY_END_YEAR || '10' 
            AND V.ROBINST_AIDY_END_YEAR || '20'
    )    
)
;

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

   select * from rorprst;

   select * from rcrapp1 where rcrapp1_aidy_code = '2728';