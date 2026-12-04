select 
    b.spriden_id as bid,
    b.spriden_last_name || ', ' || b.spriden_first_name as name,
    rprawrd_aidy_code as aidy,
    case when exists (
        select 1 from shrdgmr
        where shrdgmr_pidm = a.sgbstdn_pidm
        and shrdgmr_levl_code = a.sgbstdn_levl_code
        and shrdgmr_degc_code = a.sgbstdn_degc_code_1
        and shrdgmr_degs_code = 'AW'
    ) then 'Y' else 'N' end as graduated,
    case when rokmisc.f_calc_stud_bill_hrs('202710', rprawrd_pidm, 'N') > 0 then 'Y' else 'N' end as regd_202710,
    round(g.shrlgpa_gpa, 3) as gpa,
    l.spriden_id as lender_code,
    l.spriden_last_name as lender,
    rprawrd_accept_amt as acpt,
    rprawrd_paid_amt as paid,
    c.stvcoll_desc as college,
    p.smrprle_program_desc as program
from rprawrd
join spriden b on b.spriden_pidm = rprawrd_pidm and b.spriden_change_ind is null
join robinst on robinst_aidy_code = rprawrd_aidy_code and robinst_status_ind = 'A'
join sgbstdn a on a.sgbstdn_pidm = rprawrd_pidm
    and a.sgbstdn_stst_code in ('AS', 'IL', 'P1')
    and a.sgbstdn_term_code_eff = (
        select max(z.sgbstdn_term_code_eff) from sgbstdn z
        where z.sgbstdn_pidm = a.sgbstdn_pidm
        and substr(z.sgbstdn_term_code_eff, 0 , 4) <= robinst_aidy_end_year
    )
join stvcoll c on c.stvcoll_code = a.sgbstdn_coll_code_1
join smrprle p on p.smrprle_program = a.sgbstdn_program_1 
    and p.smrprle_levl_code = a.sgbstdn_levl_code
    and p.smrprle_curr_ind = 'Y'
join shrlgpa g on g.shrlgpa_pidm = rprawrd_pidm
    and g.shrlgpa_levl_code = a.sgbstdn_levl_code
    and shrlgpa_gpa_type_ind = 'O'
join rprlapp on rprlapp_pidm = rprawrd_pidm
    and rprlapp_aidy_code = rprawrd_aidy_code
    and rprlapp_fund_code = rprawrd_fund_code
join spriden l on l.spriden_pidm = rprlapp_lender_pidm and l.spriden_change_ind is null
where rprawrd_aidy_code in ('2526', '2627')
and rprawrd_fund_code = 'ALTERN'
and rprawrd_paid_amt > 0
and l.spriden_id in ('850001', '850002')
order by rprawrd_aidy_code
;

select * from smrprle;
select * from shrdgmr;
select * from shrlgpa;
select * from rprlapp;
