USE sakila;

-- EJERCICIO 1
-- a)
SELECT film_id
FROM film right JOIN film_actor USING(film_id) 
GROUP BY film_id
HAVING count(actor_id) >= 10;
-- b)
SELECT customer_id, first_name, last_name
FROM customer JOIN rental USING(customer_id) JOIN inventory USING(inventory_id) 
WHERE film_id NOT IN (
SELECT film_id
FROM film right JOIN film_actor USING(film_id) 
GROUP BY film_id
HAVING count(actor_id) >= 10
)
GROUP BY customer_id
ORDER BY last_name, first_name, customer_id
; -- ahora mismo sé que querría usar lo de not exist pero no me está saliento entonces no sé si está funcionando o no

-- EJERCICIO 2 
-- a)
SELECT actor_id, COUNT(distinct film_id) AS numero_peliculas
FROM film_actor right JOIN film USING(film_id)
GROUP BY actor_id;
-- b)
-- cuantos actores que hayan salido en 19 peliculas
WITH peliculas_por_actor AS (
	SELECT actor_id, COUNT(distinct film_id) AS numero_peliculas
FROM film_actor right JOIN film USING(film_id)
GROUP BY actor_id
)
SELECT numero_peliculas, COUNT(distinct actor_id) AS numero_actores
FROM peliculas_por_actor
GROUP BY numero_peliculas
ORDER BY numero_peliculas ASC;
-- he puesto que si no tiene actores pues sale un 0, no NULL y no sé si está bien

-- EJERCICIO 3
-- a)
SELECT AVG(amount) AS media_positivos
FROM payment
WHERE amount > 0;
-- b)
SELECT payment_id, p.customer_id, amount, payment_date, rental_date
FROM payment p LEFT JOIN rental r ON p.rental_id = r.rental_id
WHERE amount > (SELECT AVG(amount) AS media_positivos
FROM payment
WHERE amount > 0) AND amount > 0
ORDER BY amount DESC, payment_id ASC;
-- estoy usando el LEFT JOIN para dar prioridad a la tabla de payment, así cuando en rental no haya fecha pues salga NULL pero no me sale ningún NULL

-- EJERCICIO 4
-- a)
SELECT category_id
FROM film_category
WHERE film_id = 1;
-- b)

SELECT film_id, title, AVG(length) AS duracion_media 
FROM film left JOIN film_category USING(film_id)
WHERE category_id IN (
	SELECT category_id
	FROM film_category
	WHERE film_id = 1)
GROUP BY film_id;
-- c)
SELECT film_id, title, length
FROM film left JOIN film_category f1 USING(film_id)
WHERE category_id IN (
	SELECT category_id
	FROM film_category f2
	WHERE f1.film_id = f2.film_id)
    AND length > (
    SELECT  AVG(length) AS duracion_media 
		FROM film JOIN film_category f3 USING(film_id)
		WHERE category_id = (
			SELECT category_id
			FROM film_category 
			WHERE f.category_id = f3.category_id)
			GROUP BY film_id
    )
GROUP BY film_id; -- me estoy liando mucho luego si no lo termino 


-- EJERCICIO 5

-- clientes que hayan alquilado al menos una película de cada categoría
SELECT customer_id, COUNT(DISTINCT category_id) AS numero_cat
FROM customer left JOIN rental USING(customer_id)  left JOIN inventory USING(inventory_id) left JOIN film USING(film_id)  left JOIN film_category USING(film_id)
GROUP BY customer_id
HAVING numero_cat = (SELECT max(category_id) FROM category)
ORDER BY  numero_cat DESC
; -- lo he entendido mal y creía que era que hubiese alquilado en todas las categorías
SELECT customer_id, first_name, last_name, count(return_date)
FROM customer left JOIN rental USING(customer_id)
WHERE customer_id IN (
	SELECT customer_id
    FROM rental left JOIN inventory USING(inventory_id) left JOIN film USING(film_id) left JOIN film_category USING(film_id)
    WHERE category_id IN (
    SELECT category_id 
    from film_category JOIN film using(film_id) join inventory using(film_id)
    group by category_id
    having count(distinct inventory_id) >= 65
    )
)
GROUP BY customer_id
ORDER BY customer_id;
-- no me sale tampoco ninguno con 0 no sé ya si las cosas están bien o mal porque en otro ejercicio creo que también me ha pasado
-- desisto ten feliz navidad