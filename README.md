# 🎬 Sakila DVD Rental Analysis: SQL Project

Which films, stores and customers drive rentals? A SQL analysis of the Sakila DVD rental business: 16,044 rentals, 599 customers and $67,416.51 of payments, written in SQLite with 15 commented queries using JOINs, subqueries, CTEs and window functions.

**Headline:** the two stores perform almost the same, no category earns more than 7.9% of revenue, the top 25% of customers earn 32.5%, and **51.2% of returned rentals came back late.**

## 📌 Project Overview

Sakila is a sample database of a DVD rental company with two stores. This project asks one business question:

> **Which films, stores and customers drive rentals?**

I checked the data first, then wrote 15 queries that answer the question one part at a time: films, stores, categories, customers, actors, countries, late returns and the monthly trend.

| | |
|---|---|
| Rentals analysed | 16,044 (24 May 2005 to 14 Feb 2006) |
| Payments | $67,416.51 in 16,049 payments |
| Customers | 599, living in 108 countries |
| Films | 1,000 (958 have copies in a store) |
| Stores | 2 (Lethbridge, Canada and Woodridge, Australia) |
| Queries | 15, each with a comment that states the question it answers |

## 🛠️ Tools Used

- **SQLite** (the database)
- **DB Browser for SQLite** (writing and running the queries)

## 🖼️ Query Results Preview

### Data check: rows in every table
![Data check: rows in every table](images/query_06_data_check.png)

### Top 10 films by rentals
![Top 10 films by rentals](images/query_01_top_films.png)

### Store performance
![Store performance](images/query_02_store_performance.png)

### Rentals and revenue by category
![Rentals and revenue by category](images/query_04_categories.png)

### Top 10 customers by spend
![Top 10 customers by spend](images/query_03_top_customers.png)

### Customer spending groups (CTE and NTILE window function)
![Customer spending groups (CTE and NTILE window function)](images/query_07_customer_groups.png)

### Late returns
![Late returns](images/query_08_late_returns.png)

### Top 10 actors by rentals
![Top 10 actors by rentals](images/query_09_top_actors.png)

### Revenue by film rating
![Revenue by film rating](images/query_10_film_ratings.png)

### Top 10 countries by customers and revenue
![Top 10 countries by customers and revenue](images/query_15_countries.png)

### Monthly revenue with month-over-month change (LAG window function)
![Monthly revenue with month-over-month change (LAG window function)](images/query_12_monthly_revenue.png)

### Top 3 categories in each store (RANK window function)
![Top 3 categories in each store (RANK window function)](images/query_14_top_categories_per_store.png)

All 15 queries with their outputs are in [`Query_Results.pdf`](Query_Results.pdf), and the screenshots of every query are in the [`images/`](images/) folder.

## 💡 Key Insights

1. 🎞️ **Rentals are spread evenly across films.** BUCKET BROTHERHOOD leads with 34 rentals ($180.66), then ROCKETEER MOTHER (33). Every stocked film was rented between 4 and 34 times (16.7 on average), and the top 10 films make up only 2.0% of rentals.
2. 🏬 **The two stores perform almost the same.** Store 2 (Woodridge, Australia) has 8,121 rentals and $33,726.77. Store 1 (Lethbridge, Canada) has 7,923 rentals and $33,679.79. Store 1 earns $0.10 more per rental ($4.25 versus $4.15), so revenue differs by only 0.1%. All 599 customers rented from both stores.
3. 🏷️ **No category dominates.** Sports leads with 1,179 rentals and $5,314.21 (7.9% of revenue), and the top 5 of 16 categories earn only 35.2%. Sci-Fi earns more than Animation ($4,756.98 versus $4,656.30) despite fewer rentals (1,101 versus 1,166).
4. 🎟️ **PG-13 films earn the most by rating.** PG-13 earns $15,259.16 (22.6%) from 213 films, and G earns the least at $11,664.23 (17.3%) from 171 films.
5. 👥 **Customers are fairly similar, but the top 25% matter.** The average customer spends $112.55 (range $50.85 to $221.55). The top 25% earn 32.5% of revenue and the bottom 25% earn 18.2%. 285 of 599 customers spend more than the average. The biggest customer, KARL SEAL ($221.55), is only 0.33% of revenue.
6. ⏰ **Half of all returns come back late.** Of 15,861 returned rentals, 8,121 (51.2%) were kept longer than the film's allowed rental duration. The average rental lasts 5.03 days, and late rentals are kept about 2.5 days too long.
7. 🎭 **GINA DEGENERES is the most rented actor** with 753 rentals, followed by MATTHEW CARREY (678) and MARY KEITEL (674).
8. 🌍 **India and China lead by country.** India has 60 customers and $6,630.27 (9.8% of payments) and China has 53 customers and $5,802.73. Together they earn 18.4%. The United States is third with 36 customers and $4,110.32.
9. 📈 **July 2005 was the peak.** Revenue was $28,373.89, up 194.6% on June, then fell 15.2% in August.
10. 📦 **42 films have no copies in either store,** so they could never be rented.

## 🎯 Recommendations

- Enforce return dates. Half of all returns are late, so late fees or reminders are worth testing.
- Stock for the whole range. No category earns more than 7.9% of revenue, and 42 films have no copies at all.
- Reward the top 25% of customers, who earn about a third of revenue.
- Look at why Store 2 rents more but earns less per rental, for example through its mix of film prices.

## ⚠️ Limitations

- Sakila is a **sample dataset** of a fictional store. For example, all 599 customers rented from both stores, so the customer and store findings describe this sample only.
- Rentals exist only for **May to August 2005 and February 2006** (182 rentals). There are no rentals from September 2005 to January 2006, so the data cannot show seasonality, and the fall in February 2006 (-97.9%) is not a real drop.
- 5 payments ($9.95) are not linked to a rental, so revenue by film, store and category adds up to $67,406.56, not $67,416.51.
- "Late" means a rental was kept longer than the film's rental duration, measured from the rental and return timestamps. 183 rentals (1.1%) have no return date and are left out of the late-return rate.
- Some city names in this version of the file lost their accented characters (for example "Santa Brbara dOeste"). This does not affect any result.

## 🧹 Data Checks

| Check | Result |
|---|---|
| Tables and rows | 16 tables: actor 200, address 603, category 16, city 600, country 109, customer 599, film 1,000, film_actor 5,462, film_category 1,000, film_text 0, inventory 4,581, language 6, payment 16,049, rental 16,044, staff 2, store 2 |
| Date range | Rentals from 24 May 2005 to 14 Feb 2006 |
| Payments linked to rentals | 16,044 of 16,049 (5 payments, $9.95, have no rental) |
| Rentals without a return date | 183 (1.1%) |
| Customers with rentals in both stores | 599 of 599 |
| Films with copies in a store | 958 of 1,000 |

## 🧠 SQL Skills Used

`JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, aggregate functions, `CASE WHEN`, subqueries, CTEs (`WITH`), window functions (`NTILE`, `RANK`, `LAG`), `UNION ALL`, `STRFTIME` and `JULIANDAY` date functions.

## ▶️ How to Run

1. Install [DB Browser for SQLite](https://sqlitebrowser.org/) (free).
2. Open `sqlite-sakila.db` with **Open Database**.
3. Go to the **Execute SQL** tab and open `queries.sql`, or copy one query at a time.
4. Run a query with `Ctrl + Enter`.

## 📁 Project Structure

```
sql-sakila-dvd-rental-analysis/
├── README.md
├── queries.sql
├── sqlite-sakila.db
├── Query_Results.pdf
└── images/
    ├── query_01_top_films.png
    ├── query_02_store_performance.png
    ├── query_03_top_customers.png
    ├── query_04_categories.png
    ├── query_05_monthly_rentals.png
    ├── query_06_data_check.png
    ├── query_07_customer_groups.png
    ├── query_08_late_returns.png
    ├── query_09_top_actors.png
    ├── query_10_film_ratings.png
    ├── query_11_above_average_customers.png
    ├── query_12_monthly_revenue.png
    ├── query_13_unstocked_films.png
    ├── query_14_top_categories_per_store.png
    └── query_15_countries.png
```

| File | What it is |
|---|---|
| `queries.sql` | 15 commented queries: top films, stores, customers, categories, monthly trend, data check, customer groups, late returns, actors, ratings, subquery, LAG, unstocked films, RANK, countries |
| `sqlite-sakila.db` | The database |
| `Query_Results.pdf` | Every query with its output |
| `images/` | Screenshots of each query run in DB Browser for SQLite |

## 📚 Dataset

Sakila sample database (SQLite version), downloaded from Kaggle ("SQLite Sakila Sample Database" by Atanas Kanev). Sakila was originally created for MySQL as a sample database of a DVD rental store. It is a fictional dataset, so the findings describe this sample only.

## 👤 Author

**Imanathul Reyyan**, BSc Applied Data Analytics, University of Colombo

🌐 [Portfolio](https://imanathulreyyan.github.io) | 💼 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan)
