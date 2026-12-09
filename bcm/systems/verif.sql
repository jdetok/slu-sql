select * from gurmail a
where a.gurmail_letr_code = 'FA_CL_VERIF'
and a.gurmail_aidy_code = '2627'
and not exists (
    select 1 from gurmail z
    where z.gurmail_pidm = a.gurmail_pidm
    and z.gurmail_letr_code = 'BCM_VERIF'
)
;
