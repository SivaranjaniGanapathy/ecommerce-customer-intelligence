# E-Commerce Customer Intelligence & Revenue Analytics

**Business question:** How can an e-commerce retailer use customer and transaction data to improve retention, grow customer value, and make better product and sales decisions?

An end-to-end analytics case study on 1.07M transaction lines (Dec 2009 - Dec 2011) from a UK-based online gift retailer, built with Python, SQL and Power BI.

> **Revenue, not profit.** The dataset has no cost data. Every figure is revenue (`Quantity x Price`). Profit is never estimated.

## Key findings
| # | Finding | Evidence |
|---|---|---|
| 1 | Revenue rests on a small core | Champions: 25.2% of customers, 69.3% of revenue |
| 2 | Repeat buyers are almost the whole business | 72.4% of customers, 96.8% of revenue |
| 3 | Win-back should be targeted | At Risk + Cannot Lose Them: 499 customers, GBP 1.49M past spend. All customers inactive 181+ days: 2,380, GBP 2.34M |
| 4 | Q4 drives the year | Oct-Nov: 25.8% of 2010 revenue and 28.9% of Jan-Nov 2011 (even spread: 16.7% / 18.2%) |
| 5 | One product family has a systemic cancellation issue | Cherry Lights: 28.05% line cancellation vs 1.75% baseline |
| 6 | Country rankings hide account concentration | UK 85.7% of revenue. Ireland (2 accounts = 92%), Netherlands (1 account = 96%), Australia (1 account = 86%) |
| 7 | Revenue rankings can mislead | One order (Paper Craft, Little Birdie) puts a single-order product in the top 5 by revenue |

Full recommendations are in the [Business Recommendations](#business-recommendations) section.

## Dashboard (Power BI)
| Executive Overview | Customer Intelligence |
|---|---|
| ![Executive Overview](powerbi/screenshots/page1_executive_overview.png) | ![Customer Intelligence](powerbi/screenshots/page2_customer_intelligence.png) |
| **Product Performance** | **Geographic Analysis** |
| ![Product Performance](powerbi/screenshots/page3_product_performance.png) | ![Geographic Analysis](powerbi/screenshots/page4_geographic_analysis.png) |

## Approach
1. **Understand and clean:** 1,067,371 raw rows -> 1,049,042 after cleaning (1.72% removed, every step logged). See [docs/cleaning_and_assumptions.md](docs/cleaning_and_assumptions.md).
2. **Engineer features:** time fields, cancellation and non-product flags, invoice-level table.
3. **Explore:** revenue trend, seasonality, order value, concentration.
4. **Customer analytics:** repeat vs one-time buyers, Pareto concentration, RFM scoring.
5. **Segment and assess risk:** named RFM segments and inactivity buckets.
6. **Product and geographic analysis.**
7. **SQL:** the core analyses rebuilt with CTEs and window functions, cross-checked against Python.
8. **Power BI:** star schema, DAX measures, 4-page dashboard; exported findings and dashboard metrics may differ by scope.

## Business recommendations
1. **Protect the core.** Assign named account management to Champions and alert when one stops buying.
2. **Target win-back.** Start with the 499 At Risk and Cannot Lose Them customers.
3. **Drive the second order.** Judge acquisition by conversion to a second purchase.
4. **Plan for Q4 from September.** Stock and campaigns ahead of the Oct-Nov peak.
5. **Investigate Cherry Lights.** Review listing accuracy, quality and fulfilment.
6. **Manage concentrated accounts directly.** Treat Germany (107 customers) and France (93) as the broad-based markets.
7. **Report product rankings by revenue and order count together.**

## Method notes
- **RFM:** Recency = days from 2011-12-10 (dataset end) to last purchase; Frequency = distinct invoices; Monetary = revenue. Each scored 1-5 by quintile.
- **Net revenue** = product revenue after cancellations. Non-product lines (postage, bank charges, adjustments) are excluded.
- **Two cancellation rates:** order-level 17.1% (share of invoices that are cancellations) and line-level 1.75% (share of product lines). They are not interchangeable.

## Limitations
- Revenue only. No cost data, so no profit analysis.
- 22.6% of rows have no Customer ID, so customer-level metrics cover identified customers only.
- Dec 2011 holds 9 days of data. Two years of data limits seasonality evidence.
- "Revenue at risk" is historical spend, not a forecast of loss.
- The data shows patterns, not causes.

## Tech stack
Python (pandas, NumPy, Matplotlib, Seaborn) | SQL (SQLite: CTEs, window functions, subqueries) | Power BI (Power Query, star schema, DAX)

## Repository structure
```
notebooks/   single end-to-end analysis notebook
sql/         business queries
powerbi/     .pbix file and dashboard screenshots
outputs/     exported findings tables
docs/        data dictionary, cleaning log and assumptions
data/        not committed (see below)
```

## Reproduce
1. Download **Online Retail II** from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii).
2. Place `online_retail_II.xlsx` in `data/raw/`.
3. `pip install -r requirements.txt`
4. Open `notebooks/ecommerce_customer_intelligence.ipynb` and run cells in order. The raw file is never modified. See [reproduction notes](docs/reproduction_notes.md) for validation scope.

The PBIX contains imported data; to refresh it, update Power Query source paths to your generated CSV files.

## Dataset
UCI Online Retail II (Chen, 2012). Columns used: Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer ID, Country.
