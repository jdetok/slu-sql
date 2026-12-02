SELECT 'MADFS' FROM DUAL,RORSTAT, RBRAPBG
   WHERE RBRAPBG_PBGP_CODE = 'MR'
        AND RBRAPBG_RUN_NAME = 'ACTUAL'
        AND RORSTAT_PIDM = RBRAPBG_PIDM
        AND RORSTAT_AIDY_CODE = RBRAPBG_AIDY_CODE
--        AND RORSTAT_APRD_CODE NOT LIKE 'MAD%'

AND RORSTAT_AIDY_CODE            = :AIDY      
-- AND RORSTAT_PIDM    =:PIDM
;

select 'MADFS', rorstat_pidm from rorstat
where rorstat_aidy_code = :AIDY
and rorstat_pidm = :PIDM
and exists (
    select 1 from rbrapbg
    where rbrapbg_pidm = rorstat_pidm
    and rbrapbg_pbgp_code = 'MR'
    and rbrapbg_run_name = 'ACTUAL'
    and rbrapbg_aidy_code = rorstat_aidy_code
)
;
