select a.sgbstdn_pidm
from sgbstdn a
join rorstat b
    on b.rorstat_pidm = a.sgbstdn_pidm
    and b.rorstat_aidy_code = '2627'
    and b.rorstat_appl_rcvd_date is not null
join sfrthst c
on c.sfrthst_pidm = a.sgbstdn_pidm
and c.sfrthst_term_code = '202720'
and c.sfrthst_tmst_date = (
    select max(z.sfrthst_tmst_date)
    from sfrthst z
    where z.sfrthst_pidm = c.sfrthst_pidm
    and z.sfrthst_term_code = c.sfrthst_term_code
)
where a.sgbstdn_stst_code in ('AS', 'IL', 'P1')
and a.sgbstdn_levl_code <> 'PL'
and a.sgbstdn_term_code_eff = (
    select max(z.sgbstdn_term_code_eff)
    from sgbstdn z
    where z.sgbstdn_pidm = a.sgbstdn_pidm
    and z.sgbstdn_term_code_eff <= '202720'
)
and c.sfrthst_tmst_code in ('LH', 'HT', '3Q')
and not exists (
    select 1 from robusdf
    where robusdf_pidm = a.sgbstdn_pidm
    and robusdf_aidy_code = b.rorstat_aidy_code
    and (
        robusdf_value_330 is not null
        or to_number(robusdf_value_325) = rokmisc.f_calc_stud_bill_hrs(c.sfrthst_term_code, a.sgbstdn_pidm, 'N')
    )
)
;