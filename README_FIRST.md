# Maven Fuzzy Factory — Week 2 package using previously uploaded files

This package was prepared from the two ZIP files and the assignment document already uploaded in this conversation. No new logo, artwork or AI-generated dashboard design has been created.

## Power BI-ready summary exports

The existing Excel workbook has these sheets: Dashboard, Monthly, Products, Channels, Devices, Refunds, Funnel, Notes.

Exported summary tables:
- `dashboard.csv` — 10 data rows, 10 columns (from workbook sheet `Dashboard`)
- `monthly.csv` — 40 data rows, 10 columns (from workbook sheet `Monthly`)
- `products.csv` — 7 data rows, 11 columns (from workbook sheet `Products`)
- `channels.csv` — 11 data rows, 11 columns (from workbook sheet `Channels`)
- `devices.csv` — 5 data rows, 7 columns (from workbook sheet `Devices`)
- `refunds.csv` — 38 data rows, 5 columns (from workbook sheet `Refunds`)
- `funnel.csv` — 25 data rows, 6 columns (from workbook sheet `Funnel`)
- `notes.csv` — 18 data rows, 2 columns (from workbook sheet `Notes`)

## What this package contains

- CSV exports of the existing workbook summary sheets (values preserved; no row-level records invented).
- A revised Power BI guide designed for the summary-level data that actually exists.
- The original workbook, report, SQL scripts, DAX measures, Power BI instructions, supplied previews/backgrounds and theme file.
- A presentation script grounded in the figures already in the workbook/report.

## Important limitation

The original uploaded archives did not contain the raw source CSV datasets. The workbook contains aggregate summaries, not the detailed session/order/item/refund records. Therefore:
- These exports can support summary-level visuals in Power BI.
- They cannot substitute for the original raw datasets.
- Do not create guessed relationships between summary tables.
- A native `.pbix` file cannot be generated or tested from this environment; open Power BI Desktop, import the CSV summary tables, follow the included guide and save the report.
- The script explicitly describes the available analysis honestly.

## Key figures from the uploaded workbook

- Orders: 32,313
- Gross revenue: $1,938,509.75
- Refunds: $85,338.69
- Net revenue: $1,853,171.06
- AOV: $59.99
- Sessions: 472,871
- Conversion: 6.83%
- Items sold: 40,025
- Refunded items: 1,731
- Item refund rate: 4.32%
