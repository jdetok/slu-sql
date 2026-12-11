select 
    spriden_id as bid,
    spriden_last_name || ', ' || spriden_first_name as name,
    robnyud_value_27,
    rorstat_tgrp_code,
    rorstat_pgrp_code,
    robnyud_value_28,
    robnyud_value_23,
    robnyud_value_37
from rorstat
join robnyud on robnyud_pidm = rorstat_pidm
join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
join spriden on spriden_pidm = robnyud_pidm and spriden_change_ind is null
where rorstat_aidy_code = '" & aidy & "'
and robnyud_value_28 is not null
and substr(robnyud_value_27, 0, 4) = to_char(robinst_aidy_end_year)
and not exists (
    select 1 from rprawrd
    where rprawrd_pidm = robnyud_pidm
    and rprawrd_aidy_code = robinst_aidy_code
    and rprawrd_accept_amt > 0
)
;

-- where rorstat_aidy_code = :aidy