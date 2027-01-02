# 04: CUSTOMER PURCHASE BEHAVIOUR

# 1: IMPORT LIBRARIES
import pandas as pd
import numpy as np


# 2: LOAD CLEANED DATASET
from pathlib import Path

file_path = (
    Path(__file__).resolve().parents[1]
    / "customer_retention_cleaned.csv"
)

df = pd.read_csv(file_path)

df["Order Date"] = pd.to_datetime(df["Order Date"])

print("\n========== DATASET LOADED ==========")
print("Total Rows:", df.shape[0])
print("Total Customers:", df["Customer ID"].nunique())


# 3: CALCULATE CUSTOMER ORDER FREQUENCY
print("\n========== CUSTOMER ORDER FREQUENCY ==========")

# Counting unique orders placed by each customer.

customer_frequency = df.groupby(
    ["Customer ID", "Customer Name"]
).agg(
    Total_Orders=("Order ID", "nunique")
).reset_index()

print(customer_frequency.head(10))


# 4: IDENTIFY ONE-TIME AND REPEAT CUSTOMERS
print("\n========== ONE-TIME VS REPEAT CUSTOMERS ==========")

customer_frequency["Customer_Type"] = np.where(
    customer_frequency["Total_Orders"] == 1,
    "One-Time Customer",
    "Repeat Customer"
)

customer_type_summary = customer_frequency[
    "Customer_Type"
].value_counts().reset_index()

customer_type_summary.columns = [
    "Customer_Type",
    "Number_of_Customers"
]

customer_type_summary["Percentage"] = (
    customer_type_summary["Number_of_Customers"]
    / len(customer_frequency) * 100
).round(2)

print(customer_type_summary)


# 5: PURCHASE FREQUENCY DISTRIBUTION
print("\n========== PURCHASE FREQUENCY DISTRIBUTION ==========")

frequency_distribution = customer_frequency[
    "Total_Orders"
].value_counts().sort_index().reset_index()

frequency_distribution.columns = [
    "Number_of_Orders",
    "Number_of_Customers"
]

frequency_distribution["Customer_Percentage"] = (
    frequency_distribution["Number_of_Customers"]
    / len(customer_frequency) * 100
).round(2)

print(frequency_distribution)


# 6: CUSTOMER PURCHASE STATISTICS
print("\n========== CUSTOMER PURCHASE STATISTICS ==========")

average_orders = customer_frequency["Total_Orders"].mean()

median_orders = customer_frequency["Total_Orders"].median()

maximum_orders = customer_frequency["Total_Orders"].max()

minimum_orders = customer_frequency["Total_Orders"].min()

print("Average Orders per Customer:", round(average_orders, 2))
print("Median Orders per Customer:", median_orders)
print("Maximum Orders by a Customer:", maximum_orders)
print("Minimum Orders by a Customer:", minimum_orders)


# 7: TOP 10 CUSTOMERS BY ORDER FREQUENCY
print("\n========== TOP 10 CUSTOMERS BY ORDER FREQUENCY ==========")

top_frequent_customers = customer_frequency.sort_values(
    by="Total_Orders",
    ascending=False
).head(10)

print(top_frequent_customers)


# 8: PREPARE CUSTOMER ORDER DATES
print("\n========== CUSTOMER ORDER DATE ANALYSIS ==========")

# One row per customer and order.

customer_orders = df.groupby(
    ["Customer ID", "Customer Name", "Order ID"]
).agg(
    Order_Date=("Order Date", "min")
).reset_index()

customer_orders = customer_orders.sort_values(
    by=["Customer ID", "Order_Date"]
)

print(customer_orders.head(10))


# 9: CALCULATE DAYS BETWEEN PURCHASES
print("\n========== DAYS BETWEEN CUSTOMER PURCHASES ==========")

customer_orders["Days_Between_Purchases"] = (
    customer_orders.groupby("Customer ID")["Order_Date"]
    .diff()
    .dt.days
)

purchase_intervals = customer_orders.dropna(
    subset=["Days_Between_Purchases"]
)

print(purchase_intervals.head(10))

if not purchase_intervals.empty:
    print(
        "Average Days Between Purchases:",
        round(purchase_intervals["Days_Between_Purchases"].mean(), 2)
    )

    print(
        "Median Days Between Purchases:",
        purchase_intervals["Days_Between_Purchases"].median()
    )
else:
    print("No repeat-purchase intervals available.")


# 10: CUSTOMER-WISE AVERAGE PURCHASE INTERVAL
print("\n========== CUSTOMER-WISE PURCHASE INTERVAL ==========")

customer_purchase_intervals = purchase_intervals.groupby(
    ["Customer ID", "Customer Name"]
).agg(
    Average_Days_Between_Purchases=(
        "Days_Between_Purchases", "mean"
    ),
    Number_of_Intervals=(
        "Days_Between_Purchases", "count"
    )
).reset_index()

customer_purchase_intervals[
    "Average_Days_Between_Purchases"
] = customer_purchase_intervals[
    "Average_Days_Between_Purchases"
].round(2)

print(
    customer_purchase_intervals.sort_values(
        by="Average_Days_Between_Purchases"
    ).head(10)
)


# 11: EXPORT ANALYSIS RESULTS
customer_frequency.to_csv(
    "customer_purchase_frequency.csv",
    index=False
)

customer_type_summary.to_csv(
    "one_time_vs_repeat_customers.csv",
    index=False
)

frequency_distribution.to_csv(
    "purchase_frequency_distribution.csv",
    index=False
)

top_frequent_customers.to_csv(
    "top_customers_by_purchase_frequency.csv",
    index=False
)

customer_orders.to_csv(
    "customer_order_dates.csv",
    index=False
)

customer_purchase_intervals.to_csv(
    "customer_purchase_intervals.csv",
    index=False
)

print("\n========== EXPORT COMPLETE ==========")
print("Customer purchase behaviour files exported successfully!")

