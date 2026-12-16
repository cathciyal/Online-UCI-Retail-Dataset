# Online Retail Data Warehouse & Power BI Dashboard

End-to-end analytics project on the **UCI Online Retail dataset**: raw Excel transactions are cleaned in **Python**, loaded into a **PostgreSQL star schema** running in **Docker**, and analysed in a **3-page Power BI dashboard**.

**Pipeline:** Excel → Python (pandas) cleaning → PostgreSQL staging table → star schema (SQL) → Power BI

---

## Key Results

| Metric | Value |
|---|---|
| Raw transactions | 541,909 |
| Validated records after cleaning | 534,041 |
| Total revenue (reconciled with source) | £9,973,698.58 |
| Customers / Products | 5,921 / 3,934 |
| UK share of revenue | 84.4% |
| Revenue from anonymous (guest) customers | 16.9% |
| Repeat buyers among known customers | 65.1% |

---

## Dataset

**UCI Online Retail dataset**: transactions of a UK-based online retailer (12/2010 – 12/2011).
Download it from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/352/online+retail) and place `Online Retail.xlsx` in the `data/` folder. The raw and cleaned data files are not included in this repository because of their size.

---

## Data Cleaning (Python / pandas)

| Step | Rows removed |
|---|---|
| Zero or negative unit prices | 2,517 |
| Remaining bad-debt adjustment ("A" invoice) | 1 |
| Company costs, not sales (AMAZONFEE, BANK CHARGES, CRUK) | 87 |
| Exact duplicate rows | 5,263 |

- Added a `Revenue` column (`Quantity × UnitPrice`).
- Customers without an ID were kept as **guests** (`GUEST_<InvoiceNo>`) with an `is_guest` flag, so their revenue still counts.
- Cancellations (invoices starting with "C") were kept, so net sales stay correct.

---

## Data Warehouse (PostgreSQL star schema)

| Table | Rows | Description |
|---|---|---|
| `fact_sales` | 534,041 | One row per invoice line (quantity, unit price, revenue) |
| `dim_customer` | 5,921 | Customer and country (most frequent country per customer) |
| `dim_product` | 3,934 | Stock code and description (most frequent description) |
| `dim_date` | continuous | Gap-free calendar built with `GENERATE_SERIES` |

The schema is built by `sql/build_star_schema.sql` from a `stg_sales` staging table. A separate `rfm_customer` table scores customers on Recency, Frequency and Monetary value using `NTILE(5)`.

---

## Power BI Dashboard

About 10 DAX measures, including Total Revenue, Orders, Customers, Units Sold (net), Average Order Value, Revenue per Customer, Cancellation Rate, Revenue MoM %, Repeat Customer Rate and Anonymous Revenue Share.

**Pages:**
1. **Sales Overview**: revenue trend, KPIs, top countries
2. **Products**: top products by revenue and units
3. **Customers**: repeat customers, guest vs known customers

<!-- Add screenshots here -->
![Sales Overview](images/page1_overview.png)
![Products](images/page2_products.png)
![Customers](images/page3_customers.png)

---

## How to Run

**1. Start PostgreSQL in Docker**
```bash
docker run -d --name online-uci-retail-db \
  -e POSTGRES_USER=retail -e POSTGRES_PASSWORD=retail -e POSTGRES_DB=retail_dw \
  -p 5433:5432 -v pgdata:/var/lib/postgresql/data postgres:16-alpine
```

**2. Set up Python**
```bash
python -m venv venv
venv\Scripts\activate          # Windows
pip install pandas openpyxl sqlalchemy psycopg2-binary
```

**3. Clean the data and load the staging table**
Run the cleaning script; it writes the cleaned data into the `stg_sales` table.

**4. Build the star schema**
```bash
docker exec -i online-uci-retail-db psql -U retail -d retail_dw < sql/build_star_schema.sql
```

**5. Open the dashboard**
Open the `.pbix` file in Power BI Desktop and connect it to `localhost:5433`, database `retail_dw`.

> The credentials above are local demo values only.

---

## Tech Stack

Python (pandas, SQLAlchemy) · PostgreSQL 16 · Docker · SQL · Power BI (DAX)

## Author

**Aruna Cathciyal Gilbert Radjou**, M.Sc. Data Science, Hochschule Fulda
[LinkedIn](https://www.linkedin.com/in/aruna-cathciyal-28019b225) · [GitHub](https://github.com/cathciyal)