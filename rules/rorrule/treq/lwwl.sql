SELECT DISTINCT RORSTAT_PIDM FROM RORSTAT
WHERE RORSTAT_AIDY_CODE = :AIDY
-- AND RORSTAT_PIDM = :PIDM
AND RORSTAT_PIDM IN (
                      SELECT  DISTINCT B.RORSTAT_PIDM
                      FROM     ROVAY26, RORSTAT B
                      WHERE  ROVAY26_PIDM = B.RORSTAT_PIDM
                      AND        B.RORSTAT_AIDY_CODE    =  :AIDY                                   
                      AND        ROVAY26_LEVL_CODE      =  'PL'
                    --   AND        ROVAY26_APDC_CODE     =  STVAPDC_CODE
                      AND        ROVAY26_APDC_CODE      IN ( 'WL', 'WA')
                      AND        B.RORSTAT_AIDY_CODE = ROVAY26_AIDY_CODE)
                
     
;
select * from rovay26;

-- SELECT owner, object_name, object_type
SELECT *
FROM   all_objects
WHERE  object_name = UPPER('sorlfos')
AND    object_type IN ('TABLE', 'VIEW')

;

-- rewrite
select rorstat_pidm from rorstat
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
where exists (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
    where a.saradap_pidm = rorstat_pidm
    and a.saradap_levl_code = 'PL'
    and b.sarappd_apdc_code in ('WL', 'WA')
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
AND RORSTAT_AIDY_CODE = :AIDY    
AND RORSTAT_PIDM = :PIDM
;

select * from saradap a
join sarappd b on a.saradap_pidm = b.sarappd_pidm
    and b.sarappd_appl_no = a.saradap_appl_no
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
-- where a.saradap_pidm = rorstat_pidm
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
where a.saradap_levl_code = 'PL'
and b.sarappd_apdc_code in ('WL', 'WA')
and a.saradap_term_code_entry = (
    select max(z.saradap_term_code_entry) from saradap z
    where z.saradap_pidm = a.saradap_pidm
    and substr(z.saradap_term_code_entry, 0 , 4) = '2026'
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
;

select * from stvapdc;

select * from sgbstdn where sgbstdn_pidm = (
    select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001359172'
);

select * from saradap where saradap_pidm = (
    select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001359172'
);

select * from stvstst;

SELECT RORSTAT_PIDM
FROM RORSTAT
JOIN ROBINST ON ROBINST_STATUS_IND = 'A' AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
WHERE RORSTAT_AIDY_CODE = :AIDY 
AND RORSTAT_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001359172')
AND EXISTS (
    SELECT 1 FROM SGBSTDN S
    WHERE S.SGBSTDN_PIDM = RORSTAT_PIDM
    AND S.SGBSTDN_STST_CODE NOT IN ('AS', 'IL', 'P1')
    AND S.SGBSTDN_TERM_CODE_EFF = (
        SELECT MAX(Z.SGBSTDN_TERM_CODE_EFF) FROM SGBSTDN Z
        WHERE Z.SGBSTDN_PIDM = S.SGBSTDN_PIDM
        AND SUBSTR(Z.SGBSTDN_TERM_CODE_EFF, 0 , 4) <= ROBINST_AIDY_END_YEAR
    )
)
AND NOT EXISTS (
    SELECT 1 FROM SARADAP A
    JOIN SARAPPD B ON A.SARADAP_PIDM = B.SARAPPD_PIDM
        AND B.SARAPPD_APPL_NO = A.SARADAP_APPL_NO
        AND B.SARAPPD_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
    JOIN STVAPDC C ON C.STVAPDC_CODE = B.SARAPPD_APDC_CODE
        AND C.STVAPDC_SIGNF_IND = 'Y'
        AND C.STVAPDC_INST_ACC_IND = 'Y'
    WHERE A.SARADAP_PIDM = RORSTAT_PIDM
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
;

SELECT DISTINCT(RORSTAT_PIDM)
  FROM RORSTAT,ROBINST
 WHERE ROBINST_STATUS_IND = 'A'
   AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
  AND EXISTS
	(SELECT 'X' 
        FROM SGBSTDN C
       WHERE C.SGBSTDN_PIDM = RORSTAT_PIDM
         AND C.SGBSTDN_DEGC_CODE_1  = 'NO-DEG'
         AND C.SGBSTDN_TERM_CODE_EFF =
          (SELECT MAX(D.SGBSTDN_TERM_CODE_EFF)
             FROM SGBSTDN D 
            WHERE D.SGBSTDN_PIDM = C.SGBSTDN_PIDM
                AND SUBSTR(D.SGBSTDN_TERM_CODE_EFF,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4)))
   AND NOT EXISTS 
         (SELECT 'X'
            FROM SARADAP C
           WHERE SARADAP_PIDM = RORSTAT_PIDM
               AND SARADAP_DEGC_CODE_1 <> 'NO-DEG'
               AND SUBSTR(C.SARADAP_TERM_CODE_ENTRY,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4))
AND RORSTAT_AIDY_CODE = :AIDY         
AND RORSTAT_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001359172')

;

SELECT RORSTAT_PIDM
FROM RORSTAT
JOIN ROBINST ON ROBINST_STATUS_IND = 'A' AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
WHERE RORSTAT_AIDY_CODE = :AIDY 
AND RORSTAT_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001359172')
AND EXISTS (
    SELECT 1 FROM SGBSTDN S
    WHERE S.SGBSTDN_PIDM = RORSTAT_PIDM
    AND S.SGBSTDN_STST_CODE NOT IN ('AS', 'IL', 'P1')
    AND S.SGBSTDN_TERM_CODE_EFF = (
        SELECT MAX(Z.SGBSTDN_TERM_CODE_EFF) FROM SGBSTDN Z
        WHERE Z.SGBSTDN_PIDM = S.SGBSTDN_PIDM
        AND SUBSTR(Z.SGBSTDN_TERM_CODE_EFF, 0 , 4) <= ROBINST_AIDY_END_YEAR
    )
)
AND NOT EXISTS (
    SELECT 1 FROM SARADAP A
    JOIN SARAPPD B ON A.SARADAP_PIDM = B.SARAPPD_PIDM
        AND B.SARAPPD_APPL_NO = A.SARADAP_APPL_NO
        AND B.SARAPPD_TERM_CODE_ENTRY = A.SARADAP_TERM_CODE_ENTRY
    JOIN STVAPDC C ON C.STVAPDC_CODE = B.SARAPPD_APDC_CODE
        AND C.STVAPDC_SIGNF_IND = 'Y'
        AND C.STVAPDC_INST_ACC_IND = 'Y'
    WHERE A.SARADAP_PIDM = RORSTAT_PIDM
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
;

SELECT RORSTAT_PIDM
  FROM RORSTAT,ROBINST
 WHERE ROBINST_STATUS_IND = 'A'
   AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
  AND EXISTS
	(SELECT 'X' 
        FROM SGBSTDN C
       WHERE C.SGBSTDN_PIDM = RORSTAT_PIDM
         AND C.SGBSTDN_DEGC_CODE_1  = 'NO-DEG'
         AND C.SGBSTDN_TERM_CODE_EFF =
          (SELECT MAX(D.SGBSTDN_TERM_CODE_EFF)
             FROM SGBSTDN D 
            WHERE D.SGBSTDN_PIDM = C.SGBSTDN_PIDM
                AND SUBSTR(D.SGBSTDN_TERM_CODE_EFF,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4)))
   AND NOT EXISTS 
         (SELECT 'X'
            FROM SARADAP C
           WHERE SARADAP_PIDM = RORSTAT_PIDM
               AND SARADAP_DEGC_CODE_1 <> 'NO-DEG'
               AND SUBSTR(C.SARADAP_TERM_CODE_ENTRY,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4))
AND RORSTAT_AIDY_CODE = :AIDY         
AND RORSTAT_PIDM =:PIDM

;

SELECT RORSTAT_PIDM FROM RORSTAT
JOIN ROBINST ON ROBINST_STATUS_IND = 'A' AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
WHERE RORSTAT_AIDY_CODE = :AIDY 
AND RORSTAT_PIDM = :PIDM
AND EXISTS (
    SELECT 1 FROM SGBSTDN C
    WHERE C.SGBSTDN_PIDM = RORSTAT_PIDM
    and c.sgbstdn_stst_code in ('AS', 'P1', 'IL')
    AND C.SGBSTDN_DEGC_CODE_1 = 'NO-DEG'
    AND C.SGBSTDN_TERM_CODE_EFF = (
        SELECT MAX(D.SGBSTDN_TERM_CODE_EFF) FROM SGBSTDN D 
        WHERE D.SGBSTDN_PIDM = C.SGBSTDN_PIDM
        AND SUBSTR(D.SGBSTDN_TERM_CODE_EFF,0,4) <= ROBINST_AIDY_END_YEAR
    )
)
AND NOT EXISTS (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_pidm = rorstat_pidm
    and a.saradap_degc_code_1 <> 'NO-DEG'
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
;