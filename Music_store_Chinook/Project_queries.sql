show databases;
create database MUSIC_STORE;
USE MUSIC_STORE;

-- 1. Genre and MediaType

CREATE TABLE GENRE(
GENRE_ID INT PRIMARY KEY,
NAME VARCHAR(120)
);

SELECT * FROM GENRE;

CREATE TABLE MediaType (
	media_type_id INT PRIMARY KEY,
	name VARCHAR(120)
);

select * from MEDIATYPE;

-- EMPLOYEE
CREATE TABLE Employee (
	employee_id INT PRIMARY KEY,
	last_name VARCHAR(120),
	first_name VARCHAR(120),
	title VARCHAR(120),
	reports_to INT,
    levels VARCHAR(255),
	birthdate DATE,
	hire_date DATE,
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100)
);

SELECT * FROM EMPLOYEE;
truncate table employee;
-- 3. Customer
CREATE TABLE Customer (
	customer_id INT PRIMARY KEY,
	first_name VARCHAR(120),
	last_name VARCHAR(120),
	company VARCHAR(120),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100),
	support_rep_id INT,
	FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
);

SELECT * FROM CUSTOMER;

-- 4. Artist
CREATE TABLE Artist (
	artist_id INT PRIMARY KEY,
	name VARCHAR(120)
);

SELECT * FROM ARTIST;

-- 5. Album
CREATE TABLE Album (
	album_id INT PRIMARY KEY,
	title VARCHAR(160),
	artist_id INT,
	FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
);

SELECT * FROM ALBUM;


-- correction of the data base data 

SHOW VARIABLES LIKE 'character_set%';
SHOW VARIABLES LIKE 'collation%';

ALTER DATABASE music_store
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;


SET FOREIGN_KEY_CHECKS = 0;
truncate table employee;
TRUNCATE TABLE PlaylistTrack;
TRUNCATE TABLE InvoiceLine;
TRUNCATE TABLE track;

SET FOREIGN_KEY_CHECKS = 1;


-- 6. Track
CREATE TABLE Track (
	track_id INT PRIMARY KEY,
	name VARCHAR(255),
	album_id INT,
	media_type_id INT,
	genre_id INT,
	composer VARCHAR(255),
	milliseconds INT,
	bytes INT,
	unit_price DECIMAL(10,2),
	FOREIGN KEY (album_id) REFERENCES Album(album_id),
	FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id),
	FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
)
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\track.csv'
INTO TABLE Track
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price);

SELECT * FROM TRACK;


SHOW CREATE TABLE track;

-- 7. Invoice
CREATE TABLE Invoice (
	invoice_id INT PRIMARY KEY,
	customer_id INT,
	invoice_date DATE,
	billing_address VARCHAR(255),
	billing_city VARCHAR(100),
	billing_state VARCHAR(100),
	billing_country VARCHAR(100),
	billing_postal_code VARCHAR(20),
	total DECIMAL(10,2),
	FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

SELECT * FROM INVOICE;

-- 8. InvoiceLine
CREATE TABLE InvoiceLine (
	invoice_line_id INT PRIMARY KEY,
	invoice_id INT,
	track_id INT,
	unit_price DECIMAL(10,2),
	quantity INT,
	FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\invoice_line.csv'
INTO TABLE InvoiceLine
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(invoice_line_id, invoice_id, track_id, unit_price, quantity);

SELECT * FROM INVOICELINE;

-- 9. Playlist
CREATE TABLE Playlist (
 	playlist_id INT PRIMARY KEY,
	name VARCHAR(255)
);

SELECT * FROM PLAYLIST;


-- 10. PlaylistTrack
CREATE TABLE PlaylistTrack (
	playlist_id INT,
	track_id INT,
	PRIMARY KEY (playlist_id, track_id),
	FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\playlist_track.csv'
INTO TABLE PlaylistTrack
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(playlist_id, track_id);

SELECT count(*) FROM PLAYLISTTRACK;


SET FOREIGN_KEY_CHECKS = 0;

LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\employee.csv'
INTO TABLE Employee
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(employee_id, last_name, first_name, title, @reports_to, levels, birthdate, hire_date, address, city, state, country, postal_code, phone, fax, email)
SET reports_to = 
    CASE
        WHEN @reports_to = '' THEN NULL
        WHEN @reports_to = 'NaN' THEN NULL
        WHEN @reports_to = 'NULL' THEN NULL
        ELSE @reports_to
    END;

SET FOREIGN_KEY_CHECKS = 1;


-- Questions

-- 1. Who is the senior most employee based on job title? 
select * from employee;

select * from employee
where reports_to is null;

-- 2. Which countries have the most Invoices?
select billing_country,count(*) as vals from invoice
group by billing_country
order by vals desc
limit 1;


-- 3. What are the top 3 values of total invoice?
select distinct total 
from invoice
order by total desc
limit 3;


/* 4. Which city has the best customers? 
- We would like to throw a promotional Music Festival in the city we made the most money. 
- Write a query that returns one city that has the highest sum of invoice totals.
- Return both the city name & sum of all invoice totals */
show tables;
select billing_city,sum(total) as Total 
from invoice
group by billing_city
order by Total desc
limit 1;


/* 5. Who is the best customer? 
- The customer who has spent the most money will be declared the best customer.
- Write a query that returns the person who has spent the most money*/
select customer_id, first_name, last_name, city 
from customer
where customer_id =(select customer_id from invoice
					group by customer_id
					order by sum(total) desc
					limit 1);

-- new cmd
select c.customer_id, c.first_name, c.last_name, c.city,
       sum(i.total) as total_spent
from customer c
join invoice i
on c.customer_id = i.customer_id
group by c.customer_id, c.first_name, c.last_name, c.city
order by total_spent desc
limit 1;

/* 6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners.
-- Return your list ordered alphabetically by email starting with A.*/
select first_name, last_name, email from customer c
where customer_id in (select i.customer_id from invoice i
join invoiceline il on 
i.invoice_id = il.invoice_id
where track_id in (select track_id from genre g
				join track t on
				g.genre_id = t.genre_id
				where g.genre_id = 1))
order by c.email;

-- proper query
select distinct c.email, c.first_name, c.last_name, g.name as genre
from customer c
join invoice i        on c.customer_id = i.customer_id
join invoiceline il  on i.invoice_id = il.invoice_id
join track t          on il.track_id = t.track_id
join genre g          on t.genre_id = g.genre_id
where g.name = 'Rock'
order by c.email;

/* 7. Let's invite the artists who have written the most rock music in our dataset. 
-- Write a query that returns the Artist name and total track count of the top 10 rock bands */

select ar.name,count(ar.name) as total_count from artist ar 
join album ab on ar.artist_id = ab.artist_id
join track t on ab.album_id = t.album_id
where t.genre_id = 1
group by ar.name
order by total_count desc
limit 1;


/* 8. Return all the track names that have a song length longer than the average song length.
- Return the Name and Milliseconds for each track.
 Order by the song length, with the longest songs listed first  */
 
select track_id,name, milliseconds 
from track
where milliseconds > (select avg(milliseconds) from track)
order by milliseconds desc;

select avg(milliseconds) from track;

/* 9. Find how much amount is spent by each customer on artists? 
Write a query to return customer name, artist name and total spent */

select c.customer_id, ar.artist_id,first_name as Customer_name,ar.name as artist_name, sum(il.unit_price * il.quantity) as total_spent
from customer c
join invoice i on c.customer_id = i.customer_id
join invoiceline il on i.invoice_id = il.invoice_id
join track t on il.track_id = t.track_id
join album ab on t.album_id = ab.album_id
join artist ar on ab.artist_id = ar.artist_id
group by ar.artist_id, c.customer_id,c.first_name, ar.name;
select * from invoiceline;


/* 10. We want to find out the most popular music Genre for each country.
 We determine the most popular genre as the genre with the highest amount of purchases. 
 Write a query that returns each country along with the top Genre. 
 For countries where the maximum number of purchases is shared, return all Genres */
with country_famous as (
	select i.billing_country, g.genre_id, g.name, count(*) as total_purchase from invoice i
	join invoiceline il on i.invoice_id = il.invoice_id
	join track t on il.track_id = t.track_id
	join genre g on t.genre_id = g.genre_id
	group by i.billing_country, g.genre_id)
select * from (
select billing_country, genre_id, total_purchase ,
	rank() over(partition by billing_country order by total_purchase desc) as rank_1
from  country_famous) as t
where rank_1 = 1;




/* 11. Write a query that determines the customer that has spent the most on music for each country.
 Write a query that returns the country along with the top customer and how much they spent.
 For countries where the top amount spent is shared, provide all customers who spent this amount */
with tab_1 as(
select c.customer_id, i.billing_country,sum(i.total) as total_spent from invoice i
join customer c on i.customer_id = c.customer_id
group by c.customer_id,i.billing_country
order by total_spent desc)
select * from (
	select billing_country, customer_id, total_spent, 
    rank() over(partition by billing_country order by total_spent desc) as rn
    from tab_1
) as shivan
where rn = 1;











