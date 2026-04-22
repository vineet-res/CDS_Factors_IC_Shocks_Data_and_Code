sort fid tid
by fid: gen df5wnuclevel = d.f5wnuclevel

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
	wkmret volindx rgn_mom d.(ylevel yslope ycurv), absorb(fid tid)
    
    * 3. Return the coefficient of the interaction term
    return scalar b_placebo = _b[`placebo_interaction']
end


simulate b_int = r(b_placebo), reps(`iterations') saving(placebo_df5wnuclevel, replace): run_placebo df5wnuclevel


* Load results and plot
use placebo_df5wnuclevel, clear

hist b_int, title("Placebo Distribution: Δ CDS Level Factor") xline(-89.55, lcolor(black)) xscale(range(-95 70)) ///
xlabel(-89.55 "-89.55" -70 "-70" -35 "-35" 0 "0" 35 "35" 70 "70") xtitle(`"Coefficient on Move × IC Shock"') graphregion(color(white))

graph save Graph "C:\Users\V.Upreti\Documents\CDS determinants paper\Level_Factor_Placebo_Graph.gph"

graph export "C:\Users\V.Upreti\Documents\CDS determinants paper\Level_Factor_Placebo_Graph.png", as(png) replace

graph export "C:\Users\V.Upreti\Documents\CDS determinants paper\Level_Factor_Placebo_Graph.pdf", as(pdf) replace

Coefficient on Move × IC Shock
