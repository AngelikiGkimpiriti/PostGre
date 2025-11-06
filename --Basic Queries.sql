-->>9,14,16 NEED ATTENTION<<


--Basic Queries

--1.List the first 10 customers with their FirstName, LastName, Country, and Email.

--2.Find all tracks longer than 5 minutes.

--3.Show all unique genres in the Track table.

--4.List employees who are sales agents (Title = 'Sales Support Agent').

--5.Count the total number of invoices in the database.

--1
SELECT first_name,last_name,country,email
FROM customer
LIMIT 10;

--2
SELECT *
FROM track
WHERE milliseconds>300000

--3
SELECT DISTINCT name
FROM genre

--4
SELECT first_name,last_name 
FROM employee
WHERE title='Sales Support Agent'

--5
SELECT COUNT(invoice_id)
from invoice

--Intermediate Queries

--6.Find the top 5 customers who have spent the most money.

--7.For each country, count how many customers are from there.

--8.Show all invoices from 2010 along with the customer’s full name and invoice total.

--9.List the top 3 best-selling artists by total sales.

--10.For each employee, count how many customers they support.



--6
select customer.last_name,customer.first_name,sum(invoice.total) as total_inv
 from customer 
 inner join invoice on customer.customer_id=invoice.customer_id 
 group by customer.last_name,customer.first_name
 order by desc 
 limit by 5


--7
SELECT country,COUNT(CUSTOMER_ID)
FROM CUSTOMER
GROUP BY Country

--8
select invoice.*,customer.first_name,customer.last_name
from customer inner join invoice on customer.customer_id=invoice.customer_id 
where invoice_date>'2010-01-01'

--9 seems ok now
SELECT album_id,SUM(quantity*unit_price) as sales_per_id
 FROM (
 select unit_price,quantity,album_id
 from invoice_line inner join track on invoice_line.track_id=track.track_id, as price_and_id) 
 group by album_id
 order by sales_per_id DESC

--10
select last_name,first_name,count(support_rep_id)
from employee
inner join customer 
on employee.employee_id=customer.support_rep_id
group by employee.employee_id

--Nested Queries / Subqueries

--11.Find the track(s) that generated the most revenue.

--12.List customers who spent more than the average invoice total.

--13.Show genres that have more than 50 tracks.

--14.Find the customer(s) with the highest number of invoices.

--11 CHECK AGAIN
select name from track where track_id in(select track_id from invoice_line ORDER BY unit_price*quantity DESC limit 5 )

--12
select first_name,last_name
from customer
where customer_id in(select customer_id from invoice where total>(SELECT AVG(total) FROM invoice));


--13
select name 
from genre
where genre_id in(select genre_id from track  group by genre_id having count(*)>50)

--14-
select first_name,last_name 
from (select customer_id,first_name,last_name,count(customer_id) as number_of_ids
from invoice inner join customer on customer.customer_id=invoice.customer_id
group by customer_id,first_name,last_name 
order by number_of_ids DESC)
as all_the_data
 
-- or, because some engines might not allow the order by in a sub-query
select first_name,last_name,number_of_ids
from (select customer_id,first_name,last_name,count(customer_id) as number_of_ids
from invoice inner join customer on customer.customer_id=invoice.customer_id
group by customer_id,first_name,last_name 
)
as all_the_data
order by number_of_ids DESC


--Trigger Queries
--Trigger / Database Behavior Questions


--15.Create a trigger that logs every new customer into a separate table CustomerLog with their name, country, and registration timestamp.

--16.Create a trigger that updates a TotalSales field in the Customer table whenever a new invoice is inserted.

--15
CREATE FUNCTION new_input()
returns TRIGGER AS $$
BEGIN
    INSERT INTO CustomerLog(name,country,registration_time)
    VALUES(NEW.first_name || ' ' || NEW.last_name,new.country,new.NOW())
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER LOG_NEW_INSERT
AFTER INSERT ON customer
for each row
execute function new_input()


--16--CHECK AGAIN CHATGPT DID IT DIFFERENT
CREATE FUNCTION NEW_INVOICE()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE customer(TOTALSALES)
    set TOTALSALES=TOTALSALES+new.TOTAL)
    WHERE CUSTOMER.CUSTOMER_ID=INVOICE.INVOICE_ID
    RETURN NEW;
END
$$ LANGUAGE plpgsql;

CREATE TRIGGER TOTAL_TRIGGER
AFTER INSERT ON invoice
FOR EACH row
EXECUTE FUNCTION NEW_INVOICE()


