desc gurmail;

select * from gurmail where gurmail_letr_code = 'SFRA_2627';

select * from gurmail where gurmail_letr_code = :cde;

select * from gjbprun 
-- where gjbprun_job = 'GLBDATAJ'
where gjbprun_one_up_no = 8575938
;

select * from gjrjlis
-- where gjbprun_job = 'GLBDATAJ'
-- where gjrjlis_one_up_no = 8575938
;

select * from gjbrslt
-- where gjbrslt_one_up_no = 8575938
where gjbrslt_job = 'GLRLETR'
and gjbrslt_status_ind = 'C'
;

select a.owner, a.table_name, column_name, comments
from all_tab_columns a
join all_tab_comments b on b.table_name = a.table_name
where column_name like '%ONE_UP%'
order by owner, table_name;

select * from guroutp 
join guboutp on guroutp_one_up_no = guboutp_one_up_no
    and guboutp_file_number = guroutp_file_number
where guboutp_job = 'GLRLETR'
order by guroutp_one_up_no, guroutp_seq_no
-- where guroutp_one_up_no = 8575936
-- where guroutp_one_up_no = 8575937
-- where guroutp_one_up_no = 8575938
;

select * from guroutp
where guroutp_one_up_no = 8575104;

select * from gurbhis 
-- where gjbprun_job = 'GLBDATAJ'
where gurbhis_one_up_no = 8575938
;

select d.gjbpdef_job, d.gjbpdef_number, d.gjbpdef_desc
from gjbpdef d
where d.gjbpdef_job in ('GLRLETR', 'GLBLSELJ', 'GLBDATAJ')
  and upper(d.gjbpdef_desc) like '%WORD%';


select f.*
from gjbpdft f
where f.gjbpdft_job = 'GLRLETR'
and gjbpdft_jprm_code = '2627_PLUS_DISB'
--   and f.gjbpdft_number = :parm_no;
;
select r.*
from gjbprun r
where r.gjbprun_job = 'GLRLETR'
  and r.gjbprun_number = :parm_no;

select * from gjbpdef 
where gjbpdef_job = 'GLRLETR';

select * from sfs_utility.pbdg_cutoff_dates;

select * from (
select gurmail_pidm, count(*) as cnt from gurmail 
where gurmail_letr_code = 'FA_CL_VERIF'
and gurmail_aidy_code = '2627'
group by gurmail_pidm, gurmail_aidy_code
) where cnt > 1
;

select * from gtvletr where gtvletr;