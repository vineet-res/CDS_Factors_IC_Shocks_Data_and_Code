DATA METADATA (TEXT RECORD)

Dataset file:
  CDS_factors_IC_Shocks_data_for_regressions.dta

File format:
  Stata .dta (binary). Variables listed below reflect Stata describe output.


Description: 
  All variables contained in this file are author constructed. 
  The proprietary data underlying these variables cannot be shared due to legal considerations.
  The databases used are: LSEG Workspace (Refinitiv and Datastream), S&P Compustat (via WRDS).


Purpose:
  Analysis-ready firm-week panel used for regressions on CDS term-structure factors,
  central clearing transition timing, intermediary capital shocks, firm controls and
  macro-financial controls.


Stata code file for replicating tables shown in the paper: 
  "All_tables_repository.do"
	

Unit of observation:
  Reference-entity-by-week (unbalanced panel). A reference entity is identified by
  ref_entity_name; and region by rgn.

Time variables:
  wk_wed  : weekly observation date (Wednesday convention), Stata %td.
  mdate   : central clearing start date for the reference entity, Stata %td.

Key concepts represented:
  - CDS term structure factors (firm-specific): nuclevel, nucslope, nuccurv.
  - Clearing regime timing: mdate (start date; typically used to create Move indicator).
  - Intermediary capital shocks (regional): rgn_wicrsk.
  - Firm controls: size, lev1, BM, wkret, weqvol, sic.
  - Market/macro controls: wkmret, volindx, rgn_mom, ylevel, yslope, ycurv.
  - Liquidity proxy: ask_bid (Ask - Bid Spread).

Variable dictionary:
  For each variable: name | storage type | display format | value label | variable label

- ref_entity_name | str80   | %80s   | -     | Ref_Entity_Name
- ask_bid         | float   | %9.0g  | -     | Ask Bid Spread
- sic             | str4    | %-9s   | -     | (sic) Standard Industry Classification Code
- size            | float   | %9.0g  | -     | Log Market Value
- lev1            | float   | %9.0g  | -     | Leverage
- volindx         | float   | %8.0g  | -     | Regional Volatility Index
- rgn_mom         | float   | %8.0g  | -     | Region Specific Fama-French Momentum Factor
- wkret           | float   | %9.0g  | -     | Weekly Returns
- ylevel          | float   | %8.0g  | -     | Regional Risk-free Level Factor
- yslope          | float   | %8.0g  | -     | Regional Risk-free Slope Factor
- ycurv           | float   | %8.0g  | -     | Regional Risk-free Curvature Factor
- rgn             | str2    | %9s    | -     | Region Identifier String
- nuclevel        | float   | %8.0g  | -     | Firm-specific Level Factor
- nucslope        | float   | %8.0g  | -     | Firm-specific Slope Factor
- nuccurv         | float   | %8.0g  | -     | Firm-specific Curvature Factor
- mdate           | float   | %td    | -     | Date of Central Clearing Start
- wk_wed          | float   | %td    | -     | Weekly Date Wednesday
- wkmret          | float   | %9.0g  | -     | Weekly Market Return
- weqvol          | float   | %9.0g  | -     | Weekly Equity Return Volatility
- BM              | float   | %9.0g  | -     | Weekly Book to Market Ratio
- rgn_wicrsk      | float   | %9.0g  | -     | Weekly Intermediary Capital Shocks

Notes on units / interpretation:
  ask_bid : basis points.
  nuclevel/nucslope/nuccurv : basis points (latent DNS factors, firm-specific).
  wkret, wkmret : percent or decimal returns (percent).
  weqvol : weekly equity volatility (percent).
  ylevel/yslope/ycurv : yield-curve factors (percent).
  rgn_wicrsk : standardized innovation (unitless; z-score).


Data sources used in variable construction:
  nuclevel/nucslope/nuccurv: Extracted using ten CDS maturities (6 months to 30 years) sourced from LSEG Workspace.
  Python script used to build nuclevel/nucslope/nuccurv: "DNS_Corp_ZCDF.ipynb" 
  ylevel/yslope/ycurv: Extracted using 15 maturities (1 month to 30 years) sourced from LSEG Workspace.
  Python script used to build nuclevel/nucslope/nuccurv: "DNS_for_ZeroCoupon_Yields.ipynb"

