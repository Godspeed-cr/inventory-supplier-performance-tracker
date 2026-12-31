# Inventory & Supplier Performance Tracker

### An End-to-End Supply Chain Analytics Project

An integrated supply chain analytics solution built using **MySQL, Python, Excel and Power BI** to evaluate inventory health, monitor supplier performance, identify replenishment requirements and support operational decision-making.

## Project Overview

This project analyses simulated supply chain data across multiple warehouses and suppliers. It combines database querying, Python-based analysis, spreadsheet reporting and interactive Power BI dashboards to identify operational risks and improve inventory and supplier management.

## Tools & Technologies

| Technology | Application |
|---|---|
| MySQL | Database design, data management and SQL analysis |
| Python | Data cleaning, analysis and analytical outputs |
| Excel | Formula-based analysis and reporting dashboard |
| Power BI | Interactive dashboards and KPI monitoring |

## Dataset Overview

| Dataset | Records |
|---|---:|
| Suppliers | 6 |
| Products | 30 |
| Inventory records | 90 |
| Purchase orders | 86 |

**Warehouses:** Mumbai, Delhi and Chennai.

**Reporting date:** 12 December 2026.

*All operational data is simulated for portfolio demonstration.*

## Key Business Findings

| KPI | Result |
|---|---:|
| Total inventory value | $64,099.10 |
| Total stock units | 12,048 |
| Low-stock products | 6 |
| Total purchase orders | 86 |
| Open purchase orders | 6 |
| Overdue open orders | 2 |
| Overall on-time delivery rate | 71.25% |
| Dead-stock proxy value | $26,600 |

### Supplier Performance

Pacific Source was identified as the major supplier risk:

- On-time delivery rate: **13.3%**
- Average delivery delay: **6.07 days**
- Open purchase orders: **6**

All six currently open purchase orders were associated with Pacific Source.

### Inventory Analysis

The analysis identified inventory concentration, low-stock products and potential excess inventory.

The $26,600 dead-stock figure is an indicative proxy based on stock levels and purchase-order history. It is not confirmed dead stock because sales and consumption data were unavailable.

## Power BI Dashboard

The Power BI solution contains four analytical pages:

1. **Executive Overview:** Overall inventory and procurement KPIs.
2. **Supplier Performance:** Supplier delivery performance and risk identification.
3. **Inventory & Replenishment:** Stock health, low-stock products and replenishment analysis.
4. **External Risk:** Historical external factors and supply chain context.

## Project Structure

```text
inventory-supplier-performance-tracker/
│
├── data/
│   ├── abc_analysis.csv
│   ├── dead_stock_proxy.csv
│   ├── external_risk_monthly_2023_2025.csv
│   ├── open_orders_as_of_2026-12-12.csv
│   ├── product_inventory_analysis.csv
│   ├── reorder_plan_indicative.csv
│   ├── supplier_performance.csv
│   └── README.md
│
├── excel/
│   └── Inventory_Supplier_Performance_Excel_Dashboard.xlsx
│
powerbi/
├── inventory_tracker_v8.pbit
├── inventory_tracker.v8.pbix
├── inventory_tracker_v8.pdf
└── README.md
│
├── python/
│   ├── Inventory_Supplier_Performance_Analysis.ipynb
│   └── README.md
│
├── report/
│   ├── Stakeholder_Report.pdf
│   ├── Stakeholder_Report.docx
│   └── README.md
│
├── sql/
│   ├── 01_schema_mysql.sql
│   ├── 02_sample_data_mysql.sql
│   └── 03_analysis_queries_mysql.sql
│
└── README.md
```

## Business Recommendations

1. Review Pacific Source's delivery performance and establish corrective actions.
2. Prioritise monitoring of overdue purchase orders.
3. Review excess inventory and validate slow-moving stock using consumption data.
4. Improve replenishment planning for low-stock products.
5. Monitor supplier delivery KPIs through regular reporting.

## Limitations

- Operational data is simulated.
- Dead-stock identification is indicative and requires sales or consumption data for confirmation.
- External risk data is historical contextual information, not evidence of direct causation.
- Historical external data should be refreshed before making current operational decisions.

## Author

**Kiran B A**

PG Business Analytics  
Manipal Academy of Higher Education

