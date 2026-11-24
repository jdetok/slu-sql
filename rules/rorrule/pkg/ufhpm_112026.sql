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
-- REWRITTEN WITH ANSI JOINS
SELECT DISTINCT A.RORSTAT_PIDM
FROM RORSTAT A
INNER JOIN ROBINST R
    ON R.ROBINST_AIDY_CODE = A.RORSTAT_AIDY_CODE
INNER JOIN RORPRST B
    ON B.RORPRST_PIDM = A.RORSTAT_PIDM
INNER JOIN ROBNYUD C
    ON C.ROBNYUD_PIDM = A.RORSTAT_PIDM
INNER JOIN SARADAP D
    ON D.SARADAP_PIDM = A.RORSTAT_PIDM
INNER JOIN RCRAPP1 R1
    ON R1.RCRAPP1_PIDM = A.RORSTAT_PIDM
    AND R1.RCRAPP1_AIDY_CODE = A.RORSTAT_AIDY_CODE
INNER JOIN RCRAPP2 R2
    ON R2.RCRAPP2_PIDM = R1.RCRAPP1_PIDM
    AND R2.RCRAPP2_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R2.RCRAPP2_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R2.RCRAPP2_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCRAPP3 R3
    ON R3.RCRAPP3_PIDM = R1.RCRAPP1_PIDM
    AND R3.RCRAPP3_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R3.RCRAPP3_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R3.RCRAPP3_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCRAPP4 R4
    ON R4.RCRAPP4_PIDM = R1.RCRAPP1_PIDM
    AND R4.RCRAPP4_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R4.RCRAPP4_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R4.RCRAPP4_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCVEDEA RC
    ON RC.RCVEDEA_PIDM = R1.RCRAPP1_PIDM
    AND RC.RCVEDEA_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND RC.RCVEDEA_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND RC.RCVEDEA_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RORPRST RP
    ON RP.RORPRST_PIDM = A.RORSTAT_PIDM
    AND RP.RORPRST_PERIOD = D.SARADAP_TERM_CODE_ENTRY
WHERE A.RORSTAT_AIDY_CODE = :AIDY
-- AND A.RORSTAT_PIDM = :PIDM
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
            + NVL(R1.RCRAPP1_PAR_CHILD_SUPP, 0)
        )
    WHEN R2.RCRAPP2_MODEL_CDE = 'I'
        THEN (
            NVL(R1.RCRAPP1_CASH_AMT, 0)
            + NVL(R4.RCRAPP4_INV_NET_WORTH, 0)
            + NVL(R4.RCRAPP4_BUS_NET_WORTH, 0)
            + NVL(R1.RCRAPP1_CHILD_SUPP, 0)
        )
END <= 50000
;

SELECT DISTINCT A.RORSTAT_PIDM
FROM RORSTAT A
INNER JOIN ROBINST R
    ON R.ROBINST_AIDY_CODE = A.RORSTAT_AIDY_CODE
INNER JOIN RORPRST B
    ON B.RORPRST_PIDM = A.RORSTAT_PIDM
INNER JOIN ROBNYUD C
    ON C.ROBNYUD_PIDM = A.RORSTAT_PIDM
INNER JOIN SARADAP D
    ON D.SARADAP_PIDM = A.RORSTAT_PIDM
INNER JOIN RCRAPP1 R1
    ON R1.RCRAPP1_PIDM = A.RORSTAT_PIDM
    AND R1.RCRAPP1_AIDY_CODE = A.RORSTAT_AIDY_CODE
INNER JOIN RCRAPP2 R2
    ON R2.RCRAPP2_PIDM = R1.RCRAPP1_PIDM
    AND R2.RCRAPP2_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R2.RCRAPP2_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R2.RCRAPP2_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCRAPP3 R3
    ON R3.RCRAPP3_PIDM = R1.RCRAPP1_PIDM
    AND R3.RCRAPP3_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R3.RCRAPP3_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R3.RCRAPP3_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCRAPP4 R4
    ON R4.RCRAPP4_PIDM = R1.RCRAPP1_PIDM
    AND R4.RCRAPP4_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R4.RCRAPP4_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R4.RCRAPP4_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCVEDEA RC
    ON RC.RCVEDEA_PIDM = R1.RCRAPP1_PIDM
    AND RC.RCVEDEA_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND RC.RCVEDEA_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND RC.RCVEDEA_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RORPRST RP
    ON RP.RORPRST_PIDM = A.RORSTAT_PIDM
    AND RP.RORPRST_PERIOD = D.SARADAP_TERM_CODE_ENTRY
WHERE A.RORSTAT_AIDY_CODE = :AIDY
-- AND A.RORSTAT_PIDM = :PIDM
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
            -- + NVL(R1.RCRAPP1_PAR_CHILD_SUPP, 0)
        )
    WHEN R2.RCRAPP2_MODEL_CDE = 'I'
        THEN (
            NVL(R1.RCRAPP1_CASH_AMT, 0)
            + NVL(R4.RCRAPP4_INV_NET_WORTH, 0)
            + NVL(R4.RCRAPP4_BUS_NET_WORTH, 0)
            -- + NVL(R1.RCRAPP1_CHILD_SUPP, 0)
        )
END <= 50000
;
-- minus
SELECT DISTINCT A.RORSTAT_PIDM
FROM RORSTAT A
INNER JOIN ROBINST R
    ON R.ROBINST_AIDY_CODE = A.RORSTAT_AIDY_CODE
INNER JOIN RORPRST B
    ON B.RORPRST_PIDM = A.RORSTAT_PIDM
INNER JOIN ROBNYUD C
    ON C.ROBNYUD_PIDM = A.RORSTAT_PIDM
INNER JOIN SARADAP D
    ON D.SARADAP_PIDM = A.RORSTAT_PIDM
INNER JOIN RCRAPP1 R1
    ON R1.RCRAPP1_PIDM = A.RORSTAT_PIDM
    AND R1.RCRAPP1_AIDY_CODE = A.RORSTAT_AIDY_CODE
INNER JOIN RCRAPP2 R2
    ON R2.RCRAPP2_PIDM = R1.RCRAPP1_PIDM
    AND R2.RCRAPP2_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R2.RCRAPP2_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R2.RCRAPP2_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCRAPP3 R3
    ON R3.RCRAPP3_PIDM = R1.RCRAPP1_PIDM
    AND R3.RCRAPP3_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R3.RCRAPP3_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R3.RCRAPP3_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCRAPP4 R4
    ON R4.RCRAPP4_PIDM = R1.RCRAPP1_PIDM
    AND R4.RCRAPP4_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND R4.RCRAPP4_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND R4.RCRAPP4_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RCVEDEA RC
    ON RC.RCVEDEA_PIDM = R1.RCRAPP1_PIDM
    AND RC.RCVEDEA_INFC_CODE = R1.RCRAPP1_INFC_CODE
    AND RC.RCVEDEA_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
    AND RC.RCVEDEA_SEQ_NO = R1.RCRAPP1_SEQ_NO
INNER JOIN RORPRST RP
    ON RP.RORPRST_PIDM = A.RORSTAT_PIDM
    AND RP.RORPRST_PERIOD = D.SARADAP_TERM_CODE_ENTRY
WHERE A.RORSTAT_AIDY_CODE = :AIDY
-- AND A.RORSTAT_PIDM = :PIDM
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
            + NVL(R1.RCRAPP1_PAR_CHILD_SUPP, 0)
        )
    WHEN R2.RCRAPP2_MODEL_CDE = 'I'
        THEN (
            NVL(R1.RCRAPP1_CASH_AMT, 0)
            + NVL(R4.RCRAPP4_INV_NET_WORTH, 0)
            + NVL(R4.RCRAPP4_BUS_NET_WORTH, 0)
            + NVL(R1.RCRAPP1_CHILD_SUPP, 0)
        )
END <= 50000

;
select spriden_id from spriden where spriden_pidm = 1498591 and spriden_change_ind is null;
-- REWRITTEN WITHOUT ANSI JOINS (RORGRPS FAILS ON RULES WITH 6+ INNER JOINS)
SELECT A.RORSTAT_PIDM
FROM RORSTAT A,
    ROBINST R,
    ROBNYUD C,
    SARADAP D,
    RCRAPP1 R1,
    RCRAPP2 R2,
    RCRAPP3 R3,
    RCRAPP4 R4,
    RCVEDEA RC,
    RORPRST RP
WHERE A.RORSTAT_AIDY_CODE = :AIDY
-- AND A.RORSTAT_PIDM = :PIDM
-- ROBINST
AND R.ROBINST_AIDY_CODE = A.RORSTAT_AIDY_CODE
AND R.ROBINST_STATUS_IND = 'A'
-- ROBNYUD
AND C.ROBNYUD_PIDM = A.RORSTAT_PIDM
-- SARADAP
AND D.SARADAP_PIDM = A.RORSTAT_PIDM
-- RCRAPP1
AND R1.RCRAPP1_PIDM = A.RORSTAT_PIDM
AND R1.RCRAPP1_AIDY_CODE = A.RORSTAT_AIDY_CODE
-- RCRAPP2
AND R2.RCRAPP2_PIDM = R1.RCRAPP1_PIDM
AND R2.RCRAPP2_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R2.RCRAPP2_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R2.RCRAPP2_SEQ_NO = R1.RCRAPP1_SEQ_NO
-- RCRAPP3
AND R3.RCRAPP3_PIDM = R1.RCRAPP1_PIDM
AND R3.RCRAPP3_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R3.RCRAPP3_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R3.RCRAPP3_SEQ_NO = R1.RCRAPP1_SEQ_NO
-- RCRAPP4
AND R4.RCRAPP4_PIDM = R1.RCRAPP1_PIDM
AND R4.RCRAPP4_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R4.RCRAPP4_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R4.RCRAPP4_SEQ_NO = R1.RCRAPP1_SEQ_NO
-- RCVEDEA
AND RC.RCVEDEA_PIDM = R1.RCRAPP1_PIDM
AND RC.RCVEDEA_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND RC.RCVEDEA_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND RC.RCVEDEA_SEQ_NO = R1.RCRAPP1_SEQ_NO
-- RORPRST (RP)
AND RP.RORPRST_PIDM = A.RORSTAT_PIDM
AND RP.RORPRST_PERIOD = D.SARADAP_TERM_CODE_ENTRY
-- FILTERS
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
            + NVL(R1.RCRAPP1_PAR_CHILD_SUPP, 0)
        )
    WHEN R2.RCRAPP2_MODEL_CDE = 'I'
        THEN (
            NVL(R1.RCRAPP1_CASH_AMT, 0)
            + NVL(R4.RCRAPP4_INV_NET_WORTH, 0)
            + NVL(R4.RCRAPP4_BUS_NET_WORTH, 0)
            + NVL(R1.RCRAPP1_CHILD_SUPP, 0)
        )
END <= 50000
;

-- REWRITE 2 - main FROM is only an inline view (same pattern as the utr rules)
-- income and assets are computed once as named columns, then filtered in the outer query
select x.rorstat_pidm
from (
    select rorstat_pidm,
        -- AGI/income: parents for dependent (D), student + spouse for independent (I)
        case rcrapp2_model_cde
            when 'D' then coalesce(rcvedea_fti_par_agi, rcrapp1_par_us_inc, 0)
                        + coalesce(rcvedea_fti_psp_agi, rcvedea_psp_us_inc, 0)
            when 'I' then coalesce(rcvedea_fti_agi, rcrapp1_us_inc, 0)
                        + coalesce(rcvedea_fti_sps_agi, rcvedea_sps_us_inc, 0)
        end income,
        -- parent spouse/partner AGI/income on its own
        coalesce(rcvedea_fti_psp_agi, rcvedea_psp_us_inc, 0) psp_income,
        -- cash, investments, business net worth and child support
        case rcrapp2_model_cde
            when 'D' then nvl(rcrapp1_par_cash_amt, 0)
                        + nvl(rcrapp4_par_inv_net_worth, 0)
                        + nvl(rcrapp4_par_bus_net_worth, 0)
                        + nvl(rcrapp1_par_child_supp, 0)
            when 'I' then nvl(rcrapp1_cash_amt, 0)
                        + nvl(rcrapp4_inv_net_worth, 0)
                        + nvl(rcrapp4_bus_net_worth, 0)
                        + nvl(rcrapp1_child_supp, 0)
        end assets
    from rorstat, robinst, rcrapp1, rcrapp2, rcrapp3, rcrapp4, rcvedea
    where rorstat_aidy_code = :AIDY
    -- and rorstat_pidm = :PIDM
    -- robinst
    and robinst_aidy_code = rorstat_aidy_code
    and robinst_status_ind = 'A'
    -- rcrapp1: current EDE record
    and rcrapp1_pidm = rorstat_pidm
    and rcrapp1_aidy_code = rorstat_aidy_code
    and rcrapp1_curr_rec_ind = 'Y'
    and rcrapp1_infc_code = 'EDE'
    and rcrapp1_degree_by_july = 2
    -- rcrapp2
    and rcrapp2_pidm = rcrapp1_pidm
    and rcrapp2_aidy_code = rcrapp1_aidy_code
    and rcrapp2_infc_code = rcrapp1_infc_code
    and rcrapp2_seq_no = rcrapp1_seq_no
    -- rcrapp3
    and rcrapp3_pidm = rcrapp1_pidm
    and rcrapp3_aidy_code = rcrapp1_aidy_code
    and rcrapp3_infc_code = rcrapp1_infc_code
    and rcrapp3_seq_no = rcrapp1_seq_no
    and rcrapp3_offl_unoffl_ind = 1
    -- rcrapp4
    and rcrapp4_pidm = rcrapp1_pidm
    and rcrapp4_aidy_code = rcrapp1_aidy_code
    and rcrapp4_infc_code = rcrapp1_infc_code
    and rcrapp4_seq_no = rcrapp1_seq_no
    -- rcvedea
    and rcvedea_pidm = rcrapp1_pidm
    and rcvedea_aidy_code = rcrapp1_aidy_code
    and rcvedea_infc_code = rcrapp1_infc_code
    and rcvedea_seq_no = rcrapp1_seq_no
    -- GPA 3.0 or higher
    and exists (
        select 1 from robnyud
        where robnyud_pidm = rorstat_pidm
        and robnyud_value_29 >= '3.0'
    )
    -- F or 1 application in the latest aid year term, with a RORPRST row for that term
    and exists (
        select 1 from saradap d, rorprst rp
        where d.saradap_pidm = rorstat_pidm
        and d.saradap_styp_code in ('F', '1')
        and d.saradap_term_code_entry = (
            select max(z.saradap_term_code_entry) from saradap z
            where z.saradap_pidm = d.saradap_pidm
            and z.saradap_term_code_entry between robinst_aidy_end_year || '00'
                and robinst_aidy_end_year || '20'
        )
        and rp.rorprst_pidm = d.saradap_pidm
        and rp.rorprst_period = d.saradap_term_code_entry
        and (rp.rorprst_xhs not in (1, 3) or rp.rorprst_xhs is null)
    )
) x
where x.income <= 60000
and x.psp_income <= 60000
and x.assets <= 50000
;

-- REWRITE 3 - same as REWRITE 2, with ANSI joins in the FROM
select x.rorstat_pidm
from (
    select rorstat_pidm,
        -- AGI/income: parents for dependent (D), student + spouse for independent (I)
        case rcrapp2_model_cde
            when 'D' then coalesce(rcvedea_fti_par_agi, rcrapp1_par_us_inc, 0)
                        + coalesce(rcvedea_fti_psp_agi, rcvedea_psp_us_inc, 0)
            when 'I' then coalesce(rcvedea_fti_agi, rcrapp1_us_inc, 0)
                        + coalesce(rcvedea_fti_sps_agi, rcvedea_sps_us_inc, 0)
        end income,
        -- parent spouse/partner AGI/income on its own
        coalesce(rcvedea_fti_psp_agi, rcvedea_psp_us_inc, 0) psp_income,
        -- cash, investments, business net worth and child support
        case rcrapp2_model_cde
            when 'D' then nvl(rcrapp1_par_cash_amt, 0)
                        + nvl(rcrapp4_par_inv_net_worth, 0)
                        + nvl(rcrapp4_par_bus_net_worth, 0)
                        + nvl(rcrapp1_par_child_supp, 0)
            when 'I' then nvl(rcrapp1_cash_amt, 0)
                        + nvl(rcrapp4_inv_net_worth, 0)
                        + nvl(rcrapp4_bus_net_worth, 0)
                        + nvl(rcrapp1_child_supp, 0)
        end assets
    from rorstat
    join robinst on robinst_aidy_code = rorstat_aidy_code
        and robinst_status_ind = 'A'
    join rcrapp1 on rcrapp1_pidm = rorstat_pidm
        and rcrapp1_aidy_code = rorstat_aidy_code
    join rcrapp2 on rcrapp2_pidm = rcrapp1_pidm
        and rcrapp2_aidy_code = rcrapp1_aidy_code
        and rcrapp2_infc_code = rcrapp1_infc_code
        and rcrapp2_seq_no = rcrapp1_seq_no
    join rcrapp3 on rcrapp3_pidm = rcrapp1_pidm
        and rcrapp3_aidy_code = rcrapp1_aidy_code
        and rcrapp3_infc_code = rcrapp1_infc_code
        and rcrapp3_seq_no = rcrapp1_seq_no
    join rcrapp4 on rcrapp4_pidm = rcrapp1_pidm
        and rcrapp4_aidy_code = rcrapp1_aidy_code
        and rcrapp4_infc_code = rcrapp1_infc_code
        and rcrapp4_seq_no = rcrapp1_seq_no
    join rcvedea on rcvedea_pidm = rcrapp1_pidm
        and rcvedea_aidy_code = rcrapp1_aidy_code
        and rcvedea_infc_code = rcrapp1_infc_code
        and rcvedea_seq_no = rcrapp1_seq_no
    where rorstat_aidy_code = :AIDY
    -- and rorstat_pidm = :PIDM
    and rcrapp1_curr_rec_ind = 'Y'
    and rcrapp1_infc_code = 'EDE'
    and rcrapp1_degree_by_july = 2
    and rcrapp3_offl_unoffl_ind = 1
    -- GPA 3.0 or higher
    and exists (
        select 1 from robnyud
        where robnyud_pidm = rorstat_pidm
        and robnyud_value_29 >= '3.0'
    )
    -- F or 1 application in the latest aid year term, with a RORPRST row for that term
    and exists (
        select 1 from saradap d
        join rorprst rp on rp.rorprst_pidm = d.saradap_pidm
            and rp.rorprst_period = d.saradap_term_code_entry
        where d.saradap_pidm = rorstat_pidm
        and d.saradap_styp_code in ('F', '1')
        and d.saradap_term_code_entry = (
            select max(z.saradap_term_code_entry) from saradap z
            where z.saradap_pidm = d.saradap_pidm
            and z.saradap_term_code_entry between robinst_aidy_end_year || '00'
                and robinst_aidy_end_year || '20'
        )
        and (rp.rorprst_xhs not in (1, 3) or rp.rorprst_xhs is null)
    )
) x
where x.income <= 60000
and x.psp_income <= 60000
and x.assets <= 50000
;

-- REWRITE 4 - flat main query, no ANSI joins, no DISTINCT
-- ROBNYUD, SARADAP and RORPRST moved to EXISTS so they can't duplicate rows
SELECT A.RORSTAT_PIDM
FROM RORSTAT A,
    ROBINST R,
    RCRAPP1 R1,
    RCRAPP2 R2,
    RCRAPP3 R3,
    RCRAPP4 R4,
    RCVEDEA RC
WHERE A.RORSTAT_AIDY_CODE = :AIDY
-- AND A.RORSTAT_PIDM = :PIDM
-- ROBINST
AND R.ROBINST_AIDY_CODE = A.RORSTAT_AIDY_CODE
AND R.ROBINST_STATUS_IND = 'A'
-- RCRAPP1
AND R1.RCRAPP1_PIDM = A.RORSTAT_PIDM
AND R1.RCRAPP1_AIDY_CODE = A.RORSTAT_AIDY_CODE
AND R1.RCRAPP1_CURR_REC_IND = 'Y'
AND R1.RCRAPP1_INFC_CODE = 'EDE'
AND R1.RCRAPP1_DEGREE_BY_JULY = 2
-- RCRAPP2
AND R2.RCRAPP2_PIDM = R1.RCRAPP1_PIDM
AND R2.RCRAPP2_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R2.RCRAPP2_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R2.RCRAPP2_SEQ_NO = R1.RCRAPP1_SEQ_NO
-- RCRAPP3
AND R3.RCRAPP3_PIDM = R1.RCRAPP1_PIDM
AND R3.RCRAPP3_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R3.RCRAPP3_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R3.RCRAPP3_SEQ_NO = R1.RCRAPP1_SEQ_NO
AND R3.RCRAPP3_OFFL_UNOFFL_IND = 1
-- RCRAPP4
AND R4.RCRAPP4_PIDM = R1.RCRAPP1_PIDM
AND R4.RCRAPP4_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND R4.RCRAPP4_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND R4.RCRAPP4_SEQ_NO = R1.RCRAPP1_SEQ_NO
-- RCVEDEA
AND RC.RCVEDEA_PIDM = R1.RCRAPP1_PIDM
AND RC.RCVEDEA_AIDY_CODE = R1.RCRAPP1_AIDY_CODE
AND RC.RCVEDEA_INFC_CODE = R1.RCRAPP1_INFC_CODE
AND RC.RCVEDEA_SEQ_NO = R1.RCRAPP1_SEQ_NO
-- ROBNYUD: GPA 3.0 or higher
AND EXISTS (
    SELECT 1 FROM ROBNYUD C
    WHERE C.ROBNYUD_PIDM = A.RORSTAT_PIDM
    AND C.ROBNYUD_VALUE_29 >= '3.0'
)
-- SARADAP + RORPRST: F or 1 application in the latest aid year term, RORPRST row for that term
AND EXISTS (
    SELECT 1 FROM SARADAP D, RORPRST RP
    WHERE D.SARADAP_PIDM = A.RORSTAT_PIDM
    AND D.SARADAP_STYP_CODE IN ('F', '1')
    AND D.SARADAP_TERM_CODE_ENTRY = (
        SELECT MAX(Z.SARADAP_TERM_CODE_ENTRY)
        FROM SARADAP Z
        WHERE Z.SARADAP_PIDM = D.SARADAP_PIDM
        AND Z.SARADAP_TERM_CODE_ENTRY BETWEEN R.ROBINST_AIDY_END_YEAR || '00'
            AND R.ROBINST_AIDY_END_YEAR || '20'
    )
    AND RP.RORPRST_PIDM = D.SARADAP_PIDM
    AND RP.RORPRST_PERIOD = D.SARADAP_TERM_CODE_ENTRY
    AND (RP.RORPRST_XHS NOT IN (1, 3) OR RP.RORPRST_XHS IS NULL)
)
-- PARENT SPOUSE/PARTNER AGI/INCOME <= 60,000
AND COALESCE(RC.RCVEDEA_FTI_PSP_AGI, RC.RCVEDEA_PSP_US_INC, 0) <= 60000
-- AGI/INCOME <= 60,000
AND CASE R2.RCRAPP2_MODEL_CDE
    WHEN 'D' THEN COALESCE(RC.RCVEDEA_FTI_PAR_AGI, R1.RCRAPP1_PAR_US_INC, 0)
                + COALESCE(RC.RCVEDEA_FTI_PSP_AGI, RC.RCVEDEA_PSP_US_INC, 0)
    WHEN 'I' THEN COALESCE(RC.RCVEDEA_FTI_AGI, R1.RCRAPP1_US_INC, 0)
                + COALESCE(RC.RCVEDEA_FTI_SPS_AGI, RC.RCVEDEA_SPS_US_INC, 0)
END <= 60000
-- CASH/INVESTMENTS/BUSINESS NET WORTH/CHILD SUPPORT <= 50,000
AND CASE R2.RCRAPP2_MODEL_CDE
    WHEN 'D' THEN NVL(R1.RCRAPP1_PAR_CASH_AMT, 0)
                + NVL(R4.RCRAPP4_PAR_INV_NET_WORTH, 0)
                + NVL(R4.RCRAPP4_PAR_BUS_NET_WORTH, 0)
                + NVL(R1.RCRAPP1_PAR_CHILD_SUPP, 0)
    WHEN 'I' THEN NVL(R1.RCRAPP1_CASH_AMT, 0)
                + NVL(R4.RCRAPP4_INV_NET_WORTH, 0)
                + NVL(R4.RCRAPP4_BUS_NET_WORTH, 0)
                + NVL(R1.RCRAPP1_CHILD_SUPP, 0)
END <= 50000
;
