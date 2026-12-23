select * from saradap
where saradap_pidm = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001542916');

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
-- AND X.SARADAP_PIDM = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001533538')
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
-- rewrite
select (e.roralgs_amt + 173) as amt
from saradap a
join sarappd b on b.sarappd_pidm = a.saradap_pidm
    and b.sarappd_appl_no = a.saradap_appl_no
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_inst_acc_ind = 'Y'
    and c.stvapdc_signf_ind = 'Y'
join rbrapbg d on d.rbrapbg_pidm = a.saradap_pidm
    and d.rbrapbg_pbgp_code = 'MR'
    and d.rbrapbg_run_name = 'ACTUAL'
    and d.rbrapbg_period = :PERIOD
join roralgs e on e.roralgs_aidy_code = :AIDY
    and e.roralgs_key_1 = 'PBDG'
    and e.roralgs_key_3 = '1'
    and e.roralgs_key_4 = '6LIV'
    and nvl(e.roralgs_key_2, '~') = case when a.saradap_styp_code = 'T' then 'T' else '~' end
    and case -- level code
        when a.saradap_levl_code = 'UG' then 'UG'
    end = e.roralgs_key_5
    and case -- campus code
        when a.saradap_camp_code = 'SP' then 'FR'
    end = e.roralgs_key_6
where a.saradap_term_code_entry = (
    select max(z.saradap_term_code_entry) from saradap z
    join robinst r on r.robinst_aidy_code = :AIDY
    where z.saradap_pidm = a.saradap_pidm
    and z.saradap_term_code_entry >= (r.robinst_aidy_end_year || '00')
    and z.saradap_term_code_entry <= :PERIOD
)
and b.sarappd_seq_no = (
    select max(b.sarappd_seq_no) from sarappd z
    join robinst r on r.robinst_aidy_code = :AIDY
    where z.sarappd_pidm = b.sarappd_pidm
    and z.sarappd_appl_no = a.saradap_appl_no
    and z.sarappd_seq_no < 99
    and z.sarappd_term_code_entry >= (r.robinst_aidy_end_year || '00')
    and z.sarappd_term_code_entry <= :PERIOD
)
and not exists (
    select 1 from tbraccd t
    join tbbdetc u on u.tbbdetc_detail_code = t.tbraccd_detail_code
        and u.tbbdetc_type_ind = 'C'
        and u.tbbdetc_dcat_code = 'HOU'
    where t.tbraccd_pidm = a.saradap_pidm
    and t.tbraccd_detail_code not in ('RLAF', 'HCBF', 'HCBS')
    and t.tbraccd_term_code = :PERIOD
    group by t.tbraccd_pidm, t.tbraccd_term_code
    having sum(t.tbraccd_amount) > 0
)
and a.saradap_pidm = :PIDM
;

-- GR PA WITH SGBSTDN
SELECT (RORALGS_AMT / case when (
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
) then 2 else 1 end) as amt
FROM SGBSTDN a
join robinst on robinst_aidy_code = :AIDY and robinst_status_ind = 'A'
join sgrchrt b on b.SGRCHRT_PIDM = a.SGBSTDN_PIDM
    and b.sgrchrt_term_code_eff = (
        select max(z.sgrchrt_term_code_eff) from sgrchrt z
        where z.sgrchrt_pidm = b.sgrchrt_pidm
        and z.sgrchrt_term_code_eff <= :PERIOD
    )
join roralgs on roralgs_aidy_code = :AIDY
    AND RORALGS_KEY_1 = 'PBDG' 
    AND RORALGS_KEY_4 = '9MIS'
    AND RORALGS_KEY_5 = a.SGBSTDN_LEVL_CODE
    AND RORALGS_KEY_9 = a.SGBSTDN_MAJR_CODE_1
    AND RORALGS_KEY_11 = CASE
        WHEN b.SGRCHRT_CHRT_CODE = ('PA' || ROBINST_AIDY_START_YEAR) THEN ('PA' || ROBINST_AIDY_START_YEAR)
        WHEN b.SGRCHRT_CHRT_CODE = ('PA' || ROBINST_AIDY_END_YEAR) THEN ('PA' || ROBINST_AIDY_END_YEAR)
    END
WHERE a.SGBSTDN_STST_CODE IN  ('AS','IL')
AND a.SGBSTDN_LEVL_CODE = 'GR'
AND a.SGBSTDN_MAJR_CODE_1 = 'PA'
AND a.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(z.SGBSTDN_TERM_CODE_EFF) FROM SGBSTDN z
    WHERE z.SGBSTDN_PIDM = a.SGBSTDN_PIDM
    AND z.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
AND NOT EXISTS (
    SELECT 1 FROM SARADAP z
    JOIN SARAPPD y
        ON y.SARAPPD_PIDM = z.SARADAP_PIDM
        AND y.SARAPPD_APPL_NO = z.SARADAP_APPL_NO
        AND y.SARAPPD_TERM_CODE_ENTRY = z.SARADAP_TERM_CODE_ENTRY
    JOIN STVAPDC x
        ON x.STVAPDC_CODE = y.SARAPPD_APDC_CODE
        AND x.STVAPDC_INST_ACC_IND = 'Y'
        AND x.STVAPDC_SIGNF_IND = 'Y'
    WHERE z.SARADAP_PIDM = a.SGBSTDN_PIDM
    and z.saradap_term_code_entry = (
        select max(s.saradap_term_code_entry) from saradap s
        where s.saradap_pidm = z.saradap_pidm
        and s.saradap_term_code_entry between a.SGBSTDN_TERM_CODE_EFF 
            and ('20' || cast(substr(:AIDY, 3, 2) as int) + 1 || '00')
    ) 
    and z.saradap_appl_no = (
        select max(s.saradap_appl_no) from saradap s
        where s.saradap_pidm = z.saradap_pidm
        and s.saradap_term_code_entry = z.saradap_term_code_entry
    )
    and y.sarappd_seq_no = (
        select max(z.sarappd_seq_no) from sarappd z
        where z.sarappd_pidm = y.sarappd_pidm
        and z.sarappd_term_code_entry = y.sarappd_term_code_entry
    )
    AND z.SARADAP_PROGRAM_1 <> a.SGBSTDN_PROGRAM_1
)
AND a.SGBSTDN_PIDM = :PIDM
;

-- UG/GR/PL WITHOUT SGBSTDN
select roralgs_amt
from saradap a
join sarappd b on b.sarappd_pidm = a.saradap_pidm
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
    and b.sarappd_appl_no = a.saradap_appl_no
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_inst_acc_ind = 'Y'
    and c.stvapdc_signf_ind = 'Y'
join robinst on robinst_aidy_code = :AIDY and robinst_status_ind = 'A'
join roralgs on roralgs_aidy_code = :AIDY
    AND RORALGS_KEY_1 = 'PBDG' 
    AND RORALGS_KEY_4 = '9MIS'
    AND RORALGS_KEY_5 = a.saradap_levl_code
where a.saradap_levl_code in ('UG', 'GR', 'PL')
and a.saradap_term_code_entry = (
    select max(z.saradap_term_code_entry) from saradap z
    where z.saradap_pidm = a.saradap_pidm
    and z.saradap_term_code_entry between (robinst_aidy_end_year || '00') and :PERIOD
) 
-- and a.saradap_appl_no = (
--     select max(z.saradap_appl_no) from saradap z
--     where z.saradap_pidm = a.saradap_pidm
--     and z.saradap_term_code_entry = a.saradap_term_code_entry
-- )
and b.sarappd_seq_no = (
    select max(z.sarappd_seq_no) from sarappd z
    where z.sarappd_pidm = b.sarappd_pidm
    and z.sarappd_term_code_entry = b.sarappd_term_code_entry
)
-- and a.saradap_pidm = :PIDM
and saradap_pidm = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001542916');
