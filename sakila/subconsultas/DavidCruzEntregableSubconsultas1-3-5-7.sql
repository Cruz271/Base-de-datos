USE sakila;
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