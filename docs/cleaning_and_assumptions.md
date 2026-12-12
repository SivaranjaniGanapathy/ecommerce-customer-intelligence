# Cleaning Log and Assumptions

## Row-level cleaning
| Step | Rows | Share | Reason |
|---|---|---|---|
| Exact duplicate rows | 12,133 | 1.14% | System re-scans, not repeat purchases |
| Price <= 0 | 6,196 | 0.59% | Zero-revenue rows. Also removed all internal stock-adjustment rows (negative quantity, no "C" invoice, zero price) |
| Missing Description | 0 | 0% | Already removed by earlier steps |
| **Total** | **18,329** | **1.72%** | 1,067,371 -> 1,049,042 rows |

## Flagged, not deleted
- **Non-product codes** (postage, bank charges, discounts, manual and adjustment codes, TEST001, TEST002, and B "ADJUST BAD DEBT"): flagged with IsNonProduct and excluded from product and revenue analysis.
- **Missing Customer ID (22.6%):** kept for revenue, product and country analysis. Excluded only from customer-level analysis.
- **Cancellations:** kept and flagged. Gross revenue uses sales lines; net revenue includes cancellations.

## Issues found during the project
| Issue | Impact | Fix |
|---|---|---|
| 14 test-product rows (TEST001/TEST002, GBP 203.50) | One customer's orders showed 12 instead of 3 | Added to non-product codes |
| StockCode "B" (ADJUST BAD DEBT, GBP 11,062) | Distorted price distribution | Added to non-product codes |
| 171 StockCodes in mixed case, 1 with trailing space | Power BI rejected the product relationship | Strip and uppercase StockCode |
| 622 StockCodes with multiple descriptions | Ambiguous product names | Most frequent description per code |
| Country taken from the customer table | Dropped revenue with no Customer ID | Added dim_Country joined on the transaction's own country |
| Champions share diluted by unidentified-customer revenue | 60.1% instead of 69.3% | Scoped denominator to identified customers |

## Assumptions
- Invoices starting with "C" are cancellations (per UCI documentation).
- RFM snapshot date is the day after the last transaction (2011-12-10).
- Quintile cut-offs are relative, so scores always spread evenly. They don't imply value is evenly distributed.
- The "Loyal Customers" label requires only R >= 4 and F >= 2, so a two-order customer can qualify. This is a known edge case.
- Product figures are quoted at StockCode level.

## Limitations
- Revenue only. No cost data, so no profit.
- Customer analysis covers identified customers only.
- Dec 2011 is a partial month (9 days).
- Two years of data limits seasonality evidence.
- Country shares include unidentified-customer revenue.
- Patterns are shown, not causes.
