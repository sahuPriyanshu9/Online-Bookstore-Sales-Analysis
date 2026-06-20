-- Create Tables
DROP TABLE IF EXISTS Books;
CREATE TABLE Books (
    Book_ID SERIAL PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price NUMERIC(10, 2),
    Stock INT
);
DROP TABLE IF EXISTS customers;
CREATE TABLE Customers (
    Customer_ID SERIAL PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    Country VARCHAR(150)
);
DROP TABLE IF EXISTS orders;
CREATE TABLE Orders (
    Order_ID SERIAL PRIMARY KEY,
    Customer_ID INT REFERENCES Customers(Customer_ID),
    Book_ID INT REFERENCES Books(Book_ID),
    Order_Date DATE,
    Quantity INT,
    Total_Amount NUMERIC(10, 2)
);

SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Orders;


-- 1 Retrieve all books in the "Fiction" genre:
SELECT * FROM Books 
WHERE genre = 'Fiction';


-- 2 Find books published after the year 1950:
SELECT * FROM Books 
 WHERE published_year>1950;

-- 3 List all the customers from the canada
SELECT * FROM Customers
  WHERE country='Canada';

-- 4 Show orders placed in November 2023;
SELECT * FROM Orders
  WHERE EXTRACT(YEAR FROM order_date)=2023
  AND EXTRACT(MONTH FROM order_date)=11;

-- 5  Retrive the total stock of books available
SELECT Sum(stock)as Total_Stock_Available
  FROM Books;

-- 6 Retrive the total stock of books available in each books :
SELECT genre,
  Sum(stock)as Total_Stock_Available
  FROM Books
  GROUP BY genre;
           
-- 7 Find the details of the most expensive book:
SELECT * FROM Books 
 ORDER BY price DESC;

-- 8 Show all customers who ordered more than 1 quantity of a book:
SELECT * FROM Customers as C 
  join Orders as O 
  ON C.customer_id=O.customer_id 
WHERE O.quantity>1;

-- 9 Retrieve all Orders WHERE the Total Amount exceeds $20:
SELECT * 
 FROM Orders 
 WHERE total_amount>20;

-- 10 List all genres available in the Books table 
SELECT DISTINCT  
  genre 
  FROM Books;

-- 11 Find the Books with the lowest stock
SELECT
    book_id,
    title,
    author,
    stock
FROM Books
ORDER BY stock ASC
LIMIT 1;

-- 12) Calculate The total revenue generated from all Orders:
SELECT  
    SUM(total_amount)as Total_Revenue
    FROM Orders;

-- Advanced Queries
-- 1) Retrive the total number of books sold for each genre:
SELECT 
     B.genre ,
     SUM(O.quantity)as Books_Sold
FROM Books AS B JOIN Orders AS O
ON B.book_id=O.book_id
GROUP BY genre;

-- 2) Find the Avgerage price of books in the "Fantasy" genre:
SELECT 
    AVG(price) as average_price
FROM Books 
WHERE genre = 'Fantasy';

-- 3) List customers who have placed at least 2 orders:
SELECT  
       C.customer_id,
       C.name,
       COUNT(O.Order_ID) AS orders_counts
FROM Customers as C
JOIN Orders as O 
ON C.customer_id = O.customer_id
GROUP BY C.customer_id, C.name
HAVING COUNT(O.Order_ID) >=2;

-- 4) Find The most frequently ordered book:
SELECT 
    B.title,
    O.Book_id , 
	Count(O.order_id) as Frequently_ordered
FROM Books as B  JOIN Orders AS O
ON B.Book_id=O.Book_id
GROUP BY B.title,O.Book_id 
ORDER BY Count(O.order_id) DESC LIMIT 1;

--5)SHOW the top 3 most expensive books of 'fantasy' Genre :
SELECT *
FROM Books
WHERE genre='Fantasy'
Order by price DESC 
LIMIT 3;

-- 6) Retrieve the total quantity of books sold by each author:

SELECT b.author, SUM(o.quantity) AS Total_Books_Sold
FROM orders o
JOIN books b ON o.book_id=b.book_id
GROUP BY b.Author;





-- 7) List the cities where customers who spent over $30 are located:

SELECT DISTINCT c.city, total_amount
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
WHERE o.total_amount > 30;


-- 8) Find the customer who spent the most on orders:
SELECT c.customer_id, c.name, SUM(o.total_amount) AS Total_Spent
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY Total_spent Desc LIMIT 1;


--9) Calculate the stock remaining after fulfilling all orders:

SELECT b.book_id, b.title, b.stock, COALESCE(SUM(o.quantity),0) AS Order_quantity,  
	b.stock- COALESCE(SUM(o.quantity),0) AS Remaining_Quantity
FROM books b
LEFT JOIN orders o ON b.book_id=o.book_id
GROUP BY b.book_id ORDER BY b.book_id;