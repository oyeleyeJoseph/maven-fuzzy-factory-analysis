# Neon dashboard layout guide

Use this together with `PowerBI_Dashboard_Build_Guide.md` (data model and measures). This file covers the look: theme, backgrounds, and where each visual goes. `Dashboard_Preview_Page1.png` and `Dashboard_Preview_Page2.png` show the target. They were drawn from the real Maven numbers as a picture to build towards; the actual dashboard must be built in Power BI.

The reference image you shared used figures that do not exist in the Maven data (risk score, inventory value, regional map, customer tiers), so those panels are replaced with ones the data supports.

## 1. Set up the file

1. **View > Themes > Browse for themes** and pick `Maven_Neon_Theme.json`. (If Power BI rejects the file, skip it and set fonts and colours by hand using the colour list in section 5.)
2. **View > Page view > Fit to page.** Keep the default 16:9 canvas (1280 x 720).
3. On each page: **Format page > Canvas background > Image > Add image**. Use `Background_Page1_Overview.png` for page 1 and `Background_Page2_Products_Refunds.png` for page 2. Set **Image fit = Fit** and **Transparency = 0%**.
4. Rename the pages "Overview" and "Products and Refunds".

The backgrounds already contain the dark gradient, the left menu strip, the coloured KPI tiles and the rounded chart panels. Put visuals on top of them using the positions below. For every visual, set the position under **Format > General > Properties > Advanced options** (X, Y, Width, Height).

## 2. Page 1: Overview (background: Background_Page1_Overview.png)

| Item | Visual | X | Y | W | H | Fields |
|---|---|---|---|---|---|---|
| Title | Text box (Segoe UI Semibold 24, white) "Sales & Customer Behaviour Overview" | 170 | 8 | 640 | 36 | |
| Subtitle | Text box (Segoe UI 11, light grey) "Insights. Strategy. Growth." | 170 | 40 | 300 | 22 | |
| Year slicer | Slicer, Dropdown | 860 | 16 | 126 | 30 | DateTable[Year] |
| Device slicer | Slicer, Dropdown | 996 | 16 | 126 | 30 | website_sessions_clean[device_type] |
| Channel slicer | Slicer, Dropdown | 1132 | 16 | 126 | 30 | website_sessions_clean[traffic_channel] |
| Menu | Page navigator (Insert > Buttons > Navigator > Page navigator), vertical | 8 | 75 | 134 | 140 | |
| Product slicer | Slicer, Dropdown | 10 | 560 | 130 | 30 | products_clean[product_name] |
| Card 1 | Card | 170 | 70 | 174 | 86 | [Total Orders] |
| Card 2 | Card | 354 | 70 | 174 | 86 | [Total Revenue] |
| Card 3 | Card | 538 | 70 | 174 | 86 | [Average Order Value] |
| Card 4 | Card | 722 | 70 | 174 | 86 | [Total Refunds] |
| Card 5 | Card | 906 | 70 | 174 | 86 | [Website Sessions] |
| Card 6 | Card | 1090 | 70 | 174 | 86 | [Conversion Rate] |
| Revenue by Month | Area chart | 170 | 168 | 470 | 222 | X: DateTable[Year-Month]; Y: [Total Revenue] |
| Sessions by Device Type | Donut chart | 650 | 168 | 280 | 222 | Legend: device_type; Values: [Website Sessions] |
| Sessions by Marketing Channel | Bar chart (horizontal) | 940 | 168 | 324 | 222 | Y: traffic_channel; X: [Website Sessions] |
| Top Performing Products | Bar chart (horizontal) | 170 | 400 | 390 | 190 | Y: product_name; X: [Product Revenue] |
| Refund Rate by Product | Column chart | 570 | 400 | 340 | 190 | X: product_name; Y: [Refund Rate (Items)] |
| Sales by Product (units) | Stacked column | 920 | 400 | 344 | 190 | X: product_name; Y: [Items Sold]; Legend: order_items_clean[is_primary_item] |
| Performance tiles | 4 small Cards in a row | 180 / 306 / 432 / 558 | 632 | 118 | 66 | [Gross Margin %], [Revenue per Session], [Two-Item Order Share], [Repeat Session Share] |
| Key Insights | Text box (Segoe UI 10, white, bullets) | 700 | 636 | 564 | 70 | see section 4 |

Card settings: **Background off, Border off, Title off**. Callout value 22 pt Segoe UI Semibold, white; category label 10 pt white. Leave the tile colour to the background image.
For the four performance tiles: callout 16 pt, category label 8 pt, same transparent settings. Add a title "Business Performance Summary" as a text box at X 180, Y 604.
Set chart titles under **Format > General > Title**: bold, 12 pt, white, left-aligned (the theme does this already).

## 3. Page 2: Products and Refunds (background: Background_Page2_Products_Refunds.png)

Copy the title, slicers, page navigator and product slicer from page 1 (change the title text to "Product Sales & Refund Analysis"). Then:

| Item | Visual | X | Y | W | H | Fields |
|---|---|---|---|---|---|---|
| Card 1 | Card | 170 | 70 | 263 | 86 | [Refunded Items] |
| Card 2 | Card | 443 | 70 | 263 | 86 | [Total Refunds] |
| Card 3 | Card | 716 | 70 | 263 | 86 | [Refund Rate (Items)] |
| Card 4 | Card | 989 | 70 | 263 | 86 | [Net Revenue] |
| Sales by Product | Clustered column | 170 | 168 | 540 | 240 | X: product_name; Y: [Product Revenue] |
| Primary vs Add-on | Clustered column | 720 | 168 | 544 | 240 | X: product_name; Y: [Items Sold]; Legend: is_primary_item |
| Refund Rate by Product | Bar chart (horizontal) | 170 | 418 | 350 | 292 | Y: product_name; X: [Refund Rate (Items)] |
| Refunds by Month | Column chart | 530 | 418 | 420 | 292 | X: DateTable[Year-Month]; Y: [Total Refunds] |
| Refund Analysis | Table | 960 | 418 | 304 | 292 | product_name, [Items Sold], [Refunded Items], [Refund Rate (Items)] |

Sync the slicers across both pages: **View > Sync slicers**. Sort Refund Analysis by Refund Rate descending.

## 4. Key Insights text (page 1)

Type these as bullets in the text box. They are the full-period results from the SQL analysis, so they will not change with the slicers; say so in the video, or replace them with a Smart narrative visual if you want live text.

- Revenue reached $1.94M from 32,313 orders; December 2014 was the best month.
- Desktop converts at 8.50%, mobile at 3.09%.
- Google nonbrand search supplies 59.8% of all sessions.
- Refund rate is 4.32%; The Original Mr. Fuzzy hit 13.8% in August 2014.

## 5. Colours and fonts

Font: Segoe UI throughout. Navy page `#040A1C`, panel `#0B1739`, panel edge `#1E4AA8`.
Series colours in order: blue `#2E8BFF`, purple `#A45BFF`, green `#2BD15A`, orange `#FF9A2E`, cyan `#2FD3E0`, gold `#F5C531`.
To keep each product the same colour on every chart, set **Format > Visual > Columns/Bars > Colors** manually: Original Mr. Fuzzy blue, Forever Love Bear purple, Birthday Sugar Panda green, Hudson River Mini Bear orange.
Primary items blue, add-on items orange.

## 6. Final checks

- With no slicers, the card values must match the table in step 7 of the main build guide.
- Select Device = mobile: Conversion Rate shows 3.09%. Select Product = The Original Mr. Fuzzy and check that page 2 still responds.
- Click through the page navigator on both pages.
- Save as `Maven_Fuzzy_Factory_Dashboard.pbix`.
