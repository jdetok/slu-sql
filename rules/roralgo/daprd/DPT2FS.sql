SELECT 'DPT2FS' FROM DUAL,RORSTAT,ROBINST
WHERE (EXISTS
(SELECT 'X'
   FROM SATURN.SGBSTDN E
  WHERE E.SGBSTDN_PIDM = RORSTAT_PIDM
    AND E.SGBSTDN_LEVL_CODE = 'GR'
    AND E.SGBSTDN_COLL_CODE_1 = 'AH'            
    AND E.SGBSTDN_MAJR_CODE_1 = 'PT'
    AND E.SGBSTDN_STST_CODE IN ('AS','P1')
    AND E.SGBSTDN_TERM_CODE_EFF =
     (SELECT MAX(F.SGBSTDN_TERM_CODE_EFF)
        FROM SGBSTDN F 
       WHERE SUBSTR(F.SGBSTDN_TERM_CODE_EFF,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4)
         AND F.SGBSTDN_PIDM = E.SGBSTDN_PIDM))      
AND EXISTS (SELECT 'X'
   FROM SATURN.SGRCHRT G
  WHERE G.SGRCHRT_PIDM = RORSTAT_PIDM
    AND G.SGRCHRT_CHRT_CODE = '2020PT'
    AND G.SGRCHRT_TERM_CODE_EFF =
     (SELECT MAX(H.SGRCHRT_TERM_CODE_EFF)
        FROM SATURN.SGRCHRT H
       WHERE SUBSTR(H.SGRCHRT_TERM_CODE_EFF,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4)
         AND H.SGRCHRT_PIDM = G.SGRCHRT_PIDM)))
AND RORSTAT_AIDY_CODE            = :AIDY                
--  AND RORSTAT_PIDM    =:PIDM
;

SELECT 'DPT2FS'
FROM DUAL, RORSTAT, ROBINST
WHERE (
    EXISTS (
        SELECT 'X'
        FROM SATURN.SGBSTDN E
        WHERE E.SGBSTDN_PIDM = RORSTAT_PIDM
        AND E.SGBSTDN_LEVL_CODE = 'GR'
        AND E.SGBSTDN_COLL_CODE_1 = 'AH'
        AND E.SGBSTDN_MAJR_CODE_1 = 'PT'
        AND E.SGBSTDN_STST_CODE IN ('AS', 'P1')
        AND E.SGBSTDN_TERM_CODE_EFF = (
            SELECT MAX(F.SGBSTDN_TERM_CODE_EFF)

            FROM SGBSTDN F
            WHERE SUBSTR(F.SGBSTDN_TERM_CODE_EFF, 0, 4) <= SUBSTR(ROBINST_AIDY_END_YEAR, 0, 4)
            AND F.SGBSTDN_PIDM = E.SGBSTDN_PIDM
        )
    )
    AND EXISTS (
        SELECT 'X'
        FROM SATURN.SGRCHRT G
        WHERE G.SGRCHRT_PIDM = RORSTAT_PIDM
        AND G.SGRCHRT_CHRT_CODE = '2020PT'
        AND G.SGRCHRT_TERM_CODE_EFF = (
            SELECT MAX(H.SGRCHRT_TERM_CODE_EFF)
            FROM SATURN.SGRCHRT H
            WHERE SUBSTR(H.SGRCHRT_TERM_CODE_EFF, 0, 4) <= SUBSTR(ROBINST_AIDY_END_YEAR, 0, 4)
            AND H.SGRCHRT_PIDM = G.SGRCHRT_PIDM
        )
    )
)
AND RORSTAT_AIDY_CODE = :AIDY
--  AND RORSTAT_PIDM =:PIDM
;

-- REWRITE
-- BEFORE: 0 rows 6 seconds
-- AFTER: 0 rows < 1 second
select 'DPT2FS' from sgbstdn a
join robinst on robinst_aidy_code = :AIDY and robinst_status_ind = 'A'
join sgrchrt b on b.sgrchrt_pidm = a.sgbstdn_pidm
    and b.sgrchrt_chrt_code = '2020PT'
    and b.sgrchrt_term_code_eff = (
        select max(z.sgrchrt_term_code_eff) from sgrchrt z
        where z.sgrchrt_pidm = b.sgrchrt_pidm
        and substr(z.sgrchrt_term_code_eff, 0, 4) <= robinst_aidy_end_year
    )
    and not regexp_like(sgrchrt_term_code_eff, '^\d{6}$') -- prevents error from bad term code
where a.sgbstdn_stst_code in ('AS', 'P1')
and a.sgbstdn_majr_code_1 = 'PT'
and a.sgbstdn_coll_code_1 = 'AH'
and a.sgbstdn_levl_code = 'GR'
and a.sgbstdn_term_code_eff = (
    select max(z.sgbstdn_term_code_eff) from sgbstdn z
    where z.sgbstdn_pidm = a.sgbstdn_pidm
    and substr(z.sgbstdn_term_code_eff, 0, 4) <= robinst_aidy_end_year
)
-- where a.sgbstdn_pidm = :pidm
;
