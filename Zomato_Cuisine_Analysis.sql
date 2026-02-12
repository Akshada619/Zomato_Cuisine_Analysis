CREATE DATABASE Restaurant_db;

# Creating the City Table firstly

CREATE TABLE City (
    city_id INT PRIMARY KEY,
    city_name VARCHAR(100)
);

# Creating the Restaurant Table

CREATE TABLE Restaurant (
	restaurant_id INT PRIMARY KEY,
    restaurant_name VARCHAR(100),
    city_id INT,
    cuisines VARCHAR(200),
    average_cost_for_two INT,
    aggregate_rating DECIMAL(3,2),
    votes INT,
    has_table_booking BOOLEAN,
    FOREIGN KEY (city_id) REFERENCES City(city_id)
);

# Inserting the sample data (Multiple Cities)

INSERT INTO City (city_id, city_name) VALUES
(1, 'Delhi'),
(2, 'Mumbai'),
(3, 'Bangalore'),
(4, 'Hyderabad'),
(5, 'Chennai'),
(6, 'Kolkata'),
(7, 'Pune'),
(8, 'Jaipur'),
(9, 'Ahmedabad'),
(10, 'Lucknow'),
(11, 'Bhopal'),
(12, 'Indore'),
(13, 'Kochi'),
(14, 'Coimbatore'),
(15, 'Nagpur'),
(16, 'Surat'),
(17, 'Vishakhapatnam'),
(18, 'Patna'),
(19, 'Gurgaon'),
(20, 'Noida'),
(21, 'Thane'),
(22, 'Mysore'),
(23, 'Dehradun'),
(24, 'Varanasi'),
(25, 'Amritsar');

# Inserting into Restaurant

INSERT INTO Restaurant (restaurant_id, restaurant_name, city_id, cuisines, average_cost_for_two, aggregate_rating, votes, has_table_booking) VALUES
(101, 'Spice Hub', 1, 'Indian, Chinese', 1200, 4.2, 320, TRUE),
(102, 'Pizza Planet', 2, 'Italian, Fast Food', 800, 4.0, 450, FALSE),
(103, 'Curry Corner', 3, 'Indian', 700, 4.5, 210, TRUE),
(104, 'Sushi House', 4, 'Japanese', 2000, 4.8, 150, TRUE),
(105, 'Burger Point', 5, 'Fast Food', 500, 3.9, 500, FALSE);

# Counting restaurants by city

SELECT c.city_name, COUNT(r.restaurant_id) AS restaurant_count
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
GROUP BY c.city_name;

# Top 3 Highest-rated restaurants

SELECT restaurant_name, aggregate_rating, city_id
FROM Restaurant
ORDER BY aggregate_rating DESC
LIMIT 3;

# Average cost per Cuisine

SELECT cuisines, AVG(average_cost_for_two) AS avg_cost
FROM Restaurant
GROUP BY cuisines
ORDER BY avg_cost DESC;

# Restaurants with table booking and rating ≥ 4.0

SELECT restaurant_name, city_id, aggregate_rating, average_cost_for_two
FROM Restaurant
WHERE has_table_booking = TRUE
AND aggregate_rating >= 4.0
ORDER BY aggregate_rating DESC;

# Top Cuisine in each city by number of Restaurants

SELECT city_id, cuisines, COUNT(*) AS total
FROM Restaurant
GROUP BY city_id, cuisines
ORDER BY city_id, total DESC;

# Highest-rated restaurant per City

SELECT 	r1.city_id, r1.restaurant_name, r1.aggregate_rating
FROM Restaurant r1
WHERE r1.aggregate_rating = (
    SELECT MAX(r2.aggregate_rating)
    FROM Restaurant r2
    WHERE r2.city_id = r1.city_id
);

# Percentage of Restaurants with table booking per City

SELECT c.city_name,
	   ROUND(SUM(CASE WHEN r.has_table_booking = TRUE THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS percent_with_booking
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
GROUP BY c.city_name;

# Average Rating per Cost bracket

SELECT CASE
        WHEN average_cost_for_two < 800 THEN 'Low'
        WHEN average_cost_for_two BETWEEN 800 AND 1500 THEN 'Medium'
        ELSE 'High'
	  END AS cost_bracket,
      AVG(aggregate_rating) AS avg_rating
FROM Restaurant
GROUP BY cost_bracket;

# Most Popular Cuisines in each City

SELECT c.city_name, r.cuisines, COUNT(*) AS restaurant_count
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
GROUP BY c.city_name, r.cuisines
ORDER BY c.city_name, restaurant_count DESC;

# Top 3 Restaurants by Votes in each City

SELECT city_name, restaurant_name, votes
FROM (
   SELECT c.city_name, r.restaurant_name, r.votes,
          ROW_NUMBER() OVER(PARTITION BY r.city_id ORDER BY r.votes DESC) AS `rank`
   FROM Restaurant r
   JOIN City c ON r.city_id = c.city_id
) AS ranked
WHERE `rank` <= 3;

# Restaurants with above-average Rating per City

SELECT r.restaurant_name, c.city_name, r.aggregate_rating
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
WHERE r.aggregate_rating > (
	SELECT AVG(aggregate_rating)
    FROM Restaurant
    WHERE city_id = r.city_id
)
ORDER BY c.city_name, r.aggregate_rating DESC;

# Cities with most Restaurants offering table booking

SELECT c.city_name, COUNT(*) AS table_booking_count
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
WHERE r.has_table_booking = TRUE
GROUP BY c.city_name
ORDER BY table_booking_count DESC;

# Highest rated Cuisine per City

SELECT city_name, cuisines, AVG(aggregate_rating) AS avg_rating
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
GROUP BY city_name, cuisines
HAVING AVG(aggregate_rating) = (
    SELECT MAX(avg_cuisine)
    FROM (
        SELECT AVG(aggregate_rating) AS avg_cuisine
        FROM Restaurant r2
        WHERE r2.city_id = r.city_id AND r2.cuisines = r.cuisines
        GROUP BY r2.cuisines
    ) AS sub
)
ORDER BY city_name;

# Restaurants with multiple Cuisines

SELECT restaurant_name, cuisines
FROM Restaurant
WHERE cuisines LIKE '%,%'
ORDER BY restaurant_name;

# Top 5 Costliest Restaurants in each City

SELECT city_name, restaurant_name, average_cost_for_two
FROM (
    SELECT c.city_name, r.restaurant_name, r.average_cost_for_two,
           ROW_NUMBER() OVER (PARTITION BY r.city_id ORDER BY r.average_cost_for_two DESC) AS `rank`
	FROM Restaurant r
    JOIN City c ON r.city_id = c.city_id
) AS ranked
WHERE `rank` <= 5;

# Top 3 Cuisines by average rating in each City

SELECT city_name, cuisines, ROUND(AVG(aggregate_rating), 2) AS avg_rating
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
GROUP BY city_name, cuisines
ORDER BY city_name, avg_rating DESC;

# Restaurants with high rating but low rates

SELECT r.restaurant_name, c.city_name, r.aggregate_rating, r.votes
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
WHERE r.aggregate_rating >= 4.5 AND r.votes < 50
ORDER BY r.aggregate_rating DESC;

# Average votes per Cuisine across all Cities

SELECT cuisines, ROUND(AVG(votes), 2) AS avg_votes
FROM Restaurant
GROUP BY cuisines
ORDER BY avg_votes DESC;

# City with highest average rating overall
SELECT c.city_name, ROUND(AVG(r.aggregate_rating), 2) AS avg_rating
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
GROUP BY c.city_name
ORDER BY avg_rating DESC
LIMIT 1;

# Top rated restaurant per cuisine type

SELECT cuisines, restaurant_name, aggregate_rating
FROM (
    SELECT r.cuisines, r.restaurant_name, r.aggregate_rating,
           ROW_NUMBER() OVER (PARTITION BY r.cuisines ORDER BY r.aggregate_rating DESC) AS `rank`
	FROM Restaurant r
) AS ranked
WHERE `rank` = 1;

# Restaurants with Rating Improvement Potential

SELECT restaurant_name, city_name, aggregate_rating, votes,
       (5 - aggregate_rating) * votes AS improvement_potential
FROM Restaurant r
JOIN City c ON r.city_id = c.city_id
ORDER BY improvement_potential DESC
LIMIT 10;









