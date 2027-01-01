# SCRIPT 03: CUSTOMER ANALYSIS

# 1: IMPORT LIBRARIES
import pandas as pd
import numpy as np


# 2: LOAD CLEANED DATASET
file_path = r"./customer_retention_cleaned.csv"

df = pd.read_csv(file_path)

print("\n========== DATASET LOADED ==========")
print("Total Rows:", df.shape[0])
print("Total Columns:", df.shape[1])


# 3: CUSTOMER OVERVIEW
print("\n========== CUSTOMER OVERVIEW ==========")

total_customers = df["Customer ID"].nunique()
total_orders = df["Order ID"].nunique()
total_sales = df["Sales"].sum()
total_profit = df["Profit"].sum()
total_quantity = df["Quantity"].sum()

print("Total Customers:", total_customers)
print("Total Orders:", total_orders)
print("Total Sales:", round(total_sales, 2))
print("Total Profit:", round(total_profit, 2))
print("Total Quantity Sold:", total_quantity)


# 4: CUSTOMER-WISE ANALYSIS
print("\n========== CUSTOMER-WISE ANALYSIS ==========")

customer_analysis = df.groupby(
    ["Customer ID", "Customer Name"]
).agg(
    Total_Orders=("Order ID", "nunique"),
    Total_Sales=("Sales", "sum"),
    Total_Profit=("Profit", "sum"),
    Total_Quantity=("Quantity", "sum")
).reset_index()

customer_analysis["Average_Order_Value"] = (
    customer_analysis["Total_Sales"] /
    customer_analysis["Total_Orders"]
)

print(customer_analysis.head(10))


# 5: TOP 10 CUSTOMERS BY SALES
print("\n========== TOP 10 CUSTOMERS BY SALES ==========")

top_customers_sales = customer_analysis.sort_values(
    by="Total_Sales",
    ascending=False
).head(10)

print(
    top_customers_sales[
        ["Customer ID", "Customer Name", "Total_Sales"]
    ]
)


# 6: TOP 10 CUSTOMERS BY PROFIT
print("\n========== TOP 10 CUSTOMERS BY PROFIT ==========")

top_customers_profit = customer_analysis.sort_values(
    by="Total_Profit",
    ascending=False
).head(10)

print(
    top_customers_profit[
        ["Customer ID", "Customer Name", "Total_Profit"]
    ]
)


# 7: CUSTOMERS GENERATING NEGATIVE PROFIT
print("\n========== CUSTOMERS WITH NEGATIVE PROFIT ==========")

loss_customers = customer_analysis[
    customer_analysis["Total_Profit"] < 0
].sort_values(
    by="Total_Profit"
)

print("Number of loss-making customers:", len(loss_customers))

print(
    loss_customers[
        ["Customer ID", "Customer Name", "Total_Sales", "Total_Profit"]
    ].head(10)
)


# 8: CUSTOMER ANALYSIS BY SEGMENT
print("\n========== CUSTOMER ANALYSIS BY SEGMENT ==========")

segment_analysis = df.groupby("Segment").agg(
    Total_Customers=("Customer ID", "nunique"),
    Total_Orders=("Order ID", "nunique"),
    Total_Sales=("Sales", "sum"),
    Total_Profit=("Profit", "sum")
).reset_index()

print(segment_analysis.sort_values(
    by="Total_Sales",
    ascending=False
))


# 9: CUSTOMER ANALYSIS BY REGION
print("\n========== CUSTOMER ANALYSIS BY REGION ==========")

region_analysis = df.groupby("Region").agg(
    Total_Customers=("Customer ID", "nunique"),
    Total_Orders=("Order ID", "nunique"),
    Total_Sales=("Sales", "sum"),
    Total_Profit=("Profit", "sum")
).reset_index()

print(region_analysis.sort_values(
    by="Total_Sales",
    ascending=False
))


# 10: AVERAGE CUSTOMER VALUE
print("\n========== AVERAGE CUSTOMER VALUE ==========")

average_customer_sales = customer_analysis["Total_Sales"].mean()

average_customer_profit = customer_analysis["Total_Profit"].mean()

print("Average Sales per Customer:",
      round(average_customer_sales, 2))

print("Average Profit per Customer:",
      round(average_customer_profit, 2))


# 11: EXPORT ANALYSIS RESULTS
customer_analysis.to_csv(
    "customer_analysis.csv",
    index=False
)

segment_analysis.to_csv(
    "segment_analysis.csv",
    index=False
)

region_analysis.to_csv(
    "region_analysis.csv",
    index=False
)

top_customers_sales.to_csv(
    "top_customers_by_sales.csv",
    index=False
)

top_customers_profit.to_csv(
    "top_customers_by_profit.csv",
    index=False
)

print("\n========== EXPORT COMPLETE ==========")
print("Customer analysis files exported successfully!")