-- timed 11/24/2026 13:57:54: aidy 2627, 75 rows, 2.73 seconds
SELECT RORSTAT_PIDM
  FROM RORSTAT, ROBINST
 WHERE ROBINST_STATUS_IND = 'A'
   AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
   AND (EXISTS
(SELECT 'X'
  FROM SARAPPD A, STVAPDC
 WHERE A.SARAPPD_PIDM = RORSTAT_PIDM
   AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
   AND STVAPDC_SIGNF_IND = 'Y'
   AND A.SARAPPD_TERM_CODE_ENTRY||LPAD(A.SARAPPD_APPL_NO,2,0)||LPAD(A.SARAPPD_SEQ_NO,2,0) = 
    (SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY||LPAD(B.SARAPPD_APPL_NO,2,0)||LPAD(B.SARAPPD_SEQ_NO,2,0)) 
       FROM SARAPPD B
      WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND B.SARAPPD_TERM_CODE_ENTRY IN
                (SELECT SORXREF_EDI_QLFR
                    FROM SORXREF
                WHERE SORXREF_EDI_VALUE = 'ALL_TERMS'
                  AND SORXREF_XLBL_CODE = 'ZSFS_VAR'
                  AND SORXREF_BANNER_VALUE = RORSTAT_AIDY_CODE)
            AND B.SARAPPD_PIDM=RORSTAT_PIDM)
 AND EXISTS 
    (SELECT 'X'
	   FROM SARADAP
      WHERE SARADAP_LEVL_CODE = 'UG'
            AND SARADAP_STYP_CODE IN ('F','T','1')
	    AND SARADAP_PIDM = A.SARAPPD_PIDM
		AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
		AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO))
AND EXISTS
  (SELECT 'X'
     FROM ROBNYUD
	WHERE   ROBNYUD_PIDM                       = RORSTAT_PIDM
	  AND   SUBSTR(ROBNYUD_VALUE_27,0,4)       = '20' || SUBSTR( :AIDY                            ,3,2)

          AND ((ROBNYUD_VALUE_1                    IN ('FACHEX','EXCHNG','REM-ST','REM-CS','SSMFCS' )
	  AND   ROBNYUD_VALUE_3                    > '20' || SUBSTR( :AIDY                               ,1,2) || '20'
          AND   ROBNYUD_VALUE_5                    = 'ACPT')
          OR   (ROBNYUD_VALUE_6                      IN ('FACHEX','EXCHNG','REM-ST','REM-CS','SSMFCS' )
	  AND   ROBNYUD_VALUE_8                    > '20' || SUBSTR( :AIDY                              ,1,2) || '20'
          AND   ROBNYUD_VALUE_10                   = 'ACPT')
           OR (ROBNYUD_VALUE_11                     IN ('FACHEX','EXCHNG','REM-ST','REM-CS','SSMFCS' )
	  AND   ROBNYUD_VALUE_13                   > '20' || SUBSTR( :AIDY                              ,1,2) || '20'
          AND   ROBNYUD_VALUE_15                   = 'ACPT')
           OR (ROBNYUD_VALUE_16                    IN ('FACHEX','EXCHNG','REM-ST','REM-CS','SSMFCS' )
	  AND   ROBNYUD_VALUE_18                   > '20' || SUBSTR( :AIDY                              ,1,2) || '20'
          AND   ROBNYUD_VALUE_20                   = 'ACPT'))))

AND RORSTAT_AIDY_CODE            = :AIDY                                                 
-- AND RORSTAT_PIDM    =:PIDM

;

-- reformatted - same logic and order as above, only whitespace changed
SELECT RORSTAT_PIDM
FROM RORSTAT
JOIN ROBINST ON ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE AND ROBINST_STATUS_IND = 'A'
WHERE RORSTAT_AIDY_CODE = :AIDY
AND RORSTAT_PIDM = :PIDM
AND EXISTS (
    SELECT 1
    FROM SARADAP A
    JOIN SARAPPD B ON B.SARAPPD_PIDM = A.SARADAP_PIDM
        AND B.SARAPPD_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
        AND B.SARAPPD_APPL_NO = A.SARADAP_APPL_NO
    JOIN STVAPDC C ON C.STVAPDC_CODE = B.SARAPPD_APDC_CODE
        AND C.STVAPDC_INST_ACC_IND = 'Y'
        AND C.STVAPDC_SIGNF_IND = 'Y'
    WHERE A.SARADAP_PIDM = RORSTAT_PIDM
    AND A.SARADAP_LEVL_CODE = 'UG'
    AND A.SARADAP_STYP_CODE in ('F', '1', 'T')
    AND A.SARADAP_TERM_CODE_ENTRY = (
        SELECT MAX(Z.SARADAP_TERM_CODE_ENTRY) 
        FROM SARADAP Z
        WHERE Z.SARADAP_PIDM = A.SARADAP_PIDM
        AND SUBSTR(Z.SARADAP_TERM_CODE_ENTRY,0,4) = ROBINST_AIDY_END_YEAR
    )
    AND A.SARADAP_APPL_NO = (
        SELECT MAX(Z.SARADAP_APPL_NO) 
        FROM SARADAP Z
        WHERE Z.SARADAP_PIDM = A.SARADAP_PIDM
        AND Z.SARADAP_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
    )
    AND B.SARAPPD_SEQ_NO = (
        SELECT MAX(Z.SARAPPD_SEQ_NO) 
        FROM SARAPPD Z
        WHERE Z.SARAPPD_PIDM = B.SARAPPD_PIDM
        AND Z.SARAPPD_TERM_CODE_ENTRY = B.SARAPPD_TERM_CODE_ENTRY
        AND Z.SARAPPD_APPL_NO = B.SARAPPD_APPL_NO
    )
)
AND EXISTS (
    select 1
    from robnyud, (select level slot from dual connect by level <= 4) s
    where robnyud_pidm = rorstat_pidm
    and substr(robnyud_value_27, 0, 4) = robinst_aidy_end_year
    and decode(s.slot, 
        1, robnyud_value_1, 
        2, robnyud_value_6, 
        3, robnyud_value_11, 
        4, robnyud_value_16
    ) in ('FACHEX', 'EXCHNG', 'REM-ST', 'REM-CS', 'SSMFCS')
    and decode(s.slot, 
        1, robnyud_value_3, 
        2, robnyud_value_8, 
        3, robnyud_value_13, 
        4, robnyud_value_18
    ) > robinst_aidy_start_year || '20'
    and decode(s.slot, 
        1, robnyud_value_5, 
        2, robnyud_value_10, 
        3, robnyud_value_15, 
        4, robnyud_value_20
    ) = 'ACPT'
)

-- AND EXISTS (
--     select 1 from robnyud
--     unpivot (
--         (code, term, status) for slot in (
--             (robnyud_value_1, robnyud_value_3, robnyud_value_5) as 1,
--             (robnyud_value_6, robnyud_value_8, robnyud_value_10) as 2,
--             (robnyud_value_11, robnyud_value_13, robnyud_value_15) as 3,
--             (robnyud_value_16, robnyud_value_18, robnyud_value_20) as 4
--         )
--     )
--     where robnyud_pidm = rorstat_pidm
--     AND SUBSTR(ROBNYUD_VALUE_27, 0, 4) = robinst_aidy_end_year
--     AND code in ('FACHEX', 'EXCHNG', 'REM-ST', 'REM-CS', 'SSMFCS')
--     AND term > robinst_aidy_start_year || '20'
--     and status = 'ACPT'
-- )
-- AND EXISTS (
--     SELECT 'X'
--     FROM ROBNYUD
--     WHERE ROBNYUD_PIDM = RORSTAT_PIDM
--     AND SUBSTR(ROBNYUD_VALUE_27, 0, 4) = robinst_aidy_end_year
--     AND (
--         (
--             ROBNYUD_VALUE_1 IN ('FACHEX', 'EXCHNG', 'REM-ST', 'REM-CS', 'SSMFCS')
--             AND ROBNYUD_VALUE_3 > robinst_aidy_start_year || '20'
--             AND ROBNYUD_VALUE_5 = 'ACPT'
--         )
--         OR (
--             ROBNYUD_VALUE_6 IN ('FACHEX', 'EXCHNG', 'REM-ST', 'REM-CS', 'SSMFCS')
--             AND ROBNYUD_VALUE_8 > robinst_aidy_start_year || '20'
--             AND ROBNYUD_VALUE_10 = 'ACPT'
--         )
--         OR (
--             ROBNYUD_VALUE_11 IN ('FACHEX', 'EXCHNG', 'REM-ST', 'REM-CS', 'SSMFCS')
--             AND ROBNYUD_VALUE_13 > robinst_aidy_start_year || '20'
--             AND ROBNYUD_VALUE_15 = 'ACPT'
--         )
--         OR (
--             ROBNYUD_VALUE_16 IN ('FACHEX', 'EXCHNG', 'REM-ST', 'REM-CS', 'SSMFCS')
--             AND ROBNYUD_VALUE_18 > robinst_aidy_start_year || '20'
--             AND ROBNYUD_VALUE_20 = 'ACPT'
--         )
--     )
-- )
;
select * from robinst where robinst_aidy_code = '2627';