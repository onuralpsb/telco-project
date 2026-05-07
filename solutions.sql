-- 1.1 List the customers who are subscribed to the 'Kobiye Destek' tariff.
/* 
While writing this query, I first connected the CUSTOMERS and TARIFFS tables using an INNER JOIN on the TARIFF_ID column. 
After establishing this relationship, I applied a WHERE clause to filter the records so that only those with the tariff name 'Kobiye Destek' are included. 
This approach successfully eliminates subscribers using other plans, resulting in a clear list of customers specifically on this requested tariff.
*/
SELECT c.CUSTOMER_ID, c.NAME, t.NAME AS TARIFF_NAME 
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.NAME = 'Kobiye Destek';


-- 1.2 Find the newest customer who subscribed to this tariff.
/*
To solve this problem, I built upon the table joining and filtering logic utilized in the previous query. 
Additionally, I implemented the ORDER BY command to sort the results in descending order based on the signup date (SIGNUP_DATE). 
In the final step, I used the FETCH FIRST 1 ROW ONLY statement to extract just the top row from this sorted list, effectively identifying the most recent subscriber.
*/
SELECT c.CUSTOMER_ID, c.NAME, c.SIGNUP_DATE, t.NAME AS TARIFF_NAME 
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.NAME = 'Kobiye Destek'
ORDER BY c.SIGNUP_DATE DESC
FETCH FIRST 1 ROW ONLY;


-- 2.1 Find the distribution of tariffs among the customers.
/*
Utilizing the GROUP BY clause was the most appropriate method to determine the distribution of tariffs among the customers. 
I grouped the customers according to their tariff names and then counted the number of subscribers within each distinct group. 
Thanks to the COUNT function, I was able to successfully list the total number of users present in each tariff across our dataset.
*/
SELECT t.NAME AS TARIFF_NAME, COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
GROUP BY t.NAME
ORDER BY CUSTOMER_COUNT DESC;


-- 3.1 Identify the earliest customers to sign up.
/*
I chose to use a subquery within the WHERE clause in order to find the earliest customers to sign up in the system. 
Taking into account the project hint that the lowest ID might not always belong to the oldest customer, I focused directly on the registration date (SIGNUP_DATE) column. 
By finding the absolute minimum date in the system using the subquery, I retrieved all records in the main query that exactly match this earliest date.
*/
SELECT CUSTOMER_ID, NAME, SIGNUP_DATE
FROM CUSTOMERS
WHERE SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS);


-- 3.2 Find the distribution of these earliest customers across different cities.
/*
I began this process by wrapping the query we used to find the earliest customers in the previous step into a Common Table Expression (WITH CTE). 
This allowed me to create a temporary result set and directly group these specific customers based on their respective cities (CITY column). 
Following the grouping operation, I utilized the COUNT command to calculate exactly how many of these earliest customers reside in each city.
*/
WITH EarliestCustomers AS (
    SELECT CUSTOMER_ID, CITY
    FROM CUSTOMERS
    WHERE SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS)
)
SELECT CITY, COUNT(CUSTOMER_ID) AS EARLIEST_CUSTOMER_COUNT
FROM EarliestCustomers
GROUP BY CITY;


-- 4.1 Missing Monthly Records: Identify the IDs of these missing customers.
/*
I implemented a LEFT JOIN logic to accurately identify the customers who are missing their monthly usage (MONTHLY_STATS) records. 
By keeping the CUSTOMERS table on the left as the primary table, I matched it with the monthly statistics and specifically looked for records lacking a corresponding match. 
Using the WHERE clause to select records where the statistics ID is NULL, I successfully filtered out the problematic customers who have absolutely no usage data entered into the system.
*/
SELECT c.CUSTOMER_ID, c.NAME
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.ID IS NULL;


-- 4.2 Find the distribution of these missing customers across different cities.
/*
I expanded upon the previous query that found the customers with missing data by incorporating the city (CITY) distribution into the analysis. 
After filtering out the customers without statistical records via a LEFT JOIN, I grouped this resulting list according to their city names. 
Finally, I applied the COUNT function to determine and list exactly how many missing or erroneous customer records exist within each specific city.
*/
SELECT c.CITY, COUNT(c.CUSTOMER_ID) AS MISSING_RECORD_COUNT
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.ID IS NULL
GROUP BY c.CITY;


-- 5.1 Find the customers who have used at least 75% of their data limit.
/*
For this usage analysis, I connected three different tables—namely CUSTOMERS, TARIFFS, and MONTHLY_STATS—through their established database relationships. 
Within the WHERE clause, I mathematically compared the amount of data the user consumed (DATA_USAGE) against 75% of their tariff's total data limit (DATA_LIMIT). 
This calculation successfully allowed me to identify the heavy users who have exhausted at least three-quarters of their allocated internet quota.
*/
SELECT c.CUSTOMER_ID, c.NAME, m.DATA_USAGE, t.DATA_LIMIT
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.DATA_USAGE >= (t.DATA_LIMIT * 0.75);


-- 5.2 Identify the customers who have completely exhausted all of their package limits.
/*
To find the individuals who have completely exhausted their packages, I once again joined the TARIFFS and MONTHLY_STATS tables to cross-reference the data. 
Inside the WHERE clause, I used the logical AND operator to simultaneously check their internet, minute, and SMS usages. 
By filtering for users whose usage amounts (USAGE columns) are equal to or greater than their package limits (LIMIT columns), I successfully pinpointed those who have depleted all of their allowances.
*/
SELECT c.CUSTOMER_ID, c.NAME
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.DATA_USAGE >= t.DATA_LIMIT 
  AND m.MINUTE_USAGE >= t.MINUTE_LIMIT 
  AND m.SMS_USAGE >= t.SMS_LIMIT;


-- 6.1 Find the customers who have unpaid fees.
/*
I directed my focus to the MONTHLY_STATS table, which holds both usage and payment data, in order to identify unpaid fees. 
I listed the records where the payment status (PAYMENT_STATUS) column was explicitly marked as 'UNPAID' by using a standard WHERE condition. 
By joining these results with the CUSTOMERS table, I was able to extract the names and customer IDs of the subscribers who have failed to pay their bills.
*/
SELECT c.CUSTOMER_ID, c.NAME, m.PAYMENT_STATUS
FROM CUSTOMERS c
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.PAYMENT_STATUS = 'UNPAID';


-- 6.2 Find the distribution of all payment statuses across the different tariffs.
/*
I linked the tariffs table with the usage statistics via the customers table to perform a distribution analysis of payment statuses across different tariffs. 
I applied a dual-level GROUP BY operation, grouping the results by both the tariff name (NAME) and the invoice status (PAYMENT_STATUS). 
In the final step, I used COUNT on these groups to summarize exactly how many 'PAID' and 'UNPAID' invoices exist within each specific tariff category.
*/
SELECT t.NAME AS TARIFF_NAME, m.PAYMENT_STATUS, COUNT(m.ID) AS STATUS_COUNT
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
GROUP BY t.NAME, m.PAYMENT_STATUS
ORDER BY t.NAME, m.PAYMENT_STATUS;
SELECT * FROM TARIFFS;