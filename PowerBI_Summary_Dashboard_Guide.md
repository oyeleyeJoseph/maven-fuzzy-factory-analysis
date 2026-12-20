# Power BI build guide using the files already uploaded

## Scope and important limitation

This guide uses only the existing `Maven_Fuzzy_Factory_Analysis.xlsx` workbook. Its worksheets have been exported into CSV files in `01_POWER_BI_READY_SUMMARIES`.

These are **summary tables**, not the original row-level source datasets. They support a summary-level dashboard with monthly, product, channel, device, refund and funnel views. They do not support rebuilding the full transaction-level model, recalculating all metrics from raw records, or unrestricted cross-filtering across every dimension.

Do not load these summary CSVs into the raw-table relationships described in the original build guide. In particular, do not connect summary sheets to each other on guessed keys.

## 1. Import the existing summary CSVs

In Power BI Desktop, choose **Get data > Text/CSV** and import the relevant files:

- `monthly.csv`
- `products.csv`
- `channels.csv`
- `devices.csv`
- `refunds.csv`
- `funnel.csv`

`dashboard.csv` and `notes.csv` can be used as reference tables, but the dashboard sheet contains KPI summary cells rather than a detailed fact table. Avoid using it to double-count figures already present in the other summaries.

## 2. Create a two-page report

Use the supplied dashboard previews and background assets in `03_ORIGINAL_PROJECT_FILES` as visual references. Keep the supplied brand assets unchanged. Do not generate a new logo or artwork.

### Page 1 — Business Overview

Use the existing `monthly.csv` for a line chart:
- Axis: Month
- Values: Revenue (USD), or Net revenue (USD) if clearly labelled

Use the existing `channels.csv` for:
- Bar chart: Sessions by Traffic channel
- Table: Traffic channel, Sessions, Orders, Conversion rate, Revenue per session

Use the existing `devices.csv` for:
- Column chart: Sessions by Device
- Table: Device, Sessions, Orders, Conversion rate, Revenue per session

Use KPI cards with these workbook totals:
- Total orders: 32,313
- Gross revenue: $1,938,509.75
- Refunds: $85,338.69
- Net revenue: $1,853,171.06
- Website sessions: 472,871
- Overall conversion: 6.83%
- Average order value: $59.99

These KPI cards can be entered as static values or placed in a one-row KPI table. Clearly label them as workbook-reported totals. Do not imply they recalculate under every summary-table slicer.

### Page 2 — Products and Refunds

Use `products.csv` for:
- Bar chart: Revenue by product
- Column chart: Units sold by product
- Table: Product, units sold, revenue, primary-item units, add-on units, refunded units, refund value

Use `refunds.csv` for:
- Bar chart: Refund rate by product
- Table: Product, items sold, items refunded, refund value, refund rate

Use `funnel.csv` for:
- Funnel visual: Sessions reaching each recorded stage
- Table: Stage, sessions reaching stage, step conversion, share of landing sessions

Use `monthly.csv` for:
- Column chart: Refunds by month, if the exported monthly sheet includes the Refunds (USD) column.

## 3. Model and interactions

Because each exported file is already aggregated at a different level, keep the summary tables **disconnected** unless a real shared key and compatible grain are confirmed. Do not create many-to-many relationships just to make slicers affect all visuals.

A month slicer can filter `monthly.csv`. Product slicers can filter product visuals when sourced from the same product summary table. Channel and device visuals should use their own summary tables. Add a clear note that these are separate summary views and not a fully conformed data model.

## 4. Validation against the supplied workbook

Check the unfiltered report against the source workbook:

| KPI | Expected |
|---|---:|
| Orders | 32,313 |
| Gross revenue | $1,938,509.75 |
| Refunds | $85,338.69 |
| Net revenue | $1,853,171.06 |
| Average order value | $59.99 |
| Website sessions | 472,871 |
| Conversion rate | 6.83% |
| Items sold | 40,025 |
| Refunded items | 1,731 |
| Item refund rate | 4.32% |

Other checks:
- The Original Mr. Fuzzy revenue: $1,211,057.74
- Google Nonbrand sessions: 282,706
- Desktop sessions: 327,027; conversion: 8.50%
- Mobile sessions: 145,844; conversion: 3.09%

## 5. Save and describe accurately

Save the Power BI report as `Maven_Fuzzy_Factory_Summary_Dashboard.pbix`.

Describe it as a **summary-level dashboard built from the supplied Excel analysis workbook**. Do not describe it as a rebuilt transaction-level model or claim that all slicers filter every chart unless that behaviour has been tested in Power BI Desktop.

The original assignment also requests cleaned datasets, SQL scripts, a Power BI dashboard, analytical report, business insights and a 5–10 minute video. The existing package includes the SQL and report, but the original CSV inputs and a native `.pbix` are not present in the uploaded archives.
