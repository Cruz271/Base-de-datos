USE sakila;

SELECT f.film_id, title, count(distinct(i.inventory_id)) AS num_ejemplares, count(distinct(rental_id)) AS num_alquileres
FROM film f
	LEFT JOIN inventory i ON f.film_id = i.film_id
    AND i.store_id = 1
    LEFT JOIN rental rt ON i.inventory_id = rt.inventory_id
    AND YEAR(rental_date) = 2005
    AND MONTH(rental_date) = 5
    WHERE rating = "PG-13" 
    AND length >= 90
GROUP BY f.film_id
HAVING COUNT(distinct rt.rental_id) < 5
ORDER BY count(distinct(rental_id)) ASC, title ASC;

SELECT customer.customer_id, first_name, last_name , count(amount) AS num_pagos, sum(amount) AS importe_total
FROM payment 
	RIGHT JOIN customer ON payment.customer_id = customer.customer_id
    AND store_id = 2
    AND amount >= 6.00
    AND customer.active = 1
GROUP BY customer.customer_id
HAVING count( amount) >= 5
ORDER BY count( amount) DESC, customer_id ASC;

SELECT f.film_id, title, rating, COUNT(inventory_id) AS num_ejemplares
FROM film f
	LEFT JOIN inventory i ON f.film_id = i.film_id
    AND i.store_id = 1
WHERE rating LIKE "PG-13" OR rating LIKE "PG"
GROUP BY f.film_id
HAVING count(inventory_id) < 3
ORDER BY count(inventory_id) ASC, title ASC;

SELECT f.film_id, title, length, count(inventory_id) AS num_ejemplares
FROM inventory i
	RIGHT JOIN film f ON f.film_id = i.film_id
    AND i.store_id = 2
WHERE length >= 120
GROUP BY f.film_id
having count(inventory_id) = 0
ORDER BY title ASC;

