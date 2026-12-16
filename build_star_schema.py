from sqlalchemy import create_engine, text

engine = create_engine("postgresql+psycopg2://retail:retail@localhost:5433/retail_dw")

with open("sql/build_star_schema.sql") as f:
    sql = f.read()

with engine.begin() as conn:
    conn.execute(text(sql))

    # Checks
    for table in ["stg_sales", "fact_sales", "dim_customer", "dim_product", "dim_date"]:
        count = conn.execute(text(f"SELECT COUNT(*) FROM {table}")).scalar()
        print(f"{table}: {count:,} rows")

    stg = conn.execute(text('SELECT ROUND(SUM("Revenue")::numeric, 2) FROM stg_sales')).scalar()
    fact = conn.execute(text("SELECT ROUND(SUM(revenue)::numeric, 2) FROM fact_sales")).scalar()
    print("Revenue staging:", stg, "| Revenue fact:", fact)