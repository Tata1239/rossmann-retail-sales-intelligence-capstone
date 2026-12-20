
from fabric_db import run_query

sql = """
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT store) AS total_stores,
    SUM(CAST(sales AS BIGINT)) AS total_sales,
    SUM(CAST(customers AS BIGINT)) AS total_customers
FROM analytics.fct_daily_sales
"""

print("Testing Fabric SQL connection...", flush=True)

try:
    result = run_query(sql)
    print("\nFABRIC CONNECTION SUCCESSFUL")
    for row in result:
        print(row)

except Exception as error:
    print("\nFABRIC CONNECTION FAILED")
    print(type(error).__name__)
    print(error)
