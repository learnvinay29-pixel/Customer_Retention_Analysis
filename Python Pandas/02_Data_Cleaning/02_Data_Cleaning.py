# SCRIPT 02: DATA CLEANING

# 1: IMPORT LIBRARIES
import pandas as pd
import numpy as np


# 2: LOAD DATASET
file_path = r"C:\Users\vinay\OneDrive\Documents\Data_analyst_course\PROJECT\DATASETS\sample_-_superstore-Orders.csv"

df = pd.read_csv(file_path)

print("\n========== ORIGINAL DATASET ==========")
print("Rows:", df.shape[0])
print("Columns:", df.shape[1])


# 3: CREATE A WORKING COPY
cleaned_df = df.copy()

print("\nWorking copy created successfully!")


# 4: CHECK MISSING VALUES
print("\n========== MISSING VALUES ==========")

print(cleaned_df.isnull().sum())

print("\nTotal missing values:",
      cleaned_df.isnull().sum().sum())


# 5: CHECK DUPLICATE ROWS
print("\n========== DUPLICATE CHECK ==========")

print("Duplicate rows:",
      cleaned_df.duplicated().sum())


# 6: CONVERT DATE COLUMNS
print("\n========== DATE CONVERSION ==========")

cleaned_df["Order Date"] = pd.to_datetime(
    cleaned_df["Order Date"],
    errors="coerce"
)

cleaned_df["Ship Date"] = pd.to_datetime(
    cleaned_df["Ship Date"],
    errors="coerce"
)

print(cleaned_df[["Order Date", "Ship Date"]].dtypes)


# 7: CHECK INVALID DATE VALUES
print("\n========== INVALID DATE CHECK ==========")

print("Invalid Order Dates:",
      cleaned_df["Order Date"].isnull().sum())

print("Invalid Ship Dates:",
      cleaned_df["Ship Date"].isnull().sum())


# 8: CLEAN TEXT COLUMNS
print("\n========== TEXT CLEANING ==========")

text_columns = cleaned_df.select_dtypes(
    include="object"
).columns

for column in text_columns:
    cleaned_df[column] = cleaned_df[column].str.strip()

print("Whitespace cleaning completed!")


# 9: CHECK NUMERIC COLUMNS
print("\n========== NUMERIC VALIDATION ==========")

print("Negative Sales:",
      (cleaned_df["Sales"] < 0).sum())

print("Negative Quantity:",
      (cleaned_df["Quantity"] < 0).sum())

print("Negative Profit:",
      (cleaned_df["Profit"] < 0).sum())

print("Discount below 0:",
      (cleaned_df["Discount"] < 0).sum())

print("Discount above 1:",
      (cleaned_df["Discount"] > 1).sum())


# 10: CHECK FUTURE-DATED RECORDS
print("\n========== FUTURE DATE CHECK ==========")

analysis_cutoff = pd.Timestamp("2026-12-29")

future_records = cleaned_df[
    cleaned_df["Order Date"] > analysis_cutoff
]

print("Future-dated records:",
      len(future_records))

print(future_records[
    ["Order ID", "Order Date", "Ship Date"]
].head(10))


# 11: CREATE ANALYSIS DATASET
# Excluded future-dated records from historical analysis.
# Keeping the original source data unchanged.

analysis_df = cleaned_df[
    cleaned_df["Order Date"] <= analysis_cutoff
].copy()

print("\n========== ANALYSIS DATASET ==========")

print("Original rows:", len(df))
print("Rows after date filtering:", len(analysis_df))
print("Rows excluded:", len(df) - len(analysis_df))


# 12: FINAL DATA QUALITY CHECK
print("\n========== FINAL DATA QUALITY ==========")

print("Missing values:")
print(analysis_df.isnull().sum())

print("\nDuplicate rows:",
      analysis_df.duplicated().sum())

print("\nData types:")
print(analysis_df.dtypes)


# 13: EXPORT CLEANED DATASET
output_file = "customer_retention_cleaned.csv"

analysis_df.to_csv(output_file, index=False)

print("\nCleaned dataset exported successfully!")
print("File name:", output_file)


