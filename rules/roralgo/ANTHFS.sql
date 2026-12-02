SELECT 'ANTHFS', RORSTAT_PIDM
  FROM RORSTAT, ROBINST
 WHERE ROBINST_STATUS_IND = 'A'
   AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
   AND (EXISTS
(SELECT 'X'
  FROM SARAPPD A, STVAPDC
 WHERE A.SARAPPD_PIDM = RORSTAT_PIDM
   AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
   AND STVAPDC_INST_ACC_IND = 'Y'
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
      WHERE SARADAP_LEVL_CODE = 'GR'
            AND SARADAP_PROGRAM_1 = 'AN11'
	    AND SARADAP_PIDM = A.SARAPPD_PIDM
		AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
		AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO))
	OR (EXISTS
(SELECT 'X'
   FROM SATURN.SGBSTDN E
  WHERE E.SGBSTDN_PIDM = RORSTAT_PIDM
    AND E.SGBSTDN_LEVL_CODE = 'GR'
    AND E.SGBSTDN_STST_CODE IN ('AS', 'IL', 'P1')
    AND E.SGBSTDN_PROGRAM_1 = 'AN11'
    AND E.SGBSTDN_TERM_CODE_EFF =
     (SELECT MAX(F.SGBSTDN_TERM_CODE_EFF)
        FROM SGBSTDN F 
	WHERE SUBSTR(F.SGBSTDN_TERM_CODE_EFF,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4)
         AND F.SGBSTDN_PIDM = E.SGBSTDN_PIDM))
 AND NOT EXISTS (SELECT 'X'
  FROM SARAPPD A, STVAPDC
 WHERE A.SARAPPD_PIDM = RORSTAT_PIDM
   AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
   AND STVAPDC_INST_ACC_IND = 'Y'
   AND STVAPDC_SIGNF_IND = 'Y'
   AND A.SARAPPD_TERM_CODE_ENTRY = 
    (SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY) 
       FROM SARAPPD B
      WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND SUBSTR(B.SARAPPD_TERM_CODE_ENTRY,0,4) >= SUBSTR(ROBINST_AIDY_END_YEAR,0,4))
   AND A.SARAPPD_APPL_NO = 
    (SELECT MAX(C.SARAPPD_APPL_NO) 
       FROM SARAPPD C
      WHERE C.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND C.SARAPPD_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY)
   AND A.SARAPPD_SEQ_NO = 
    (SELECT MAX(D.SARAPPD_SEQ_NO) 
       FROM SARAPPD D
      WHERE D.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND D.SARAPPD_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
	    AND D.SARAPPD_APPL_NO = A.SARAPPD_APPL_NO))))
-- AND RORSTAT_APRD_CODE <> 'ANTHFS'
 AND RORSTAT_AIDY_CODE            = :AIDY                                             
--  AND RORSTAT_PIDM    =:PIDM
;

SELECT 'ANTHFS', RORSTAT_PIDM
FROM RORSTAT, ROBINST
WHERE ROBINST_STATUS_IND = 'A'
AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
AND (
    EXISTS (
        SELECT 'X'
        FROM SARAPPD A, STVAPDC
        WHERE A.SARAPPD_PIDM = RORSTAT_PIDM
        AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
        AND STVAPDC_INST_ACC_IND = 'Y'
        AND STVAPDC_SIGNF_IND = 'Y'
        AND A.SARAPPD_TERM_CODE_ENTRY || LPAD(A.SARAPPD_APPL_NO, 2, 0) || LPAD(A.SARAPPD_SEQ_NO, 2, 0) = (
            SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY || LPAD(B.SARAPPD_APPL_NO, 2, 0) || LPAD(B.SARAPPD_SEQ_NO, 2, 0))
            FROM SARAPPD B
            WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
            AND B.SARAPPD_TERM_CODE_ENTRY IN (
                SELECT SORXREF_EDI_QLFR
                FROM SORXREF
                WHERE SORXREF_EDI_VALUE = 'ALL_TERMS'
                AND SORXREF_XLBL_CODE = 'ZSFS_VAR'
                AND SORXREF_BANNER_VALUE = RORSTAT_AIDY_CODE
            )
            AND B.SARAPPD_PIDM = RORSTAT_PIDM
        )
        AND EXISTS (
            SELECT 'X'
            FROM SARADAP
            WHERE SARADAP_LEVL_CODE = 'GR'
            AND SARADAP_PROGRAM_1 = 'AN11'
            AND SARADAP_PIDM = A.SARAPPD_PIDM
            AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
            AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO
        )
    )
    OR (
        EXISTS (
            SELECT 'X'
            FROM SATURN.SGBSTDN E
            WHERE E.SGBSTDN_PIDM = RORSTAT_PIDM
            AND E.SGBSTDN_LEVL_CODE = 'GR'
            AND E.SGBSTDN_STST_CODE IN ('AS', 'IL', 'P1')
            AND E.SGBSTDN_PROGRAM_1 = 'AN11'
            AND E.SGBSTDN_TERM_CODE_EFF = (
                SELECT MAX(F.SGBSTDN_TERM_CODE_EFF)
                FROM SGBSTDN F
                WHERE SUBSTR(F.SGBSTDN_TERM_CODE_EFF, 0, 4) <= SUBSTR(ROBINST_AIDY_END_YEAR, 0, 4)
                AND F.SGBSTDN_PIDM = E.SGBSTDN_PIDM
            )
        )
        AND NOT EXISTS (
            SELECT 'X'
            FROM SARAPPD A, STVAPDC
            WHERE A.SARAPPD_PIDM = RORSTAT_PIDM
            AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
            AND STVAPDC_INST_ACC_IND = 'Y'
            AND STVAPDC_SIGNF_IND = 'Y'
            AND A.SARAPPD_TERM_CODE_ENTRY = (
                SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY)
                FROM SARAPPD B
                WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
                AND SUBSTR(B.SARAPPD_TERM_CODE_ENTRY, 0, 4) >= SUBSTR(ROBINST_AIDY_END_YEAR, 0, 4)
            )
            AND A.SARAPPD_APPL_NO = (
                SELECT MAX(C.SARAPPD_APPL_NO)
                FROM SARAPPD C
                WHERE C.SARAPPD_PIDM = A.SARAPPD_PIDM
                AND C.SARAPPD_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
            )
            AND A.SARAPPD_SEQ_NO = (
                SELECT MAX(D.SARAPPD_SEQ_NO)
                FROM SARAPPD D
                WHERE D.SARAPPD_PIDM = A.SARAPPD_PIDM
                AND D.SARAPPD_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
                AND D.SARAPPD_APPL_NO = A.SARAPPD_APPL_NO
            )
        )
    )
)
-- AND RORSTAT_APRD_CODE <> 'ANTHFS'
AND RORSTAT_AIDY_CODE = :AIDY
--  AND RORSTAT_PIDM =:PIDM
;


-- BEFORE 27 2.6
-- after 27 0.6
SELECT 'ANTHFS', RORSTAT_PIDM
FROM RORSTAT
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
where rorstat_pidm in ((
    select a.saradap_pidm from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_levl_code = 'GR'
    and a.saradap_program_1 = 'AN11'
    and a.saradap_term_code_entry = (robinst_aidy_end_year - 2) || '00'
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
    join robinst on robinst_aidy_code = :AIDY and robinst_status_ind = 'A'
    where a.sgbstdn_stst_code in ('AS', 'P1', 'IL')
    and a.sgbstdn_program_1 = 'AN11'
    and a.sgbstdn_term_code_eff = (
        select max(z.sgbstdn_term_code_eff) from sgbstdn z
        where z.sgbstdn_pidm = a.sgbstdn_pidm
        and substr(z.sgbstdn_term_code_eff, 0, 4) <= robinst_aidy_end_year
    )
))
AND RORSTAT_AIDY_CODE = :AIDY
AND RORSTAT_PIDM = :PIDM
;
select spriden_id from spriden where spriden_pidm = 947225 and spriden_change_ind is null;