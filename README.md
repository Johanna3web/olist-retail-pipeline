# Olist Retail Pipeline

End-to-end PostgreSQL 18 ELT pipeline and Tableau Public dashboard analysing ~100,000 Brazilian e-commerce orders (Sept 2016 to Aug 2018) in BRL.

- **Tableau Public Dashboard:** [View Interactive Dashboard](https://public.tableau.com/views/OlistE-CommerceSalesDeliveryCustomerRetention/Dashboard1)
- **Key Findings:** Late deliveries drop average review scores from 4.29 to 2.57; only 3.0% of customers (2,801 of 93,358) reorder; average delivery ranges from 8.8 days (SP) to 29.4 days (RR).
- **Run Order:** `sql/01_create_raw_tables.sql` -> `sql/02_load_raw.sql` -> `sql/03_clean_tables.sql` -> `sql/04_analysis_queries.sql` -> `sql/05_export_csvs.sql`
- **Dataset:** Brazilian E-Commerce Public Dataset by Olist on Kaggle (excluded from Git via `.gitignore`).
