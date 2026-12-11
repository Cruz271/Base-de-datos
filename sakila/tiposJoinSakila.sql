use sakila;

-- ojo que hay copias físicas que no se han devuelto.
SELECT * 
FROM inventory JOIN rental USING(inventory_id) where inventory_id = 2047;

-- 1) Saca el listado de copias físicas de películas que nunca han sido alquiladas.
SELECT * 
FROM inventory LEFT JOIN rental USING(inventory_id)
WHERE rental_id IS NULL;

-- Comprobaciones para asegurar que lo estoy haciendo bien porque todavía no sé mucho SQL.
SELECT * 
FROM inventory LEFT JOIN rental USING(inventory_id)
WHERE inventory_id = 5;

SELECT * 
FROM rental 
where inventory_id = 5;
-- Conclusión: correcto, la copia física 5 no se ha alquilado.



-- 3) Saca el listado de los nombres de películas que no tienen copias físicas.
SELECT * 
FROM film LEFT JOIN inventory USING(film_id)
where inventory_id is null;

SELECT * 
FROM inventory where film_id = 38;


-- Preguntas:
-- a) ¿La peli 14 tiene algún rental?
SELECT *
-- FROM rental LEFT|RIGHT JOIN inventory USING(inventory_id)
WHERE film_id = 14;

SELECT *
FROM rental RIGHT JOIN inventory USING(inventory_id)
WHERE film_id = 14;

SELECT *
FROM rental LEFT JOIN inventory USING(inventory_id)
WHERE film_id = 14;


-- 2) Saca el listado de los nombres de películas que nunca han sido alquiladas

-- Academy dinosaur que no tiene rental_id pero sí inventory_id
-- La film_id 14,33,36,38... todas las de la consulta anterior

SELECT f.film_id,f.title,i.inventory_id,i.film_id,r.rental_id,r.inventory_id
FROM
	film f LEFT JOIN inventory i ON f.film_id = i.film_id
			LEFT JOIN rental r ON r.inventory_id = i.inventory_id
WHERE rental_id is null;
-- la solución buena es esta: 
SELECT f.film_id, f.title,COUNT(rental_id)
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id
			LEFT JOIN rental r ON r.inventory_id = i.inventory_id
            GROUP BY f.film_id
            HAVING COUNT(rental_id) = 0;
    
<<<<<<< HEAD
-- SIMULACRO EXAMEN A 
-- CONSULTA 1:  
SELECT rating, count(rating), ROUND(AVG(length), 1) FROM film GROUP BY rating ORDER BY rating ASC;
-- CONSULTA 2: 
SELECT CONCAT(first_name," ",last_name) AS name, city, length( CONCAT(first_name," ",last_name)) AS longitud_nombre FROM customer JOIN address USING(address_id) JOIN city USING(city_id) WHERE LENGTH( CONCAT(first_name," ",last_name)) >= 14 GROUP BY customer_id ORDER BY length( CONCAT(first_name," ",last_name))DESC, concat(first_name," ",last_name) ASC ;
-- CONSULTA 3: 
SELECT name, COUNT(film_id), ROUND(AVG(length), 1) FROM film JOIN film_category USING(film_id) JOIN category USING(category_id) WHERE rating like  "PG-13" GROUP BY category_id ORDER BY COUNT(film_id) DESC;
-- CONSULTA 4: 
SELECT CONCAT(first_name," ",last_name), COUNT(film_id) FROM actor JOIN film_actor USING(actor_id) JOIN film USING(film_id) WHERE last_name LIKE 'S%' GROUP BY actor_id HAVING COUNT(film_id) >= 15 ORDER BY COUNT(film_id) DESC;
-- CONSULTA 5:
SELECT concat(first_name," ",last_name), YEAR(payment_date), MONTH(payment_date), COUNT(payment_id), COUNT(customer_id), round(sum(amount), 2) FROM staff JOIN payment USING(staff_id) GROUP BY staff_id,first_name,last_name,year(payment_date),month(payment_date);


-- Consulta 1: Películas por clasificación
SELECT rating AS clasificacion, COUNT(*) AS peliculas, ROUND(AVG(length),1) AS duracion_media FROM film GROUP BY rating ORDER BY rating;

-- Consulta 2: Clientes y ciudades
SELECT CONCAT(c.first_name,' ',c.last_name) AS nombre_completo, ci.city AS ciudad, CHAR_LENGTH(CONCAT(c.first_name,' ',c.last_name)) AS longitud_nombre FROM customer c JOIN address a ON c.address_id=a.address_id JOIN city ci ON a.city_id=ci.city_id WHERE CHAR_LENGTH(CONCAT(c.first_name,' ',c.last_name))>=14 ORDER BY longitud_nombre DESC,nombre_completo ASC;

-- Consulta 3: Películas PG-13 por categoría
SELECT ca.name AS categoria, COUNT(*) AS peliculas, ROUND(AVG(f.length),1) AS duracion_media FROM film f JOIN film_category fc ON f.film_id=fc.film_id JOIN category ca ON fc.category_id=ca.category_id WHERE f.rating='PG-13' GROUP BY ca.category_id,ca.name ORDER BY peliculas DESC,categoria ASC;

-- Consulta 4: Actores con muchas películas
SELECT a.first_name AS nombre,a.last_name AS apellido,COUNT(*) AS peliculas FROM actor a JOIN film_actor fa ON a.actor_id=fa.actor_id WHERE a.last_name LIKE 'S%' GROUP BY a.actor_id,a.first_name,a.last_name HAVING COUNT(*)>=15 ORDER BY peliculas DESC,apellido ASC;

-- Consulta 5: Cobros mensuales por empleado
SELECT s.first_name AS nombre,s.last_name AS apellido,YEAR(p.payment_date) AS anio,MONTH(p.payment_date) AS mes,COUNT(*) AS pagos,COUNT(DISTINCT p.customer_id) AS clientes,ROUND(SUM(p.amount),2) AS importe_total FROM staff s JOIN payment p ON s.staff_id=p.staff_id GROUP BY s.staff_id,s.first_name,s.last_name,YEAR(p.payment_date),MONTH(p.payment_date) ORDER BY anio,mes,apellido,nombre;


-- SIMULACRO EXAMEN B 	
-- CONSULTA 1: 
SELECT store_id, count(inventory_id), count(distinct(title)) FROM store JOIN inventory USING(store_id) JOIN film USING(film_id) GROUP BY store_id ORDER BY store_id ASC;
-- CONSULTA 2:
SELECT title, name, replacement_cost, rental_rate, replacement_cost - rental_rate AS diferencia_coste FROM language JOIN film USING(language_id) WHERE replacement_cost - rental_rate > 20 GROUP BY title, name, replacement_cost, rental_rate ORDER BY replacement_cost - rental_rate DESC, title ASC; 
-- CONSULTA 3:
SELECT country, count(city_id) FROM country JOIN city USING(country_id) where country in ('Canada', 'India') group by country_id  ORDER BY count(city_id) DESC, country ASC; 
-- CONSULTA 4: 
SELECT CONCAT(first_name," ", last_name), count(film_id) FROM actor JOIN film_actor USING(actor_id) JOIN film USING(film_id) WHERE LENGTH(last_name) >= 8 GROUP BY actor_id HAVING count(film_id) >= 25 ORDER BY count(film_id) DESC, last_name ASC;
-- CONSULTA 5:
SELECT YEAR(rental_date), MONTH(rental_date), count(rental_id), count(return_date) FROM customer JOIN rental USING(customer_id) WHERE last_name like 'M%' GROUP BY YEAR(rental_date), MONTH(rental_date) ORDER BY year(rental_date) ASC, MONTH(rental_date) ASC;







-- enseñame actores, y en cuantas peliculas sale que el nombre contenga la letra "s" y haya estado en 20 películas o más

select  count(film_id)
from film 
where length(title) <= 10 AND length(title) >=9
;









-- obten el listado de idiomas que no tienen ninguna película 
SELECT * FROM language LEFT JOIN film USING(language_id) WHERE film_id is null;
-- ¿Hay algún actor que no salga en ninguna película?
SELECT concat(first_name," ",last_name) FROM actor left JOIN film_actor USING(actor_id) left JOIN film USING(film_id) WHERE film_id IS NULL;

select * from film;
-- resolución examen
-- 1. 
SELECT district, count(address_id) FROM address group by district order by count(address_id) desc, district asc;
-- 2.
SELECT concat(first_name," ",last_name), title, length AS duracion_minutos FROM actor join film_actor using (actor_id) join film using (film_id) where length >= 150 order by title asc, last_name asc;
-- 3. 
select country, count(distinct(city_id)), count(address_id) from country join city using(country_id) join address using(city_id) where country in("india","china")group by country_id order by count(address_id) desc;
-- 4. 
select title, count(actor_id) from film join film_actor using(film_id) join actor using(actor_id) where rating like "PG-13" group by film_id having count(actor_id) >= 6 order by count(actor_id) desc, title asc;
-- 5.  corregir
select dayofweek(rental_date) AS dia, count(rental_id), count(return_date) from customer join rental using(customer_id) where first_name like "S%" group by dayofweek(rental_date) order by dayofweek(rental_date) asc;

-- seguimos con los tipos de joins
### 1. Idiomas y películas 

# Muestra el identificador y nombre de todos los idiomas, junto con el identificador y título de sus películas. Incluye los idiomas que no tengan películas. Ordena por idioma y título.

### 2. Películas y ejemplares 

# Muestra el identificador y título de todas las películas y el identificador de cada ejemplar del inventario. Incluye las películas sin ejemplares. Ordena por título y ejemplar.

### 3. Películas y reparto 

# Muestra el identificador y título de todas las películas, junto con los identificadores de los actores que participan en ellas. Incluye las películas sin actores. Ordena por título y actor.

SELECT *
FROM film_actor RIGHT JOIN film USING(film_id)
WHERE film_actor.actor_id is null;

### 4. Ciudades y direcciones 

# Muestra el identificador y nombre de todas las ciudades, junto con el identificador y texto de las direcciones registradas. Incluye ciudades sin direcciones. Ordena por ciudad y dirección.

SELECT city_id,city,address_id,address, country.*
FROM city LEFT JOIN address USING(city_id) JOIN country USING(country_id)
WHERE address_id is null
-- WHERE city like 'Lond%'
ORDER BY city_id;

-- OJO PIOJO CON ESTE EJEMPLO.


### 5. Ejemplares y alquileres 
# Muestra el identificador de todos los ejemplares, su película y el identificador de cada alquiler registrado. Incluye los ejemplares nunca alquilados. Ordena por identificador de ejemplar y alquiler.



 
### 6. Inventario de la tienda 1 
# Muestra todas las películas y los identificadores de los ejemplares disponibles en la tienda 1. Incluye las películas sin ejemplares en esa tienda, aunque tengan en otra. Ordena por título y ejemplar.


### 7. Alquileres de mayo de 2005 
# Muestra el identificador, nombre y apellidos de todos los clientes y los alquileres que realizaron en mayo de 2005, con su fecha. Incluye clientes sin alquileres ese mes. Ordena por cliente y fecha.

SELECT customer_id,count(rental_id)
FROM rental right JOIN customer USING(customer_id)
WHERE YEAR(rental_date) = 2005 AND MONTH(rental_date) = 05
group by customer_id;

select count(*) from customer;

SELECT *
FROM rental RIGHT JOIN customer USING(customer_id)
WHERE YEAR(rental_date) = 2005 AND MONTH(rental_date) = 05
	AND rental_id is null;

SELECT *
FROM customer ;


SELECT *
FROM rental r RIGHT JOIN customer c ON r.customer_id = c.customer_id
WHERE (rental_date is null) OR (YEAR(rental_date) = 2005 AND MONTH(rental_date) = 05);

select year(null);


-- QUEREMOS MOVER EL FILTRO DE SITIO
SELECT *
FROM rental R RIGHT JOIN customer C ON (r.customer_id = c.customer_id AND YEAR(rental_date) = 2005 AND MONTH(rental_date) = 05);



### 8. Películas por idioma 
# Muestra todos los idiomas y las películas asociadas a cada uno, incluyendo los idiomas sin películas. Esta vez la tabla de películas debe aparecer a la izquierda del JOIN. Ordena por idioma y título.



### 9. Películas y copias 
# Muestra todas las películas y sus identificadores de inventario, incluyendo las que no tienen copias. Sitúa la tabla de inventario a la izquierda del JOIN. Ordena por película y ejemplar.

### 10. Películas y asociaciones con actores 
# Muestra todas las películas y sus identificadores de actores asociados, incluidas las que no tienen ninguno. Sitúa la tabla intermedia de actores a la izquierda. Ordena por título.

### 11. Ciudades y direcciones 
# Muestra todas las ciudades y sus direcciones, incluidas las ciudades sin direcciones. Sitúa la tabla de direcciones a la izquierda del JOIN. Ordena por ciudad y dirección.


### 12. Alquileres por ejemplar 
# Muestra cada ejemplar del inventario y los identificadores de sus alquileres, incluyendo los nunca alquilados. Sitúa rental a la izquierda del JOIN. Ordena por ejemplar y alquiler.

### 13. Ejemplares de la tienda 2 

# Muestra todas las películas y sus ejemplares de la tienda 2, incluyendo las películas que no tengan ejemplares en esa tienda. Sitúa inventory a la izquierda del JOIN. Ordena por título y ejemplar.
 
### 14. Idiomas sin películas 

# Muestra exclusivamente el identificador y nombre de los idiomas que no tienen películas asociadas. Incluye el identificador de la película en la salida para apreciar el valor nulo. Ordena por idioma.

### 15. Películas sin inventario 

# Muestra exclusivamente el identificador y título de las películas que carecen de ejemplares. Incluye también inventory_id en la salida. Utiliza 

### 16. Películas sin actores 

# Muestra exclusivamente las películas sin actores asociados. Devuelve identificador, título y el identificador del actor, y ordena por título.

### 17. Ejemplares nunca alquilados 

# Muestra exclusivamente los ejemplares que nunca se han alquilado. Devuelve el identificador del ejemplar, su película y el identificador del alquiler (nulo). Utiliza 

### 18. Ciudades sin direcciones (agrupación) 

# Muestra las ciudades que no tienen ninguna dirección registrada, junto con el número de direcciones y el máximo identificador de dirección. Ordena por ciudad.
select city, count(address_id), max(address_id)  from city left join address on city.city_id = address.city_id where address_id is null group by city.city_id;

### 19. Películas con menos de 3 copias en tienda 1 
# Muestra el identificador y título de las películas que tienen menos de tres ejemplares en la tienda 1, 
# incluidos los que tienen cero. Añade el recuento de ejemplares y el máximo identificador de ejemplar. Ordena por recuento y título.
SELECT 
    f.film_id, f.title, i.store_id, COUNT(i.inventory_id)
FROM
    film f
        LEFT JOIN
    inventory i ON f.film_id = i.film_id AND i.store_id = 1
GROUP BY f.film_id
HAVING COUNT(i.inventory_id) < 3;

SELECT 
    f.film_id, f.title, i.store_id, COUNT(i.inventory_id)
FROM
    inventory i
        RIGHT JOIN
    film f ON i.film_id = f.film_id AND store_id = 1
GROUP BY f.film_id
HAVING COUNT(i.inventory_id) < 3;
### 20. Películas jamás alquiladas (varios JOIN) 

# Muestra las películas que nunca se han alquilado, considerando todos sus ejemplares en las dos tiendas. Devuelve identificador, título, número de alquileres y máximo identificador de alquiler. Ordena por título.

-- SOLUCIONES DEL PROFESOR
### 19. Películas con menos de 3 copias en tienda 1 
# Muestra el identificador y título de las películas que tienen menos de tres ejemplares en la tienda 1, 
# incluidos los que tienen cero. Añade el recuento de ejemplares y el máximo identificador de ejemplar. Ordena por recuento y título.

SELECT f.film_id,f.title,count(i.inventory_id)
FROM 
inventory i RIGHT JOIN film f ON i.film_id = f.film_id
GROUP BY f.film_id
HAVING count(i.inventory_id) < 3;

-- Le añadimos lo de la tienda 1

SELECT f.film_id,f.title,count(i.inventory_id)
FROM 
inventory i RIGHT JOIN film f ON i.film_id = f.film_id
WHERE i.store_id = 1
GROUP BY f.film_id
HAVING count(i.inventory_id) < 3;

-- Esto es incorrecto porque falta la 14, por ejemplo.
-- La peli 14 NO TIENE COPIAS EN NINGUNA TIENDA, 
-- por tanto, no tiene copias en la tienda 1.
-- Ergo, debería salir en esta consulta.

-- SOLUCIÓN:
SELECT 
    f.film_id, f.title, COUNT(i.inventory_id)
FROM
    inventory i
        RIGHT JOIN
    film f ON i.film_id = f.film_id AND i.store_id = 1
GROUP BY f.film_id
HAVING COUNT(i.inventory_id) < 3;

-- ¿Por qué tiene que ir en el ON y no en el WHERE?  [A CONTESTAR POR EL ALUMNO]


-- otra posible solución:
SELECT f.film_id,f.title,i.inventory_id,i.store_id
FROM inventory i RIGHT JOIN film f ON i.film_id = f.film_id
WHERE store_id = 1 OR store_id is null;
-- Aquí entra al cóctel toda la tabla film y toda la tabla inventory.
-- Esto da lugar a filas con store_id 1,2 o null. Como filtro en el where,
-- esas filas con store_id = 2 van a desaparecer. Si la peli no tenía copias
-- en la tienda 1, al desaparecer han desaparecido y el count no va a poder
-- contarlas porque no están.

SELECT f.film_id,f.title,i.inventory_id,i.store_id
FROM 
inventory i RIGHT JOIN film f ON i.film_id = f.film_id AND store_id = 1;
-- Aquí sin embargo, entra al cóctel toda la tabla film CON UNA PARTE de la tabla inventory.
-- Esto da lugar a filas con store_id 1 o null. No puede haber filas con store_id = 2.
-- ¿Qué store_id van a tener las filas que en la query anterior tenían un store_id = 2?
-- Esas filas tendrán un NULL en store_id. Se puede comprobar con las películas 2 y 3.
-- En la consulta anterior, la peli 2 y la peli 3 no salen (porque tenían store_id=2). En esta,
-- SÍ salen la 2 y la 3 porque se les ha puesto un null en store_id.

-- CONCLUSIÓN: 

SELECT f.film_id,f.title,count(i.inventory_id)
FROM 
inventory i RIGHT JOIN film f ON i.film_id = f.film_id
WHERE store_id = 1 OR store_id is null
GROUP BY f.film_id
HAVING count(i.inventory_id) < 3;

### 20. Películas jamás alquiladas (varios JOIN) 

# Muestra las películas que nunca se han alquilado, considerando todos sus ejemplares en las dos tiendas. Devuelve identificador, título, número de alquileres y máximo identificador de alquiler. Ordena por título.

SELECT inventory_id, film_id, rental_id FROM rental right join inventory USING(inventory_id) where rental_id is null;
-- PERO SE PIDEN PELÍCULAS
select count(inventory_id), film_id, count(rental_id), title from rental right join inventory using(inventory_id)  right join film using(film_id) group by film_id having count(rental_id) = 0;
-- en general si estoy usando left joins pues lo más normal es que toda la cadena sea de left porque claro es lo que quiero, y si no al revés claro. puedo coger partes de las tablas con el on, tengo la tabla gigante y ya cojo lo que quiero de las tablas 
-- con el where, luego agrupo y ya por último filtro esas agrupaciones con having 


-- los ejercicios que tenemos que entregar
-- 21
WITH pelis_pg AS (select * from film where rating in ("PG","PG-13")), 
inventory_tienda_1 AS(select * from inventory where store_id = 1)
SELECT film_id, title,rating, count(inventory_id)
FROM pelis_pg left join inventory_tienda_1 using(film_id)
group by film_id
order by count(inventory_id) ASC, title ASC;
-- EQUIVALENTE 
SELECT f.film_id, title,rating,count(inventory_id) AS num_copias
FROM film f LEFT JOIN inventory i ON (f.film_id = i.film_id) 
									AND (i.store_id = 1)
WHERE f.rating IN ("PG","PG-13")
GROUP BY film_id
ORDER BY num_copias ASC, title ASC;

-- ejercicios que hacemos en clase 03/12
-- Ejercicio 1
select category_id, count(distinct(film_id))
from film_category
group by category_id 
having count(distinct film_id) >= 65;

SELECT 
    film_id, title, length
FROM
    film
        JOIN
    film_category USING (film_id)
WHERE
    category_id IN (SELECT 
            category_id
        FROM
            film_category
        GROUP BY category_id
        HAVING COUNT(DISTINCT film_id) >= 65)
ORDER BY title , film_id;
-- ejercicio 2
SELECT customer_id
FROM payment
GROUP BY customer_id
HAVING sum(amount) > 180;

select payment_id, customer_id, payment_date, amount
from payment
where customer_id IN (SELECT customer_id
FROM payment
GROUP BY customer_id
HAVING sum(amount) > 180)
order by customer_id, payment_date, payment_id;

-- ejercicio 3
select num_alquileres, count(customer_id)
from
	(select customer_id, count(rental_id) AS num_alquileres
	from rental
	group by customer_id) AS num_alquileres_por_clientes
group by num_alquileres
order by num_alquileres ASC;

 