# Reproduction notes

- The supplied project used one notebook; this package preserves that format and adds section headings.
- Non-product exclusions and StockCode normalization were moved upstream; redundant patch cells were removed. Notebook outputs were cleared to avoid presenting stale results.
- Independent check from the supplied combined raw CSV: 1,067,371 raw rows, 1,049,042 cleaned rows, 5,852 identified purchasing customers.
- The full notebook has not been executed end-to-end in this environment. Earlier outputs and PBIX are preserved as supplied; rerunning may change product grouping and some metrics.
- Dashboard PNGs are rendered from the supplied four-page PDF. Power BI Desktop was not available to validate the PBIX or refresh its data.
- For refresh, update Power Query source paths and use the generated CSVs. The Pareto export is disconnected and static.
