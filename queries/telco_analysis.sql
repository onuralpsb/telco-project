-- Telco customer analysis (Oracle Database 21c)

-- ---------------------------------------------------------------------------
-- 1. Customers on a specific tariff
-- ---------------------------------------------------------------------------

-- 1.1 List the customers subscribed to the 'Kobiye Destek' tariff.
SELECT c.CUSTOMER_ID, c.NAME, t.NAME AS TARIFF_NAME
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.NAME = 'Kobiye Destek'
ORDER BY c.CUSTOMER_ID;

-- 1.2 Find the newest customer on this tariff.
-- WITH TIES also returns customers who signed up on the same day.
SELECT c.CUSTOMER_ID, c.NAME, c.SIGNUP_DATE, t.NAME AS TARIFF_NAME
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.NAME = 'Kobiye Destek'
ORDER BY c.SIGNUP_DATE DESC
FETCH FIRST 1 ROW WITH TIES;

-- ---------------------------------------------------------------------------
-- 2. Tariff distribution
-- ---------------------------------------------------------------------------

-- 2.1 Count the customers on each tariff.
-- Starting from TARIFFS with a LEFT JOIN keeps tariffs that nobody uses.
SELECT t.NAME AS TARIFF_NAME, COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
FROM TARIFFS t
LEFT JOIN CUSTOMERS c ON c.TARIFF_ID = t.TARIFF_ID
GROUP BY t.NAME
ORDER BY CUSTOMER_COUNT DESC;

-- ---------------------------------------------------------------------------
-- 3. Earliest customers
-- ---------------------------------------------------------------------------

-- 3.1 Find the first customers to sign up.
-- The lowest ID is not always the oldest customer, so the query uses SIGNUP_DATE.
SELECT CUSTOMER_ID, NAME, SIGNUP_DATE
FROM CUSTOMERS
WHERE SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS)
ORDER BY CUSTOMER_ID;

-- 3.2 Count those earliest customers by city.
WITH EarliestCustomers AS (
    SELECT CUSTOMER_ID, CITY
    FROM CUSTOMERS
    WHERE SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS)
)
SELECT CITY, COUNT(CUSTOMER_ID) AS EARLIEST_CUSTOMER_COUNT
FROM EarliestCustomers
GROUP BY CITY
ORDER BY EARLIEST_CUSTOMER_COUNT DESC, CITY;

-- ---------------------------------------------------------------------------
-- 4. Missing monthly records
-- ---------------------------------------------------------------------------

-- 4.1 Find the customers without a monthly record.
-- The LEFT JOIN leaves NULLs where MONTHLY_STATS has no matching row.
SELECT c.CUSTOMER_ID, c.NAME
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.ID IS NULL
ORDER BY c.CUSTOMER_ID;

-- 4.2 Count those customers by city.
SELECT c.CITY, COUNT(c.CUSTOMER_ID) AS MISSING_RECORD_COUNT
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.ID IS NULL
GROUP BY c.CITY
ORDER BY MISSING_RECORD_COUNT DESC, c.CITY;

-- ---------------------------------------------------------------------------
-- 5. Usage
-- ---------------------------------------------------------------------------

-- 5.1 Find the customers who have used at least 75% of their data limit.
SELECT c.CUSTOMER_ID, c.NAME, m.DATA_USAGE, t.DATA_LIMIT,
       ROUND(100 * m.DATA_USAGE / t.DATA_LIMIT, 1) AS USED_PERCENT
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.DATA_USAGE >= t.DATA_LIMIT * 0.75
ORDER BY USED_PERCENT DESC, c.CUSTOMER_ID;

-- 5.2 Find the customers who have used up all of their limits.
SELECT c.CUSTOMER_ID, c.NAME, t.NAME AS TARIFF_NAME
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.DATA_USAGE   >= t.DATA_LIMIT
  AND m.MINUTE_USAGE >= t.MINUTE_LIMIT
  AND m.SMS_USAGE    >= t.SMS_LIMIT
ORDER BY c.CUSTOMER_ID;

-- ---------------------------------------------------------------------------
-- 6. Payments
-- ---------------------------------------------------------------------------

-- 6.1 Find the customers with an unpaid bill.
SELECT c.CUSTOMER_ID, c.NAME, m.PAYMENT_STATUS
FROM CUSTOMERS c
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
WHERE m.PAYMENT_STATUS = 'UNPAID'
ORDER BY c.CUSTOMER_ID;

-- 6.2 Count each payment status by tariff.
SELECT t.NAME AS TARIFF_NAME, m.PAYMENT_STATUS, COUNT(m.ID) AS STATUS_COUNT
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
GROUP BY t.NAME, m.PAYMENT_STATUS
ORDER BY t.NAME, m.PAYMENT_STATUS;
