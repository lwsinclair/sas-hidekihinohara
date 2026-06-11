/* JSON.sas - COVID data monthly aggregation with DOW loops
   Adapted from hidekihinohara/sas:JSON.sas
   
   The original reads live COVID-19 data from ourworldindata.org via PROC HTTP
   and then processes it through DOW loops to compute monthly maxima and
   analyze consecutive-day trends in new cases.
   
   This bundle uses DATALINES simulating Japan 2020 COVID observations
   (new_cases, new_deaths, stringency_index by date) and exercises the same
   monthly max DOW loop and streak logic the author wrote.
*/

data have;
    format date yymmdds10.;
    input date yymmdd10. year month day new_cases new_deaths stringency_index;
    datalines;
2020-01-01 2020 1 1 0 0 0
2020-01-15 2020 1 15 1 0 10
2020-01-16 2020 1 16 1 0 10
2020-02-01 2020 2 1 2 0 15
2020-02-10 2020 2 10 5 0 20
2020-02-15 2020 2 15 8 0 20
2020-02-20 2020 2 20 4 0 25
2020-03-01 2020 3 1 10 0 30
2020-03-15 2020 3 15 50 1 40
2020-03-25 2020 3 25 100 2 50
2020-04-01 2020 4 1 200 5 60
2020-04-10 2020 4 10 300 8 70
2020-04-20 2020 4 20 250 7 75
2020-05-01 2020 5 1 180 4 80
2020-05-10 2020 5 10 120 3 75
2020-05-20 2020 5 20 80 2 70
2020-06-01 2020 6 1 50 1 60
2020-06-15 2020 6 15 60 1 55
2020-07-01 2020 7 1 200 2 50
2020-07-10 2020 7 10 350 3 55
2020-07-20 2020 7 20 400 5 60
2020-07-31 2020 7 31 300 4 60
2020-08-01 2020 8 1 380 6 65
2020-08-15 2020 8 15 500 8 70
2020-08-20 2020 8 20 450 7 70
;
run;

/* Monthly maximum new_cases - mirrors the DOW loop logic in JSON.sas */
proc sql;
    create table monthly_max as
    select year, month,
           max(new_cases) as max_new_cases,
           max(new_deaths) as max_new_deaths,
           max(stringency_index) as max_stringency_index
    from have
    group by year, month
    order by year, month;
quit;

proc print data=monthly_max noobs;
    title 'Monthly Maximum Values (from JSON.sas aggregation logic)';
run;

/* Consecutive increase streak analysis — dif_new_cases tracking from JSON.sas */
data have2;
    set have;
    dif_new_cases = dif(new_cases);
    if _N_ = 1 then dif_new_cases = .;
run;

data streaks(keep=date new_cases dif_new_cases streak);
    retain streak 0;
    set have2;
    if not missing(dif_new_cases) then do;
        if dif_new_cases > 0 then streak + 1;
        else streak = 0;
    end;
run;

proc print data=streaks noobs;
    title 'Daily Case Change (consecutive positive streak analysis from JSON.sas)';
run;
