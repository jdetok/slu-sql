SELECT 'PA3', RORSTAT_PIDM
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
   AND A.SARAPPD_TERM_CODE_ENTRY = 
    (SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY) 
       FROM SARAPPD B
      WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND B.SARAPPD_TERM_CODE_ENTRY = '202510')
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
      WHERE SARADAP_LEVL_CODE = 'GR'
           AND SARADAP_MAJR_CODE_1 = 'PA'
	    AND SARADAP_PIDM = A.SARAPPD_PIDM
		AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
		AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO)))
--AND RORSTAT_APRD_CODE NOT LIKE 'PA3'
 AND RORSTAT_AIDY_CODE            = :AIDY                      
--  AND RORSTAT_PIDM    =:PIDM
;

SELECT 'PA3', RORSTAT_PIDM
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
        AND A.SARAPPD_TERM_CODE_ENTRY = (
            SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY)
            FROM SARAPPD B
            WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
            AND B.SARAPPD_TERM_CODE_ENTRY = '202510'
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
            WHERE SARADAP_LEVL_CODE = 'GR'
            AND SARADAP_MAJR_CODE_1 = 'PA'
            AND SARADAP_PIDM = A.SARAPPD_PIDM
            AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
            AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO
        )
    )
)
AND RORSTAT_AIDY_CODE = :AIDY
-- AND RORSTAT_PIDM = :PIDM
;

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
AND RORSTAT_PIDM = :PIDM

;