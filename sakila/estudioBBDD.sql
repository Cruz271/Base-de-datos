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

-- aqui es donde empiezo a estudiar las subconsultas:

-- Primer reto:
SELECT title, rental_rate
FROM film 
WHERE rental_rate > (SELECT AVG(rental_rate) FROM film)
GROUP BY film_id
ORDER BY title ASC;
-- Segundo reto:
SELECT actor_id, first_name, last_name
FROM actor
WHERE actor_id NOT IN (select actor_id from film_actor)
order by actor_id ASC;
-- Reto 3:
SELECT film_id, title 
FROM film 
WHERE film_id IN (SELECT film_id FROM inventory WHERE store_id = 2)
ORDER BY title ASC;
-- Reto 4: 
SELECT customer_id, first_name, last_name
FROM customer
WHERE customer_id IN (SELECT customer_id FROM payment WHERE amount > 11.00)
ORDER BY last_name ASC;
-- Reto 5:
SELECT customer_id, first_name, last_name
FROM customer
WHERE customer_id IN (SELECT customer_id FROM payment group by customer_id having count(*) > 40)
ORDER BY customer_id ASC;
-- Reto 6:
SELECT film_id, title
FROM film
WHERE film_id IN (SELECT film_id FROM film_category WHERE category_id IN (SELECT category_id FROM category WHERE name LIKE "Action"))
ORDER BY title ASC;
-- Reto 7: 
SELECT actor_id, first_name, last_name, COUNT(film_id) AS num_peliculas
FROM actor join film_actor using(actor_id)
GROUP BY actor_id
HAVING count(film_id) > (SELECT AVG(num_pelis) FROM (SELECT count(film_id) as num_pelis from film_actor GROUP BY actor_id) AS tabla_film)
ORDER BY num_peliculas DESC, actor_id ASC;

SELECT AVG(total)
FROM (
SELECT customer_id, SUM(amount) AS total
FROM payment
GROUP BY customer_id
) AS tabla_totales;


SELECT AVG(num_pelis)
FROM(
SELECT actor_id, COUNT(film_id) AS num_pelis
FROM film_actor
GROUP BY actor_id
) AS tabla_peliculas;