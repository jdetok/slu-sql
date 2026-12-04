select rokmisc.f_calc_stud_bill_hrs('202720', 1462792, 'N') from dual
;
select spriden_id, spriden_pidm from spriden where spriden_change_ind is null 
and spriden_id in ('001454467', '100006005', '001517628')
;
-- 001454467	1462792
-- 001517628	1526639
-- 100006005	1472950

select * from sgbstdn where sgbstdn_pidm = 1526639;
select * from saradap where saradap_pidm = 1526639;

--GRAD FR CAMPUS ...FALL THROUGH GROUP ENROLLED
-- select * from (
SELECT case 
    when RORALGS_KEY_10 = 'HCOR' then roralgs_amt
    else round(roralgs_amt * nvl(rokmisc.f_calc_stud_bill_hrs(:PERIOD, x.SGBSTDN_PIDM, 'N'), 6))
end as amt
FROM SGBSTDN X
join roralgs on roralgs_aidy_code = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    AND RORALGS_KEY_3 IS NULL
    AND RORALGS_KEY_4 = '1TUI'
    and RORALGS_KEY_5 = X.SGBSTDN_LEVL_CODE
    and RORALGS_KEY_6 = X.SGBSTDN_CAMP_CODE
    AND RORALGS_KEY_7 IS NULL
    AND RORALGS_KEY_8 IS NULL
    AND RORALGS_KEY_9 IS NULL
    AND decode(RORALGS_KEY_10, case 
        when x.sgbstdn_program_1 in ('HDS12', 'AIM11', 'HLIN13') 
            and x.sgbstdn_term_code_admit >= '202710'
        then 'HCOR' 
    end, 1) = 1
    AND RORALGS_KEY_11 IS NULL
    AND RORALGS_KEY_12 IS NULL
WHERE X.SGBSTDN_LEVL_CODE = 'GR'
and X.SGBSTDN_CAMP_CODE = 'FR'
AND X.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
AND X.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF) FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = X.SGBSTDN_PIDM
    AND Y.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
AND x.SGBSTDN_PIDM = :PIDM
;
--GRAD FR CAMPUS ...FALL THROUGH GROUP NOT ENROLLED WITH SGASTDN
SELECT (roralgs_amt * 6)
FROM SGBSTDN X, RORALGS
WHERE RORALGS_KEY_1 = 'PBDG'

AND RORALGS_KEY_4 = '1TUI' -- budget component

AND CASE -- level code
    WHEN X.SGBSTDN_LEVL_CODE = 'GR' THEN 'GR'
END = RORALGS_KEY_5

AND CASE -- campus code
    WHEN X.SGBSTDN_CAMP_CODE = 'FR' THEN 'FR'                   
END = RORALGS_KEY_6
AND RORALGS_KEY_3 IS NULL
AND RORALGS_KEY_7 IS NULL
AND RORALGS_KEY_8 IS NULL
AND RORALGS_KEY_9 IS NULL
AND RORALGS_KEY_10 IS NULL
AND RORALGS_KEY_11 IS NULL
AND RORALGS_KEY_12 IS NULL

-- max sgbstdn term <= passed period
AND X.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = X.SGBSTDN_PIDM
    AND Y.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
AND NOT EXISTS (
    SELECT 1
    FROM SARADAP
    INNER JOIN SARAPPD
        ON SARAPPD_PIDM = SARADAP_PIDM
        AND SARAPPD_APPL_NO = SARADAP_APPL_NO
        AND SARAPPD_TERM_CODE_ENTRY = SARADAP_TERM_CODE_ENTRY
    INNER JOIN STVAPDC
        ON STVAPDC_CODE = SARAPPD_APDC_CODE
        AND STVAPDC_INST_ACC_IND = 'Y'
        AND STVAPDC_SIGNF_IND = 'Y'
    WHERE SARADAP_PIDM = X.SGBSTDN_PIDM
    AND SARADAP_TERM_CODE_ENTRY > X.SGBSTDN_TERM_CODE_EFF 
    AND SARADAP_TERM_CODE_ENTRY <= ('20' || cast(substr(:AIDY, 3, 2) as int) + 1 || '00')
    AND SARADAP_PROGRAM_1 <> X.SGBSTDN_PROGRAM_1
)
AND X.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
-- AND X.SGBSTDN_PIDM = :PIDM
AND RORALGS_AIDY_CODE = :AIDY
--END
;
select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    where a.saradap_pidm = 1472950
    and a.saradap_levl_code = 'GR'
    and a.saradap_camp_code = 'FR'
    and a.saradap_term_code_entry >= '202710'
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



SELECT CASE
    WHEN NVL(ROKMISC.F_CALC_STUD_BILL_HRS(:PERIOD, X.SGBSTDN_PIDM, 'N'), 0) > 0
        THEN round(roralgs_amt * NVL(ROKMISC.F_CALC_STUD_BILL_HRS(:PERIOD, X.SGBSTDN_PIDM, 'N'), 0))
    END as calc_amt
FROM SGBSTDN X
join roralgs on roralgs_aidy_code = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    AND RORALGS_KEY_3 IS NULL
    AND RORALGS_KEY_4 = '1TUI'
    and RORALGS_KEY_5 = X.SGBSTDN_LEVL_CODE
    and RORALGS_KEY_6 = X.SGBSTDN_CAMP_CODE
    AND RORALGS_KEY_7 IS NULL
    AND RORALGS_KEY_8 IS NULL
    AND RORALGS_KEY_9 IS NULL
    AND RORALGS_KEY_10 = 'HCOR_ONLINE'
    AND RORALGS_KEY_11 IS NULL
    AND RORALGS_KEY_12 IS NULL
WHERE X.SGBSTDN_LEVL_CODE = 'GR'
and X.SGBSTDN_CAMP_CODE = 'FR'
and X.SGBSTDN_PROGRAM_1 in ('HDS13', 'AIM12', 'HLIN14')
AND X.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
AND X.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF) FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = X.SGBSTDN_PIDM
    AND Y.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
-- AND X.SGBSTDN_PIDM = :PIDM
;

select saradap_program_1, saradap_levl_code, saradap_camp_code from saradap where saradap_pidm = 1526639;
-- 001454467	1462792
-- 001517628	1526639
-- 100006005	1472950

select * from sgbstdn where sgbstdn_pidm = 1526639;
select * from saradap where saradap_pidm = 1526639;

--GRAD FR CAMPUS ...FALL THROUGH GROUP NOT ENROLLED WITH SGASTDN
SELECT roralgs_amt * 6 as amt
FROM SGBSTDN x
join roralgs on roralgs_aidy_code = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    AND RORALGS_KEY_3 IS NULL
    AND RORALGS_KEY_4 = '1TUI'
    and RORALGS_KEY_5 = X.SGBSTDN_LEVL_CODE
    and RORALGS_KEY_6 = X.SGBSTDN_CAMP_CODE
    AND RORALGS_KEY_7 IS NULL
    AND RORALGS_KEY_8 IS NULL
    AND RORALGS_KEY_9 IS NULL
    AND decode(RORALGS_KEY_10, case when x.sgbstdn_program_1 in ('HDS13', 'AIM12', 'HLIN14') then 'HCOR_ONLINE' end, 1) = 1
    AND RORALGS_KEY_11 IS NULL
    AND RORALGS_KEY_12 IS NULL
WHERE X.SGBSTDN_LEVL_CODE = 'GR'
and X.SGBSTDN_CAMP_CODE = 'FR'
AND X.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
AND X.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = X.SGBSTDN_PIDM
    AND Y.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
AND X.SGBSTDN_PIDM = :PIDM
;
--END
--GRAD FR CAMPUS ...FALL THROUGH GROUP NOT ENROLLED WITH SGASTDN
SELECT (roralgs_amt * 6)
FROM SGBSTDN X, RORALGS
WHERE RORALGS_KEY_1 = 'PBDG'

AND RORALGS_KEY_4 = '1TUI' -- budget component

AND CASE -- level code
    WHEN X.SGBSTDN_LEVL_CODE = 'GR' THEN 'GR'
END = RORALGS_KEY_5

AND CASE -- campus code
    WHEN X.SGBSTDN_CAMP_CODE = 'FR' THEN 'FR'                   
END = RORALGS_KEY_6
AND RORALGS_KEY_3 IS NULL
AND RORALGS_KEY_7 IS NULL
AND RORALGS_KEY_8 IS NULL
AND RORALGS_KEY_9 IS NULL
AND RORALGS_KEY_10 IS NULL
AND RORALGS_KEY_11 IS NULL
AND RORALGS_KEY_12 IS NULL

-- max sgbstdn term <= passed period
AND X.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = X.SGBSTDN_PIDM
    AND Y.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
AND NOT EXISTS (
    SELECT 1
    FROM SARADAP
    INNER JOIN SARAPPD
        ON SARAPPD_PIDM = SARADAP_PIDM
        AND SARAPPD_APPL_NO = SARADAP_APPL_NO
        AND SARAPPD_TERM_CODE_ENTRY = SARADAP_TERM_CODE_ENTRY
    INNER JOIN STVAPDC
        ON STVAPDC_CODE = SARAPPD_APDC_CODE
        AND STVAPDC_INST_ACC_IND = 'Y'
        AND STVAPDC_SIGNF_IND = 'Y'
    WHERE SARADAP_PIDM = X.SGBSTDN_PIDM
    AND SARADAP_TERM_CODE_ENTRY > X.SGBSTDN_TERM_CODE_EFF 
    AND SARADAP_TERM_CODE_ENTRY <= ('20' || cast(substr(:AIDY, 3, 2) as int) + 1 || '00')
    AND SARADAP_PROGRAM_1 <> X.SGBSTDN_PROGRAM_1
)
AND X.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
-- AND X.SGBSTDN_PIDM = :PIDM
AND RORALGS_AIDY_CODE = :AIDY
--END
;

--GRAD FR CAMPUS ...FALL THROUGH GROUP NO SGASTDN
SELECT (roralgs_amt * 6)
FROM SARADAP X, SARAPPD b, RORALGS, STVAPDC
WHERE RORALGS_KEY_1 = 'PBDG'

AND RORALGS_KEY_4 = '1TUI' -- budget component

AND CASE -- level code
    WHEN X.SARADAP_LEVL_CODE = 'GR' THEN 'GR'
END = RORALGS_KEY_5

AND CASE -- campus code
    WHEN X.SARADAP_CAMP_CODE = 'FR' THEN 'FR'                   
END = RORALGS_KEY_6

AND RORALGS_KEY_3 IS NULL
AND RORALGS_KEY_7 IS NULL
AND RORALGS_KEY_8 IS NULL
AND RORALGS_KEY_9 IS NULL
AND RORALGS_KEY_10 IS NULL
AND RORALGS_KEY_11 IS NULL
AND RORALGS_KEY_12 IS NULL

-- max saradap term <= passed period	
AND X.SARADAP_TERM_CODE_ENTRY = (
     SELECT MAX(Y.SARADAP_TERM_CODE_ENTRY)
    FROM SARADAP Y, ROBINST
    WHERE Y.SARADAP_PIDM = X.SARADAP_PIDM
	AND Y.SARADAP_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
    AND Y.SARADAP_TERM_CODE_ENTRY <= :PERIOD
	AND ROBINST_AIDY_CODE = :AIDY
)
--max application decision code sequence number
AND b.SARAPPD_SEQ_NO = (SELECT MAX (b.SARAPPD_SEQ_NO)
	FROM SARAPPD Y, ROBINST
	WHERE     Y.SARAPPD_PIDM = b.SARAPPD_PIDM
	AND Y.SARAPPD_SEQ_NO < 99
	AND Y.SARAPPD_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
	AND Y.SARAPPD_TERM_CODE_ENTRY <= :PERIOD
	AND ROBINST_AIDY_CODE = :AIDY           
	AND X.SARADAP_APPL_NO = Y.SARAPPD_APPL_NO) 

AND STVAPDC_INST_ACC_IND = 'Y'
AND STVAPDC_SIGNF_IND = 'Y'

AND b.SARAPPD_APDC_CODE = STVAPDC_CODE	
AND X.SARADAP_APPL_NO = b.SARAPPD_APPL_NO
AND X.SARADAP_TERM_CODE_ENTRY = b.SARAPPD_TERM_CODE_ENTRY
AND RORALGS_AIDY_CODE = :AIDY
AND b.SARAPPD_PIDM = X.SARADAP_PIDM	
AND X.SARADAP_PIDM = :PIDM
--END
;

--GRAD FR CAMPUS ...FALL THROUGH GROUP NO SGASTDN
SELECT (roralgs_amt * 6)
FROM SARADAP X, SARAPPD b, RORALGS, STVAPDC
WHERE RORALGS_KEY_1 = 'PBDG'

AND RORALGS_KEY_4 = '1TUI' -- budget component

AND CASE -- level code
    WHEN X.SARADAP_LEVL_CODE = 'GR' THEN 'GR'
END = RORALGS_KEY_5

AND CASE -- campus code
    WHEN X.SARADAP_CAMP_CODE = 'FR' THEN 'FR'                   
END = RORALGS_KEY_6

AND RORALGS_KEY_3 IS NULL
AND RORALGS_KEY_7 IS NULL
AND RORALGS_KEY_8 IS NULL
AND RORALGS_KEY_9 IS NULL
AND RORALGS_KEY_10 IS NULL
AND RORALGS_KEY_11 IS NULL
AND RORALGS_KEY_12 IS NULL

-- max saradap term <= passed period	
AND X.SARADAP_TERM_CODE_ENTRY = (
     SELECT MAX(Y.SARADAP_TERM_CODE_ENTRY)
    FROM SARADAP Y, ROBINST
    WHERE Y.SARADAP_PIDM = X.SARADAP_PIDM
	AND Y.SARADAP_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
    AND Y.SARADAP_TERM_CODE_ENTRY <= :PERIOD
	AND ROBINST_AIDY_CODE = :AIDY
)
--max application decision code sequence number
AND b.SARAPPD_SEQ_NO = (SELECT MAX (b.SARAPPD_SEQ_NO)
	FROM SARAPPD Y, ROBINST
	WHERE     Y.SARAPPD_PIDM = b.SARAPPD_PIDM
	AND Y.SARAPPD_SEQ_NO < 99
	AND Y.SARAPPD_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
	AND Y.SARAPPD_TERM_CODE_ENTRY <= :PERIOD
	AND ROBINST_AIDY_CODE = :AIDY           
	AND X.SARADAP_APPL_NO = Y.SARAPPD_APPL_NO) 

AND STVAPDC_INST_ACC_IND = 'Y'
AND STVAPDC_SIGNF_IND = 'Y'

AND b.SARAPPD_APDC_CODE = STVAPDC_CODE	
AND X.SARADAP_APPL_NO = b.SARAPPD_APPL_NO
AND X.SARADAP_TERM_CODE_ENTRY = b.SARAPPD_TERM_CODE_ENTRY
AND RORALGS_AIDY_CODE = :AIDY
AND b.SARAPPD_PIDM = X.SARADAP_PIDM	
-- AND X.SARADAP_PIDM = :PIDM
--END
;

select roralgs_amt * (case when roralgs_key_10 = 'HCOR' then 1 else 6 end) as amt
from saradap a
join sarappd b on a.saradap_pidm = b.sarappd_pidm
    and b.sarappd_appl_no = a.saradap_appl_no
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_signf_ind = 'Y'
    and c.stvapdc_inst_acc_ind = 'Y'
join roralgs on roralgs_aidy_code = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    AND RORALGS_KEY_3 IS NULL
    AND RORALGS_KEY_4 = '1TUI'
    and RORALGS_KEY_5 = a.saradap_levl_code
    and RORALGS_KEY_6 = a.saradap_camp_code
    AND RORALGS_KEY_7 IS NULL
    AND RORALGS_KEY_8 IS NULL
    AND RORALGS_KEY_9 IS NULL
    AND decode(RORALGS_KEY_10, case 
        when a.saradap_program_1 in ('HDS12', 'AIM11', 'HLIN13') 
            and a.saradap_term_code_entry >= '202710'
        then 'HCOR' 
    end, 1) = 1
    AND RORALGS_KEY_11 IS NULL
    AND RORALGS_KEY_12 IS NULL
join robinst on robinst_aidy_code = roralgs_aidy_code and robinst_status_ind = 'A'
where a.saradap_levl_code = 'GR'
and a.saradap_camp_code = 'FR'
and a.saradap_term_code_entry = (
    select max(z.saradap_term_code_entry) from saradap z
    where z.saradap_pidm = a.saradap_pidm
    and z.saradap_term_code_entry between robinst_aidy_end_year || '00' and :PERIOD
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
and a.saradap_pidm = :PIDM
;
-- 001454467	1462792
-- 001517628	1526639
-- 100006005	1472950

-- sequence 320 - GR not enrolled
SELECT RORALGS_AMT
FROM SGBSTDN a, RORALGS
WHERE RORALGS_KEY_1 = 'PBDG'
AND RORALGS_KEY_4 = '2FEE'
AND CASE
    WHEN a.SGBSTDN_LEVL_CODE = 'GR' THEN 'GR'
END = RORALGS_KEY_5
AND RORALGS_KEY_12 = 'FT'
-- sgbstdn term
AND a.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN
    WHERE SGBSTDN_PIDM = a.SGBSTDN_PIDM
    AND SGBSTDN_TERM_CODE_EFF <= :PERIOD
)	
AND NOT EXISTS (
    SELECT 1
    FROM SARADAP
    INNER JOIN SARAPPD
        ON SARAPPD_PIDM = SARADAP_PIDM
        AND SARAPPD_APPL_NO = SARADAP_APPL_NO
        AND SARAPPD_TERM_CODE_ENTRY = SARADAP_TERM_CODE_ENTRY
    INNER JOIN STVAPDC
        ON STVAPDC_CODE = SARAPPD_APDC_CODE
        AND STVAPDC_INST_ACC_IND = 'Y'
        AND STVAPDC_SIGNF_IND = 'Y'
    WHERE SARADAP_PIDM = a.SGBSTDN_PIDM
    AND SARADAP_TERM_CODE_ENTRY > a.SGBSTDN_TERM_CODE_EFF 
    AND SARADAP_TERM_CODE_ENTRY <= ('20' || cast(substr(:AIDY, 3, 2) as int) + 1 || '00')
    AND SARADAP_PROGRAM_1 <> a.SGBSTDN_PROGRAM_1
)
AND a.SGBSTDN_PIDM NOT IN (
    SELECT SGRSATT_PIDM
    FROM SGRSATT
    WHERE SGRSATT_ATTS_CODE IN ('GG2','GG3','GG4','GG5','GG6')
    AND SGRSATT_TERM_CODE_EFF = (
        SELECT MAX(z.SGRSATT_TERM_CODE_EFF)
        FROM SGRSATT z
        WHERE z.SGRSATT_PIDM = SGRSATT_PIDM
        AND z.SGRSATT_TERM_CODE_EFF <= a.SGBSTDN_TERM_CODE_EFF
    )
)
AND a.SGBSTDN_STST_CODE IN  ('AS','IL')
AND RORALGS_AIDY_CODE = :AIDY
AND a.SGBSTDN_PIDM = :PIDM
-- ;
;

SELECT roralgs_amt as amt
FROM SGBSTDN x
join roralgs on roralgs_aidy_code = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    AND RORALGS_KEY_3 IS NULL
    AND RORALGS_KEY_4 = '2FEE'
    and RORALGS_KEY_5 = X.SGBSTDN_LEVL_CODE
    and RORALGS_KEY_6 = X.SGBSTDN_CAMP_CODE
    AND RORALGS_KEY_7 IS NULL
    AND RORALGS_KEY_8 IS NULL
    AND RORALGS_KEY_9 IS NULL
    AND RORALGS_KEY_10 = 'HCOR'
    AND RORALGS_KEY_11 IS NULL
    AND RORALGS_KEY_12 IS NULL
WHERE X.SGBSTDN_LEVL_CODE = 'GR'
and X.SGBSTDN_CAMP_CODE = 'FR'
AND X.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
and x.SGBSTDN_PROGRAM_1 in ('HDS13', 'AIM12', 'HLIN14') 
AND X.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = X.SGBSTDN_PIDM
    AND Y.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
AND X.SGBSTDN_PIDM = :PIDM

;
select roralgs_amt
from saradap a
join sarappd b on a.saradap_pidm = b.sarappd_pidm
    and b.sarappd_appl_no = a.saradap_appl_no
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_signf_ind = 'Y'
    and c.stvapdc_inst_acc_ind = 'Y'
join roralgs on roralgs_aidy_code = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    AND RORALGS_KEY_3 IS NULL
    AND RORALGS_KEY_4 = '2FEE'
    and RORALGS_KEY_5 = a.saradap_levl_code
    and RORALGS_KEY_6 = a.saradap_camp_code
    AND RORALGS_KEY_7 IS NULL
    AND RORALGS_KEY_8 IS NULL
    AND RORALGS_KEY_9 IS NULL
    AND RORALGS_KEY_10 = 'HCOR'
    AND RORALGS_KEY_11 IS NULL
    AND RORALGS_KEY_12 IS NULL
join robinst on robinst_aidy_code = roralgs_aidy_code and robinst_status_ind = 'A'
where a.saradap_levl_code = 'GR'
and a.saradap_camp_code = 'FR'
and a.saradap_program_1 in ('HDS13', 'AIM12', 'HLIN14') 
and a.saradap_term_code_entry = (
    select max(z.saradap_term_code_entry) from saradap z
    where z.saradap_pidm = a.saradap_pidm
    and z.saradap_term_code_entry between robinst_aidy_end_year || '00' and :PERIOD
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
and a.saradap_pidm = :PIDM
;

select rorstat_pell_sched_awd from rorstat where rorstat_pidm = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001538031');

SELECT RCRAPP1_PIDM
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
-- AND RCRAPP1_PIDM = :PIDM  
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

AND RNKNEED.F_CALC_GROSS_NEED(RCRAPP1_PIDM, RCRAPP1_AIDY_CODE) > 80000
;

