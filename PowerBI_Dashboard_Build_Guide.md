# Power BI dashboard: build guide

Maven Fuzzy Factory | Week 2 | Track 1

This guide takes about 60 to 90 minutes. At the end you will have the `.pbix` file the assignment asks for. Every number on the dashboard should match the check table in step 7.

## 1. Load the data

1. Open Power BI Desktop > **Get data > Text/CSV**.
2. Load these five files from `01_Cleaned_Data`. Click **Transform Data** instead of Load for each one:
   - `orders_clean.csv`
   - `order_items_clean.csv`
   - `order_item_refunds_clean.csv`
   - `products_clean.csv`
   - `website_sessions_clean.csv`
3. `website_pageviews.csv` is not needed for the dashboard (it is only used for the funnel in the report).

## 2. Power Query steps (document these for Task 1)

For every table:

- Promote the first row to headers (Power BI does this automatically for CSV).
- Check each column type under **Transform > Data Type**:

| Table | Column | Type |
|---|---|---|
| orders_clean | created_at | Date/Time |
| orders_clean | order_month | Date |
| orders_clean | price_usd, cogs_usd, refunded_amount_usd, gross_margin_usd, net_revenue_usd | Fixed decimal number |
| orders_clean | order_id, website_session_id, user_id, primary_product_id, items_purchased | Whole number |
| order_items_clean | created_at, refunded_at | Date/Time |
| order_items_clean | price_usd, cogs_usd, refund_amount_usd | Fixed decimal number |
| order_item_refunds_clean | refunded_at | Date/Time |
| order_item_refunds_clean | refund_amount_usd | Fixed decimal number |
| products_clean | launched_at | Date/Time |
| website_sessions_clean | created_at | Date/Time |
| website_sessions_clean | session_date | Date |
| website_sessions_clean | is_repeat_session | Whole number |

- In `website_sessions_clean`, **leave utm_source, utm_campaign, utm_content and http_referer with their blanks**. They are real untagged sessions. Use the `traffic_channel` and `utm_source_clean` columns for charts.
- Use **Home > Close & Apply**.

Data profiling check: turn on **View > Column quality / Column distribution / Column profile** (use "based on entire dataset"). You should see 0 errors everywhere, and empties only in the four UTM/referer columns and `refunded_at` in order_items_clean.

## 3. Build the model

Go to **Model view** and create these relationships (drag the key from one table to the other):

| From (one side) | To (many side) | Cardinality | Filter direction |
|---|---|---|---|
| website_sessions_clean[website_session_id] | orders_clean[website_session_id] | One to many | Single (sessions filter orders) |
| orders_clean[order_id] | order_items_clean[order_id] | One to many | Single |
| products_clean[product_id] | order_items_clean[product_id] | One to many | Single |
| order_items_clean[order_item_id] | order_item_refunds_clean[order_item_id] | One to many | Single |
| DateTable[Date] | website_sessions_clean[session_date] | One to many | Single |

Create `DateTable` first using the formula at the bottom of `DAX_measures.txt`, then mark it as a date table (**Table tools > Mark as date table**).

Because the date filter runs through the session date, a handful of orders placed just after midnight land in the next month compared with the SQL results (6 orders across the whole period, at most $80 difference in any month). Totals are identical.

## 4. Add the measures

Create a blank table called `_Measures` and paste each measure from `DAX_measures.txt`. Format them: Total Revenue, Net Revenue, Total Refunds, Average Order Value as currency (USD, 2 decimals); Conversion Rate and Refund Rate as percentage with 2 decimals.

## 5. Page 1: Business overview

Canvas size 16:9. Theme colours: navy `#1F3A5F`, teal `#2A9D8F`, orange `#E76F51`, grey `#8D99AE`.

| Row | Visual | Fields |
|---|---|---|
| Top | Six **Card** visuals | Total Orders, Total Revenue, Total Refunds, Average Order Value, Website Sessions, Conversion Rate |
| Middle left (wide) | **Line chart** "Revenue by month" | X: DateTable[Year-Month] (sorted by YearMonthSort); Y: Total Revenue |
| Middle right | **Bar chart** "Top performing products" | Y: products_clean[product_name]; X: Product Revenue; sort descending; data labels on |
| Bottom left | **Bar chart** "Sessions by marketing channel" | Y: website_sessions_clean[traffic_channel]; X: Website Sessions |
| Bottom middle | **Donut or column chart** "Sessions by device type" | Legend/axis: device_type; Values: Website Sessions |
| Bottom right | **Table** | Channel, Sessions, Orders, Conversion Rate, Revenue per Session |

Slicers (top strip or left panel): DateTable[Year], DateTable[Month], website_sessions_clean[device_type], website_sessions_clean[traffic_channel], products_clean[product_name].

## 6. Page 2: Sales by product and refunds

| Visual | Fields |
|---|---|
| Cards | Refunded Items, Total Refunds, Refund Rate (Items), Net Revenue |
| Clustered column "Sales by product" | X: product_name; Y: Product Revenue and Items Sold (use two visuals if scales clash) |
| Stacked column "Primary vs add-on units" | X: product_name; Y: Items Sold; Legend: order_items_clean[is_primary_item] |
| Bar chart "Refund rate by product" | Y: product_name; X: Refund Rate (Items) |
| Column chart "Refunds by month" | X: DateTable[Year-Month]; Y: Total Refunds |
| Table "Refund analysis" | product_name, Items Sold, Refunded Items, Refund Rate (Items), Total Refunds |

Copy the slicers from page 1 and use **View > Sync slicers** so they apply to both pages.

Add a text box title on each page, and a short text box note on page 2: "Refund rate for The Original Mr. Fuzzy was 13.8% (Aug 2014) and 13.3% (Sep 2014) against 2.5% to 5.7% in other 2014 months."

Turn on tooltips and **Edit interactions** so slicers filter every visual.

## 7. Check the dashboard against the SQL results

With no slicers selected, the cards must show:

| Measure | Expected |
|---|---|
| Total Orders | 32,313 |
| Total Revenue | $1,938,509.75 |
| Total Refunds | $85,338.69 |
| Net Revenue | $1,853,171.06 |
| Average Order Value | $59.99 |
| Website Sessions | 472,871 |
| Conversion Rate | 6.83% |
| Refunded Items | 1,731 |
| Refund Rate (Items) | 4.32% |

Other checks: Original Mr. Fuzzy revenue $1,211,057.74; desktop sessions 327,027, mobile 145,844; Google Nonbrand sessions 282,706; highest month 2014-12 at about $144,823.

If a total is off, the usual causes are a wrong relationship direction or a column imported as text.

Slicer test: select Device = mobile. Conversion Rate should show 3.09%; select desktop and it should show 8.50%.

## 8. Save and record

1. Save as `Maven_Fuzzy_Factory_Dashboard.pbix`.
2. Record the 5 to 10 minute video (script in `06_Video_and_Posts/Video_Script.md`).
3. Optional: **File > Export > PDF** for a static copy, and take a screenshot of each page for GitHub and your LinkedIn post.
