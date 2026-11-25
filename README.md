# Olist E-Commerce Analysis: SQL, Power BI and Insight Memo

An end-to-end analysis of the public Brazilian E-Commerce (Olist) dataset (about 100,000 orders, 9 related CSV files). It shows multi-table SQL, data quality work and business insight.

**Tools:** PostgreSQL 18, Power BI Desktop, Excel

## Business questions answered
1. Monthly revenue and month-on-month growth
2. Repeat-customer rate and cohort retention
3. Does late delivery lower review scores, and by how much?
4. Top categories and sellers by revenue, with % of total
5. Payment method and instalment patterns

## Headline findings
- **Growth stalled.** Revenue peaked at 1.00M in Nov 2017 (+52.1% MoM) and has been flat at 850K to 990K a month since early 2018. Total: 13.45M.
- **Late delivery costs reviews.** On-time orders average 4.29 stars, late orders 2.27. Orders 8+ days late average 1.70. 6.7% of delivered orders are late.
- **Customers rarely return.** Only 3.03% placed a second order, and under 1% of any cohort returns in a later month.
- **Seller concentration.** The top 10% of sellers earn 67.4% of revenue. No single category is above 10%.

Full write-up: [docs/insight_memo.docx](docs/insight_memo.docx)

## Repository structure
```
olist-project/
  sql/
    schema.sql                 create schema and 8 tables
    data_quality_checks.sql    row counts, orphan keys, nulls, duplicates, date sanity
    analysis_queries.sql       the 5 business questions (CTEs and window functions)
    reporting_views.sql        three views that Power BI reads
  powerbi/olist.pbix
  docs/
    data_quality_log.docx
    business_questions_results.docx
    insight_memo.docx
  screenshots/
  README.md
```

## How to reproduce
1. Download the dataset from Kaggle ("Brazilian E-Commerce Public Dataset by Olist").
2. Create a database `olist_db` and run `sql/schema.sql`.
3. Import each CSV into its table (csv format, header ON, UTF8).
4. Run `sql/data_quality_checks.sql`, then `sql/analysis_queries.sql`.
5. Run `sql/reporting_views.sql`, then open `powerbi/olist.pbix` (server `localhost`, database `olist_db`).

## Data quality summary
| Check | Result | Decision |
|---|---|---|
| Row counts vs CSV | All 8 tables match | None needed |
| Orphan keys | 0 items without order, 0 orders without customer | None needed |
| Orders with no items | 775 (603 unavailable, 164 canceled, 8 other) | Exclude canceled and unavailable |
| Delivered, no delivery date | 8 | Exclude from delivery analysis |
| Products without category | 610 | Label `unknown` |
| Orders with 2+ reviews | 547 | Keep the latest review per order |
| `customer_id` vs real people | 99,441 vs 96,096 | Use `customer_unique_id` |
| Sparse months | Sep to Dec 2016, Sep to Oct 2018 | Analysis window: Jan 2017 to Aug 2018 |
| Zero-value payments | 9 (3 not_defined, 6 voucher) | Exclude `not_defined` |
| Carrier date before purchase date | Many orders, mostly same-day gaps | Never use the carrier date |

## Power BI model
Star schema: `DimDate` connects to three fact views (`rpt_item_facts`, `rpt_order_facts`, `rpt_payments`). The fact views are not related to each other.

**DAX measures:** `Revenue`, `Orders`, `Avg Order Value`, `Revenue PM`, `MoM %`, `Revenue % of Total`, `Avg Delay Days`, `Late Rate %`, `Avg Review Score`.

| Page | Contents |
|---|---|
| Sales overview | KPI cards, revenue trend, top 10 categories, year slicer |
| Delivery & customer experience | Late rate, average delay, review score, score by delay bucket, late rate by state and by month |

![Sales overview](screenshots/page1_sales_overview.png)
![Delivery and customer experience](screenshots/page2_delivery_cx.png)

## Design decisions
- **Revenue** is item `price`, excluding freight, which is reported separately.
- **People** are counted with `customer_unique_id`, because `customer_id` is created per order.
- **Reviews** are deduplicated to the latest review per order.
- **Late** means delivered on a later calendar day than the estimated date.
- **No foreign keys** were added, so the quality checks could document orphan rows.
- **Items and payments are separate views.** Joining them would repeat rows and double-count revenue.

## Limitations
- The lateness and review link is a correlation, not proof of cause.
- Cohort retention for recent months is short, because the data ends in Aug 2018.
- Payment values include freight, so they are higher than item revenue.
