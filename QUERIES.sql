USE GYM_FITNESS_DB;

-- Q1: Members with subscriptions expiring within 7 days

SELECT
    m.member_id,
    m.first_name,
    m.last_name,
    s.end_date,
    COUNT(DISTINCT c.check_in_id) AS visits_last_30_days,

    (
        SELECT COUNT(*) + 1
        FROM subscriptions s2
        JOIN members m2 ON m2.member_id = s2.member_id
        LEFT JOIN check_ins c2
            ON c2.member_id = m2.member_id
            AND c2.check_in_time >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        WHERE s2.status = 'Active'
          AND s2.end_date BETWEEN CURDATE()
          AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
          AND s2.subscription_id <> s.subscription_id
        GROUP BY s2.subscription_id
        HAVING COUNT(DISTINCT c2.check_in_id) >
               COUNT(DISTINCT c.check_in_id)
    ) AS priority_check

FROM members m
JOIN subscriptions s
    ON m.member_id = s.member_id
LEFT JOIN check_ins c
    ON m.member_id = c.member_id
    AND c.check_in_time >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)

WHERE s.status = 'Active'
  AND s.end_date BETWEEN CURDATE()
  AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)

GROUP BY
    m.member_id,
    m.first_name,
    m.last_name,
    s.subscription_id,
    s.end_date

ORDER BY visits_last_30_days DESC;


-- ==========================================
-- Q2: MEMBER ENGAGEMENT QUARTILES
-- Calculate visits in the last 60 days
-- and average spending in each quartile
-- ==========================================

DROP TEMPORARY TABLE IF EXISTS temp_engagement_quartiles;
DROP TEMPORARY TABLE IF EXISTS temp_engagement_compare;
DROP TEMPORARY TABLE IF EXISTS temp_engagement;

CREATE TEMPORARY TABLE temp_engagement AS
SELECT
    m.member_id,
    m.first_name,

    -- Count gym visits in the last 60 days
    (
        SELECT COUNT(*)
        FROM check_ins c
        WHERE c.member_id = m.member_id
          AND c.check_in_time >=
              DATE_SUB(CURDATE(), INTERVAL 60 DAY)
    ) AS total_visits,

    -- Calculate total successful payments
    (
        SELECT COALESCE(SUM(p.amount), 0)
        FROM payments p
        WHERE p.member_id = m.member_id
          AND p.payment_status = 'Completed'
    ) AS total_spending

FROM members m;
CREATE TEMPORARY TABLE temp_engagement_compare AS
SELECT *
FROM temp_engagement;
SET @total_members = (
    SELECT COUNT(*)
    FROM temp_engagement
);
CREATE TEMPORARY TABLE temp_engagement_quartiles AS
SELECT
    e.member_id,
    e.first_name,
    e.total_visits,
    e.total_spending,

    CEIL(
        (
            SELECT COUNT(*) + 1
            FROM temp_engagement_compare x
            WHERE x.total_visits > e.total_visits
               OR (
                   x.total_visits = e.total_visits
                   AND x.member_id < e.member_id
               )
        ) * 4.0 / @total_members
    ) AS engagement_quartile

FROM temp_engagement e;
SELECT *
FROM temp_engagement_quartiles
ORDER BY engagement_quartile;
SELECT
    engagement_quartile,
    AVG(total_spending) AS average_spending
FROM temp_engagement_quartiles
GROUP BY engagement_quartile
ORDER BY engagement_quartile;
DROP TEMPORARY TABLE IF EXISTS temp_engagement_quartiles;
DROP TEMPORARY TABLE IF EXISTS temp_engagement_compare;
DROP TEMPORARY TABLE IF EXISTS temp_engagement;

-- Q3: Class attendance and utilisation

SELECT
    c.class_name,
    t.trainer_name,
    COUNT(DISTINCT c.class_id) AS total_classes,
    SUM(c.capacity) AS total_capacity,
    COUNT(DISTINCT CASE
        WHEN cb.status = 'Attended'
        THEN cb.booking_id
    END) AS total_attendance,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN cb.status = 'Attended'
            THEN cb.booking_id
        END) * 100.0 / NULLIF(SUM(c.capacity), 0),
        2
    ) AS utilisation_percentage

FROM classes c
JOIN trainers t
    ON c.trainer_id = t.trainer_id
LEFT JOIN class_bookings cb
    ON c.class_id = cb.class_id

WHERE c.class_date >= DATE_SUB(CURDATE(), INTERVAL 4 WEEK)

GROUP BY c.class_name, t.trainer_id, t.trainer_name

HAVING utilisation_percentage < 50;

-- Q4: Average weight change per trainer

SELECT
    t.trainer_id,
    t.trainer_name,

    AVG(
        latest.weight - first_record.weight
    ) AS average_weight_change

FROM trainers t

JOIN trainer_clients tc
    ON t.trainer_id = tc.trainer_id

JOIN measurements first_record
    ON tc.member_id = first_record.member_id
    AND first_record.measured_on = (
        SELECT MIN(m1.measured_on)
        FROM measurements m1
        WHERE m1.member_id = tc.member_id
    )

JOIN measurements latest
    ON tc.member_id = latest.member_id
    AND latest.measured_on = (
        SELECT MAX(m2.measured_on)
        FROM measurements m2
        WHERE m2.member_id = tc.member_id
    )

WHERE tc.status = 'Active'

GROUP BY t.trainer_id, t.trainer_name;

-- Q5: Monthly revenue by plan type

SELECT
    YEAR(py.payment_date) AS revenue_year,
    MONTH(py.payment_date) AS revenue_month,
    p.plan_type,
    SUM(py.amount) AS total_revenue

FROM payments py

JOIN subscriptions s
    ON py.subscription_id = s.subscription_id

JOIN plans p
    ON s.plan_id = p.plan_id

WHERE py.payment_status = 'Completed'

GROUP BY
    YEAR(py.payment_date),
    MONTH(py.payment_date),
    p.plan_type

ORDER BY revenue_year, revenue_month, p.plan_type;


-- Calculate percentage of members who renewed

SELECT
    COUNT(DISTINCT CASE
        WHEN renewal_count > 1 THEN member_id
    END) * 100.0 /
    NULLIF(COUNT(DISTINCT member_id), 0)
    AS renewal_percentage

FROM
(
    SELECT
        member_id,
        COUNT(subscription_id) AS renewal_count
    FROM subscriptions
    GROUP BY member_id
) AS renewal_data;

-- Q6: Revenue at risk

SELECT
    m.member_id,
    m.first_name,
    m.last_name,
    s.subscription_id,
    p.plan_name,
    p.price AS revenue_at_risk

FROM members m

JOIN subscriptions s
    ON m.member_id = s.member_id

JOIN plans p
    ON s.plan_id = p.plan_id

WHERE s.status = 'Active'

AND NOT EXISTS
(
    SELECT 1
    FROM check_ins c
    WHERE c.member_id = m.member_id
      AND c.check_in_time >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
);

-- Calculate total revenue at risk

SELECT
    SUM(p.price) AS total_revenue_at_risk

FROM subscriptions s

JOIN plans p
    ON s.plan_id = p.plan_id

WHERE s.status = 'Active'

AND NOT EXISTS
(
    SELECT 1
    FROM check_ins c
    WHERE c.member_id = s.member_id
      AND c.check_in_time >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
);

-- Q7 PART A: Peak check-in hours

SELECT
    HOUR(check_in_time) AS check_in_hour,
    COUNT(*) AS total_visits

FROM check_ins

GROUP BY HOUR(check_in_time)

ORDER BY total_visits DESC;


-- Q7 PART B: Weekday with lowest average footfall

SELECT
    weekday_name,
    AVG(daily_visits) AS average_footfall

FROM
(
    SELECT
        DATE(check_in_time) AS visit_date,
        DAYNAME(check_in_time) AS weekday_name,
        COUNT(*) AS daily_visits

    FROM check_ins

    GROUP BY DATE(check_in_time), DAYNAME(check_in_time)

) AS daily_attendance

GROUP BY weekday_name

ORDER BY average_footfall ASC
LIMIT 1;

-- Q8: Check active clients assigned to each trainer

SELECT
    trainer_id,
    COUNT(*) AS active_clients
FROM trainer_clients
WHERE status = 'Active'
GROUP BY trainer_id;

-- Attempt to assign another member
-- Replace the IDs with valid member and trainer IDs

CALL sp_assign_trainer(1, 1);

-- Q9: Check classes that are full

SELECT
    c.class_id,
    c.class_name,
    c.capacity,
    COUNT(cb.booking_id) AS total_bookings

FROM classes c

LEFT JOIN class_bookings cb
    ON c.class_id = cb.class_id
    AND cb.status = 'Booked'

GROUP BY c.class_id, c.class_name, c.capacity

HAVING COUNT(cb.booking_id) >= c.capacity;


-- Find the next available class

SELECT
    c.class_id,
    c.class_name,
    c.class_date,
    c.start_time,
    c.capacity,
    COUNT(cb.booking_id) AS booked_seats

FROM classes c

LEFT JOIN class_bookings cb
    ON c.class_id = cb.class_id
    AND cb.status = 'Booked'

WHERE c.class_date >= CURDATE()

GROUP BY
    c.class_id,
    c.class_name,
    c.class_date,
    c.start_time,
    c.capacity

HAVING booked_seats < c.capacity

ORDER BY c.class_date, c.start_time
LIMIT 1;

-- Attempt a booking
-- The procedure rejects the booking if the class is full

CALL sp_book_class(1, 1);


USE GYM_FITNESS_DB;

-- ==========================================
-- Q10: CORRECTED MEMBERSHIP FREEZE PROCEDURE
-- ==========================================

DROP PROCEDURE IF EXISTS sp_freeze_membership;
DELIMITER //

CREATE PROCEDURE sp_freeze_membership(
    IN p_subscription_id INT,
    IN p_days INT
)
BEGIN

    -- Check whether freeze duration is valid
    IF p_days < 1 OR p_days > 30 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Freeze duration must be between 1 and 30 days';
    END IF;

    -- Check whether membership is active
    IF NOT EXISTS (
        SELECT 1
        FROM subscriptions
        WHERE subscription_id = p_subscription_id
          AND status = 'Active'
          AND end_date >= CURDATE()
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only active memberships can be frozen';
    END IF;

    -- Check whether membership was already frozen
    IF EXISTS (
        SELECT 1
        FROM freezes
        WHERE subscription_id = p_subscription_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Membership can only be frozen once';
    END IF;

    -- Insert freeze details, including freeze end date
    INSERT INTO freezes
    (
        subscription_id,
        freeze_start,
        freeze_end,
        freeze_days
    )
    VALUES
    (
        p_subscription_id,
        CURDATE(),
        DATE_ADD(CURDATE(), INTERVAL p_days DAY),
        p_days
    );

    SELECT 'Membership frozen successfully' AS message;

END //

DELIMITER ;
DELETE FROM freezes
WHERE subscription_id = 2;

UPDATE subscriptions
SET start_date = CURDATE(),
    end_date = DATE_ADD(CURDATE(), INTERVAL 89 DAY),
    status = 'Active'
WHERE subscription_id = 2;

CALL sp_freeze_membership(2, 20);

SELECT *
FROM freezes
WHERE subscription_id = 2;

SELECT *
FROM subscriptions
WHERE subscription_id = 2;

CALL sp_freeze_membership(2, 10);

USE GYM_FITNESS_DB;

-- =====================================================
-- Q11: LATE PAYMENT AND MEMBERSHIP REACTIVATION
-- Requirement:
-- Payment received 6 days after membership expiry.
-- Reactivate membership with a new start date.
-- Avoid overlapping membership dates.
-- =====================================================


-- STEP 1: Remove the previous payment trigger

DROP TRIGGER IF EXISTS trg_extend_subscription_after_payment;


-- STEP 2: Create the corrected payment trigger

DELIMITER //

CREATE TRIGGER trg_extend_subscription_after_payment
AFTER INSERT ON payments
FOR EACH ROW
BEGIN
    DECLARE v_duration INT;
    DECLARE v_new_start DATE;

    -- Process only successful payments
    IF NEW.payment_status = 'Success' THEN

        -- Get the membership plan duration
        SELECT p.duration_days
        INTO v_duration
        FROM subscriptions s
        JOIN plans p
            ON s.plan_id = p.plan_id
        WHERE s.subscription_id = NEW.subscription_id;

        -- Calculate the new membership start date
        SELECT
            CASE
                WHEN NEW.payment_date > end_date
                THEN NEW.payment_date
                ELSE DATE_ADD(end_date, INTERVAL 1 DAY)
            END
        INTO v_new_start
        FROM subscriptions
        WHERE subscription_id = NEW.subscription_id;

        -- Reactivate the membership and update dates
        UPDATE subscriptions
        SET start_date = v_new_start,
            end_date = DATE_ADD(
                v_new_start,
                INTERVAL (v_duration - 1) DAY
            ),
            status = 'Active'
        WHERE subscription_id = NEW.subscription_id;

    END IF;

END //

DELIMITER ;


-- STEP 3: Prepare an expired membership for testing
-- Subscription 2 is made to expire 6 days before today

UPDATE subscriptions
SET start_date = DATE_SUB(CURDATE(), INTERVAL 35 DAY),
    end_date = DATE_SUB(CURDATE(), INTERVAL 6 DAY),
    status = 'Expired'
WHERE subscription_id = 2;


-- STEP 4: Get the member ID and plan price for payment

SELECT member_id
INTO @payment_member_id
FROM subscriptions
WHERE subscription_id = 2;

SELECT p.price
INTO @payment_amount
FROM subscriptions s
JOIN plans p
    ON s.plan_id = p.plan_id
WHERE s.subscription_id = 2;


-- STEP 5: Insert successful payment
-- The trigger automatically reactivates the membership

INSERT INTO payments
(
    subscription_id,
    member_id,
    amount,
    payment_date,
    payment_status
)
VALUES
(
    2,
    @payment_member_id,
    @payment_amount,
    CURDATE(),
    'Success'
);


-- STEP 6: Display payment details

SELECT *
FROM payments
WHERE subscription_id = 2;


-- STEP 7: Verify the renewed membership

SELECT
    subscription_id,
    member_id,
    start_date,
    end_date,
    status
FROM subscriptions
WHERE subscription_id = 2;


-- STEP 8: Verify the trigger

SHOW TRIGGERS;

-- Q12: Check locker 12 allocation

SELECT *
FROM locker_allocations
WHERE locker_id = 12;


-- Assign locker 12 to member 1
-- Run only if locker 12 is currently available

INSERT INTO locker_allocations
(locker_id, member_id, assigned_on, released_on)
VALUES
(12, 1, CURDATE(), NULL);


-- Attempt to assign the same locker to member 2
-- Expected result: Trigger rejects the allocation

INSERT INTO locker_allocations
(locker_id, member_id, assigned_on, released_on)
VALUES
(12, 2, CURDATE(), NULL);


-- Release locker 12 from member 1

UPDATE locker_allocations
SET released_on = CURDATE()
WHERE locker_id = 12
  AND member_id = 1
  AND released_on IS NULL;


-- Assign locker 12 to member 2 after release

INSERT INTO locker_allocations
(locker_id, member_id, assigned_on, released_on)
VALUES
(12, 2, CURDATE(), NULL);


-- Verify the final locker allocation

SELECT *
FROM locker_allocations
WHERE locker_id = 12;