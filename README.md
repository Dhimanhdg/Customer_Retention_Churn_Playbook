# E-Commerce Customer Retention & Churn Playbook

![E-Commerce Customer Retention Dashboard](3_Power_BI/Customer_Retention_Churn_Playbook.png)

A dual-layer SQL + Power BI business intelligence system built to analyze customer spending tiers, track executive sales metrics, and identify active revenue churn signals.

---

## 🎯 The Business Objective

In the fast-paced e-commerce sector, acquiring new customers can cost up to 5x more than retaining existing ones. The core goal of this project was to build an executive-facing business intelligence workflow designed to solve a critical corporate challenge: **retaining high-value e-commerce spenders and flagging at-risk customers before revenue leaks out.**

Instead of reacting to customer churn after it happens, this playbook implements a proactive retention strategy. By combining database-level customer segmentation with an executive-ready interactive dashboard, the system exposes active revenue leakage, identifies region-specific churn hotspots, and segment customers by value tiers. This enables growth, marketing, and success teams to intervene with surgical precision.

---

## 🛠️ Repository Structure

```
├── 1_Data/
│   └── Financials.csv                       # Raw customer transaction data
├── 2_SQL_Scripts/
│   └── Pro.sql                              # Data aggregation views and segmentation queries
├── 3_Power_BI/
│   ├── Customer_Retention_Churn_Playbook.pbix # Interactive Power BI report file
│   └── Customer_Retention_Churn_Playbook.png  # High-resolution dashboard preview
└── README.md                                # Project documentation
```

---

## 🗃️ Phase 1: Data Architecture & Extraction (SQL Layer)

A dashboard is only as good as the data fueling it. Rather than overloading Power BI's memory with raw, unoptimized data tables, the heavy lifting was performed directly at the database layer. By modeling the data and preparing clean views in SQL, we established clean relational boundaries, applied efficient group-by aggregations, and created performant logical segmentations.

Specifically, we designed dynamic SQL Views using conditional `CASE WHEN` statements to classify users into behavioral and priority buckets based on their transactional footprints.

### Key Query Implementations

#### 1. Dynamic Customer Spending Segmentation
This logic aggregates raw order history to classify customers into discrete value tiers. It identifies "High Value" VIP clients driving the majority of transaction volume:

```sql
CREATE VIEW customer_analytics AS 
SELECT 
    customer_id, 
    SUM(unit_price * quantity) AS total_spent,
    CASE 
        WHEN SUM(unit_price * quantity) > 500 THEN 'High Value'
        WHEN SUM(unit_price * quantity) BETWEEN 200 AND 500 THEN 'Mid Value'
        ELSE 'Low Value' 
    END AS spending_segment
FROM customer_data
GROUP BY customer_id;
```

#### 2. Proactive Churn Recovery Priority Setup
To help retention managers triage their outreach lists, this logic flags customers who have shown warning signs (like multiple cancellations) while excluding paused accounts from high-priority pipelines:

```sql
CREATE VIEW churn_recovery_pipeline AS
SELECT 
    customer_id, 
    cancellations_count,
    subscription_status,
    CASE 
        WHEN subscription_status = 'paused' THEN 'Low Priority'
        WHEN cancellations_count > 3 THEN 'High Priority'
        WHEN cancellations_count <= 3 THEN 'Medium Priority'
        ELSE 'No Action'
    END AS recovery_priority_level
FROM customer_data;
```

#### 3. Core KPI Summary
By calculating high-level health indicators (Total Revenue, Active Customers, and Churn Rate) in a single database view, we minimize DAX overhead and optimize dashboard refresh speeds:

```sql
CREATE VIEW kpi_summary AS
SELECT 
    SUM(unit_price * quantity) AS total_revenue,
    COUNT(DISTINCT CASE WHEN subscription_status = 'active' THEN customer_id END) AS active_customers,
    (SUM(CASE WHEN subscription_status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) AS churn_rate
FROM customer_data;
```

---

## 🎨 Phase 2: User Interface Design & Polish (Power BI Layer)

To transform these backend insights into a premium decision-making tool, we built a highly polished, interactive dashboard. The UI was designed around a clean corporate aesthetic, discarding generic styles in favor of a modern layout that mimics bespoke enterprise software.

We focused on three key design mechanics to maximize visual excellence and usability:

*   **Card Contouring:** To prevent visual clutter, we created custom soft-gray rounded rectangle containers as background shapes placed underneath each KPI visual. This creates clear visual groupings, giving the primary metrics (Total Revenue, Active Customers, Churn Rate) a distinct, card-like modular layout.
*   **Horizontal Array Spacing:** Executive screens require perfect alignment. Using Power BI's "Distribute Horizontally" and alignment tools, we formatted the spacing of KPIs, charts, and filter panes down to the pixel. This ensures the dashboard feels balanced and presents a professional, cohesive layout across desktop and mobile viewing.
*   **Iconography Integration:** We layered transparent, high-quality business symbols next to key indicators (Total Sales, Targets, and Customer Counts). This provides rapid visual anchors, allowing stakeholders to scan the dashboard and digest key takeaways in seconds.

---

## 📈 Phase 3: Dynamic Business Insights

Running these customer datasets through our dual-layer architecture revealed critical takeaways about the company's financial health:

1.  **Retention Over Acquisition:** Analysis of the customer spending tiers confirmed that the **High Value segment drives the vast majority of overall e-commerce revenue**, despite accounting for a small percentage of the total customer count. Consequently, reducing churn within this top tier yields a mathematically higher return on investment than mass customer acquisition.
2.  **Geographical Churn Hotspots:** SQL analysis successfully isolated the top three countries with the highest volume of cancelled subscriptions. This flags critical regional performance drops, allowing logistics and regional marketing teams to address local friction points (such as shipping delays or localized payment issues).
3.  **Active Retention Targeting:** Paired age-demographic and subscription-state queries show clear patterns in behavior. Marketing campaigns can now target Mature vs. Young demographics with customized incentives based on their high-risk cancellation profiles, saving potentially thousands of dollars in monthly recurring revenue (MRR).

---

## 🚀 How to Run the Playbook

1.  **Database Setup:** Run the script in `2_SQL_Scripts/Pro.sql` on your database server to set up the data architecture and compile the underlying Views.
2.  **Import Data:** Load the transaction sheet from `1_Data/Financials.csv` to populate the database tables.
3.  **Explore Dashboard:** Open `3_Power_BI/Customer_Retention_Churn_Playbook.pbix` in Power BI Desktop to explore the interactive visual analytics, slice by segment, and filter by geography.
