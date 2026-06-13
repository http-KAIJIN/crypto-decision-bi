-- ============================================================
-- Script  : 03_generate_dim_date.sql
-- Purpose : Populate dim_date from 2022-01-01 to 2027-12-31
-- Method  : Stored procedure with WHILE loop
-- Run     : After 03_create_dim_tables.sql
--           Execute: CALL generate_dim_date();
-- Output  : 2191 rows (6 years of calendar dates)
-- ============================================================

USE crypto_dw;

DROP PROCEDURE IF EXISTS generate_dim_date;

DELIMITER $$

CREATE PROCEDURE generate_dim_date()
BEGIN
    DECLARE v_date      DATE    DEFAULT '2022-01-01';
    DECLARE v_end_date  DATE    DEFAULT '2027-12-31';
    DECLARE v_date_id   INT;
    DECLARE v_dow       TINYINT;    -- Day of week ISO: 1=Mon, 7=Sun

    -- Clean existing data before regenerating
    TRUNCATE TABLE dim_date;

    WHILE v_date <= v_end_date DO

        -- Build the YYYYMMDD integer key
        SET v_date_id = YEAR(v_date) * 10000
                      + MONTH(v_date) * 100
                      + DAY(v_date);

        -- MySQL DAYOFWEEK: 1=Sunday ... 7=Saturday
        -- Convert to ISO: 1=Monday ... 7=Sunday
        SET v_dow = CASE DAYOFWEEK(v_date)
                        WHEN 1 THEN 7   -- Sunday → 7
                        ELSE DAYOFWEEK(v_date) - 1
                    END;

        INSERT INTO dim_date (
            date_id,
            full_date,
            year,
            quarter,
            month,
            month_name,
            week_of_year,
            day_of_month,
            day_of_week,
            day_name,
            is_weekend
        )
        VALUES (
            v_date_id,
            v_date,
            YEAR(v_date),
            QUARTER(v_date),
            MONTH(v_date),
            MONTHNAME(v_date),
            WEEK(v_date, 3),            -- Mode 3 = ISO week (Mon start)
            DAY(v_date),
            v_dow,
            DAYNAME(v_date),
            CASE WHEN v_dow IN (6, 7) THEN TRUE ELSE FALSE END
        );

        SET v_date = DATE_ADD(v_date, INTERVAL 1 DAY);

    END WHILE;

    -- Summary output
    SELECT
        COUNT(*)            AS total_rows,
        MIN(full_date)      AS first_date,
        MAX(full_date)      AS last_date,
        SUM(is_weekend)     AS weekend_days,
        COUNT(*) - SUM(is_weekend) AS weekdays
    FROM dim_date;

END$$

DELIMITER ;

-- Execute immediately
CALL generate_dim_date();
