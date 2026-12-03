USE sakila;

-- 21
SELECT 
    f.film_id, 
    f.title, 
    f.rating, 
    COUNT(i.inventory_id) AS num_ejemplares
FROM film f
LEFT JOIN inventory i 
    ON f.film_id = i.film_id 
    AND i.store_id = 1
WHERE f.rating IN ('PG', 'PG-13')
GROUP BY f.film_id, f.title, f.rating
HAVING COUNT(i.inventory_id) < 3
ORDER BY num_ejemplares ASC, f.title ASC;


-- 22
SELECT 
    f.film_id, 
    f.title, 
    f.length, 
    COUNT(i.inventory_id) AS num_ejemplares
FROM inventory i
RIGHT JOIN film f 
    ON i.film_id = f.film_id 
    AND i.store_id = 2
WHERE f.length >= 120
GROUP BY f.film_id, f.title, f.length
HAVING COUNT(i.inventory_id) = 0
ORDER BY f.title ASC;


-- 23
SELECT 
    c.customer_id, 
    c.first_name, 
    c.last_name, 
    COUNT(r.rental_id) AS num_alquileres
FROM customer c
LEFT JOIN rental r 
    ON c.customer_id = r.customer_id 
    AND r.rental_date >= '2005-05-01' 
    AND r.rental_date < '2005-06-01'
WHERE c.store_id = 1 
  AND c.active = 1
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(r.rental_id) < 3
ORDER BY num_alquileres ASC, c.customer_id ASC;


-- 24
SELECT 
    c.customer_id, 
    c.first_name, 
    c.last_name, 
    COUNT(p.payment_id) AS num_pagos, 
    SUM(p.amount) AS importe_total
FROM payment p
RIGHT JOIN customer c 
    ON p.customer_id = c.customer_id 
    AND p.amount >= 6.00
WHERE c.store_id = 2 
  AND c.active = 1
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(p.payment_id) >= 5
ORDER BY num_pagos DESC, c.customer_id ASC;


-- 25
SELECT 
    f.film_id, 
    f.title, 
    COUNT(DISTINCT i.inventory_id) AS num_ejemplares, 
    COUNT(DISTINCT r.rental_id) AS num_alquileres
FROM film f
LEFT JOIN inventory i 
    ON f.film_id = i.film_id 
    AND i.store_id = 1
LEFT JOIN rental r 
    ON i.inventory_id = r.inventory_id 
    AND r.rental_date >= '2005-05-01' 
    AND r.rental_date < '2005-06-01'
WHERE f.rating = 'PG-13' 
  AND f.length >= 90
GROUP BY f.film_id, f.title
HAVING COUNT(DISTINCT r.rental_id) < 5
ORDER BY num_alquileres ASC, f.title ASC;


-- 26
SELECT 
    a.actor_id, 
    a.first_name, 
    a.last_name, 
    COUNT(f.film_id) AS num_peliculas_r
FROM film f
INNER JOIN film_actor fa 
    ON f.film_id = fa.film_id 
    AND f.rating = 'R'
RIGHT JOIN actor a 
    ON fa.actor_id = a.actor_id
WHERE a.last_name LIKE 'B%'
GROUP BY a.actor_id, a.first_name, a.last_name
HAVING COUNT(f.film_id) >= 4
ORDER BY num_peliculas_r DESC, a.actor_id ASC;


-- 27
SELECT 
    f.film_id, 
    f.title, 
    COUNT(DISTINCT r.rental_id) AS num_alquileres, 
    COUNT(DISTINCT p.payment_id) AS num_pagos, 
    COALESCE(SUM(p.amount), 0.00) AS importe_total
FROM film f
LEFT JOIN inventory i 
    ON f.film_id = i.film_id 
    AND i.store_id = 2
LEFT JOIN rental r 
    ON i.inventory_id = r.inventory_id 
    AND r.rental_date >= '2005-05-01' 
    AND r.rental_date < '2005-06-01'
LEFT JOIN payment p 
    ON r.rental_id = p.rental_id 
    AND p.amount >= 4.00
WHERE f.rating = 'R' 
  AND f.length >= 120
GROUP BY f.film_id, f.title
HAVING COUNT(DISTINCT r.rental_id) < 3
ORDER BY num_alquileres DESC, f.title ASC;