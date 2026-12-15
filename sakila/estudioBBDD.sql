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

-- bloque 1 ejercicio 5

SELECT film_id, title, length
FROM film
WHERE length > (SELECT AVG(length) FROM film)
ORDER BY length DESC, film_id ASC;

-- bloque 1 ejercicio 6

SELECT customer_id, first_name, last_name, sum(amount) AS total_pagado 
FROM customer JOIN payment USING(customer_id)
GROUP BY customer_id
HAVING SUM(amount) > (SELECT (SELECT SUM(amount) FROM payment) / (SELECT COUNT(customer_id) FROM customer))
ORDER BY total_pagado DESC, customer_id ASC;

-- bloque 1 ejercicio 1


SELECT film_id, title, length
FROM film
WHERE film_id IN 
	(SELECT film_id FROM film_category
        WHERE category_id IN 
        (SELECT category_id FROM film_category
                GROUP BY category_id
                   HAVING  COUNT(film_id) >= 65
               ))
ORDER BY title , film_id;

SELECT category_id FROM film_category
                GROUP BY category_id
                   HAVING  COUNT(film_id) >= 65
               ;
-- bloque 3 ejercicio 2
WITH actores_mas_35_film AS 
	(SELECT actor_id
FROM film_actor
group by actor_id
HAVING COUNT(film_id) >= 35)
SELECT film_id, title, rating
FROM film
WHERE film_id IN (SELECT film_id FROM film_actor WHERE actor_id IN (select actor_id from actores_mas_35_film))
order  by title, film_id;

SELECT actor_id
FROM film_actor
group by actor_id
HAVING COUNT(film_id) >= 35;

-- bloque 1, ejercicio 2

SELECT payment_id, customer_id, payment_date, amount
FROM payment
WHERE customer_id IN (SELECT customer_id
 FROM payment 
 GROUP BY customer_id
 HAVING SUM(amount) > 180)
 ORDER BY customer_id, payment_date, payment_id;
 
 -- condición: que el cliente de ese pago haya pagado en total más de 180
 -- necesito calcular antes el total pagado por cada cliente, SUM(amount) agrupado por customer_id -> subconsulta
 -- me devuelve customer_id -> subconsulta con IN 
 
 -- primero la consulta sola para comprobarla
 SELECT customer_id
 FROM payment 
 GROUP BY customer_id
 HAVING SUM(amount) > 180;
 
 -- resultado con with
 with clientes_grandes AS (SELECT customer_id
 FROM payment 
 GROUP BY customer_id
 HAVING SUM(amount) > 180)
 SELECT payment_id, customer_id, payment_date, amount
FROM payment
WHERE customer_id IN (select customer_id FROM clientes_grandes)
 ORDER BY customer_id, payment_date, payment_id;
 
 -- bloque 1 ejercicio 7
 SELECT f1.film_id, f1.title, f1.rating, f1.replacement_cost
 FROM film AS f1
 WHERE replacement_cost > 
	(SELECT avg(f2.replacement_cost)
    from film AS f2
	WHERE f1.rating = f2.rating)
    ORDER BY film_id;
    
    -- EXPLICACIONES PORQUE SOY ESPECIAL 	
 
    SELECT title, length
    FROM film
    WHERE length > (SELECT AVG(length) FROM film);
    
    -- quiero los titulos de las películas de la categoría Children
    
    -- primero el identificador de la categoría
    SELECT category_id FROM category WHERE name = 'Children';
    
    SELECT film_id FROM film_category WHERE category_id = 3;
    
    SELECT film_id FROM film_category WHERE category_id IN (SELECT category_id FROM category WHERE name = 'Children');
    -- el chungo 
    
    SELECT first_name, last_name 
    FROM customer;
 -- los voy creando 1 a 1
 
    SELECT title FROM film WHERE title = 'ALONE TRIP';
	SELECT inventory_id FROM inventory WHERE film_id IN (SELECT film_id FROM film WHERE title = 'ALONE TRIP');
    SELECT rental_id FROM rental WHERE inventory_id IN (SELECT inventory_id FROM inventory WHERE film_id IN (SELECT film_id FROM film WHERE title = 'ALONE TRIP'));
    SELECT customer_id FROM customer WHERE customer_id IN (SELECT customer_id FROM rental WHERE inventory_id IN (SELECT inventory_id FROM inventory WHERE film_id IN (SELECT film_id FROM film WHERE title = 'ALONE TRIP')));
    SELECT 
    first_name, last_name
FROM
    customer
WHERE
    customer_id IN (SELECT 
            customer_id
        FROM
            rental
        WHERE
            inventory_id IN (SELECT 
                    inventory_id
                FROM
                    inventory
                WHERE
                    film_id IN (SELECT 
                            film_id
                        FROM
                            film
                        WHERE
                            title = 'ALONE TRIP')));
                            
-- ahora el parentesis que cambia según la fila

SELECT f1.film_id, f1.title, f1.rating, f1.replacement_cost
FROM film AS f1
WHERE f1.replacement_cost > (
	SELECT AVG(f2.replacement_cost)
    FROM film AS f2 
    WHERE f2.rating = f1.rating);
    
    -- otro porro
    
    SELECT f.film_id, f.title, f.length, fc1.category_id
    FROM film AS f JOIN film_category AS fc1 USING(film_id)
    WHERE f.length > (SELECT AVG(length) FROM film AS f2 JOIN film_category AS fc2 USING(film_id)
		WHERE fc1.category_id = fc2.category_id);
        
-- siguiente ejemplo

WITH recuento AS (
	SELECT rating, COUNT(*) AS num_peliculas
    FROM film
    GROUP BY rating
)
SELECT rating, num_peliculas
FROM recuento
WHERE num_peliculas > (SELECT AVG(num_peliculas) FROM recuento);

-- a ver si me sale de una puta vez

WITH alquileres AS(
	SELECT customer_id, count(*) AS total_alquileres
    FROM rental
    GROUP BY customer_id
)
SELECT customer_id, total_alquileres
FROM customer JOIN alquileres USING(customer_id)
WHERE total_alquileres > (SELECT AVG(total_alquileres) FROM alquileres);


-- bloque 2 ejercicio 6 otra vez
WITH peliculas AS (
	SELECT category_id, COUNT(distinct film_id) AS numero_peliculas
    FROM film_category RIGHT JOIN category USING(category_id)
    GROUP BY category_id
)
SELECT category_id, name, numero_peliculas
FROM peliculas JOIN category USING(category_id)
WHERE numero_peliculas > (SELECT AVG(numero_peliculas) FROM peliculas)
ORDER BY numero_peliculas DESC, category_id ASC;

-- otro ejercicio

-- numero de copias que tienen en inventory. 

WITH numeracion AS (
	SELECT film_id, title, count(inventory_id) AS numero_copias
    FROM inventory RIGHT JOIN film USING(film_id)
    GROUP BY film_id
)
SELECT *
FROM numeracion
ORDER BY numero_copias, film_id;

SELECT title, count(inventory_id) AS numero_copias
    FROM inventory RIGHT JOIN film USING(film_id)
    GROUP BY film_id
    ORDER BY numero_copias, film_id;
    
    -- bloque 1 ejercicio 5
    
SELECT film_id, title, length
FROM film
WHERE length > (SELECT AVG(length) FROM film)
ORDER BY length DESC, film_id ASC;

-- bloque 1 ejercicio 2

SELECT payment_id, customer_id, payment_date, amount
FROM payment
WHERE customer_id IN (SELECT customer_id FROM payment GROUP BY customer_id HAVING sum(amount) > 180)
ORDER BY customer_id, payment_date, payment_id;

-- bloque 1 ejercicio 1

SELECT film_id, title, length
FROM film
WHERE film_id IN (SELECT film_id FROM film_category WHERE category_id IN (SELECT category_id FROM film_category GROUP BY category_id HAVING count(film_id) >= 65))
ORDER BY title, film_id;

-- bloque 1 ejercicio 6

WITH pagado AS (
	SELECT customer_id, first_name, last_name, SUM(amount) AS total_pagado
    FROM payment right JOIN customer USING(customer_id)
    GROUP BY customer_id
)
SELECT *
FROM pagado 
WHERE total_pagado > (SELECT SUM(total_pagado) FROM pagado) / (SELECT count(customer_id) FROM customer)
ORDER BY total_pagado DESC, customer_id ASC;

-- bloque 1 ejercicio 7

SELECT f1.film_id, f1.title, f1.rating, f1.replacement_cost
FROM film  f1
WHERE f1.replacement_cost > (
	SELECT AVG(f2.replacement_cost) FROM film  f2
    WHERE f2.rating = f1.rating
)
ORDER BY f1.rating, f1.replacement_cost DESC, f1.film_id;

-- bloque 2 ejercicio 1

SELECT 
    actor_id, first_name, last_name
FROM
    actor
WHERE
    actor_id IN (SELECT 
            actor_id
        FROM
            film_actor
        WHERE
            film_id IN (SELECT 
                    film_id
                FROM
                    film
                WHERE
                    film_id IN (SELECT film_id
FROM inventory JOIN rental USING(inventory_id)
GROUP BY film_id
HAVING COUNT(DISTINCT rental_id) >=30)))
ORDER BY last_name, first_name, actor_id;

SELECT film_id
FROM inventory JOIN rental USING(inventory_id)
GROUP BY film_id
HAVING COUNT(DISTINCT rental_id) >=30;

-- bloque 1 ejercicio 8

SELECT 
    store_id, customer_id, first_name, last_name, SUM(amount)
FROM
    customer cfuera
        JOIN
    payment p USING (customer_id)
GROUP BY cfuera.customer_id
HAVING SUM(amount) < (SELECT 
        SUM(amount)
    FROM
        payment
            JOIN
        customer cdentro USING (customer_id)
    WHERE
        cfuera.store_id = cdentro.store_id
            AND cdentro.customer_id != cfuera.customer_id);


-- bloque 2 ejercicio 1

SELECT actor_id, first_name, last_name
FROM actor
WHERE actor_id IN (
		SELECT actor_id FROM film_actor 
        WHERE film_id IN (
			SELECT film_id FROM film LEFT JOIN inventory USING(film_id) LEFT JOIN rental USING(inventory_id)
           GROUP BY film_id HAVING COUNT(rental_id) >= 30
        )
)
GROUP BY actor_id
ORDER BY last_name, first_name, actor_id;

-- bloque 2 ejercicio 2

(SELECT actor_id
 FROM film JOIN film_actor USING(film_id) GROUP BY actor_id HAVING AVG(length) > 130);

SELECT inventory_id, film_id, store_id
FROM inventory
WHERE film_id IN (SELECT film_id
 FROM film JOIN film_actor WHERE actor_id IN (SELECT actor_id
 FROM film_actor JOIN film USING(film_id) GROUP BY actor_id HAVING AVG(length) > 130))
ORDER BY film_id, store_id, inventory_id;

-- solución profesor
SELECT actor_id
FROM film_actor JOIN film USING(film_id)
GROUP BY actor_id
HAVING avg(length) > 130;
-- como lo tengo yo por ahora pero claro... 

SELECT distinct inventory_id, film_id, store_id
FROM inventory JOIN film USING(film_id)
	JOIN film_actor USING(film_id)
    WHERE actor_id IN (SELECT actor_id
FROM film_actor JOIN film USING(film_id)
GROUP BY actor_id
HAVING avg(length) > 130)
ORDER BY film_id, store_id, inventory_id;

-- bloque 2 ejercicio 3
WITH numero_actores AS (SELECT film_id, count(actor_id) AS totales
FROM film_actor
GROUP BY film_id)
SELECT rating, MAX(totales), MIN(totales), count(film_id) AS numero_peliculas
FROM film left JOIN numero_actores USING(film_id)
GROUP BY rating
order by rating;

-- numero de actores por película
SELECT film_id, count(actor_id)
FROM film_actor
GROUP BY film_id;
-- si quieres agrupar después de haber agrupado seguramente necesites una subconsulta en el FROM

-- bloque 1,3,5,7
-- bloque 3 ejercicio 1

-- SOLUCIÓN PROFE
SELECT 
    customer_id, first_name, last_name, country
FROM
    country
        JOIN
    city USING (country_id)
        JOIN
    address USING (city_id)
        JOIN
    customer USING (address_id)
WHERE
    country_id IN (SELECT 
            country_id
        FROM
            payment
                LEFT JOIN
            customer USING (customer_id)
                LEFT JOIN
            address USING (address_id)
                LEFT JOIN
            city USING (city_id)
        GROUP BY customer_id
        HAVING (SUM(amount) >= 200));
    
-- MI SOLUCIÓN
SELECT 
    customer_id, first_name, last_name, country
FROM
    country
        JOIN
    city USING (country_id)
        JOIN
    address USING (city_id)
        JOIN
    customer USING (address_id)
WHERE country_id IN (
    SELECT country_id  FROM city WHERE city_id IN (
		SELECT  city_id FROM  address  WHERE address_id IN (
			SELECT   address_id FROM customer WHERE customer_id IN (
				SELECT  customer_id FROM payment GROUP BY customer_id HAVING SUM(amount) >= 200
                )
			)
		)
	)
ORDER BY country, customer_id;

-- bloque 3 ejercicio 3
WITH copias_totales AS (
SELECT inventory_id, count(rental_id) AS cuenta
FROM rental RIGHT JOIN inventory USING(inventory_id)
GROUP BY inventory_id)
SELECT cuenta, count(inventory_id)
FROM copias_totales
GROUP BY cuenta
ORDER BY cuenta ASC;

-- bloque 3 ejercicio 5
SELECT customer_id, first_name, last_name, SUM(amount) AS total_pagado
FROM customer JOIN payment USING(customer_id)
WHERE customer_id IN (

SELECT customer_id
FROM payment RIGHT JOIN customer USING(customer_id)
WHERE amount IN (
	SELECT MAX(amount) FROM payment
)
GROUP BY customer_id
)
GROUP BY customer_id
ORDER BY total_pagado DESC, customer_id ASC
;

-- bloque 3 ejercicio 7
SELECT r1.rental_id, r1.customer_id, film_id, title, length
FROM film JOIN inventory USING(film_id) JOIN rental r1 USING(inventory_id)
WHERE rental_id  IN (
	SELECT rental_id FROM rental r3 JOIN inventory USING(inventory_id) JOIN film USING(film_id) 
    WHERE length > (SELECT  AVG(distinct length) FROM customer JOIN rental r2 USING(customer_id) JOIN inventory USING(inventory_id) JOIN film USING(film_id) WHERE r3.customer_id = r2.customer_id)
)
GROUP BY rental_id
ORDER BY customer_id, rental_id;

-- bloque 3 ejercicio 2
SELECT film_id, title, rating
FROM film JOIN film_actor USING(film_id)
WHERE actor_id IN (SELECT actor_id FROM film_actor JOIN film USING(film_id) GROUP BY actor_id HAVING COUNT(distinct film_id) >= 35)
ORDER BY title, film_id;

-- bloque 3 ejercicio 5
SELECT MAX(amount) FROM payment; -- este es el máximo que se ha pagado
-- ¿Qué clientes pueden haber pagado eso?
-- necesito clientes que al menos UN pago sea igual a ese máximo... como hago para solo seleccionar 1 y que el resto me de igual?
-- pues tengo que conseguir al menos primero que haya hecho ese pago a secas 
SELECT customer_id FROM customer JOIN payment USING(customer_id) WHERE amount = 11.99;
-- resultado final
SELECT customer_id, first_name, last_name, SUM(amount) AS total_pagado FROM customer JOIN payment USING(customer_id)
WHERE customer_id IN (SELECT customer_id FROM customer JOIN payment USING(customer_id) WHERE amount =(SELECT MAX(amount) FROM payment))
GROUP BY customer_id
ORDER BY total_pagado DESC, customer_id ASC
;

-- bloque 2 ejercicio 6
-- categorías -> COUNT(peliculas)>AVG(peliculas por categoría) se incluye las categorías con 0 (outer join) 
WITH totalefect AS (SELECT category_id, name, COUNT(DISTINCT film_id) AS numero_peliculas
FROM category LEFT JOIN film_category USING(category_id) LEFT JOIN film USING(film_id)
GROUP BY category_id, name)
SELECT *
FROM totalefect
WHERE numero_peliculas > (SELECT AVG(numero_peliculas) FROM totalefect)
ORDER BY numero_peliculas DESC, category_id ASC;


-- bloque 1 ejercicio 3
-- necesito el numero de alquileres y el número de clientes... creo que es que cuantos clientes han realizado por ejemplo 2 alquileres. creo asi que primero
-- tengo que agrupar por numero_alquileres, y para eso como lo hago?
-- es un count(rental_id) eso lo agrupo por cliente juraría yo
SELECT customer_id, COUNT(rental_id) FROM rental GROUP BY customer_id;
-- me está devolviendo las cosas pero ahora lo hago distinct para que salgan un número de cada y lo ordeno 
SELECT customer_id, COUNT(distinct rental_id) FROM rental GROUP BY customer_id ORDER BY COUNT(rental_id) ASC;
-- ahora veo que tengo un cliente que ha hecho 12, 3 que han hecho 14... etc asi que voy por buen camino.
-- ahora lo que quiero en verdad es sacar solo el count y agruparlo fuera
WITH cuentas AS
(SELECT customer_id, COUNT(distinct rental_id) numero_alquileres FROM rental right JOIN customer USING(customer_id) GROUP BY customer_id )
SELECT  numero_alquileres, COUNT(customer_id) AS numero_clientes
FROM cuentas 
GROUP BY numero_alquileres
ORDER BY numero_alquileres ASC
;


-- bloque 3 ejercicio 3
WITH cuentas AS (
SELECT  inventory_id, COUNT(distinct rental_id) numero_alquileres FROM rental RIGHT JOIN inventory USING(inventory_id)  GROUP BY inventory_id
)
SELECT numero_alquileres, count(inventory_id) AS numero_copias 
 FROM cuentas
 GROUP BY numero_alquileres
 ORDER BY numero_alquileres ASC
;

-- bloque 2 ejercicio 1
-- peliculas alquiladas más de 30 veces no?
SELECT actor_id, first_name, last_name
FROM actor 
WHERE actor_id IN (
	SELECT actor_id FROM film_actor  JOIN film USING(film_id)  JOIN inventory USING(film_id) JOIN rental USING (inventory_id)
WHERE film_id IN (
SELECT  film_id FROM rental JOIN inventory USING(inventory_id) GROUP BY film_id HAVING COUNT(distinct rental_id) >= 30
))
ORDER BY last_name, first_name, actor_id
;