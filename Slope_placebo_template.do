sort fid tid
by fid: gen df5wnucslope = d.f5wnucslope
/*
qui {
	reghdfe df5wnucslope befaft rgn_wicrsk mov_icrsk f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
	wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid) cluster(fid tid) 
	}
gen touse = 1 if e(sample)
*/
* Set number of iterations
local iterations = 1000

* Create a program to run the placebo for a specific dependent variable
capture program drop run_placebo
program run_placebo, rclass
    syntax name(name=dv)
    
    * 1. Randomly reassign the 'Move' date for each firm
    * We preserve the original data structure but shuffle the 'Move' timing
    tempvar random_date
    bysort fid: gen `random_date' = runiform() if _n == 1
    bysort fid (tid): replace `random_date' = `random_date'[1]
    
    * Create placebo 'Move' dummy (e.g., set move to 1 for the second half of the firm's timeline randomly)
    tempvar placebo_move placebo_interaction
    gen `placebo_move' = (runiform() > 0.5) 
    gen `placebo_interaction' = `placebo_move' * rgn_wicrsk
    
    * 2. Run the regression
    reghdfe `dv' `placebo_move' rgn_wicrsk `placebo_interaction' f5wask_bid wkret weqvol adj_f5wlev1 size f5wBM ///
	wkmret volindx rgn_mom d.(ylevel yslope ycurv) , absorb(fid tid)
    
    * 3. Return the coefficient of the interaction term
    return scalar b_placebo = _b[`placebo_interaction']
end


simulate b_int = r(b_placebo), reps(`iterations') saving(placebo_df5wnucslope, replace): run_placebo df5wnucslope


* Load results and plot
use placebo_df5wnucslope, clear

sum b_int
local lo = r(min)
local hi = r(max)

hist b_int, title("Placebo Distribution: Δ CDS Slope Factor") xline(42.41, lcolor(black)) ///
xscale(range(-20 45)) xlabel(-20 "-20" -10 "-10" 0 "0" 10 "10" 20 "20" 42.41 "42.41") ///
xtitle(`"Coefficient on Move × IC Shock"') graphregion(color(white))

graph save Graph "C:\Users\V.Upreti\Documents\CDS determinants paper\Slope_Factor_Placebo_Graph_new.gph"

graph export "C:\Users\V.Upreti\Documents\CDS determinants paper\Slope_Factor_Placebo_Graph_new.png", as(png) replace

graph export "C:\Users\V.Upreti\Documents\CDS determinants paper\Slope_Factor_Placebo_Graph.pdf", as(pdf) replace

Coefficient on Move × IC Shock
