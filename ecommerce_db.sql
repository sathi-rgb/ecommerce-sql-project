CREATE DATABASE ecommerce_db;
USE ecommerce_db;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    amount DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers VALUES
(1,'Amit Sharma','Kolkata','2022-01-10'),
(2,'Sita Roy','Delhi','2021-03-15'),
(3,'Rahul Das','Mumbai','2020-07-20'),
(4,'Priya Sen','Bangalore','2019-11-05'),
(5,'John Mathew','Chennai','2018-06-18'),
(6,'Neha Kapoor','Delhi','2022-09-12'),
(7,'Arjun Mehta','Mumbai','2021-12-01'),
(8,'Riya Gupta','Pune','2023-02-14'),
(9,'Karan Singh','Hyderabad','2017-04-25'),
(10,'Anjali Verma','Chennai','2020-08-19');

INSERT INTO products VALUES
(101,'Laptop','Electronics',60000),
(102,'Mobile','Electronics',20000),
(103,'Headphones','Accessories',2000),
(104,'Shoes','Fashion',3000),
(105,'Watch','Fashion',5000),
(106,'Tablet','Electronics',30000),
(107,'Camera','Electronics',45000),
(108,'Bag','Fashion',2500),
(109,'Keyboard','Accessories',1500),
(110,'Mouse','Accessories',800);

INSERT INTO orders VALUES
(1001,1,'2023-01-10'),
(1002,2,'2023-01-15'),
(1003,3,'2023-02-01'),
(1004,4,'2023-02-10'),
(1005,5,'2023-02-20'),
(1006,1,'2023-03-05'),
(1007,2,'2023-03-12'),
(1008,3,'2023-03-18'),
(1009,4,'2023-04-02'),
(1010,5,'2023-04-10');

INSERT INTO order_details VALUES
(1,1001,101,1,60000),
(2,1001,103,2,4000),
(3,1002,102,1,20000),
(4,1003,104,2,6000),
(5,1004,105,1,5000),
(6,1005,106,1,30000),
(7,1006,107,1,45000),
(8,1007,108,2,5000),
(9,1008,109,3,4500),
(10,1009,110,2,1600),
(11,1010,101,1,60000);

SELECT SUM(amount) AS total_revenue
FROM order_details;

SELECT MONTH(o.order_date) AS month,
       SUM(od.amount) AS revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
GROUP BY MONTH(o.order_date);

SELECT c.name,
       SUM(od.amount) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_details od ON o.order_id = od.order_id
GROUP BY c.name
ORDER BY total_spent DESC;

SELECT p.product_name,
       SUM(od.quantity) AS total_sold
FROM products p
JOIN order_details od ON p.product_id = od.product_id
GROUP BY p.product_name
ORDER BY total_sold DESC;

SELECT p.category,
       SUM(od.amount) AS revenue
FROM products p
JOIN order_details od ON p.product_id = od.product_id
GROUP BY p.category;

SELECT DATE_FORMAT(c.signup_date, '%Y-%m') AS cohort_month,
       DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       COUNT(DISTINCT c.customer_id) AS active_users
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY cohort_month, order_month
ORDER BY cohort_month, order_month;

SELECT cohort_month,
       month_number,
       retained_customers,
       FIRST_VALUE(retained_customers) OVER 
           (PARTITION BY cohort_month ORDER BY month_number) AS cohort_size,
       ROUND(
           retained_customers * 100.0 /
           FIRST_VALUE(retained_customers) OVER 
               (PARTITION BY cohort_month ORDER BY month_number),
           2
       ) AS retention_rate
FROM (
    SELECT DATE_FORMAT(c.signup_date, '%Y-%m') AS cohort_month,
           TIMESTAMPDIFF(MONTH, c.signup_date, o.order_date) AS month_number,
           COUNT(DISTINCT c.customer_id) AS retained_customers
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY cohort_month, month_number
) t;

SELECT name, total_spent
FROM (
    SELECT c.name,
           SUM(od.amount) AS total_spent,
           RANK() OVER (ORDER BY SUM(od.amount) DESC) AS rnk
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY c.name
) t
WHERE rnk <= 3;

SELECT c.name,
       SUM(od.amount) AS total_spent,
       CASE 
           WHEN SUM(od.amount) > 50000 THEN 'High Value'
           WHEN SUM(od.amount) > 20000 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS customer_segment
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_details od ON o.order_id = od.order_id
GROUP BY c.name;

CREATE INDEX idx_orders_customer_id ON orders(customer_id);