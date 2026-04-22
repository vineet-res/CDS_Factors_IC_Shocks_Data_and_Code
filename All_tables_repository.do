use "C:\Data\CDS_factors_IC_Shocks_data_for_regressions.dta" // Update as required.

label var mdate "Clearing Start Date"

* Indicator Variable representing move to central clearing
gen befaft = cond(ndate<mdate, 0, 1)
label var befaft "Move"

* Interaction variables
gen mov_icrsk = befaft*rgn_wicrsk
label var mov_icrsk "Move x IC Shock"

gen eu = cond(rgn=="EU",1,0)

gen eu_wicrsk = eu * rgn_wicrsk
label var eu_wicrsk "EU x IC Shock"

gen eu_mov_icrsk = eu*befaft*rgn_wicrsk
label var eu_mov_icrsk "EU x Move x IC Shock"

sort ref_entity_name wk_wed

* Indicator Variable representing firm id
egen fid = group(ref_entity_name)
label var befaft "Firm_id"

order wk_wed, after(fid)

sort fid wk_wed

by fid (wk_wed): gen tid = _n

sort fid tid

xtset fid tid 

sort fid tid

* Creating winsorised variables
foreach var of varlist nuclevel nucslope nuccurv lev1 BM ask_bid {
    
    capture confirm variable f1w`var'
    if _rc {
        gen f1w`var' = `var'
    }
    capture confirm variable f5w`var'
    if _rc {
        gen f5w`var' = `var'
    }

}

levelsof fid, local(fids)

foreach j of local fids {
    foreach var of varlist nuclevel nucslope nuccurv lev1 BM ask_bid {

        quietly capture summarize `var' if fid == `j', detail
        if (_rc | r(N)==0) {
            di as text "No observations for fid `j' on `var'"
            continue
        }
        local p1  = r(p1)
		local p5  = r(p5)
        local p95 = r(p95)
		local p99 = r(p99)

        
		qui {
			replace f1w`var' = `p1'  if fid==`j' & f1w`var' <  `p1'
			replace f5w`var' = `p5'  if fid==`j' & f5w`var' <  `p5'
			replace f1w`var' = `p99' if fid==`j' & f1w`var' >  `p99' & !missing(f1w`var')
			replace f5w`var' = `p95' if fid==`j' & f5w`var' >  `p95' & !missing(f5w`var')
		}

    }
    di as result "Done for fid `j''"
}

egen temp = median(f5wlev1), by(sic qdate)
gen adj_f5wlev1 = f5wlev1 - temp
drop temp


***SUMMARY STATISTICS

* 1) Define the variables once
local vlist nuclevel f5wnuclevel nucslope f5wnucslope nuccurv f5wnuccurv ///
            rgn_wicrsk ask_bid f5wask_bid wkret weqvol size ///
            lev1 f5wlev1 adj_f5wlev1 BM f5wBM wkmret volindx rgn_mom ///
            ylevel yslope ycurv

* 2) Build a single-line cells spec (no labels here; we’ll use collabels())
local cellspec "count(fmt(%9.0f)) mean(fmt(%9.2f)) sd(fmt(%9.2f)) min(fmt(%9.2f)) p5(fmt(%9.2f)) p50(fmt(%9.2f)) p95(fmt(%9.2f)) max(fmt(%9.2f))"

* 4) ALL sample [Table 1 Panel A]
eststo clear
estpost tabstat `vlist', statistics(count mean sd min p5 p50 p95 max) columns(statistics)
esttab using "sumstat_all.rtf", replace rtf ///
    cells("`cellspec'") ///
    collabels("Count" "Mean" "Std. Dev" "Min" "P5" "Med" "P95" "Max", replace) ///
	varlabels( ///
        nuclevel      "CDS Level" ///
        f5wnuclevel   "CDS Level (WP5)" ///
        nucslope      "CDS Slope" ///
        f5wnucslope   "CDS Slope (WP5)" ///
        nuccurv       "CDS Curvature" ///
        f5wnuccurv    "CDS Curvature (WP5)" ///
        rgn_wicrsk    "IC Shock" ///
        ask_bid      "Ask - Bid" ///
        f5wask_bid   "Ask - Bid (WP5)" ///
        wkret         "Stock Returns" ///
        weqvol        "Returns Volatility" ///
        size          "Size" ///
        lev1          "Leverage" ///
        f5wlev1       "Leverage (WP5)" ///
        adj_f5wlev1   "Adj Leverage" ///
        BM            "Book-to-Market" ///
        f5wBM         "Book-to-Market (WP5)" ///
        wkmret        "Market Returns" ///
        volindx       "Market Volatility" ///
        rgn_mom       "Momentum Factor" ///
        ylevel        "Yield Level" ///
        yslope        "Yield Slope" ///
        ycurv         "Yield Curvature" ///
    ) ///
    varwidth(24) noobs nonum nomtitle

* 5) EU sample [Table 1 Panel B]
eststo clear
estpost tabstat `vlist' if rgn=="EU", statistics(count mean sd min p5 p50 p95 max) columns(statistics)
esttab using "sumstat_eu.rtf", replace rtf ///
    cells("`cellspec'") ///
    collabels("Count" "Mean" "Std. Dev" "Min" "P5" "Med" "P95" "Max", replace) ///
	varlabels( ///
        nuclevel      "CDS Level" ///
        f5wnuclevel   "CDS Level (WP5)" ///
        nucslope      "CDS Slope" ///
        f5wnucslope   "CDS Slope (WP5)" ///
        nuccurv       "CDS Curvature" ///
        f5wnuccurv    "CDS Curvature (WP5)" ///
        rgn_wicrsk    "IC Shock" ///
        ask_bid      "Ask - Bid" ///
        f5wask_bid   "Ask - Bid (WP5)" ///
        wkret         "Stock Returns" ///
        weqvol        "Returns Volatility" ///
        size          "Size" ///
        lev1          "Leverage" ///
        f5wlev1       "Leverage (WP5)" ///
        adj_f5wlev1   "Adj Leverage" ///
        BM            "Book-to-Market" ///
        f5wBM         "Book-to-Market (WP5)" ///
        wkmret        "Market Returns" ///
        volindx       "Market Volatility" ///
        rgn_mom       "Momentum Factor" ///
        ylevel        "Yield Level" ///
        yslope        "Yield Slope" ///
        ycurv         "Yield Curvature" ///
    ) ///
    varwidth(24) noobs nonum nomtitle

* 6) US sample [Table 1 Panel C]
eststo clear
estpost tabstat `vlist' if rgn=="US", statistics(count mean sd min p5 p50 p95 max) columns(statistics)
esttab using "sumstat_us.rtf", replace rtf ///
    cells("`cellspec'") ///
    collabels("Count" "Mean" "Std. Dev" "Min" "P5" "Med" "P95" "Max", replace) ///
	varlabels( ///
        nuclevel      "CDS Level" ///
        f5wnuclevel   "CDS Level (WP5)" ///
        nucslope      "CDS Slope" ///
        f5wnucslope   "CDS Slope (WP5)" ///
        nuccurv       "CDS Curvature" ///
        f5wnuccurv    "CDS Curvature (WP5)" ///
        rgn_wicrsk    "IC Shock" ///
        ask_bid      "Ask - Bid" ///
        f5wask_bid   "Ask - Bid (WP5)" ///
        wkret         "Stock Returns" ///
        weqvol        "Returns Volatility" ///
        size          "Size" ///
        lev1          "Leverage" ///
        f5wlev1       "Leverage (WP5)" ///
        adj_f5wlev1   "Adj Leverage" ///
        BM            "Book-to-Market" ///
        f5wBM         "Book-to-Market (WP5)" ///
        wkmret        "Market Returns" ///
        volindx       "Market Volatility" ///
        rgn_mom       "Momentum Factor" ///
        ylevel        "Yield Level" ///
        yslope        "Yield Slope" ///
        ycurv         "Yield Curvature" ///
    ) ///
    varwidth(24) noobs nonum nomtitle



***********************#######################################***********************
***********************************Regression Tables*********************************
***********************#######################################***********************


reghdfe d.f5wnuclevel befaft rgn_wicrsk mov_icrsk f5wask_bid, absorb(fid tid) cluster(fid tid)
est sto base_level
estadd local c_fixed "Yes" , replace : base_level
estadd local w_fixed "Yes" , replace : base_level


reghdfe d.f5wnuclevel befaft rgn_wicrsk mov_icrsk f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
, absorb(fid tid) cluster(fid tid)
est sto firm_level
estadd local c_fixed "Yes" , replace : firm_level
estadd local w_fixed "Yes" , replace : firm_level


reghdfe d.f5wnuclevel befaft rgn_wicrsk mov_icrsk f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid) cluster(fid tid)
est sto all_level
estadd local c_fixed "Yes" , replace : all_level
estadd local w_fixed "Yes" , replace : all_level



reghdfe d.f5wnuclevel befaft rgn_wicrsk mov_icrsk eu_wicrsk eu_mov_icrsk f5wask_bid wkret weqvol /// 
adj_f5wlev1 size f5wBM wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid) cluster(fid tid)
est sto rgn_level
estadd local c_fixed "Yes" , replace : rgn_level
estadd local w_fixed "Yes" , replace : rgn_level

*Table 2
esttab base_level firm_level all_level using f5wlevelregs.rtf, varwidth(15) replace ///
title("Δ Level Factor Regressions") cells(b(label(Coef.) star fmt(3)) t(par fmt(2) label("(t-stat)"))) eqlabel(none) ///
starlevels( * 0.10 ** 0.05 *** 0.010) mlabels("Baseline" "Firm Specific" "Firm and Macro")  modelwidth(15) nonumbers ///
varlabels(befaft "Move" rgn_wicrsk "IC Shock" mov_icrsk "Move × IC Shock" f5wask_bid "Ask - Bid" wkret "Stock Returns" weqvol "Returns Volatility" ///
size "Size" adj_f5wlev1 "Leverage" f5wBM "Book-to-Market" wkmret "Market Returns" volindx "Market Volatility" ///
rgn_mom "Momentum Factor" D.ylevel "Δ Yield Level" D.yslope "Δ Yield Slope" D.ycurv "Δ Yield Curvature" _cons "Intercept")  ///
stats(c_fixed w_fixed N N_clust1 N_clust2 r2_a, fmt(%~12s %~12s %12.0gc %12.0gc %12.0gc %9.3f) ///
labels("Firm FE" "Week FE" "Observations" "Firm Clusters" "Week Clusters" "Adj R-Sq")) ///
addnotes("Standard errors are clustered at both the firm and week levels." "Δ denotes the first-difference operator.")


reghdfe d.f5wnucslope befaft rgn_wicrsk mov_icrsk f5wask_bid, absorb(fid tid) cluster(fid tid)
est sto base_slope
estadd local c_fixed "Yes" , replace : base_slope
estadd local w_fixed "Yes" , replace : base_slope


reghdfe d.f5wnucslope befaft rgn_wicrsk mov_icrsk f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
, absorb(fid tid) cluster(fid tid)
est sto firm_slope
estadd local c_fixed "Yes" , replace : firm_slope
estadd local w_fixed "Yes" , replace : firm_slope


reghdfe d.f5wnucslope befaft rgn_wicrsk mov_icrsk f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid) cluster(fid tid)
est sto all_slope
estadd local c_fixed "Yes" , replace : all_slope
estadd local w_fixed "Yes" , replace : all_slope


reghdfe d.f5wnucslope befaft rgn_wicrsk mov_icrsk eu_wicrsk eu_mov_icrsk f5wask_bid wkret weqvol ///
adj_f5wlev1 size f5wBM wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid) cluster(fid tid)
est sto rgn_slope
estadd local c_fixed "Yes" , replace : rgn_slope
estadd local w_fixed "Yes" , replace : rgn_slope

*Table 3
esttab base_slope firm_slope all_slope using f5wsloperegs.rtf, varwidth(15) replace ///
 title("Δ Slope Factor Regressions") cells(b(label(Coef.) star fmt(3)) t(par fmt(2) label("(t-stat)"))) eqlabel(none) ///
 starlevels( * 0.10 ** 0.05 *** 0.010) mlabels("Baseline" "Firm Specific" "Firm and Macro")  modelwidth(15) nonumbers ///
 varlabels(befaft "Move" rgn_wicrsk "IC Shock" mov_icrsk "Move × IC Shock" f5wask_bid "Ask - Bid" wkret "Stock Returns" weqvol "Returns Volatility" ///
size "Size" adj_f5wlev1 "Leverage" f5wBM "Book-to-Market" wkmret "Market Returns" volindx "Market Volatility" ///
rgn_mom "Momentum Factor" D.ylevel "Δ Yield Level" D.yslope "Δ Yield Slope" D.ycurv "Δ Yield Curvature" _cons "Intercept")  ///
stats(c_fixed w_fixed N N_clust1 N_clust2 r2_a, fmt(%~12s %~12s %12.0gc %12.0gc %12.0gc %9.3f) ///
labels("Firm FE" "Week FE" "Observations" "Firm Clusters" "Week Clusters" "Adj R-Sq")) ///
addnotes("Standard errors are clustered at both the firm and week levels." "Δ denotes the first-difference operator.")


reghdfe d.f5wnuccurv befaft rgn_wicrsk mov_icrsk f5wask_bid, absorb(fid tid) cluster(fid tid)
est sto base_curv
estadd local c_fixed "Yes" , replace : base_curv
estadd local w_fixed "Yes" , replace : base_curv


reghdfe d.f5wnuccurv befaft rgn_wicrsk mov_icrsk f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
, absorb(fid tid) cluster(fid tid)
est sto firm_curv
estadd local c_fixed "Yes" , replace : firm_curv
estadd local w_fixed "Yes" , replace : firm_curv


reghdfe d.f5wnuccurv befaft rgn_wicrsk mov_icrsk f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid) cluster(fid tid)
est sto all_curv
estadd local c_fixed "Yes" , replace : all_curv
estadd local w_fixed "Yes" , replace : all_curv


reghdfe d.f5wnuccurv befaft rgn_wicrsk mov_icrsk eu_wicrsk eu_mov_icrsk f5wask_bid wkret weqvol ///
adj_f5wlev1 size f5wBM wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid) cluster(fid tid)
est sto rgn_curv
estadd local c_fixed "Yes" , replace : rgn_curv
estadd local w_fixed "Yes" , replace : rgn_curv

*Table 4
esttab base_curv firm_curv all_curv using f5wcurvregs.rtf, varwidth(15) replace ///
 title("Δ Curvature Factor Regressions") cells(b(label(Coef.) star fmt(3)) t(par fmt(2) label("(t-stat)"))) eqlabel(none) ///
 starlevels( * 0.10 ** 0.05 *** 0.010) mlabels("Baseline" "Firm Specific" "Firm and Macro")  modelwidth(15) nonumbers ///
 varlabels(befaft "Move" rgn_wicrsk "IC Shock" mov_icrsk "Move × IC Shock" f5wask_bid "Ask - Bid" wkret "Stock Returns" weqvol "Returns Volatility" ///
size "Size" adj_f5wlev1 "Leverage" f5wBM "Book-to-Market" wkmret "Market Returns" volindx "Market Volatility" ///
rgn_mom "Momentum Factor" D.ylevel "Δ Yield Level" D.yslope "Δ Yield Slope" D.ycurv "Δ Yield Curvature" _cons "Intercept")  ///
stats(c_fixed w_fixed N N_clust1 N_clust2 r2_a, fmt(%~12s %~12s %12.0gc %12.0gc %12.0gc %9.3f) ///
labels("Firm FE" "Week FE" "Observations" "Firm Clusters" "Week Clusters" "Adj R-Sq")) ///
addnotes("Standard errors are clustered at both the firm and week levels." "Δ denotes the first-difference operator.")

*Table 5
esttab rgn_level rgn_slope rgn_curv using f5wrgnregs.rtf, varwidth(15) replace ///
 title("Regional Heterogeneity Regressions") cells(b(label(Coef.) star fmt(3)) t(par fmt(2) label("(t-stat)"))) eqlabel(none) ///
 starlevels( * 0.10 ** 0.05 *** 0.010) mlabels("Baseline" "Firm Specific" "Firm and Macro")  modelwidth(15) nonumbers ///
 varlabels(befaft "Move" rgn_wicrsk "IC Shock" mov_icrsk "Move × IC Shock" eu_wicrsk "EU × IC Shock" eu_mov_icrsk "EU × Move × IC Shock" ///
 f5wask_bid "Ask - Bid" wkret "Stock Returns" weqvol "Returns Volatility" ///
size "Size" adj_f5wlev1 "Leverage" f5wBM "Book-to-Market" wkmret "Market Returns" volindx "Market Volatility" ///
rgn_mom "Momentum Factor" D.ylevel "Δ Yield Level" D.yslope "Δ Yield Slope" D.ycurv "Δ Yield Curvature" _cons "Intercept")  ///
stats(c_fixed w_fixed N N_clust1 N_clust2 r2_a, fmt(%~12s %~12s %12.0gc %12.0gc %12.0gc %9.3f) ///
labels("Firm FE" "Week FE" "Observations" "Firm Clusters" "Week Clusters" "Adj R-Sq")) ///
addnotes("Standard errors are clustered at both the firm and week levels." "Δ denotes the first-difference operator.")



***PARALLEL TRENDS ANALYSIS

sort fid tid

by fid: gen time_to_event = wk_wed - mdate

replace time_to_event = round(time_to_event/7)

tab time_to_event if time_to_event>=-15 & time_to_event<=15

clonevar time_to_event_accum = time_to_event

replace time_to_event_accum = -10 if time_to_event_accum < -10 & !mi(time_to_event_accum)

replace time_to_event_accum = 10 if time_to_event_accum > 10 & !mi(time_to_event_accum)

tab time_to_event_accum

tab time_to_event_accum , gen(x)

sum time_to_event_accum
local min = r(min)
local i = `min'
foreach var of varlist x1-x20 {
	label variable `var' "`i'"
	local i = `i'+1
	gen icr`var' = rgn_wicrsk*`var'
}


***Parallel Trends test for the level factor

/*
We assess the parallel-trends assumption using an event-study specification interacting intermediary capital innovations with event-time indicators. 
Using week −2 as the omitted baseline period, a joint test of the pre-event coefficients fails to reject the null of no differential pre-trends (p-value > 0.10). 
Consistent with this result, the estimated pre-event coefficients are small and centered around zero.

Results are qualitatively similar when alternative pre-event baselines are used, although the joint test becomes more sensitive when the omitted period is set to week −1, 
consistent with anticipation effects.

*/

* Level factor
reghdfe d.f5wnuclevel icrx5-icrx8 icrx10-icrx13 f5wask_bid adj_f5wlev1 size f5wBM weqvol wkret wkmret volindx rgn_mom d.(ylevel yslope ycurv) ///
		, absorb(fid tid) cluster(fid)

test icrx5 icrx6 icrx7 icrx8

coefplot, baselevels vertical keep(icrx*) omitted order(icrx5 icrx6 icrx7 icrx8 . icrx10 icrx11 icrx12 icrx13) ///
level(95) yline(0, lcolor(edkblue*0.8)) xline(5, lwidth(vthin) lpattern(dash) lcolor(teal)) ylabel(,labsize(*0.75)) ///
xlabel(1 "-6" 2 "-5" 3 "-4" 4 "-3" 6 "-1" 7 "0" 8 "1" 9 "2" , labsize(*0.75)) ///
ytitle("ICR × Event-time coefficient", size(small)) xtitle("Weeks relative to OTC → Exchange move", size(small)) addplot(line @b @at) ///
ciopts(lpattern(dash) recast(rcap) msize(medium)) msymbol(circle_hollow) scheme(s1mono) ///
title("Δ Level Factor Parallel Trends Plot", size(medium))

* Slope factor
reghdfe d.f5wnucslope icrx5-icrx8 icrx10-icrx13 f5wask_bid adj_f5wlev1 size f5wBM weqvol wkret wkmret volindx rgn_mom d.(ylevel yslope ycurv) ///
		, absorb(fid tid) cluster(fid)

test icrx5 icrx6 icrx7 icrx8

coefplot, baselevels vertical keep(icrx*) omitted order(icrx5 icrx6 icrx7 icrx8 . icrx10 icrx11 icrx12 icrx13) ///
level(95) yline(0, lcolor(edkblue*0.8)) xline(5, lwidth(vthin) lpattern(dash) lcolor(teal)) ylabel(,labsize(*0.75)) ///
xlabel(1 "-6" 2 "-5" 3 "-4" 4 "-3" 6 "-1" 7 "0" 8 "1" 9 "2" , labsize(*0.75)) ///
ytitle("ICR × Event-time coefficient", size(small)) xtitle("Weeks relative to OTC → Exchange move", size(small)) addplot(line @b @at) ///
ciopts(lpattern(dash) recast(rcap) msize(medium)) msymbol(circle_hollow) scheme(s1mono) ///
title("Δ Slope Factor Parallel Trends Plot", size(medium))

*Curvature factor
reghdfe d.f5wnuccurv icrx5-icrx8 icrx10-icrx13 f5wask_bid adj_f5wlev1 size f5wBM weqvol wkret wkmret volindx rgn_mom d.(ylevel yslope ycurv) ///
		, absorb(fid tid) cluster(fid)

test icrx5 icrx6 icrx7 icrx8

coefplot, baselevels vertical keep(icrx*) omitted order(icrx5 icrx6 icrx7 icrx8 . icrx10 icrx11 icrx12 icrx13) ///
level(95) yline(0, lcolor(edkblue*0.8)) xline(5, lwidth(vthin) lpattern(dash) lcolor(teal)) ylabel(,labsize(*0.75)) ///
xlabel(1 "-6" 2 "-5" 3 "-4" 4 "-3" 6 "-1" 7 "0" 8 "1" 9 "2" , labsize(*0.75)) ///
ytitle("ICR × Event-time coefficient", size(small)) xtitle("Weeks relative to OTC → Exchange move", size(small)) addplot(line @b @at) ///
ciopts(lpattern(dash) recast(rcap) msize(medium)) msymbol(circle_hollow) scheme(s1mono) ///
title("Δ Curvature Factor Parallel Trends Plot", size(medium))
