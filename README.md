# Retail Sales Analysis: profit, returns and opportunity loss

A four-page Excel dashboard over four years of US retail orders: 5,009 orders and 9,994 order lines, 2014 to 2017. It moves from the headline numbers to the two questions that matter: what returns cost us, and where the margin disappears.

## The four pages

<table>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="assets/main-home.png" width="100%" alt="Main home dashboard page">
      <br><sub><b>Main home</b><br>How sales, profit and margin moved across the four years</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="assets/financial-position.png" width="100%" alt="Financial position dashboard page">
      <br><sub><b>Financial position</b><br>Where profit sits by region, category and segment</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="assets/why-we-lost-2015.png" width="100%" alt="Why we lost in 2015 dashboard page">
      <br><sub><b>Why we lost in 2015</b><br>What changed in 2015 while sales were falling</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="assets/opportunity-loss.png" width="100%" alt="Opportunity loss dashboard page">
      <br><sub><b>Opportunity loss</b><br>What returns cost in sales and profit, and where they come from</sub>
    </td>
  </tr>
</table>

## Data

| Field | Meaning |
| --- | --- |
| Order Date, Ship Date, Order Delivery (Days) | When the order was placed and delivered, and the shipping lag |
| Ship Mode, Segment, Region, State, City | How it shipped and who bought it |
| Category, Sub-Category, Product Name | What was sold |
| Sales, Quantity, Discount, Profit | The money side, per line |
| Returns | Orders that came back |

## Results

**1. Sales grew 51% in four years, but profit stopped growing in 2017.** Sales went from 484,248 in 2014 to 733,215 in 2017. Profit rose every year until 2017, then fell slightly (79,183 to 77,712) while sales grew another 20%. The margin, not the revenue, is the problem at the end of the period.

**2. Returns cost 180,504 in sales and 23,232 in profit.** 296 of 5,009 orders came back, and the return rate is almost identical across categories (7.8% to 8.4%), so this is a process problem, not a product problem. Net sales after returns are 2,116,697 against 2,297,201 booked.

**3. Furniture is where the margin goes.** Overall profit margin is 12.43%, but Furniture runs at 2.36%, against Office Supplies and Technology in the high teens. Discounting is the lever: the average discount across all lines is 15.62%.

**4. Central is the weakest region on margin.** West made 88,755 profit on 617,975 (14.4%) and East 86,538 on 637,076 (13.6%), while Central made 43,341 on 487,233 (8.9%) on almost the same revenue as the others.

**What it means:** fix returns and Furniture pricing before pushing more volume, because in 2017 the extra sales did not carry extra profit.

## How it was built

- The data sheet is cleaned once (delivery days, month/year, actual sales net of returns) and every page reads from it.
- The returns table is joined back to orders by Order ID to separate booked sales from actual sales.
- Four dashboard pages are built from pivot tables and charts, with one page per question rather than one page for everything.

## What I'd do next

- Add a discount band analysis: how profit behaves at 0-10%, 10-20%, 20-30% and above 30% discount.
- Track return rate by ship mode, since the returns are spread evenly by category.

## Files

- `dashboard/retail-sales-dashboard.xlsx`: the workbook with the four dashboard pages.
- `data/orders.xlsx`: the full orders data behind the dashboard.
- `assets/`: one image per dashboard page.
- `report-retail-sales-profit-analysis.pdf`: the written analysis, 5 pages. Why profit stopped growing in 2017, what returns cost, and where the margin goes, with the method and the limits.
- `analysis-retail-sales-profit-analysis.sql`: seven queries that reproduce every figure in the report.
