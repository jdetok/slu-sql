select
    spriden_id,
    spriden_last_name || ', ' || spriden_first_name as name,
    rcrapp1_degree_by_july,
    rcvedea_workforce_program
from rcrapp1
join rcvedea on rcvedea_pidm = rcrapp1_pidm 
    and rcvedea_aidy_code = rcrapp1_aidy_code
    and rcvedea_infc_code = rcrapp1_infc_code
    and rcvedea_seq_no = rcrapp1_seq_no
join spriden on spriden_pidm = rcrapp1_pidm and spriden_change_ind is null
where rcrapp1_aidy_code = '2627'
and rcrapp1_infc_code = 'EDE'
and rcrapp1_curr_rec_ind = 'Y'
and (
    rcrapp1_degree_by_july = '1'
    or rcvedea_workforce_program = '1'
)
; 
desc rcrapp1;
desc rcvedea;

select distinct rcvedea_workforce_program
from rcvedea
where rcvedea_aidy_code = '2627'
and rcvedea_infc_code = 'EDE'
and rcvedea_curr_rec_ind = 'Y'
;

select * from rorstat where rorstat_aidy_code = '2728'
and rorstat_pckg_comp_date is not null
and rorstat_pgrp_code is not null
;