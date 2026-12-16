import pandas as pd
from sqlalchemy import create_engine

# Connect to the Docker PostgreSQL
engine = create_engine("postgresql+psycopg2://retail:retail@localhost:5433/retail_dw")

# Read the cleaned CSV
df = pd.read_csv("data/online_retail_clean.csv",
                 dtype={"InvoiceNo": str, "StockCode": str, "CustomerID": str})

# Load it into a staging table
df.to_sql("stg_sales", engine, if_exists="replace", index=False)
print("Rows loaded:", len(df))