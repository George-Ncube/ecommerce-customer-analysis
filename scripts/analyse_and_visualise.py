# WIP: loading data into SQLite for portable analysis
import pandas as pd, sqlite3

customers = pd.read_csv('../data/customers.csv')
orders = pd.read_csv('../data/orders.csv')
print(orders.shape)
print(orders.head())
