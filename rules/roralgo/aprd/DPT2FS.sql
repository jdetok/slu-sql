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
    AND G.SGRCHRT_CHRT_CODE = '2027PT'
    AND G.SGRCHRT_TERM_CODE_EFF =
     (SELECT MAX(H.SGRCHRT_TERM_CODE_EFF)
        FROM SATURN.SGRCHRT H
       WHERE SUBSTR(H.SGRCHRT_TERM_CODE_EFF,0,4) <= SUBSTR(ROBINST_AIDY_END_YEAR,0,4)
         AND H.SGRCHRT_PIDM = G.SGRCHRT_PIDM)))
--AND RORSTAT_APRD_CODE <> 'DPT2FS'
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
        AND G.SGRCHRT_CHRT_CODE = '2027PT'
        AND G.SGRCHRT_TERM_CODE_EFF = (
            SELECT MAX(H.SGRCHRT_TERM_CODE_EFF)
            FROM SATURN.SGRCHRT H
            WHERE SUBSTR(H.SGRCHRT_TERM_CODE_EFF, 0, 4) <= SUBSTR(ROBINST_AIDY_END_YEAR, 0, 4)
            AND H.SGRCHRT_PIDM = G.SGRCHRT_PIDM
        )
    )
)
--AND RORSTAT_APRD_CODE <> 'DPT2FS'
AND RORSTAT_AIDY_CODE = :AIDY
--  AND RORSTAT_PIDM =:PIDM
;

-- before 195 6
select 'DPT2FS', rorstat_pidm from rorstat
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
where exists (
    select 1 from sgbstdn a
    where a.sgbstdn_pidm = rorstat_pidm
    and a.sgbstdn_stst_code in ('AS', 'IL')
    and a.sgbstdn_levl_code = 'GR'
    and a.sgbstdn_coll_code_1 = 'AH'
    and a.sgbstdn_majr_code_1 = 'PT'
    and a.sgbstdn_term_code_eff = (
        select max(z.sgbstdn_term_code_eff) from sgbstdn z
        where z.sgbstdn_pidm = a.sgbstdn_pidm
        and substr(z.sgbstdn_term_code_eff, 0, 4) <= robinst_aidy_end_year
    )
)
and exists (
    select 1 from sgrchrt a
    where a.sgrchrt_pidm = rorstat_pidm
    and a.sgrchrt_chrt_code = (robinst_aidy_end_year) || 'PT'
    and a.sgrchrt_term_code_eff = (
        select max(z.sgrchrt_term_code_eff) from sgrchrt z
        where z.sgrchrt_pidm = a.sgrchrt_pidm
        and substr(z.sgrchrt_term_code_eff, 0, 4) <= robinst_aidy_end_year
    )
)
AND RORSTAT_AIDY_CODE = :AIDY
AND RORSTAT_PIDM = :PIDM
;
