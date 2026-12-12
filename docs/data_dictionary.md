# Data Dictionary

## Source columns (UCI Online Retail II)
| Column | Description |
|---|---|
| Invoice | Invoice number. A leading "C" marks a cancellation |
| StockCode | Product code |
| Description | Product name (free text, inconsistent over time) |
| Quantity | Units per line. Negative for cancellations |
| InvoiceDate | Invoice date and time |
| Price | Unit price in GBP |
| Customer ID | Customer identifier (missing on 22.6% of rows) |
| Country | Customer country |

## Derived columns
| Column | Definition |
|---|---|
| SourceSheet | Source worksheet (2009-2010 or 2010-2011) |
| IsCancellation | Invoice starts with "C" |
| IsNonProduct | StockCode is an administrative code (postage, bank charges, adjustments, test codes) |
| Revenue | Quantity x Price. **Revenue, not profit** |
| IsSalesLine | Not a cancellation and Quantity > 0 |
| InvoiceYearMonth, InvoiceDayOfWeek, InvoiceHour | Time features from InvoiceDate |
| IsUK | Country is United Kingdom |

## Customer table (RFM)
| Column | Definition |
|---|---|
| Recency | Days from 2011-12-10 to last purchase (lower is better) |
| Frequency | Distinct sales invoices |
| Monetary | Total revenue from sales lines |
| R_Score, F_Score, M_Score | 1-5 quintile scores (Recency reversed) |
| SegmentName | Rule-based segment from R and F (and M for Cannot Lose Them) |
| InactivityBucket | Active (0-90), Cooling Off (91-180), At Risk (181-365), Inactive/Lost (366+) days |

## Power BI model
fact_Sales (one row per line) -> dim_Customer, dim_Product, dim_Date, dim_Country (all many-to-one).
