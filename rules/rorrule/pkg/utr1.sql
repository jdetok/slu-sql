SELECT DISTINCT(RCRAPP1_PIDM)
FROM RCRAPP1
join rcrapp3 on rcrapp3_pidm = rcrapp1_pidm
    and rcrapp3_aidy_code = rcrapp1_aidy_code
    and rcrapp3_seq_no = rcrapp1_seq_no
    and rcrapp3_infc_code = rcrapp1_infc_code
    and rcrapp3_offl_unoffl_ind = '1'
join robinst on robinst_aidy_code = rcrapp1_aidy_code and robinst_status_ind = 'A'
WHERE RCRAPP1_AIDY_CODE = :AIDY                                     
-- AND RCRAPP1_PIDM = :PIDM
AND NVL(RCRAPP3_YR_IN_COLL_2,'X') NOT IN ('4')
and exists (
    select 1 from rbrapbg
    where rbrapbg_pidm = rcrapp1_pidm
    and rbrapbg_aidy_code = rcrapp1_aidy_code
    and rbrapbg_run_name = 'ACTUAL'
    and rbrapbg_pbgp_code = 'UG'
)
AND EXISTS (
    SELECT RNVAND0_PIDM, RNVAND0_GROSS_NEED FROM RNVAND0
    WHERE  RNVAND0_PIDM = RCRAPP1_PIDM                       
    AND RNVAND0_AIDY_CODE = rcrapp1_aidy_code                                   
    AND RNVAND0_GROSS_NEED >=  63400
)
AND EXISTS (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_term_code_entry between robinst_aidy_end_year || '00' and robinst_aidy_end_year || '20'
    and a.saradap_levl_code = 'UG'
    and a.saradap_styp_code = 'T'
    and a.saradap_coll_code_1 <> 'PS'
    and a.saradap_pidm = rcrapp1_pidm
)
-- and rcrapp1_pidm = 1461173
-- 170 new, 66 old
;
select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001452867';
-- 1461173
select * from saradap where saradap_pidm = 1461173;

select 1 from saradap a
join sarappd b on a.saradap_pidm = b.sarappd_pidm
    and b.sarappd_appl_no = a.saradap_appl_no
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_signf_ind = 'Y'
    and c.stvapdc_inst_acc_ind = 'Y'
join robinst on robinst_status_ind = 'A' and robinst_aidy_code = '2627'
where a.saradap_term_code_entry between robinst_aidy_end_year || '00' and robinst_aidy_end_year || '20'
and a.saradap_levl_code = 'UG'
and a.saradap_styp_code = 'T'
and a.saradap_coll_code_1 <> 'PS'
and saradap_pidm = 1461173
;

SELECT SORXREF_EDI_QLFR
                FROM SORXREF
                WHERE SORXREF_EDI_VALUE = 'ALL_TERMS'
                AND SORXREF_XLBL_CODE = 'ZSFS_VAR'
                and sorxref_banner_value = '2627';

SELECT DISTINCT(RCRAPP1_PIDM)
FROM RCRAPP1
join rcrapp3 on rcrapp3_pidm = rcrapp1_pidm
    and rcrapp3_aidy_code = rcrapp1_aidy_code
    and rcrapp3_seq_no = rcrapp1_seq_no
    and rcrapp3_infc_code = rcrapp1_infc_code
    and rcrapp3_offl_unoffl_ind = '1'
join robinst on robinst_aidy_code = rcrapp1_aidy_code and robinst_status_ind = 'A'
join robnyud on robnyud_pidm = rcrapp1_pidm
WHERE RCRAPP1_AIDY_CODE = :AIDY
-- and rcrapp1_pidm = :PIDM
AND RCRAPP1_CURR_REC_IND = 'Y'
AND RCRAPP1_INFC_CODE = 'EDE'
and exists (
    select 1 from rbrapbg
    where rbrapbg_pidm = rcrapp1_pidm
    and rbrapbg_aidy_code = rcrapp1_aidy_code
    and rbrapbg_run_name = 'ACTUAL'
    and rbrapbg_pbgp_code = 'UG'
)
AND NVL(RCRAPP3_YR_IN_COLL_2,'X') NOT IN ('4')
AND EXISTS (
    SELECT RNVAND0_PIDM FROM RNVAND0
    WHERE  RNVAND0_PIDM = RCRAPP1_PIDM                
    AND RNVAND0_AIDY_CODE = rcrapp1_aidy_code                            
    AND RNVAND0_GROSS_NEED between 35001 and 50000
)
AND SUBSTR(ROBNYUD_VALUE_27,0,4) = robinst_aidy_end_year
and exists (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    join robinst on robinst_status_ind = 'A' and robinst_aidy_code = rcrapp1_aidy_code
    where a.saradap_levl_code = 'UG'
    and a.saradap_styp_code in ('T')
    and a.saradap_coll_code_1 <> 'PS'
    and a.saradap_pidm = rcrapp1_pidm
    and a.saradap_term_code_entry = (
        select max(z.saradap_term_code_entry) from saradap z
        where z.saradap_pidm = a.saradap_pidm
        and z.saradap_term_code_entry between robinst_aidy_end_year || '00' and robinst_aidy_end_year || '20'
    )
)
;
-- add this to the ufhpm rule
select rcrapp1_par_child_supp, rcrapp1_child_supp
from rcrapp1
where rcrapp1_aidy_code = '2627'
;

select * from sfs_utility.pbdg_cutoff_dates;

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
        join robinst on robinst_status_ind = 'A' and robinst_aidy_code = rcrapp1_aidy_code
        join sarappd b on a.saradap_pidm = b.sarappd_pidm
            and b.sarappd_appl_no = a.saradap_appl_no
            and b.sarappd_term_code_entry = a.saradap_term_code_entry
        join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
            and c.stvapdc_signf_ind = 'Y'
            and c.stvapdc_inst_acc_ind = 'Y'
        where a.saradap_pidm = rcrapp1_pidm
        and a.saradap_levl_code = 'UG'
        and a.saradap_styp_code = 'T'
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
where rnkneed.f_calc_gross_need(rcrapp1_pidm, rcrapp1_aidy_code) >= 63400
;

SELECT DISTINCT A.RORSTAT_PIDM
FROM RORSTAT A, ROBINST R, RORPRST B, ROBNYUD C, SARADAP D, RCRAPP1 R1, 
    RCRAPP2 R2, RCRAPP3 R3,RCRAPP4 R4, RCVEDEA RC, RORPRST RP
WHERE R.ROBINST_AIDY_CODE = A.RORSTAT_AIDY_CODE
AND A.RORSTAT_AIDY_CODE = :AIDY     
-- AND A.RORSTAT_PIDM = :PIDM     
AND B.RORPRST_PIDM = A.RORSTAT_PIDM
AND C.ROBNYUD_PIDM = A.RORSTAT_PIDM
AND D.SARADAP_PIDM = A.RORSTAT_PIDM
AND R1.RCRAPP1_PIDM = A.RORSTAT_PIDM 
AND R1.RCRAPP1_AIDY_CODE = A.RORSTAT_AIDY_CODE
AND R2.RCRAPP2_PIDM = R1.RCRAPP1_PIDM 
AND R2.RCRAPP2_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R2.RCRAPP2_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R2.RCRAPP2_SEQ_NO = R1.RCRAPP1_SEQ_NO
AND R3.RCRAPP3_PIDM = R1.RCRAPP1_PIDM 
AND R3.RCRAPP3_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R3.RCRAPP3_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R3.RCRAPP3_SEQ_NO = R1.RCRAPP1_SEQ_NO   
AND R4.RCRAPP4_PIDM = R1.RCRAPP1_PIDM 
AND R4.RCRAPP4_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R4.RCRAPP4_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R4.RCRAPP4_SEQ_NO = R1.RCRAPP1_SEQ_NO
AND RC.RCVEDEA_PIDM = R1.RCRAPP1_PIDM 
AND RC.RCVEDEA_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND RC.RCVEDEA_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND RC.RCVEDEA_SEQ_NO = R1.RCRAPP1_SEQ_NO
AND RP.RORPRST_PIDM = A.RORSTAT_PIDM(+)
AND RP.RORPRST_PERIOD = D.SARADAP_TERM_CODE_ENTRY(+)
AND (RP.RORPRST_XHS NOT IN (1,3) OR RP.RORPRST_XHS IS NULL)
AND R1.RCRAPP1_CURR_REC_IND = 'Y'
AND R1.RCRAPP1_INFC_CODE = 'EDE'
AND R1.RCRAPP1_DEGREE_BY_JULY = 2
AND R3.RCRAPP3_OFFL_UNOFFL_IND = 1
AND D.SARADAP_STYP_CODE IN ('F', '1')
AND C.ROBNYUD_VALUE_29 >= '3.0'
AND D.SARADAP_TERM_CODE_ENTRY = (
    SELECT MAX(Z.SARADAP_TERM_CODE_ENTRY)
    FROM SARADAP Z
    WHERE Z.SARADAP_PIDM = D.SARADAP_PIDM
    AND Z.SARADAP_TERM_CODE_ENTRY BETWEEN (R.ROBINST_AIDY_END_YEAR || '00') 
        AND (R.ROBINST_AIDY_END_YEAR || '20')
)
AND NVL(NVL(RC.RCVEDEA_FTI_PSP_AGI, RC.RCVEDEA_PSP_US_INC), 0) <= 60000
AND CASE -- AGI/INCOME < 60,000
    WHEN R2.RCRAPP2_MODEL_CDE = 'D' 
        THEN NVL(NVL(RC.RCVEDEA_FTI_PAR_AGI, R1.RCRAPP1_PAR_US_INC), 0)
           + NVL(NVL(RC.RCVEDEA_FTI_PSP_AGI, RC.RCVEDEA_PSP_US_INC), 0)
    WHEN R2.RCRAPP2_MODEL_CDE = 'I'
        THEN NVL(NVL(RC.RCVEDEA_FTI_AGI, R1.RCRAPP1_US_INC), 0) 
           + NVL(NVL(RC.RCVEDEA_FTI_SPS_AGI, RC.RCVEDEA_SPS_US_INC), 0)
END <= 60000
AND CASE -- CASH/INVESTMENT/ASSETS < 50,000
    WHEN R2.RCRAPP2_MODEL_CDE = 'D' 
        THEN (
            NVL(R1.RCRAPP1_PAR_CASH_AMT, 0) 
            + NVL(R4.RCRAPP4_PAR_INV_NET_WORTH, 0) 
            + NVL(R4.RCRAPP4_PAR_BUS_NET_WORTH, 0)
        )
    WHEN R2.RCRAPP2_MODEL_CDE = 'I'
        THEN (
            NVL(R1.RCRAPP1_CASH_AMT, 0) 
            + NVL(R4.RCRAPP4_INV_NET_WORTH, 0) 
            + NVL(R4.RCRAPP4_BUS_NET_WORTH, 0)
        )
END <= 50000
;

SELECT X.RCRAPP1_PIDM
FROM (
    SELECT RCRAPP1_PIDM, RCRAPP1_AIDY_CODE
    FROM RCRAPP1
    JOIN RCRAPP3 ON RCRAPP3_PIDM = RCRAPP1_PIDM
        AND RCRAPP3_AIDY_CODE = RCRAPP1_AIDY_CODE
        AND RCRAPP3_SEQ_NO = RCRAPP1_SEQ_NO
        AND RCRAPP3_INFC_CODE = RCRAPP1_INFC_CODE
        AND RCRAPP3_OFFL_UNOFFL_IND = '1'
        AND NVL(RCRAPP3_YR_IN_COLL_2, 'X') <> '4'
        AND NVL(RCRAPP3_GRAD_OR_PROF, 'X') <> '1'
    JOIN ROBINST ON ROBINST_STATUS_IND = 'A' AND ROBINST_AIDY_CODE = RCRAPP1_AIDY_CODE
    JOIN ROBNYUD ON ROBNYUD_PIDM = RCRAPP1_PIDM
        AND SUBSTR(ROBNYUD_VALUE_27, 0, 4) = ROBINST_AIDY_END_YEAR
    WHERE RCRAPP1_AIDY_CODE = :AIDY  
    AND RCRAPP1_CURR_REC_IND = 'Y'
    AND RCRAPP1_INFC_CODE = 'EDE'
    AND EXISTS (
        SELECT 1 FROM RBRAPBG
        WHERE RBRAPBG_PIDM = RCRAPP1_PIDM
        AND RBRAPBG_AIDY_CODE = RCRAPP1_AIDY_CODE
        AND RBRAPBG_RUN_NAME = 'ACTUAL'
        AND RBRAPBG_PBGP_CODE = 'UG'
    )
    AND EXISTS (
        SELECT 1 FROM SARADAP A
        JOIN SARAPPD B ON A.SARADAP_PIDM = B.SARAPPD_PIDM
            AND B.SARAPPD_APPL_NO = A.SARADAP_APPL_NO
            AND B.SARAPPD_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
        JOIN STVAPDC C ON C.STVAPDC_CODE = B.SARAPPD_APDC_CODE
            AND C.STVAPDC_SIGNF_IND = 'Y'
            AND C.STVAPDC_INST_ACC_IND = 'Y'
        JOIN ROBINST ON ROBINST_STATUS_IND = 'A' AND ROBINST_AIDY_CODE = RCRAPP1_AIDY_CODE
        WHERE A.SARADAP_PIDM = RCRAPP1_PIDM
        AND A.SARADAP_LEVL_CODE = 'UG'
        AND A.SARADAP_STYP_CODE IN ('F', '1')
        AND A.SARADAP_TERM_CODE_ENTRY = (
            SELECT MAX(Z.SARADAP_TERM_CODE_ENTRY) FROM SARADAP Z
            WHERE Z.SARADAP_PIDM = A.SARADAP_PIDM
            AND SUBSTR(Z.SARADAP_TERM_CODE_ENTRY, 0 , 4) = ROBINST_AIDY_END_YEAR
        )
        AND A.SARADAP_APPL_NO = (
            SELECT MAX(Z.SARADAP_APPL_NO) FROM SARADAP Z
            WHERE Z.SARADAP_PIDM = A.SARADAP_PIDM
            AND Z.SARADAP_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
        )
        AND B.SARAPPD_SEQ_NO = (
            SELECT MAX(Z.SARAPPD_SEQ_NO) FROM SARAPPD Z
            WHERE Z.SARAPPD_PIDM = B.SARAPPD_PIDM
            AND Z.SARAPPD_TERM_CODE_ENTRY = B.SARAPPD_TERM_CODE_ENTRY
            AND Z.SARAPPD_APPL_NO = B.SARAPPD_APPL_NO
        )
    )
    -- NECESSARY FOR SPEED - FORCES OPTIMIZER TO EXECUTE FUNCTION CALL LAST
    AND ROWNUM > 0 
) X
WHERE RNKNEED.F_CALC_GROSS_NEED(RCRAPP1_PIDM, RCRAPP1_AIDY_CODE) < 1
-- AND RCRAPP1_PIDM = :PIDM
;

SELECT X.RCRAPP1_PIDM
FROM (
    SELECT RCRAPP1_PIDM, RCRAPP1_AIDY_CODE
    FROM RCRAPP1
    JOIN RCRAPP3 ON RCRAPP3_PIDM = RCRAPP1_PIDM
        AND RCRAPP3_AIDY_CODE = RCRAPP1_AIDY_CODE
        AND RCRAPP3_SEQ_NO = RCRAPP1_SEQ_NO
        AND RCRAPP3_INFC_CODE = RCRAPP1_INFC_CODE
        AND RCRAPP3_OFFL_UNOFFL_IND = '1'
        AND NVL(RCRAPP3_YR_IN_COLL_2, 'X') <> '4'
        AND NVL(RCRAPP3_GRAD_OR_PROF, 'X') <> '1'
    JOIN ROBINST ON ROBINST_STATUS_IND = 'A' AND ROBINST_AIDY_CODE = RCRAPP1_AIDY_CODE
    JOIN ROBNYUD ON ROBNYUD_PIDM = RCRAPP1_PIDM
        AND SUBSTR(ROBNYUD_VALUE_27, 0, 4) = ROBINST_AIDY_END_YEAR
    WHERE RCRAPP1_AIDY_CODE = :AIDY   
    AND RCRAPP1_CURR_REC_IND = 'Y'
    AND RCRAPP1_INFC_CODE = 'EDE'
    AND EXISTS (
        SELECT 1 FROM RBRAPBG
        WHERE RBRAPBG_PIDM = RCRAPP1_PIDM
        AND RBRAPBG_AIDY_CODE = RCRAPP1_AIDY_CODE
        AND RBRAPBG_RUN_NAME = 'ACTUAL'
        AND RBRAPBG_PBGP_CODE = 'UG'
    )
    AND EXISTS (
        SELECT 1 FROM SARADAP A
        JOIN SARAPPD B ON A.SARADAP_PIDM = B.SARAPPD_PIDM
            AND B.SARAPPD_APPL_NO = A.SARADAP_APPL_NO
            AND B.SARAPPD_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
        JOIN STVAPDC C ON C.STVAPDC_CODE = B.SARAPPD_APDC_CODE
            AND C.STVAPDC_SIGNF_IND = 'Y'
            AND C.STVAPDC_INST_ACC_IND = 'Y'
        JOIN ROBINST ON ROBINST_STATUS_IND = 'A' AND ROBINST_AIDY_CODE = RCRAPP1_AIDY_CODE
        WHERE A.SARADAP_PIDM = RCRAPP1_PIDM
        AND A.SARADAP_LEVL_CODE = 'UG'
        AND A.SARADAP_STYP_CODE IN ('F', '1')
        AND A.SARADAP_TERM_CODE_ENTRY = (
            SELECT MAX(Z.SARADAP_TERM_CODE_ENTRY) FROM SARADAP Z
            WHERE Z.SARADAP_PIDM = A.SARADAP_PIDM
            AND SUBSTR(Z.SARADAP_TERM_CODE_ENTRY, 0 , 4) = ROBINST_AIDY_END_YEAR
        )
        AND A.SARADAP_APPL_NO = (
            SELECT MAX(Z.SARADAP_APPL_NO) FROM SARADAP Z
            WHERE Z.SARADAP_PIDM = A.SARADAP_PIDM
            AND Z.SARADAP_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
        )
        AND B.SARAPPD_SEQ_NO = (
            SELECT MAX(Z.SARAPPD_SEQ_NO) FROM SARAPPD Z
            WHERE Z.SARAPPD_PIDM = B.SARAPPD_PIDM
            AND Z.SARAPPD_TERM_CODE_ENTRY = B.SARAPPD_TERM_CODE_ENTRY
            AND Z.SARAPPD_APPL_NO = B.SARAPPD_APPL_NO
        )
    )
    -- NECESSARY FOR SPEED - FORCES OPTIMIZER TO EXECUTE FUNCTION CALL LAST
    AND ROWNUM > 0 
) X
WHERE RNKNEED.F_CALC_GROSS_NEED(RCRAPP1_PIDM, RCRAPP1_AIDY_CODE) < 1
AND X.RCRAPP1_PIDM = :PIDM
;