# 01: DATA UNDERSTANDING:


# 1: IMPORT LIBRARIES
import pandas as pd
import numpy as np


# 2: LOAD DATASET
file_path = r"C:\Users\vinay\OneDrive\Documents\Data_analyst_course\PROJECT\DATASETS\sample_-_superstore-Orders.csv"

df = pd.read_csv(file_path)
# print(df)


# 3: VIEW THE DATASET
print("\n========== FIRST 5 ROWS ==========")
print(df.head(5))

print("\n========== LAST 5 ROWS ==========")
print(df.tail(5))


# 4: UNDERSTAND DATASET SIZE
print("\n========== DATASET SHAPE ==========")
print("Rows:", df.shape[0])
print("Columns:", df.shape[1])


# 5: VIEW COLUMN NAMES
print("\n========== COLUMN NAMES ==========")
print(df.columns.tolist())


# STEP 6: UNDERSTAND DATA TYPES AND MISSING VALUES
print("\n========== DATASET INFORMATION ==========")
df.info()


# STEP 7: STATISTICAL SUMMARY
print("\n========== STATISTICAL SUMMARY ==========")
print(df.describe())


# STEP 8: CHECK MISSING VALUES
print("\n========== MISSING VALUES ==========")
print(df.isnull().sum())


# STEP 9: CHECK UNIQUE VALUES
print("\n========== UNIQUE VALUES ==========")

for column in df.columns:
    print(column, ":", df[column].nunique())


# STEP 10: CHECK DUPLICATE ROWS
print("\n========== DUPLICATE ROWS ==========")
print("Total duplicate rows:", df.duplicated().sum())


# STEP 11: CUSTOMER UNDERSTANDING
print("\n========== CUSTOMER ANALYSIS OVERVIEW ==========")

print("Total Customers:", df["Customer ID"].nunique())

print("Total Orders:", df["Order ID"].nunique())

print("Total Sales:", df["Sales"].sum())

print("Total Profit:", df["Profit"].sum())


# STEP 12: CUSTOMER SEGMENT DISTRIBUTION
print("\n========== CUSTOMER SEGMENT DISTRIBUTION ==========")
print(df["Segment"].value_counts())


# STEP 13: REGION DISTRIBUTION
print("\n========== REGION DISTRIBUTION ==========")
print(df["Region"].value_counts())


# STEP 14: CATEGORY DISTRIBUTION
print("\n========== PRODUCT CATEGORY DISTRIBUTION ==========")
print(df["Category"].value_counts())



