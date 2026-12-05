"""Load the raw Excel files into BigQuery, without business transformations."""
import pandas as pd
from google.cloud import bigquery

PROJECT = "thc-analytics"
DATASET = "thc_raw"
LOCATION = "EU"
FOLDER = "data/THCAnalyticsInsights"

# table name -> (file name, columns to keep)
FILES = {
    "orders": ("orders_recrutement.xlsx",
               ["date_date", "customers_id", "orders_id", "net_sales"]),
    "sales": ("sales_recrutement.xlsx",
              ["date_date", "customer_id", "order_id", "products_id", "net_sales", "qty"]),
}

client = bigquery.Client(project=PROJECT, location=LOCATION)
client.create_dataset(f"{PROJECT}.{DATASET}", exists_ok=True)

for table, (file_name, columns) in FILES.items():
    # usecols skips the empty extra column in the sales file
    df = pd.read_excel(f"{FOLDER}/{file_name}", usecols=columns)
    df["date_date"] = pd.to_datetime(df["date_date"]).dt.date

    # WRITE_TRUNCATE replaces the table, so re-running never duplicates rows
    config = bigquery.LoadJobConfig(write_disposition="WRITE_TRUNCATE")
    client.load_table_from_dataframe(
        df, f"{PROJECT}.{DATASET}.{table}", job_config=config
    ).result()
    print(f"{table}: loaded {len(df)} rows")