SELECT 'EMIBFS' FROM DUAL, spriden z
WHERE z.spriden_pidm in
(SELECT SPRIDEN_PIDM
  FROM SPRIDEN, ROBINST
 WHERE ROBINST_STATUS_IND = 'A'
   AND (EXISTS
(SELECT 'X'
  FROM SARAPPD A, STVAPDC
 WHERE A.SARAPPD_PIDM = SPRIDEN_PIDM
   AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
   AND STVAPDC_INST_ACC_IND = 'Y'
   AND A.SARAPPD_TERM_CODE_ENTRY = 
    (SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY) 
       FROM SARAPPD B
      WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND SUBSTR(B.SARAPPD_TERM_CODE_ENTRY,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4))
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
	    AND D.SARAPPD_APPL_NO = A.SARAPPD_APPL_NO)
   AND EXISTS 
    (SELECT 'X'
	   FROM SARADAP
      WHERE SARADAP_LEVL_CODE = 'PB' 
           AND SARADAP_MAJR_CODE_1 IN ('INTB')
	    AND SARADAP_PIDM = A.SARAPPD_PIDM
		AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
		AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO))
	OR (EXISTS
(SELECT 'X'
   FROM SATURN.SGBSTDN E
  WHERE E.SGBSTDN_PIDM = SPRIDEN_PIDM
    AND E.SGBSTDN_LEVL_CODE IN ('PB','GR')
    AND E.SGBSTDN_MAJR_CODE_1 = 'INTB'
    AND E.SGBSTDN_STST_CODE IN ('AS','PI')
    AND E.SGBSTDN_TERM_CODE_EFF =
     (SELECT MAX(F.SGBSTDN_TERM_CODE_EFF)
        FROM SGBSTDN F 
       WHERE SUBSTR(F.SGBSTDN_TERM_CODE_EFF,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4)
         AND F.SGBSTDN_PIDM = E.SGBSTDN_PIDM))
 AND NOT EXISTS (SELECT 'X'
  FROM SARAPPD A, STVAPDC
 WHERE A.SARAPPD_PIDM = SPRIDEN_PIDM
   AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
   AND STVAPDC_INST_ACC_IND = 'Y'
   AND A.SARAPPD_TERM_CODE_ENTRY = 
    (SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY) 
       FROM SARAPPD B
      WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND SUBSTR(B.SARAPPD_TERM_CODE_ENTRY,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4))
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
 AND ROBINST_AIDY_CODE            = :AIDY      
AND SPRIDEN_PIDM    = z.spriden_pidm )
and z.spriden_change_ind is null
-- and z.spriden_pidm = :PIDM
;

SELECT 'EMIBFS'
FROM DUAL, spriden z
WHERE z.spriden_pidm IN (
    SELECT SPRIDEN_PIDM
    FROM SPRIDEN, ROBINST
    WHERE ROBINST_STATUS_IND = 'A'
    AND (
        EXISTS (
            SELECT 'X'
            FROM SARAPPD A, STVAPDC
            WHERE A.SARAPPD_PIDM = SPRIDEN_PIDM
            AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
            AND STVAPDC_INST_ACC_IND = 'Y'
            AND A.SARAPPD_TERM_CODE_ENTRY = (
                SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY)
                FROM SARAPPD B
                WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
                AND SUBSTR(B.SARAPPD_TERM_CODE_ENTRY, 0, 4) <= SUBSTR(ROBINST_AIDY_END_YEAR, 0, 4)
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
            AND EXISTS (
                SELECT 'X'
                FROM SARADAP
                WHERE SARADAP_LEVL_CODE = 'PB'
                AND SARADAP_MAJR_CODE_1 IN ('INTB')
                AND SARADAP_PIDM = A.SARAPPD_PIDM
                AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
                AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO
            )
        )
        OR (
            EXISTS (
                SELECT 'X'
                FROM SATURN.SGBSTDN E
                WHERE E.SGBSTDN_PIDM = SPRIDEN_PIDM
                AND E.SGBSTDN_LEVL_CODE IN ('PB', 'GR')
                AND E.SGBSTDN_MAJR_CODE_1 = 'INTB'
                AND E.SGBSTDN_STST_CODE IN ('AS', 'PI')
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
                WHERE A.SARAPPD_PIDM = SPRIDEN_PIDM
                AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
                AND STVAPDC_INST_ACC_IND = 'Y'
                AND A.SARAPPD_TERM_CODE_ENTRY = (
                    SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY)
                    FROM SARAPPD B
                    WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
                    AND SUBSTR(B.SARAPPD_TERM_CODE_ENTRY, 0, 4) <= SUBSTR(ROBINST_AIDY_END_YEAR, 0, 4)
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
    AND ROBINST_AIDY_CODE = :AIDY
    AND SPRIDEN_PIDM = z.spriden_pidm
)
AND z.spriden_change_ind IS NULL
-- AND z.spriden_pidm = :PIDM
;

-- REWRITE
-- BEFORE 287 rows 18 seconds
-- AFTER 25 rows 1.5 seconds
select 'EMIBFS'
from ((
    select a.saradap_pidm as pidm from saradap a
    join robinst on robinst_aidy_code = :AIDY and robinst_status_ind = 'A'
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_majr_code_1 = 'INTB'
    and a.saradap_levl_code in ('PB', 'GR')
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
) union (
    select a.sgbstdn_pidm as pidm from sgbstdn a
    join robinst on robinst_aidy_code = :AIDY and robinst_status_ind = 'A'
    where a.sgbstdn_stst_code in ('AS', 'P1')
    and a.sgbstdn_majr_code_1 = 'INTB'
    and a.sgbstdn_levl_code in ('PB', 'GR')
    and a.sgbstdn_term_code_eff = (
        select max(z.sgbstdn_term_code_eff) from sgbstdn z
        where z.sgbstdn_pidm = a.sgbstdn_pidm
        and substr(z.sgbstdn_term_code_eff, 0, 4) <= robinst_aidy_end_year
    )
)) a
-- where a.pidm = :PIDM
;
select * from rorstat
-- where rorstat_aidy_code = '2627'
where rorstat_aprd_code = 'GRBFS'
order by rorstat_aidy_code desc
;