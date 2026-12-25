-- Checks the analysis against known answers for the sample data.
-- The script stops with an error at the first wrong result.
SET SERVEROUTPUT ON
DECLARE
    v_actual NUMBER;

    PROCEDURE check_equal (p_label VARCHAR2, p_actual NUMBER, p_expected NUMBER) IS
    BEGIN
        IF p_actual IS NULL OR p_actual <> p_expected THEN
            RAISE_APPLICATION_ERROR(-20001,
                p_label || ': expected ' || p_expected || ', got ' || NVL(TO_CHAR(p_actual), 'NULL'));
        END IF;
        DBMS_OUTPUT.PUT_LINE('PASS  ' || p_label || ' = ' || p_actual);
    END;
BEGIN
    SELECT COUNT(*) INTO v_actual FROM CUSTOMERS;
    check_equal('customers', v_actual, 250);

    SELECT COUNT(*) INTO v_actual
    FROM CUSTOMERS c JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
    WHERE t.NAME = 'Kobiye Destek';
    check_equal('1.1 customers on Kobiye Destek', v_actual, 30);

    SELECT MAX(c.CUSTOMER_ID) KEEP (DENSE_RANK LAST ORDER BY c.SIGNUP_DATE) INTO v_actual
    FROM CUSTOMERS c JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
    WHERE t.NAME = 'Kobiye Destek';
    check_equal('1.2 newest customer on Kobiye Destek', v_actual, 65);

    SELECT COUNT(*) INTO v_actual
    FROM CUSTOMERS WHERE SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS);
    check_equal('3.1 earliest customers', v_actual, 6);

    SELECT COUNT(*) INTO v_actual
    FROM CUSTOMERS c LEFT JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
    WHERE m.ID IS NULL;
    check_equal('4.1 customers without a monthly record', v_actual, 12);

    SELECT COUNT(*) INTO v_actual
    FROM CUSTOMERS c
    JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
    JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
    WHERE m.DATA_USAGE >= t.DATA_LIMIT * 0.75;
    check_equal('5.1 customers at 75% of their data limit', v_actual, 29);

    SELECT COUNT(*) INTO v_actual
    FROM CUSTOMERS c
    JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
    JOIN MONTHLY_STATS m ON c.CUSTOMER_ID = m.CUSTOMER_ID
    WHERE m.DATA_USAGE >= t.DATA_LIMIT AND m.MINUTE_USAGE >= t.MINUTE_LIMIT AND m.SMS_USAGE >= t.SMS_LIMIT;
    check_equal('5.2 customers with every limit used up', v_actual, 9);

    SELECT COUNT(*) INTO v_actual FROM MONTHLY_STATS WHERE PAYMENT_STATUS = 'UNPAID';
    check_equal('6.1 customers with an unpaid bill', v_actual, 42);
END;
/
