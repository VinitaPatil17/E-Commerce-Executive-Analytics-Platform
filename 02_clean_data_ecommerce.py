import pandas as pd
import numpy as np

df = pd.read_csv('/home/claude/ecommerce_project/data/global_superstore_raw.csv', parse_dates=['Order Date', 'Ship Date'])

print("=== RAW SHAPE ===", df.shape)
print("\n=== NULLS ===")
print(df.isnull().sum()[df.isnull().sum() > 0])

# Postal Code is null for most non-US rows (US-only zip system) -> expected, not an error. Leave as-is, not used in analysis.
df = df.drop(columns=['Postal Code'])

# Check for duplicate orders/rows
print("\nDuplicate rows:", df.duplicated().sum())

# Feature engineering
df['Order Year'] = df['Order Date'].dt.year
df['Order Month'] = df['Order Date'].dt.to_period('M').astype(str)
df['Order Quarter'] = df['Order Date'].dt.to_period('Q').astype(str)
df['Shipping Days'] = (df['Ship Date'] - df['Order Date']).dt.days

# Profit margin per line item
df['Profit Margin %'] = np.where(df['Sales'] != 0, (df['Profit'] / df['Sales']) * 100, 0)

# Flag loss-making transactions
df['Is Loss'] = df['Profit'] < 0

df.to_csv('/home/claude/ecommerce_project/data/superstore_clean.csv', index=False)

print("\n=== CLEAN SHAPE ===", df.shape)
print("\n=== KPI SNAPSHOT ===")
print("Total Sales: $%.0f" % df['Sales'].sum())
print("Total Profit: $%.0f" % df['Profit'].sum())
print("Overall Profit Margin: %.2f%%" % (df['Profit'].sum() / df['Sales'].sum() * 100))
print("Total Orders (unique Order ID):", df['Order ID'].nunique())
print("Total Customers:", df['Customer ID'].nunique())
print("Loss-making line items: %d (%.1f%%)" % (df['Is Loss'].sum(), df['Is Loss'].mean()*100))
print("Saved to superstore_clean.csv")
