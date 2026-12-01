select * from (
select spriden_id, case
    when nvl(rokmisc.f_calc_stud_bill_hrs(:PERIOD, x.sgbstdn_pidm, 'N'), 0) > 0
    then case when (b.sgrsatt_atts_code is not null or c.sgrchrt_chrt_code is not null)
        then round(roralgs_amt * nvl(rokmisc.f_calc_stud_bill_hrs(:PERIOD, x.sgbstdn_pidm, 'N'), 0) * 0.85)
        else round(roralgs_amt * nvl(rokmisc.f_calc_stud_bill_hrs(:PERIOD, x.sgbstdn_pidm, 'N'), 0))
    end
end as calc_amt, sgrsatt_atts_code, sgrchrt_chrt_code
from sgbstdn x 
join spriden on spriden_pidm = x.sgbstdn_pidm and spriden_change_ind  is null
left join sgrsatt b on b.sgrsatt_pidm = x.sgbstdn_pidm
    and b.sgrsatt_term_code_eff = (
        select max(y.sgrsatt_term_code_eff)
        from sgrsatt y
        where y.sgrsatt_term_code_eff <= :PERIOD
        and y.sgrsatt_pidm =  b.sgrsatt_pidm
    )
    and sgrsatt_atts_code in ('PS15') 
left join sgrchrt c on c.sgrchrt_pidm = x.sgbstdn_pidm
    and c.sgrchrt_chrt_code like 'PS%'
    and c.sgrchrt_term_code_eff = (
        select max(z.sgrchrt_term_code_eff) from sgrchrt z
        where z.sgrchrt_pidm = c.sgrchrt_pidm
        and z.sgrchrt_term_code_eff <= :PERIOD
    )
join roralgs on roralgs_aidy_code = :AIDY
    and roralgs_key_1 = 'PBDG'
    and roralgs_key_4 = '1TUI'
    and roralgs_key_5 = x.sgbstdn_levl_code
    and roralgs_key_6 = x.sgbstdn_camp_code
    and roralgs_key_7 = x.sgbstdn_coll_code_1
    and roralgs_key_9 is null
    and roralgs_key_10 is null
    and roralgs_key_11 is null
where x.sgbstdn_levl_code = 'GR'
and x.sgbstdn_camp_code = 'FR'
and x.sgbstdn_coll_code_1 = 'PS'
and x.sgbstdn_stst_code in  ('AS','IL','P1')
and x.sgbstdn_term_code_eff = (
    select max(y.sgbstdn_term_code_eff)
    from sgbstdn y
    where y.sgbstdn_pidm = x.sgbstdn_pidm
    and y.sgbstdn_term_code_eff <= :PERIOD
)
and not exists (
    select 1 from sgrsatt z
    where z.sgrsatt_pidm = x.sgbstdn_pidm
    and z.sgrsatt_term_code_eff = (
        select max(y.sgrsatt_term_code_eff) from sgrsatt y
        where y.sgrsatt_term_code_eff <= :PERIOD
        and y.sgrsatt_pidm = z.sgrsatt_pidm
    )
    and z.sgrsatt_atts_code like 'GG%'
)
-- and x.sgbstdn_pidm = :PIDM
-- and x.sgbstdn_pidm = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001454156')
) where calc_amt is not null
;
select * from sgrsatt where sgrsatt_pidm = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '000846401');


select case when (b.sgrsatt_atts_code is not null or c.sgrchrt_chrt_code is not null)
    then round((roralgs_amt * 12) * 0.85) else round(roralgs_amt * 12)
end as calc_amt
from sgbstdn x 
left join sgrsatt b on b.sgrsatt_pidm = x.sgbstdn_pidm
    and b.sgrsatt_term_code_eff = (
        select max(y.sgrsatt_term_code_eff)
        from sgrsatt y
        where y.sgrsatt_term_code_eff <= :PERIOD
        and y.sgrsatt_pidm =  b.sgrsatt_pidm
    )
    and sgrsatt_atts_code in ('PS15')
left join sgrchrt c on c.sgrchrt_pidm = x.sgbstdn_pidm
    and c.sgrchrt_chrt_code like 'PS%'
    and c.sgrchrt_term_code_eff = (
        select max(z.sgrchrt_term_code_eff) from sgrchrt z
        where z.sgrchrt_pidm = c.sgrchrt_pidm
        and z.sgrchrt_term_code_eff <= :PERIOD
    )
join roralgs on roralgs_aidy_code = :AIDY
    and roralgs_key_1 = 'PBDG'
    and roralgs_key_4 = '1TUI'
    and roralgs_key_5 = x.sgbstdn_levl_code
    and roralgs_key_6 = x.sgbstdn_camp_code
    and roralgs_key_7 = x.sgbstdn_coll_code_1
    and roralgs_key_9 is null
    and roralgs_key_10 is null
    and roralgs_key_11 is null
where x.sgbstdn_levl_code = 'GR'
and x.sgbstdn_camp_code = 'FR'
and x.sgbstdn_coll_code_1 = 'PS'
and x.sgbstdn_stst_code in  ('AS','IL','P1')
and x.sgbstdn_term_code_eff = (
    select max(y.sgbstdn_term_code_eff)
    from sgbstdn y
    where y.sgbstdn_pidm = x.sgbstdn_pidm
    and y.sgbstdn_term_code_eff <= :PERIOD
)
and not exists (
    select 1 from sgrsatt z
    where z.sgrsatt_pidm = x.sgbstdn_pidm
    and z.sgrsatt_term_code_eff = (
        select max(y.sgrsatt_term_code_eff) from sgrsatt y
        where y.sgrsatt_term_code_eff <= :PERIOD
        and y.sgrsatt_pidm = z.sgrsatt_pidm
    )
    and z.sgrsatt_atts_code like 'GG%'
)
-- and x.sgbstdn_pidm = (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001454156')
;

select case when (d.saraatt_atts_code is not null or e.sarchrt_chrt_code is not null)
    then round((roralgs_amt * 12) * 0.85) else round(roralgs_amt * 12)
end as calc_amt
from saradap a
join sarappd b on b.sarappd_pidm = a.saradap_pidm
    and b.sarappd_term_code_entry = a.saradap_term_code_entry
    and b.sarappd_appl_no = a.saradap_appl_no
join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_inst_acc_ind = 'Y'
    and c.stvapdc_signf_ind = 'Y'
left join saraatt d on d.saraatt_pidm = a.saradap_pidm
    and d.saraatt_term_code = (
        select max(y.saraatt_term_code)
        from saraatt y
        where y.saraatt_term_code <= :PERIOD
        and y.saraatt_pidm =  d.saraatt_pidm
    )
    and d.saraatt_atts_code in ('PS15')
left join sarchrt e on e.sarchrt_pidm = a.saradap_pidm    
    and e.sarchrt_chrt_code like 'PS%'
    and e.sarchrt_term_code_entry = (
        select max(z.sarchrt_term_code_entry) from sarchrt z
        where z.sarchrt_pidm = e.sarchrt_pidm
        and z.sarchrt_term_code_entry <= :PERIOD
    )
join roralgs on roralgs_aidy_code = :AIDY 
    and roralgs_key_1 = 'PBDG'
    and roralgs_key_4 = '1TUI'
    and roralgs_key_5 = a.saradap_levl_code
    and roralgs_key_6 = a.saradap_camp_code
    and roralgs_key_7 = a.saradap_coll_code_1
    and roralgs_key_9 is null
    and roralgs_key_10 is null
    and roralgs_key_11 is null
join robinst r on r.robinst_aidy_code = :AIDY and r.robinst_status_ind = 'A'
where a.saradap_term_code_entry = (
    select max(z.saradap_term_code_entry)
    from saradap z
    where z.saradap_pidm = a.saradap_pidm
    and z.saradap_term_code_entry between r.robinst_aidy_end_year || '10' and :PERIOD
)
and a.saradap_appl_no = (
    select max(z.saradap_appl_no) from saradap z
    where z.saradap_pidm = a.saradap_pidm
    and z.saradap_term_code_entry = a.saradap_term_code_entry
)
and b.sarappd_seq_no = (
    select max(z.sarappd_seq_no)
    from sarappd z
    where z.sarappd_pidm = b.sarappd_pidm
    and z.sarappd_appl_no = b.sarappd_appl_no
    and z.sarappd_term_code_entry = b.sarappd_term_code_entry
)
and a.saradap_levl_code = 'GR'
and a.saradap_coll_code_1 = 'PS'
and a.saradap_camp_code = 'FR'
and not exists (
    select 1 from saraatt z
    where z.saraatt_pidm = a.saradap_pidm
    and z.saraatt_term_code = (
        select max(y.saraatt_term_code) from saraatt y
        where y.saraatt_term_code <= :PERIOD
        and y.saraatt_pidm = z.saraatt_pidm
    )
    and z.saraatt_atts_code like 'GG%'
)
and a.saradap_pidm = :PIDM
;

--GRAD SE, BA, PS, G% ATTRIBUTES WITH SGASTDN
--DON'T NEED SEQUENCE FOR ENROLLED SINCE IT'S ALWAYS A FLAT RATE
SELECT RORALGS_AMT
FROM SGBSTDN X, SGRSATT b, RORALGS
WHERE RORALGS_KEY_1 = 'PBDG'

AND RORALGS_KEY_4 = '1TUI' -- budget component

AND CASE -- level code
    WHEN X.SGBSTDN_LEVL_CODE = 'GR' THEN 'GR'
END = RORALGS_KEY_5

AND CASE -- campus code
    WHEN X.SGBSTDN_CAMP_CODE = 'FR' THEN 'FR'
END = RORALGS_KEY_6

AND CASE -- college code
    WHEN X.SGBSTDN_COLL_CODE_1 = 'SE' THEN 'SE'
    WHEN X.SGBSTDN_COLL_CODE_1 = 'BA' THEN 'BA'
	WHEN X.SGBSTDN_COLL_CODE_1 = 'PS' THEN 'PS'
END = RORALGS_KEY_7

AND CASE -- cohort code
    WHEN b.SGRSATT_ATTS_CODE = 'GG2' THEN 'GG2'
    WHEN b.SGRSATT_ATTS_CODE = 'GG3' THEN 'GG3'
	WHEN b.SGRSATT_ATTS_CODE = 'GG4' THEN 'GG4'
	WHEN b.SGRSATT_ATTS_CODE = 'GG5' THEN 'GG5'
	WHEN b.SGRSATT_ATTS_CODE = 'GGI2' THEN 'GGI2'
	WHEN b.SGRSATT_ATTS_CODE = 'GGI3' THEN 'GGI3'
	WHEN b.SGRSATT_ATTS_CODE = 'PS15' THEN 'PS15' -- for sps added 5/19
END = RORALGS_KEY_10

-- max sgbstdn term <= passed period
AND X.SGBSTDN_TERM_CODE_EFF = (
    SELECT MAX(Y.SGBSTDN_TERM_CODE_EFF)
    FROM SGBSTDN Y
    WHERE Y.SGBSTDN_PIDM = X.SGBSTDN_PIDM
    AND Y.SGBSTDN_TERM_CODE_EFF <= :PERIOD
)
	--max attribute term <= passed term
AND b.SGRSATT_TERM_CODE_EFF = (
SELECT MAX(Y.SGRSATT_TERM_CODE_EFF)
    FROM SGRSATT Y
    WHERE Y.SGRSATT_TERM_CODE_EFF <= :PERIOD
	AND b.SGRSATT_PIDM =  Y.SGRSATT_PIDM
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
AND X.SGBSTDN_PIDM = b.SGRSATT_PIDM
AND RORALGS_AIDY_CODE = :AIDY
AND X.SGBSTDN_PIDM =  (select spriden_pidm from spriden where spriden_change_ind is null and spriden_id = '001454156')

;
--END