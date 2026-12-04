select spriden_id, rcresar_pell_elgbl from rorstat
join spriden on spriden_pidm = rorstat_pidm and spriden_change_ind is null
join rcvedea on rcvedea_pidm = rorstat_pidm and rcvedea_aidy_code = rorstat_aidy_code
join rcresar on rcresar_pidm = rorstat_pidm and rcresar_aidy_code = rorstat_aidy_code
    and rcresar_seq_no = rcvedea_seq_no
    and rcresar_infc_code = rcvedea_infc_code
where rorstat_aidy_code = '2728'
and rcvedea_curr_rec_ind = 'Y'
and rcvedea_infc_code = 'EDE'
and rorstat_appl_rcvd_date is not null
and rcresar_pell_elgbl = 'Y'
order by rorstat_pell_sched_awd asc;

select * from rcvedea;
select * from rcresar;