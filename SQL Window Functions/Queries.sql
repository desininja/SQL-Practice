-- To create table and practice questions.
CREATE TABLE sales_data (
    sale_id SERIAL PRIMARY KEY,
    employee_name TEXT,
    department TEXT,
    sale_date DATE,
    amount NUMERIC
);

INSERT INTO sales_data (employee_name, department, sale_date, amount) VALUES
('Alice', 'Electronics', '2024-01-01', 500),
('Bob', 'Electronics', '2024-01-02', 300),
('Alice', 'Electronics', '2024-01-03', 700),
('Charlie', 'Furniture', '2024-01-01', 1000),
('David', 'Furniture', '2024-01-02', 200),
('Eve', 'Furniture', '2024-01-03', 800),
('Bob', 'Electronics', '2024-01-04', 150),
('Charlie', 'Furniture', '2024-01-05', 400);


-- QUESTION 1:
/*
Challenge A: The "Best Seller" (Ranking)
Goal: For each department, rank the employees based on their highest single sale amount. I want to see ROW_NUMBER, RANK, and DENSE_RANK side-by-side.
*/

SELECT  department,
		employee_name,
		amount,
		ROW_NUMBER() OVER(PARTITION BY department ORDER BY amount DESC) as row_nm,
		RANK() OVER(PARTITION BY department ORDER BY amount DESC) as rank_nm,
		DENSE_RANK() OVER(PARTITION BY department ORDER BY amount DESC) as dense_rnk_nm

FROM sales_data;

/*
OUTPUT:

"employee_name"	"department"	"row_nm"	"rank_nm"	"dense_rnk_nm"
"Alice"	"Electronics"	1	1	1
"Alice"	"Electronics"	2	2	2
"Bob"	"Electronics"	3	3	3
"Bob"	"Electronics"	4	4	4
"Charlie"	"Furniture"	1	1	1
"Eve"	"Furniture"	2	2	2
"Charlie"	"Furniture"	3	3	3
"David"	"Furniture"	4	4	4

*/


/*
Challenge B: The "Running Total" (Frames)
Goal: Create a list of all sales ordered by date, and include a column showing the cumulative total of sales as time goes on.
*/

SELECT  sale_date,
        amount,
		SUM(amount) OVER(ORDER BY sale_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as cumulative_sum
FROM sales_data;


/*
OUTPUT

"sale_id"	"sale_date"	"cumulative_sum"
1	"2024-01-01"	500
4	"2024-01-01"	1500
5	"2024-01-02"	1700
2	"2024-01-02"	2000
3	"2024-01-03"	2700
6	"2024-01-03"	3500
7	"2024-01-04"	3650
8	"2024-01-05"	4050

*/


/*
Challenge C: "Growth Analysis" (LEAD/LAG)
Goal: For each employee, show their current sale amount and the amount of their previous sale. Then, calculate the difference (Current - Previous).
*/

SELECT *,
	amount - previous_sale as difference
FROM (
SELECT 
	employee_name,
	amount,
	LAG(amount) OVER(PARTITION BY employee_name ORDER BY sale_date) as previous_sale
FROM sales_data) t1;

/*
OUTPUT

"employee_name"	"amount"	"previous_sale"	"difference"
"Alice"	500		
"Alice"	700	500	200
"Bob"	300		
"Bob"	150	300	-150
"Charlie"	1000		
"Charlie"	400	1000	-600
"David"	200		
"Eve"	800		
*/




--Named Window Query

SELECT employee_name, 
       RANK() OVER w, 
       DENSE_RANK() OVER w
FROM sales_data
WINDOW w AS (PARTITION BY department ORDER BY amount DESC);




SELECT FIRST_VALUE(amount) OVER(PARTITION BY department) as high_roller,
        NTILE(3) OVER(PARTITION BY department) as tiers,
        SUM(amount) OVER(PARTITION BY department ORDER BY sale_date ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING) as running_sum

FROM sales_data;


/*
The "Boss Level" Challenge: Market Analysis
The Goal: You need to generate a report that analyzes how each sale compares to the "Big Players" and the "Department Leader." For every sale in our sales_data table:

The High Roller: Use FIRST_VALUE to show the highest sale amount in that specific department.

The Percentile: Use NTILE(3) to bucket sales into "Low", "Medium", and "High" tiers across the whole company.

The Local Window: Use a frame to calculate the average of the current sale, the one immediately before it, and the one immediately after it (a moving average of 3 rows) within each department.
*/




SELECT  employee_name,
		department,
		amount,
		FIRST_VALUE(amount) OVER(PARTITION BY department ORDER BY amount DESC) as dept_max_sale,
        NTILE(3) OVER(ORDER BY amount DESC) as tiers,
        ROUND(AVG(amount) OVER(PARTITION BY department ORDER BY sale_date ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING),2) as rolling_avg_triad
		
FROM sales_data
ORDER BY department, sale_date;