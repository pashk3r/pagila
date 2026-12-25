-- 1st query
SELECT
	c.name AS category,
	COUNT(fc.film_id) AS films_count
FROM
	category c LEFT JOIN film_category fc
	ON fc.category_id = c.category_id
GROUP BY c.category_id, c.name
ORDER BY films_count DESC;

-- 2nd query
SELECT
	a.actor_id,
	a.first_name,
	a.last_name,
	COUNT(r.rental_id) AS rentals_count
FROM
	actor a
	JOIN film_actor fa ON fa.actor_id = a.actor_id
	JOIN inventory i ON i.film_id = fa.film_id
	JOIN rental r ON r.inventory_id = i.inventory_id
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY rentals_count DESC
LIMIT 10;

-- 3rd query
SELECT
	c.name AS category,
	SUM(p.amount) AS total_spent
FROM
	category c
	JOIN film_category fc ON fc.category_id = c.category_id
	JOIN inventory i ON i.film_id = fc.film_id
	JOIN rental r ON r.inventory_id = i.inventory_id
	JOIN payment p ON p.rental_id = r.rental_id
GROUP BY c.category_id, c.name
ORDER BY total_spent DESC
LIMIT 1;

-- 4th query
SELECT f.title
FROM film f
WHERE NOT EXISTS (
    SELECT 1
	FROM inventory i
	WHERE i.film_id = f.film_id
)
ORDER BY f.title;

-- 5th query
WITH ranked AS (
    SELECT
		a.actor_id,
		a.first_name,
		a.last_name,
        COUNT(*) AS films_count,
        DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS rnk
    FROM
		actor a
    	JOIN film_actor fa ON fa.actor_id = a.actor_id
    	JOIN film_category fc ON fc.film_id = fa.film_id
    	JOIN category c ON c.category_id = fc.category_id
    WHERE c.name = 'Children'
    GROUP BY a.actor_id, a.first_name, a.last_name
)

SELECT
	first_name,
	last_name,
	films_count
FROM ranked
WHERE rnk <= 3
ORDER BY films_count DESC, last_name;

-- 6th query
SELECT
	ci.city_id,
	ci.city,
    SUM(CASE WHEN cu.active = 1 THEN 1 ELSE 0 END) AS active_customers,
    SUM(CASE WHEN cu.active = 0 THEN 1 ELSE 0 END) AS inactive_customers
FROM
	city ci
	JOIN address a ON a.city_id = ci.city_id
	JOIN customer cu ON cu.address_id = a.address_id
GROUP BY ci.city_id, ci.city
ORDER BY inactive_customers DESC, ci.city;

-- 7th query
WITH category_rentals AS (
    SELECT
        ci.city_id,
        ci.city,
        ca.name AS category,
        SUM(EXTRACT(EPOCH FROM (r.return_date - r.rental_date)) / 3600) AS total_rental_hours
    FROM
		city ci
    	JOIN address a ON a.city_id = ci.city_id
    	JOIN customer cu ON cu.address_id = a.address_id
    	JOIN rental r ON r.customer_id = cu.customer_id
		JOIN inventory i ON i.inventory_id = r.inventory_id
    	JOIN film f ON f.film_id = i.film_id
   		JOIN film_category fc ON fc.film_id = f.film_id
    	JOIN category ca ON ca.category_id = fc.category_id
    WHERE (ci.city ILIKE 'a%' OR ci.city LIKE '%-%') AND r.return_date IS NOT NULL
    GROUP BY ci.city_id, ci.city, ca.category_id, ca.name
),

ranked_categories AS (
    SELECT
        city,
        category,
        total_rental_hours,
        RANK() OVER (PARTITION BY city_id ORDER BY total_rental_hours DESC) AS category_rank
    FROM category_rentals
)

SELECT
    city,
    category,
    ROUND(total_rental_hours::numeric, 2) AS total_rental_hours
FROM ranked_categories
WHERE category_rank = 1
ORDER BY city;