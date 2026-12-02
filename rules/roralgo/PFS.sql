SELECT 'PFS' FROM DUAL,RORSTAT
WHERE RORSTAT_PGRP_CODE IN ('UG-PS','UG-PSC','UG-PSN')
--AND RORSTAT_APRD_CODE NOT LIKE 'PFS%'
AND RORSTAT_AIDY_CODE            = :AIDY      
-- AND RORSTAT_PIDM    =:PIDM
;

SELECT 'PFS', RORSTAT_PIDM FROM RORSTAT
WHERE RORSTAT_PGRP_CODE IN ('UG-PS', 'UG-PSC', 'UG-PSN')
AND RORSTAT_AIDY_CODE = :AIDY
AND RORSTAT_PIDM = :PIDM
;

select rorstat_pgrp_code from rorstat where rorstat_aidy_code = '2627' and rorstat_pgrp_code like 'UG-P%' group by rorstat_pgrp_code;
