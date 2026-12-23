select * from (
    with tmst as (
        select sfrthst_pidm as pidm, sfrthst_term_code as term_code, sfrthst_tmst_code as tmst_code from sfrthst t
        where t.sfrthst_tmst_date = (
            select max(z.sfrthst_tmst_date) from sfrthst z
            where z.sfrthst_pidm = t.sfrthst_pidm
            and z.sfrthst_term_code = t.sfrthst_term_code
        )
    ), gg as (
        select a.sgrsatt_pidm as pidm, a.sgrsatt_term_code_eff as term_code, a.sgrsatt_atts_code as atts_code
        from sgrsatt a
        join robinst on robinst_aidy_code = '2627'
        where a.sgrsatt_term_code_eff = (
            select max(z.sgrsatt_term_code_eff) from sgrsatt z
            where z.sgrsatt_pidm = a.sgrsatt_pidm
            and z.sgrsatt_term_code_eff <= (robinst_aidy_end_year + 1) || '00'
        )
        and a.sgrsatt_atts_code like '%GG%'
    ), loan as (
        select rprawrd_pidm as pidm from rprawrd
        where rprawrd_aidy_code = '2627'
        and rprawrd_fund_code in ('DLUL', 'DLSL', 'DLGL')
        and rprawrd_awst_code in ('ACPT', 'OFRD')
    ), stu as (
        select 
            s.sgbstdn_pidm, s.sgbstdn_stst_code, 
            s.sgbstdn_levl_code, s.sgbstdn_camp_code, 
            s.sgbstdn_coll_code_1, s.sgbstdn_majr_code_1,
            nvl(rokmisc.f_calc_stud_bill_hrs('202710', s.sgbstdn_pidm, 'N'), 0) as fl_hrs,
            nvl(rokmisc.f_calc_stud_bill_hrs('202720', s.sgbstdn_pidm, 'N'), 0) as sp_hrs
        from sgbstdn s
        join robinst on robinst_aidy_code = '2627'
        where s.sgbstdn_term_code_eff = (
            select max(z.sgbstdn_term_code_eff) from sgbstdn z
            where z.sgbstdn_pidm = s.sgbstdn_pidm
            and z.sgbstdn_term_code_eff <= (robinst_aidy_end_year + 1) || '00'
        )
        and s.sgbstdn_stst_code = 'AS'
        and s.sgbstdn_levl_code in ('UG', 'GR', 'PL', 'PM')
        and s.sgbstdn_styp_code not in ('X', 'Y', 'Z')
        and not exists (
            select 1 from gg 
            where gg.pidm = s.sgbstdn_pidm
            and gg.term_code <= s.sgbstdn_term_code_eff
        )
        and s.sgbstdn_pidm in (select pidm from loan)
    )
    select
        spriden_id as bid,
        spriden_last_name || ', ' || spriden_first_name as name,
        s.sgbstdn_levl_code as levl,
        s.sgbstdn_camp_code as camp,
        s.sgbstdn_coll_code_1 as coll_cde,
        sc.stvcoll_desc as coll,
        rorstat_aprd_code,
        fl.tmst_code as fl_tmst,
        s.fl_hrs,
        sp.tmst_code as sp_tmst,
        s.sp_hrs,
        robusdf_value_326 as anticipated_smr,
        s.fl_hrs + s.sp_hrs + nvl(robusdf_value_326, 0) as total,
        rorhold_from_date as hold_from,
        rorhold_to_date as hold_to
    from rorstat
    join robusdf on robusdf_pidm = rorstat_pidm and robusdf_aidy_code = rorstat_aidy_code
    join robinst on robinst_aidy_code = robusdf_aidy_code and robinst_status_ind = 'A'
    join spriden on spriden_pidm = robusdf_pidm and spriden_change_ind is null
    join stu s on s.sgbstdn_pidm = robusdf_pidm
    left join stvcoll sc on sc.stvcoll_code = s.sgbstdn_coll_code_1
    left join tmst fl on fl.pidm = robusdf_pidm and fl.term_code = '202710'
    left join tmst sp on sp.pidm = robusdf_pidm and sp.term_code = '202720'
    left join rorhold on rorhold_pidm = rorstat_pidm and rorhold_aidy_code = rorstat_aidy_code
        and rorhold_hold_code = 'SR'
    where rorstat_aidy_code = '2627'
) 
where total < decode(levl, 'PM', 3, 'GR', 12, 24)
and not (levl = 'GR' and nvl(fl_tmst, '-') = 'FT' and nvl(sp_tmst, '-') = 'FT')
and not (
    rorstat_aprd_code in (
        select rtvaprd_code from rtvaprd
        where rtvaprd_active_ind = 'Y'
        and lower(rtvaprd_desc) like '%spring%'
        and lower(rtvaprd_desc) not like '%winter%'
        and lower(rtvaprd_desc) not like '%fall%'
        and lower(rtvaprd_desc) not like '%sum%'
    ) and nvl(sp_tmst, '-') = 'FT'
)
;

-- dynamic
select * from (
    with tmst as (
        select sfrthst_pidm as pidm, sfrthst_term_code as term_code, sfrthst_tmst_code as tmst_code from sfrthst t
        where t.sfrthst_tmst_date = (
            select max(z.sfrthst_tmst_date) from sfrthst z
            where z.sfrthst_pidm = t.sfrthst_pidm
            and z.sfrthst_term_code = t.sfrthst_term_code
        )
    ), gg as (
        select a.sgrsatt_pidm as pidm, a.sgrsatt_term_code_eff as term_code, a.sgrsatt_atts_code as atts_code
        from sgrsatt a
        join robinst on robinst_aidy_code = '" & aidy & "'
        -- join robinst on robinst_aidy_code = :aidy
        where a.sgrsatt_term_code_eff = (
            select max(z.sgrsatt_term_code_eff) from sgrsatt z
            where z.sgrsatt_pidm = a.sgrsatt_pidm
            and z.sgrsatt_term_code_eff <= (robinst_aidy_end_year + 1) || '00'
        )
        and a.sgrsatt_atts_code like '%GG%'
    ), loan as (
        select rprawrd_pidm as pidm from rprawrd
        where rprawrd_aidy_code = '" & aidy & "'
        -- where rprawrd_aidy_code = :aidy
        and rprawrd_fund_code in ('DLUL', 'DLSL', 'DLGL')
        and rprawrd_awst_code in ('ACPT', 'OFRD')
    ), stu as (
        select 
            s.sgbstdn_pidm, s.sgbstdn_stst_code, 
            s.sgbstdn_levl_code, s.sgbstdn_camp_code, 
            s.sgbstdn_coll_code_1, s.sgbstdn_majr_code_1,
            nvl(rokmisc.f_calc_stud_bill_hrs(robinst_aidy_end_year || '10', s.sgbstdn_pidm, 'N'), 0) as fl_hrs,
            nvl(rokmisc.f_calc_stud_bill_hrs(robinst_aidy_end_year || '20', s.sgbstdn_pidm, 'N'), 0) as sp_hrs
        from sgbstdn s
        join robinst on robinst_aidy_code = '" & aidy & "'
        -- join robinst on robinst_aidy_code = :aidy
        where s.sgbstdn_term_code_eff = (
            select max(z.sgbstdn_term_code_eff) from sgbstdn z
            where z.sgbstdn_pidm = s.sgbstdn_pidm
            and z.sgbstdn_term_code_eff <= (robinst_aidy_end_year + 1) || '00'
        )
        and s.sgbstdn_stst_code = 'AS'
        and s.sgbstdn_levl_code in ('UG', 'GR', 'PL', 'PM')
        and s.sgbstdn_styp_code not in ('X', 'Y', 'Z')
        and not exists (
            select 1 from gg 
            where gg.pidm = s.sgbstdn_pidm
            and gg.term_code <= s.sgbstdn_term_code_eff
        )
        and s.sgbstdn_pidm in (select pidm from loan)
    )
    select
        spriden_id as bid,
        spriden_last_name || ', ' || spriden_first_name as name,
        s.sgbstdn_levl_code as levl,
        s.sgbstdn_camp_code as camp,
        s.sgbstdn_coll_code_1 as coll_cde,
        sc.stvcoll_desc as coll,
        rorstat_aprd_code,
        fl.tmst_code as fl_tmst,
        s.fl_hrs,
        sp.tmst_code as sp_tmst,
        s.sp_hrs,
        robusdf_value_326 as anticipated_smr,
        s.fl_hrs + s.sp_hrs + nvl(robusdf_value_326, 0) as total,
        rorhold_from_date as hold_from,
        rorhold_to_date as hold_to,
        robusdf_value_321 as fl_form_comp,
        robusdf_value_328 as fl_cuml_hrs,
        robusdf_value_330 as sp_form_comp,
        robusdf_value_336 as sp_cuml_hrs
    from rorstat
    join robusdf on robusdf_pidm = rorstat_pidm and robusdf_aidy_code = rorstat_aidy_code
    join robinst on robinst_aidy_code = rorstat_aidy_code and robinst_status_ind = 'A'
    join spriden on spriden_pidm = rorstat_pidm and spriden_change_ind is null
    join stu s on s.sgbstdn_pidm = rorstat_pidm
    left join stvcoll sc on sc.stvcoll_code = s.sgbstdn_coll_code_1
    left join tmst fl on fl.pidm = robusdf_pidm and fl.term_code = robinst_aidy_end_year || '10'
    left join tmst sp on sp.pidm = robusdf_pidm and sp.term_code = robinst_aidy_end_year || '20'
    left join rorhold on rorhold_pidm = rorstat_pidm and rorhold_aidy_code = rorstat_aidy_code
        and rorhold_hold_code = 'SR'
    where rorstat_aidy_code = '" & aidy & "'
    -- where rorstat_aidy_code = :aidy
) 
where total < decode(levl, 'PM', 3, 'GR', 12, 24)
and not (levl = 'GR' and nvl(fl_tmst, '-') = 'FT' and nvl(sp_tmst, '-') = 'FT')
and not (
    rorstat_aprd_code in (
        select rtvaprd_code from rtvaprd
        where rtvaprd_active_ind = 'Y'
        and lower(rtvaprd_desc) like '%spring%'
        and lower(rtvaprd_desc) not like '%winter%'
        and lower(rtvaprd_desc) not like '%fall%'
        and lower(rtvaprd_desc) not like '%sum%'
    ) and nvl(sp_tmst, '-') = 'FT'
)
;