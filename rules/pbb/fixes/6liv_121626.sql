-- 001490963
SELECT (
    (case when exists (
        select 1 from SGRSATT b
        where b.SGRSATT_PIDM = a.SGBSTDN_PIDM
        and b.SGRSATT_ATTS_CODE = 'SPSA'
        and b.SGRSATT_TERM_CODE_EFF = (
            select max(z.SGRSATT_TERM_CODE_EFF)
            from SGRSATT z
            where z.SGRSATT_PIDM = b.SGRSATT_PIDM
            and z.SGRSATT_TERM_CODE_EFF <= :PERIOD
        )
    ) then (
        roralgs_amt - (
            select roralgs_amt from roralgs
            where roralgs_aidy_code = :AIDY
            and roralgs_key_1 = 'PBDG'
            and roralgs_key_4 = '5CAF'
        )
    ) else roralgs_amt
    end) / case when (
        exists (
            select 1 from sfrstcr
            where sfrstcr_pidm = a.sgbstdn_pidm
            and sfrstcr_term_code = :PERIOD
            and sfrstcr_ptrm_code in ('PS2', 'S8B')
        ) and not exists (
            select 1 from sfrstcr
            where sfrstcr_pidm = a.sgbstdn_pidm
            and sfrstcr_term_code = :PERIOD
            and sfrstcr_ptrm_code not in ('PS2', 'S8B')
        )
    ) then 2 else 1 end
) as amt
FROM SGBSTDN a
JOIN RORPRST on RORPRST_PIDM = a.SGBSTDN_PIDM
    and RORPRST_PERIOD = :PERIOD
    and RORPRST_XHS <> '2'
JOIN RORALGS on RORALGS_AIDY_CODE = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    and RORALGS_KEY_4 = '6LIV'
    and RORALGS_KEY_2 is null
    and RORALGS_KEY_5 = a.SGBSTDN_LEVL_CODE
    and RORALGS_KEY_6 = a.SGBSTDN_CAMP_CODE
    and RORALGS_KEY_3 = case when RORPRST_XHS = '3' then '1' when RORPRST_XHS in ('1', '4') then '3' end
WHERE a.SGBSTDN_LEVL_CODE = 'UG'
AND a.SGBSTDN_PIDM = :PIDM
AND a.SGBSTDN_CAMP_CODE = 'FR'
and (
    (a.SGBSTDN_STYP_CODE in ('F', '1') and RORPRST_XHS_LOCK_IND = 'Y')
    or (a.SGBSTDN_STYP_CODE not in ('F', '1'))
)
AND a.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = a.SGBSTDN_PIDM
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
    WHERE SARADAP_PIDM = a.SGBSTDN_PIDM
    AND SARADAP_TERM_CODE_ENTRY > a.SGBSTDN_TERM_CODE_EFF 
    AND SARADAP_TERM_CODE_ENTRY <= ('20' || substr(:AIDY, 3, 2) || '20')
    AND SARADAP_PROGRAM_1 <> a.SGBSTDN_PROGRAM_1
)
AND a.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
and not exists (
    select 1
    from tbraccd 
    join tbbdetc on tbbdetc_detail_code = tbraccd_detail_code
        and tbbdetc_type_ind = 'C'
        and tbbdetc_dcat_code = 'HOU'
    where tbraccd_pidm = a.sgbstdn_pidm
    and tbraccd_detail_code not in ('RLAF', 'HCBF', 'HCBS')
    and tbraccd_term_code = :PERIOD
    group by tbraccd_pidm, tbraccd_term_code
    having sum(tbraccd_amount) > 0
)
;

select 1 from sfrstcr
where sfrstcr_pidm = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001490963')
and sfrstcr_term_code = '202710'
and sfrstcr_ptrm_code in ('PS2', 'S8B')
;

 select 1 from SGRSATT b
        where b.SGRSATT_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001490963')
        and b.SGRSATT_ATTS_CODE = 'SPSA'
        and b.SGRSATT_TERM_CODE_EFF = (
            select max(z.SGRSATT_TERM_CODE_EFF)
            from SGRSATT z
            where z.SGRSATT_PIDM = b.SGRSATT_PIDM
            and z.SGRSATT_TERM_CODE_EFF <= :PERIOD
        )
        ;

select * from sgbstdn a where a.SGBSTDN_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001490963')
;

SELECT (
    (case when exists (
        select 1 from SGRSATT b
        where b.SGRSATT_PIDM = a.SGBSTDN_PIDM
        and b.SGRSATT_ATTS_CODE = 'SPSA'
        and b.SGRSATT_TERM_CODE_EFF = (
            select max(z.SGRSATT_TERM_CODE_EFF)
            from SGRSATT z
            where z.SGRSATT_PIDM = b.SGRSATT_PIDM
            and z.SGRSATT_TERM_CODE_EFF <= :PERIOD
        )
    ) then (
        roralgs_amt - (
            select roralgs_amt from roralgs
            where roralgs_aidy_code = :AIDY
            and roralgs_key_1 = 'PBDG'
            and roralgs_key_4 = '5CAF'
        )
    ) else roralgs_amt
    end) / case when (
        exists (
            select 1 from sfrstcr
            where sfrstcr_pidm = a.sgbstdn_pidm
            and sfrstcr_term_code = :PERIOD
            and sfrstcr_ptrm_code in ('PS2', 'S8B')
        ) and not exists (
            select 1 from sfrstcr
            where sfrstcr_pidm = a.sgbstdn_pidm
            and sfrstcr_term_code = :PERIOD
            and sfrstcr_ptrm_code not in ('PS2', 'S8B')
        )
    ) then 2 else 1 end
) as amt
FROM SGBSTDN a
join spriden on spriden_change_ind is null and spriden_pidm = sgbstdn_pidm
JOIN RORPRST on RORPRST_PIDM = a.SGBSTDN_PIDM
    and RORPRST_PERIOD = :PERIOD
    and RORPRST_XHS <> '2'
JOIN RORALGS on RORALGS_AIDY_CODE = :AIDY
    and RORALGS_KEY_1 = 'PBDG'
    and RORALGS_KEY_4 = '6LIV'
    and RORALGS_KEY_2 is null
    and RORALGS_KEY_5 = a.SGBSTDN_LEVL_CODE
    and RORALGS_KEY_6 = a.SGBSTDN_CAMP_CODE
    and RORALGS_KEY_3 = case
        when (
            RORPRST_XHS = '3'
            and (
                a.SGBSTDN_STYP_CODE in ('F', '1')
                and RORPRST_XHS_LOCK_IND = 'Y'
            ) or (
                a.SGBSTDN_STYP_CODE not in ('F', '1')
            )
        ) then '1'
        when (
            RORPRST_XHS in ('1', '4')
            and (
                a.SGBSTDN_STYP_CODE in ('F', '1')
                and RORPRST_XHS_LOCK_IND = 'Y'
            ) or (
                a.SGBSTDN_STYP_CODE not in ('F', '1')
            )
        ) then '3'
    end
WHERE a.SGBSTDN_LEVL_CODE = 'UG'
-- AND a.SGBSTDN_PIDM = :PIDM
AND a.SGBSTDN_CAMP_CODE = 'FR'
AND a.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = a.SGBSTDN_PIDM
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
    WHERE SARADAP_PIDM = a.SGBSTDN_PIDM
    AND SARADAP_TERM_CODE_ENTRY > a.SGBSTDN_TERM_CODE_EFF 
    AND SARADAP_TERM_CODE_ENTRY <= ('20' || substr(:AIDY, 3, 2) || '20')
    AND SARADAP_PROGRAM_1 <> a.SGBSTDN_PROGRAM_1
)
AND a.SGBSTDN_STST_CODE IN  ('AS','IL','P1')
and not exists (
    select 1
    from tbraccd 
    join tbbdetc on tbbdetc_detail_code = tbraccd_detail_code
        and tbbdetc_type_ind = 'C'
        and tbbdetc_dcat_code = 'HOU'
    where tbraccd_pidm = a.sgbstdn_pidm
    and tbraccd_detail_code not in ('RLAF', 'HCBF', 'HCBS')
    and tbraccd_term_code = :PERIOD
    group by tbraccd_pidm, tbraccd_term_code
    having sum(tbraccd_amount) > 0
)
;

--UNDERGRAD MADRID NO SGASTDN
SELECT (RORALGS_AMT + 172) as amt, roralgs_aidy_code
FROM SARADAP X, SARAPPD b, RORALGS, STVAPDC,RBRAPBG
WHERE RORALGS_KEY_1 = 'PBDG'
AND RORALGS_KEY_4 = '6LIV'
AND RORALGS_KEY_3 = '1' 
AND CASE -- level code
    WHEN X.SARADAP_LEVL_CODE = 'UG' THEN 'UG'
END = RORALGS_KEY_5	
AND CASE -- campus code
    WHEN X.SARADAP_CAMP_CODE = 'SP' THEN 'FR'
END = RORALGS_KEY_6
AND X.SARADAP_TERM_CODE_ENTRY = (
    SELECT MAX(Y.SARADAP_TERM_CODE_ENTRY)
    FROM SARADAP Y, ROBINST
    WHERE Y.SARADAP_PIDM = X.SARADAP_PIDM
	AND Y.SARADAP_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
    AND Y.SARADAP_TERM_CODE_ENTRY <= :PERIOD
	AND ROBINST_AIDY_CODE = :AIDY
)
AND b.SARAPPD_SEQ_NO = (
    SELECT MAX (b.SARAPPD_SEQ_NO)
    FROM SARAPPD Y, ROBINST
    WHERE     Y.SARAPPD_PIDM = b.SARAPPD_PIDM
    AND Y.SARAPPD_SEQ_NO < 99
    AND Y.SARAPPD_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
    AND Y.SARAPPD_TERM_CODE_ENTRY <= :PERIOD
    AND ROBINST_AIDY_CODE = :AIDY           
    AND X.SARADAP_APPL_NO = Y.SARAPPD_APPL_NO
)     
AND STVAPDC_INST_ACC_IND = 'Y'
AND STVAPDC_SIGNF_IND = 'Y'		
 
AND RBRAPBG_PBGP_CODE = 'MR'
AND RBRAPBG_RUN_NAME = 'ACTUAL'
AND RBRAPBG_PERIOD = :PERIOD
AND RBRAPBG_PIDM = X.SARADAP_PIDM
 
AND b.SARAPPD_APDC_CODE = STVAPDC_CODE	
AND X.SARADAP_APPL_NO = b.SARAPPD_APPL_NO
AND X.SARADAP_TERM_CODE_ENTRY = b.SARAPPD_TERM_CODE_ENTRY
AND RORALGS_AIDY_CODE = :AIDY
AND X.SARADAP_PIDM = b.SARAPPD_PIDM
AND X.SARADAP_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001533538')
and not exists (
    select 1
    from tbraccd 
    join tbbdetc on tbbdetc_detail_code = tbraccd_detail_code
        and tbbdetc_type_ind = 'C'
        and tbbdetc_dcat_code = 'HOU'
    where tbraccd_pidm = x.saradap_pidm
    and tbraccd_detail_code not in ('RLAF', 'HCBF', 'HCBS')
    and tbraccd_term_code = :PERIOD
    group by tbraccd_pidm, tbraccd_term_code
    having sum(tbraccd_amount) > 0
)
;

--UNDERGRAD MADRID NO SGASTDN
SELECT (RORALGS_AMT + 173) as amt
FROM SARADAP X, SARAPPD b, RORALGS, STVAPDC,RBRAPBG
WHERE RORALGS_KEY_1 = 'PBDG'
AND RORALGS_KEY_4 = '6LIV'
AND RORALGS_KEY_3 = '1' 
and nvl(roralgs_key_2, '~') = case when x.saradap_styp_code = 'T' then 'T' else '~' end
AND CASE -- level code
    WHEN X.SARADAP_LEVL_CODE = 'UG' THEN 'UG'
END = RORALGS_KEY_5	
AND CASE -- campus code
    WHEN X.SARADAP_CAMP_CODE = 'SP' THEN 'FR'
END = RORALGS_KEY_6
AND X.SARADAP_TERM_CODE_ENTRY = (
    SELECT MAX(Y.SARADAP_TERM_CODE_ENTRY)
    FROM SARADAP Y, ROBINST
    WHERE Y.SARADAP_PIDM = X.SARADAP_PIDM
	AND Y.SARADAP_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
    AND Y.SARADAP_TERM_CODE_ENTRY <= :PERIOD
	AND ROBINST_AIDY_CODE = :AIDY
)
AND b.SARAPPD_SEQ_NO = (
    SELECT MAX (b.SARAPPD_SEQ_NO)
    FROM SARAPPD Y, ROBINST
    WHERE     Y.SARAPPD_PIDM = b.SARAPPD_PIDM
    AND Y.SARAPPD_SEQ_NO < 99
    AND Y.SARAPPD_TERM_CODE_ENTRY >= (ROBINST_AIDY_END_YEAR || '00')
    AND Y.SARAPPD_TERM_CODE_ENTRY <= :PERIOD
    AND ROBINST_AIDY_CODE = :AIDY           
    AND X.SARADAP_APPL_NO = Y.SARAPPD_APPL_NO
)     
AND STVAPDC_INST_ACC_IND = 'Y'
AND STVAPDC_SIGNF_IND = 'Y'		
 
AND RBRAPBG_PBGP_CODE = 'MR'
AND RBRAPBG_RUN_NAME = 'ACTUAL'
AND RBRAPBG_PERIOD = :PERIOD
AND RBRAPBG_PIDM = X.SARADAP_PIDM
 
AND b.SARAPPD_APDC_CODE = STVAPDC_CODE	
AND X.SARADAP_APPL_NO = b.SARAPPD_APPL_NO
AND X.SARADAP_TERM_CODE_ENTRY = b.SARAPPD_TERM_CODE_ENTRY
AND RORALGS_AIDY_CODE = :AIDY
AND X.SARADAP_PIDM = b.SARAPPD_PIDM
AND X.SARADAP_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001533538')
and not exists (
    select 1
    from tbraccd 
    join tbbdetc on tbbdetc_detail_code = tbraccd_detail_code
        and tbbdetc_type_ind = 'C'
        and tbbdetc_dcat_code = 'HOU'
    where tbraccd_pidm = x.saradap_pidm
    and tbraccd_detail_code not in ('RLAF', 'HCBF', 'HCBS')
    and tbraccd_term_code = :PERIOD
    group by tbraccd_pidm, tbraccd_term_code
    having sum(tbraccd_amount) > 0
)
;