# Olist – Sales Performance Dashboard (Snowflake + Power BI)

End-to-end BI project on **~100,000 real e-commerce orders** from Olist, a Brazilian marketplace connecting small businesses to online sales channels.

![Dashboard](dashboard.png)

## Business question

> **How are Olist's sales evolving, and which products and regions drive them?**

## Key findings

- **Strong growth in 2017, then a plateau in 2018.** Monthly revenue grew from about R$0.1M (Jan 2017) to about R$1M, with a peak in **November 2017 (Black Friday)**, then stabilised around R$0.8–1M per month.
- **Sales are highly concentrated geographically.** São Paulo (SP) alone generates **nearly 40% of revenue**; SP, Rio de Janeiro (RJ) and Minas Gerais (MG) together account for about 63%.
- **Catalogue size ≠ revenue.** *bed_bath_table* has the most products in the catalogue but ranks only 3rd in revenue, behind *health_beauty* and *watches_gifts*.
- **Almost no repeat customers.** 96,211 orders for 93,104 unique customers (≈1.03 orders per customer): customer retention is a clear area for improvement.

**Recommendations:** expand beyond the South-East, focus on high-basket categories, and launch a retention programme.

## KPIs

| KPI | Value | DAX measure |
|---|---|---|
| Revenue (R$) | 13,181,027 | `CA = SUM(FACT_SALES[REVENUE])` |
| Orders | 96,211 | `Nb commandes = DISTINCTCOUNT(FACT_SALES[ORDER_ID])` |
| Average basket (R$) | 137.00 | `Panier moyen = DIVIDE([CA], [Nb commandes])` |
| Unique customers | 93,104 | `Clients uniques = DISTINCTCOUNT(FACT_SALES[CUSTOMER_UNIQUE_ID])` |

Business rules: delivered orders only, January 2017 – August 2018 (incomplete months excluded), revenue = product price (freight excluded).
All DAX measures were **validated against SQL control queries** in Snowflake.

## Architecture

```
CSV files (Kaggle)
   │  stage + COPY INTO
   ▼
BRONZE  (OLIST.RAW)     raw tables, explicit DDL
   │  SQL (CTAS)
   ▼
SILVER  (OLIST.SILVER)  delivered orders, period filter, English categories
   │  SQL (CTAS)
   ▼
GOLD    (OLIST.GOLD)    star schema: FACT_SALES + DIM_PRODUCT
   │  Power BI (Import mode, key-pair authentication)
   ▼
Power BI dashboard
```

- **Medallion architecture** (Bronze / Silver / Gold) in Snowflake
- **Star schema**: `FACT_SALES` (one row per item sold) linked to `DIM_PRODUCT` (many-to-one)
- **Security**: dedicated service user `POWERBI_USER` with a read-only role on the Gold layer (least privilege), authenticated with an RSA key pair

## Repository content

| File | Description |
|---|---|
| `01_bronze_load.sql` | File format, stage, table DDL, `COPY INTO`, row-count checks |
| `02_silver.sql` | Cleaning and enrichment (filters, joins, category translation) |
| `03_gold.sql` | Star schema and KPI control query |
| `04_powerbi_access.sql` | Read-only role and service user for Power BI |
| `olist_dashboard.pbix` | Power BI report |
| `dashboard.png` | Dashboard screenshot |

## Tools

Snowflake · SQL · Power BI · DAX

## Data source

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). Amounts are in Brazilian reais (R$).

## Next steps
## Analyse de la croissance mensuelle

**Ajouts :**
- Une table `Calendrier` (DAX), reliée à `FACT_SALES[ORDER_DATE]` et marquée comme table de dates
- Une mesure `CA mois précédent` : `CALCULATE([CA], DATEADD(Calendrier[Date], -1, MONTH))`
- Une mesure `Croissance mensuelle %` : `DIVIDE([CA] - [CA mois précédent], [CA mois précédent])`
- Une page « Croissance mensuelle » avec une mise en forme conditionnelle (vert = hausse, rouge = baisse)

**Ce que montrent les données :**
- Novembre 2017 : **+52,4 %** de chiffre d'affaires, l'effet Black Friday
- Décembre 2017 : **−26,5 %**, la retombée juste après
- En 2018, la croissance se stabilise entre −12 % et +15 % par mois
- Monthly growth rate (%) with a calendar table
- Delivery performance and customer reviews analysis
- Customer retention analysis

---
*Author: Sarah Ait Oubelli*
