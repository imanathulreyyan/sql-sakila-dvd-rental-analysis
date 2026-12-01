-- ============================================================
-- Sakila DVD Rental Analysis (SQLite)
-- Author: Imanathul Reyyan
-- Question: Which films, stores and customers drive rentals?
-- ============================================================


-- ============================================================
-- QUERY 1: Top 10 films by number of rentals
-- ============================================================

SELECT f.film_id,
       f.title,
       c.name              AS category,
       COUNT(r.rental_id)  AS total_rentals,
       SUM(p.amount)       AS revenue
FROM rental r
JOIN inventory i      ON r.inventory_id = i.inventory_id
JOIN film f           ON i.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c       ON fc.category_id = c.category_id
LEFT JOIN payment p   ON r.rental_id = p.rental_id
GROUP BY f.film_id, f.title, c.name
ORDER BY total_rentals DESC
LIMIT 10;


-- ============================================================
-- QUERY 2: Store-wise performance
-- ============================================================

SELECT s.store_id,
       ci.city,
       co.country,
       COUNT(r.rental_id)                 AS total_rentals,
       COUNT(DISTINCT r.customer_id)      AS unique_customers,
       SUM(p.amount)                      AS revenue,
       ROUND(SUM(p.amount) / COUNT(r.rental_id), 2) AS revenue_per_rental
FROM rental r
JOIN inventory i  ON r.inventory_id = i.inventory_id
JOIN store s      ON i.store_id = s.store_id
JOIN address a    ON s.address_id = a.address_id
JOIN city ci      ON a.city_id = ci.city_id
JOIN country co   ON ci.country_id = co.country_id
LEFT JOIN payment p ON r.rental_id = p.rental_id
GROUP BY s.store_id, ci.city, co.country;


-- ============================================================
-- QUERY 3: Top 10 customers by total spend
-- ============================================================

SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       ci.city,
       COUNT(r.rental_id) AS total_rentals,
       SUM(p.amount)      AS total_spent
FROM customer c
JOIN rental r       ON c.customer_id = r.customer_id
LEFT JOIN payment p ON r.rental_id = p.rental_id
JOIN address a      ON c.address_id = a.address_id
JOIN city ci        ON a.city_id = ci.city_id
GROUP BY c.customer_id, customer_name, ci.city
ORDER BY total_spent DESC
LIMIT 10;


-- ============================================================
-- QUERY 4: Category-wise rentals and revenue
-- ============================================================

SELECT c.name AS category,
       COUNT(r.rental_id) AS total_rentals,
       SUM(p.amount)      AS revenue
FROM rental r
JOIN inventory i      ON r.inventory_id = i.inventory_id
JOIN film_category fc ON i.film_id = fc.film_id
JOIN category c       ON fc.category_id = c.category_id
LEFT JOIN payment p   ON r.rental_id = p.rental_id
GROUP BY c.name
ORDER BY total_rentals DESC;


-- ============================================================
-- QUERY 5: Monthly rental trend
-- ============================================================

SELECT strftime('%Y-%m', rental_date) AS month,
       COUNT(*) AS rentals
FROM rental
GROUP BY month
ORDER BY month;


-- ============================================================
-- QUERY 6: Data check: how big is each table?
-- ============================================================

SELECT 'actor' AS tbl, COUNT(*) AS row_count FROM actor
UNION ALL SELECT 'film', COUNT(*) FROM film
UNION ALL SELECT 'customer', COUNT(*) FROM customer
UNION ALL SELECT 'inventory', COUNT(*) FROM inventory
UNION ALL SELECT 'rental', COUNT(*) FROM rental
UNION ALL SELECT 'payment', COUNT(*) FROM payment
UNION ALL SELECT 'store', COUNT(*) FROM store;


-- ============================================================
-- QUERY 7: Customer spending groups: how much do the top 25% of customers earn?
-- ============================================================

WITH customer_spend AS (
    SELECT customer_id,
           COUNT(*)    AS payments,
           SUM(amount) AS total_spent
    FROM payment
    GROUP BY customer_id
),
ranked AS (
    SELECT customer_id,
           total_spent,
           NTILE(4) OVER (ORDER BY total_spent DESC) AS spend_group
    FROM customer_spend
)
SELECT spend_group,
       COUNT(*)                                        AS customers,
       ROUND(SUM(total_spent), 2)                      AS revenue,
       ROUND(100.0 * SUM(total_spent) /
             (SELECT SUM(total_spent) FROM customer_spend), 1) AS pct_of_revenue,
       ROUND(AVG(total_spent), 2)                      AS avg_per_customer
FROM ranked
GROUP BY spend_group
ORDER BY spend_group;


-- ============================================================
-- QUERY 8: Late returns: how many rentals came back after the allowed rental duration?
-- ============================================================

SELECT COUNT(*)                                             AS returned_rentals,
       SUM(CASE WHEN days_out > rental_duration THEN 1 ELSE 0 END) AS late_returns,
       ROUND(100.0 * SUM(CASE WHEN days_out > rental_duration THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct,
       ROUND(AVG(days_out), 2)                              AS avg_days_out
FROM (
    SELECT r.rental_id,
           f.rental_duration,
           julianday(r.return_date) - julianday(r.rental_date) AS days_out
    FROM rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f      ON i.film_id = f.film_id
    WHERE r.return_date IS NOT NULL
);


-- ============================================================
-- QUERY 9: Top 10 actors by number of rentals
-- ============================================================

SELECT a.actor_id,
       a.first_name || ' ' || a.last_name AS actor_name,
       COUNT(r.rental_id)                 AS total_rentals
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN inventory i   ON fa.film_id = i.film_id
JOIN rental r      ON i.inventory_id = r.inventory_id
GROUP BY a.actor_id, actor_name
ORDER BY total_rentals DESC
LIMIT 10;


-- ============================================================
-- QUERY 10: Revenue and rentals by film rating
-- ============================================================

SELECT f.rating,
       COUNT(DISTINCT f.film_id) AS films,
       COUNT(r.rental_id)        AS total_rentals,
       ROUND(SUM(p.amount), 2)   AS revenue
FROM film f
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r    ON i.inventory_id = r.inventory_id
LEFT JOIN payment p ON r.rental_id = p.rental_id
GROUP BY f.rating
ORDER BY revenue DESC;


-- ============================================================
-- QUERY 11: Subquery: customers who spent more than the average customer
-- ============================================================

SELECT COUNT(*) AS customers_above_average,
       (SELECT COUNT(*) FROM customer) AS all_customers
FROM (
    SELECT customer_id, SUM(amount) AS total_spent
    FROM payment
    GROUP BY customer_id
    HAVING SUM(amount) > (
        SELECT AVG(customer_total)
        FROM (SELECT SUM(amount) AS customer_total FROM payment GROUP BY customer_id)
    )
);


-- ============================================================
-- QUERY 12: Window function: monthly revenue and month-over-month change
-- ============================================================

WITH monthly AS (
    SELECT strftime('%Y-%m', payment_date) AS month,
           ROUND(SUM(amount), 2)           AS revenue
    FROM payment
    GROUP BY month
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS previous_month,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS change_pct
FROM monthly
ORDER BY month;


-- ============================================================
-- QUERY 13: Films in the catalogue that were never rented
-- ============================================================

SELECT COUNT(*) AS films_never_rented
FROM film f
WHERE f.film_id NOT IN (
    SELECT DISTINCT i.film_id
    FROM inventory i
    JOIN rental r ON i.inventory_id = r.inventory_id
);


-- ============================================================
-- QUERY 14: Window function: top 3 categories in each store
-- ============================================================

WITH store_category AS (
    SELECT i.store_id,
           c.name AS category,
           COUNT(r.rental_id) AS total_rentals
    FROM rental r
    JOIN inventory i      ON r.inventory_id = i.inventory_id
    JOIN film_category fc ON i.film_id = fc.film_id
    JOIN category c       ON fc.category_id = c.category_id
    GROUP BY i.store_id, c.name
),
ranked AS (
    SELECT store_id, category, total_rentals,
           RANK() OVER (PARTITION BY store_id ORDER BY total_rentals DESC) AS rank_in_store
    FROM store_category
)
SELECT store_id, rank_in_store, category, total_rentals
FROM ranked
WHERE rank_in_store <= 3
ORDER BY store_id, rank_in_store;


-- ============================================================
-- QUERY 15: Top 10 countries by customers and revenue
-- ============================================================

SELECT co.country,
       COUNT(DISTINCT c.customer_id) AS customers,
       ROUND(SUM(p.amount), 2)       AS revenue
FROM customer c
JOIN address a  ON c.address_id = a.address_id
JOIN city ci    ON a.city_id = ci.city_id
JOIN country co ON ci.country_id = co.country_id
JOIN payment p  ON c.customer_id = p.customer_id
GROUP BY co.country
ORDER BY revenue DESC
LIMIT 10;
