CREATE DATABASE GYM_FITNESS_DB;

USE GYM_FITNESS_DB;
-- =====================================================
-- PROJECT 15: GYM AND FITNESS MEMBERSHIP SYSTEM
-- =====================================================

-- =====================================================
-- 1. MEMBERS TABLE
-- =====================================================

CREATE TABLE members
(
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50),
    gender VARCHAR(10),
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE,
    date_of_birth DATE,
    joining_date DATE NOT NULL,
    status ENUM('Active','Inactive','Suspended')
    DEFAULT 'Active'
);

INSERT INTO members
(first_name,last_name,gender,phone,email,date_of_birth,joining_date,status)
VALUES
('Saiesha','Kavuri','Female','9876500001','saiesha@gmail.com','2003-05-12','2026-01-01','Active'),
('Priya','Sharma','Female','9876500002','priya@gmail.com','2002-04-15','2026-01-05','Active'),
('Rahul','Kumar','Male','9876500003','rahul@gmail.com','2001-06-20','2026-02-01','Active'),
('Anjali','Reddy','Female','9876500004','anjali@gmail.com','2003-02-10','2026-02-10','Active'),
('Arjun','Rao','Male','9876500005','arjun@gmail.com','2000-08-18','2026-03-01','Inactive');

SELECT * FROM members;

-- =====================================================
-- 2. PLANS TABLE
-- =====================================================

CREATE TABLE plans
(
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(50) NOT NULL,
    duration_days INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    plan_type VARCHAR(30),
    description VARCHAR(255)
);

INSERT INTO plans
(plan_name,duration_days,price,plan_type,description)
VALUES
('Monthly',30,1500,'Basic','One month gym access'),
('Quarterly',90,4000,'Standard','Three month gym access'),
('Half Yearly',180,7000,'Premium','Six month gym access'),
('Yearly',365,12000,'Premium','One year gym access'),
('Personal Training',90,6000,'Personal','Personal trainer package');

SELECT * FROM plans;


-- =====================================================
-- 3. SUBSCRIPTIONS TABLE
-- =====================================================

CREATE TABLE subscriptions
(
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status ENUM('Active','Expired','Frozen','Inactive')
    DEFAULT 'Active',

    FOREIGN KEY(member_id) REFERENCES members(member_id),
    FOREIGN KEY(plan_id) REFERENCES plans(plan_id)
);

INSERT INTO subscriptions
(member_id,plan_id,start_date,end_date,status)
VALUES
(1,2,'2026-09-01','2026-11-30','Active'),
(2,1,'2026-11-01','2026-11-30','Active'),
(3,3,'2026-06-01','2026-11-28','Active'),
(4,2,'2026-08-01','2026-10-30','Expired'),
(5,4,'2026-03-01','2027-02-28','Active');

SELECT * FROM subscriptions;


-- =====================================================
-- 4. TRAINERS TABLE
-- =====================================================

CREATE TABLE trainers
(
    trainer_id INT PRIMARY KEY AUTO_INCREMENT,
    trainer_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    phone VARCHAR(15) UNIQUE,
    experience_years INT,
    status ENUM('Active','Inactive') DEFAULT 'Active'
);

INSERT INTO trainers
(trainer_name,specialization,phone,experience_years,status)
VALUES
('Ramesh','Weight Training','9000000001',8,'Active'),
('Suresh','Yoga','9000000002',5,'Active'),
('Mahesh','Cardio','9000000003',6,'Active'),
('Rajesh','Zumba','9000000004',4,'Active'),
('Karthik','Strength Training','9000000005',10,'Active');

SELECT * FROM trainers;


-- =====================================================
-- 5. TRAINER_CLIENTS TABLE
-- =====================================================

CREATE TABLE trainer_clients
(
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    trainer_id INT NOT NULL,
    member_id INT NOT NULL,
    assigned_date DATE NOT NULL,
    status ENUM('Active','Inactive') DEFAULT 'Active',

    FOREIGN KEY(trainer_id) REFERENCES trainers(trainer_id),
    FOREIGN KEY(member_id) REFERENCES members(member_id)
);

INSERT INTO trainer_clients
(trainer_id,member_id,assigned_date,status)
VALUES
(1,1,'2026-09-01','Active'),
(2,2,'2026-09-05','Active'),
(3,3,'2026-09-10','Active'),
(4,4,'2026-09-15','Active'),
(5,5,'2026-09-20','Inactive');

SELECT * FROM trainer_clients;


-- =====================================================
-- 6. CLASSES TABLE
-- =====================================================

CREATE TABLE classes
(
    class_id INT PRIMARY KEY AUTO_INCREMENT,
    class_name VARCHAR(100) NOT NULL,
    trainer_id INT,
    class_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    capacity INT NOT NULL,

    FOREIGN KEY(trainer_id) REFERENCES trainers(trainer_id)
);

INSERT INTO classes
(class_name,trainer_id,class_date,start_time,end_time,capacity)
VALUES
('Yoga',2,'2026-11-21','07:00:00','08:00:00',15),
('Zumba',4,'2026-11-21','09:00:00','10:00:00',20),
('Cardio',3,'2026-11-22','11:00:00','12:00:00',15),
('Weight Training',1,'2026-11-22','16:00:00','17:00:00',10),
('Aerobics',5,'2026-11-23','18:00:00','19:00:00',20);

SELECT * FROM classes;


-- =====================================================
-- 7. CLASS_BOOKINGS TABLE
-- =====================================================

CREATE TABLE class_bookings
(
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    class_id INT NOT NULL,
    member_id INT NOT NULL,
    booking_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Booked','Cancelled','Attended') DEFAULT 'Booked',

    FOREIGN KEY(class_id) REFERENCES classes(class_id),
    FOREIGN KEY(member_id) REFERENCES members(member_id)
);

INSERT INTO class_bookings
(class_id,member_id,booking_time,status)
VALUES
(1,1,'2026-11-19 10:00:00','Booked'),
(1,2,'2026-11-19 10:30:00','Attended'),
(2,3,'2026-11-19 11:00:00','Booked'),
(3,4,'2026-11-19 11:30:00','Cancelled'),
(4,5,'2026-11-19 12:00:00','Booked');

SELECT * FROM class_bookings;


-- =====================================================
-- 8. CHECK_INS TABLE
-- =====================================================

CREATE TABLE check_ins
(
    check_in_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    check_in_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    check_out_time DATETIME,

    FOREIGN KEY(member_id) REFERENCES members(member_id)
);

INSERT INTO check_ins
(member_id,check_in_time,check_out_time)
VALUES
(1,'2026-11-16 07:00:00','2026-11-16 08:00:00'),
(2,'2026-11-16 08:00:00','2026-11-16 09:00:00'),
(3,'2026-11-17 09:00:00','2026-11-17 10:00:00'),
(4,'2026-11-18 17:00:00','2026-11-18 18:00:00'),
(5,'2026-11-19 18:00:00','2026-11-19 19:00:00');

SELECT * FROM check_ins;


-- =====================================================
-- 9. PAYMENTS TABLE
-- =====================================================

CREATE TABLE payments
(
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    subscription_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    payment_method VARCHAR(30),
    payment_status ENUM('Success','Failed','Pending') DEFAULT 'Success',

    FOREIGN KEY(member_id) REFERENCES members(member_id),
    FOREIGN KEY(subscription_id) REFERENCES subscriptions(subscription_id)
);

INSERT INTO payments
(member_id,subscription_id,amount,payment_date,payment_method,payment_status)
VALUES
(1,1,4000,'2026-09-01','UPI','Success'),
(2,2,1500,'2026-11-01','Cash','Success'),
(3,3,7000,'2026-06-01','Card','Success'),
(4,4,4000,'2026-08-01','UPI','Success'),
(5,5,12000,'2026-03-01','Card','Success');

SELECT * FROM payments;


-- =====================================================
-- 10. FREEZES TABLE
-- =====================================================

CREATE TABLE freezes
(
    freeze_id INT PRIMARY KEY AUTO_INCREMENT,
    subscription_id INT NOT NULL,
    freeze_start DATE NOT NULL,
    freeze_days INT NOT NULL,
    freeze_end DATE NOT NULL,

    FOREIGN KEY(subscription_id) REFERENCES subscriptions(subscription_id)
);

INSERT INTO freezes
(subscription_id,freeze_start,freeze_days,freeze_end)
VALUES
(1,'2026-10-01',10,'2026-10-10'),
(2,'2026-11-05',5,'2026-11-09'),
(3,'2026-09-01',15,'2026-09-15'),
(4,'2026-09-10',7,'2026-09-16'),
(5,'2026-08-01',20,'2026-08-20');

SELECT * FROM freezes;


-- =====================================================
-- 11. LOCKERS TABLE
-- =====================================================

CREATE TABLE lockers
(
    locker_id INT PRIMARY KEY,
    locker_location VARCHAR(50),
    status ENUM('Available','Occupied') DEFAULT 'Available'
);

INSERT INTO lockers
(locker_id,locker_location,status)
VALUES
(1,'Ground Floor','Occupied'),
(2,'Ground Floor','Occupied'),
(3,'First Floor','Available'),
(4,'First Floor','Available'),
(5,'Second Floor','Occupied');

SELECT * FROM lockers;


-- =====================================================
-- 12. LOCKER_ALLOCATIONS TABLE
-- =====================================================

CREATE TABLE locker_allocations
(
    allocation_id INT PRIMARY KEY AUTO_INCREMENT,
    locker_id INT NOT NULL,
    member_id INT NOT NULL,
    assigned_on DATE NOT NULL,
    released_on DATE,

    FOREIGN KEY(locker_id) REFERENCES lockers(locker_id),
    FOREIGN KEY(member_id) REFERENCES members(member_id)
);

INSERT INTO locker_allocations
(locker_id,member_id,assigned_on,released_on)
VALUES
(1,1,'2026-09-01',NULL),
(2,2,'2026-09-05',NULL),
(3,3,'2026-09-10','2026-10-10'),
(4,4,'2026-09-15','2026-10-15'),
(5,5,'2026-09-20',NULL);

SELECT * FROM locker_allocations;


-- =====================================================
-- 13. MEASUREMENTS TABLE
-- =====================================================

CREATE TABLE measurements
(
    measurement_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    measured_on DATE NOT NULL,
    weight DECIMAL(5,2),
    height DECIMAL(5,2),
    bmi DECIMAL(5,2),

    FOREIGN KEY(member_id) REFERENCES members(member_id)
);

INSERT INTO measurements
(member_id,measured_on,weight,height,bmi)
VALUES
(1,'2026-09-01',70,1.70,24.22),
(2,'2026-09-05',65,1.65,23.88),
(3,'2026-09-10',85,1.80,26.23),
(4,'2026-09-15',60,1.60,23.44),
(5,'2026-09-20',90,1.75,29.39);

SELECT * FROM measurements;


-- =====================================================
-- 14. PERSONAL_TRAINING_PACKAGES TABLE
-- =====================================================

CREATE TABLE personal_training_packages
(
    package_id INT PRIMARY KEY AUTO_INCREMENT,
    package_name VARCHAR(100),
    session_count INT,
    price DECIMAL(10,2),
    validity_days INT
);

INSERT INTO personal_training_packages
(package_name,session_count,price,validity_days)
VALUES
('Basic PT',10,3000,30),
('Standard PT',20,5500,60),
('Premium PT',30,8000,90),
('Weight Loss PT',15,4500,45),
('Strength Training PT',25,7000,90);

SELECT * FROM personal_training_packages;


-- =====================================================
-- 15. MEMBERSHIP_TRANSFERS TABLE
-- =====================================================

CREATE TABLE membership_transfers
(
    transfer_id INT PRIMARY KEY AUTO_INCREMENT,
    subscription_id INT NOT NULL,
    old_member_id INT NOT NULL,
    new_member_id INT NOT NULL,
    transfer_date DATE NOT NULL,
    status ENUM('Pending','Approved','Rejected') DEFAULT 'Pending',

    FOREIGN KEY(subscription_id) REFERENCES subscriptions(subscription_id),
    FOREIGN KEY(old_member_id) REFERENCES members(member_id),
    FOREIGN KEY(new_member_id) REFERENCES members(member_id)
);

INSERT INTO membership_transfers
(subscription_id,old_member_id,new_member_id,transfer_date,status)
VALUES
(1,1,2,'2026-11-01','Pending'),
(2,2,3,'2026-11-02','Approved'),
(3,3,4,'2026-11-03','Rejected'),
(4,4,5,'2026-11-04','Pending'),
(5,5,1,'2026-11-05','Approved');

SELECT * FROM membership_transfers;

SHOW TABLES;

TRIGGERS :

DELIMITER //

-- Check class capacity before inserting a booking
CREATE TRIGGER trg_check_class_capacity
BEFORE INSERT ON class_bookings
FOR EACH ROW
BEGIN
    DECLARE booked_count INT;
    DECLARE class_capacity INT;

    -- Get the capacity of the selected class
    SELECT capacity
    INTO class_capacity
    FROM classes
    WHERE class_id = NEW.class_id;

    -- Count existing bookings for that class
    SELECT COUNT(*)
    INTO booked_count
    FROM class_bookings
    WHERE class_id = NEW.class_id
      AND status = 'Booked';

    -- Reject booking if the class is full
    IF booked_count >= class_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Class is full. Booking rejected.';
    END IF;

END //

DELIMITER ;
-- Check class capacity and existing bookings
SELECT * FROM classes;

SELECT * FROM class_bookings;


DELIMITER //

-- Create a trigger that runs after inserting a payment
CREATE TRIGGER trg_extend_subscription_after_payment
AFTER INSERT ON payments
FOR EACH ROW
BEGIN
    DECLARE v_duration INT;

    -- Get the membership plan duration
    SELECT p.duration_days
    INTO v_duration
    FROM subscriptions s
    JOIN plans p ON s.plan_id = p.plan_id
    WHERE s.subscription_id = NEW.subscription_id;

    -- Extend the subscription end date
    UPDATE subscriptions
    SET end_date = DATE_ADD(end_date, INTERVAL v_duration DAY),
        status = 'Active'
    WHERE subscription_id = NEW.subscription_id;

END //

DELIMITER ;
SHOW TRIGGERS;


DELIMITER //

-- Check trainer capacity before assigning a client
CREATE TRIGGER trg_check_trainer_capacity
BEFORE INSERT ON trainer_clients
FOR EACH ROW
BEGIN
    DECLARE active_client_count INT;

    -- Count the trainer's existing active clients
    SELECT COUNT(*)
    INTO active_client_count
    FROM trainer_clients
    WHERE trainer_id = NEW.trainer_id
      AND status = 'Active';

    -- Reject assignment if the trainer already has 20 active clients
    IF active_client_count >= 20 AND NEW.status = 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trainer already has 20 active clients. Assignment rejected.';
    END IF;

END //

DELIMITER ;
SELECT
    trainer_id,
    COUNT(*) AS active_clients
FROM trainer_clients
WHERE status = 'Active'
GROUP BY trainer_id;
-- Check whether the freeze trigger exists
SHOW TRIGGERS
WHERE `Trigger` = 'trg_extend_freeze_period';


DELIMITER //

-- Check locker availability before assigning it
CREATE TRIGGER trg_check_locker_availability
BEFORE INSERT ON locker_allocations
FOR EACH ROW
BEGIN
    -- Reject allocation if the locker is already occupied
    IF EXISTS (
        SELECT 1
        FROM locker_allocations
        WHERE locker_id = NEW.locker_id
          AND released_on IS NULL
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Locker is already occupied. Choose another locker.';

    END IF;

END //

DELIMITER ;


DELIMITER //

-- Check weight change after inserting a measurement
CREATE TRIGGER trg_track_member_progress
AFTER INSERT ON measurements
FOR EACH ROW
BEGIN
    DECLARE previous_weight DECIMAL(5,2);

    -- Get the previous recorded weight of the member
    SELECT weight
    INTO previous_weight
    FROM measurements
    WHERE member_id = NEW.member_id
      AND measurement_id <> NEW.measurement_id
    ORDER BY measured_on DESC
    LIMIT 1;

    -- Display progress information through the trigger's logic
    IF previous_weight IS NOT NULL
       AND previous_weight <> NEW.weight THEN

        -- Record the weight change in a session variable
        SET @weight_progress = CONCAT(
            'Weight changed from ',
            previous_weight,
            ' kg to ',
            NEW.weight,
            ' kg'
        );

    END IF;

END //

DELIMITER ;

DELIMITER //

-- Check cancellation time before updating a booking
CREATE TRIGGER trg_check_cancellation_time
BEFORE UPDATE ON class_bookings
FOR EACH ROW
BEGIN
    DECLARE v_class_datetime DATETIME;

    -- Apply the rule only when a booking is changed to Cancelled
    IF NEW.status = 'Cancelled' AND OLD.status <> 'Cancelled' THEN

        -- Get the class date and starting time
        SELECT TIMESTAMP(class_date, start_time)
        INTO v_class_datetime
        FROM classes
        WHERE class_id = OLD.class_id;

        -- Reject cancellation within 2 hours of class start
        IF NOW() > DATE_SUB(v_class_datetime, INTERVAL 2 HOUR) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Free cancellation is allowed only 2 hours before class start.';
        END IF;

    END IF;
END //

DELIMITER ;
SHOW TRIGGERS;

-- STORED PROCEDURES

DELIMITER //

-- Create a procedure to renew membership
CREATE PROCEDURE sp_renew_membership(
    IN p_subscription_id INT
)
BEGIN
    DECLARE v_duration INT;
    DECLARE v_start_date DATE;

    -- Get the membership plan duration
    SELECT p.duration_days
    INTO v_duration
    FROM subscriptions s
    JOIN plans p ON s.plan_id = p.plan_id
    WHERE s.subscription_id = p_subscription_id;

    -- Check whether the subscription exists
    IF v_duration IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Subscription not found';

    ELSE

        -- Use today if the subscription has expired;
        -- otherwise, continue from its existing end date
        SELECT
            CASE
                WHEN end_date < CURDATE() THEN CURDATE()
                ELSE DATE_ADD(end_date, INTERVAL 1 DAY)
            END
        INTO v_start_date
        FROM subscriptions
        WHERE subscription_id = p_subscription_id;

        -- Update the subscription dates and status
        UPDATE subscriptions
        SET start_date = v_start_date,
            end_date = DATE_ADD(v_start_date, INTERVAL v_duration - 1 DAY),
            status = 'Active'
        WHERE subscription_id = p_subscription_id;

    END IF;

END //

DELIMITER ;
-- =====================================================
-- PROCEDURE 2: BOOK A CLASS
-- Purpose: Book a member into a class if seats are available
-- =====================================================

DROP PROCEDURE IF EXISTS sp_book_class;

DELIMITER //

CREATE PROCEDURE sp_book_class(
    IN p_member_id INT,
    IN p_class_id INT
)
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_booked INT;

    -- Get the class capacity
    SELECT capacity INTO v_capacity
    FROM classes
    WHERE class_id = p_class_id;

    -- Check whether the class exists
    IF v_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Class not found';
    END IF;

    -- Count existing bookings
    SELECT COUNT(*) INTO v_booked
    FROM class_bookings
    WHERE class_id = p_class_id
      AND status = 'Booked';

    -- Reject booking if the class is full
    IF v_booked >= v_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Class is full';
    ELSE
        -- Insert a new booking
        INSERT INTO class_bookings
        (class_id, member_id, booking_time, status)
        VALUES
        (p_class_id, p_member_id, NOW(), 'Booked');
    END IF;

END //

DELIMITER ;


-- =====================================================
-- PROCEDURE 3: EXPIRE MEMBERSHIPS
-- Purpose: Change expired subscriptions to Expired status
-- =====================================================

DROP PROCEDURE IF EXISTS sp_expire_memberships;

DELIMITER //

CREATE PROCEDURE sp_expire_memberships()
BEGIN

    -- Update subscriptions whose end date has passed
    UPDATE subscriptions
    SET status = 'Expired'
    WHERE end_date < CURDATE()
      AND status = 'Active';

    -- Display the number of expired subscriptions
    SELECT ROW_COUNT() AS expired_memberships;

END //

DELIMITER ;


-- =====================================================
-- PROCEDURE 4: MONTHLY REVENUE
-- Purpose: Calculate total successful payment revenue
-- for a selected month and year
-- =====================================================

DROP PROCEDURE IF EXISTS sp_monthly_revenue;

DELIMITER //

CREATE PROCEDURE sp_monthly_revenue(
    IN p_year INT,
    IN p_month INT
)
BEGIN

    -- Calculate monthly revenue
    SELECT
        p_year AS revenue_year,
        p_month AS revenue_month,
        COALESCE(SUM(amount), 0) AS total_revenue
    FROM payments
    WHERE YEAR(payment_date) = p_year
      AND MONTH(payment_date) = p_month
      AND payment_status = 'Completed';

END //

DELIMITER ;


-- =====================================================
-- PROCEDURE 5: FREEZE MEMBERSHIP
-- Purpose: Freeze a membership once for a maximum
-- of 30 days
-- =====================================================

DROP PROCEDURE IF EXISTS sp_freeze_membership;

DELIMITER //

CREATE PROCEDURE sp_freeze_membership(
    IN p_subscription_id INT,
    IN p_days INT
)
BEGIN

    -- Validate freeze duration
    IF p_days < 1 OR p_days > 30 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Freeze duration must be between 1 and 30 days';
    END IF;

    -- Check whether the subscription is active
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

    -- Check whether the membership was already frozen
    IF EXISTS (
        SELECT 1
        FROM freezes
        WHERE subscription_id = p_subscription_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Membership can only be frozen once';
    END IF;

    -- Insert freeze record
    -- The existing freeze trigger extends the end date
    INSERT INTO freezes
    (subscription_id, freeze_start, freeze_days)
    VALUES
    (p_subscription_id, CURDATE(), p_days);

    SELECT 'Membership frozen successfully' AS message;

END //

DELIMITER ;


-- =====================================================
-- PROCEDURE 6: ASSIGN TRAINER
-- Purpose: Assign a trainer to a member
-- =====================================================

DROP PROCEDURE IF EXISTS sp_assign_trainer;

DELIMITER //

CREATE PROCEDURE sp_assign_trainer(
    IN p_member_id INT,
    IN p_trainer_id INT
)
BEGIN

    -- Check whether the member exists
    IF NOT EXISTS (
        SELECT 1 FROM members
        WHERE member_id = p_member_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member not found';
    END IF;

    -- Check whether the trainer exists
    IF NOT EXISTS (
        SELECT 1 FROM trainers
        WHERE trainer_id = p_trainer_id
          AND status = 'Active'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Active trainer not found';
    END IF;

    -- Insert trainer assignment
    -- The trainer capacity trigger checks the 20-client limit
    INSERT INTO trainer_clients
    (trainer_id, member_id, assigned_date, status)
    VALUES
    (p_trainer_id, p_member_id, CURDATE(), 'Active');

    SELECT 'Trainer assigned successfully' AS message;

END //

DELIMITER ;


-- =====================================================
-- PROCEDURE 7: ALLOCATE LOCKER
-- Purpose: Automatically assign an available locker
-- =====================================================

DROP PROCEDURE IF EXISTS sp_allocate_locker;

DELIMITER //

CREATE PROCEDURE sp_allocate_locker(
    IN p_member_id INT
)
BEGIN
    DECLARE v_locker_id INT DEFAULT NULL;

    -- Find the first locker without an active allocation
    SELECT l.locker_id
    INTO v_locker_id
    FROM lockers l
    WHERE NOT EXISTS (
        SELECT 1
        FROM locker_allocations la
        WHERE la.locker_id = l.locker_id
          AND la.released_on IS NULL
    )
    ORDER BY l.locker_id
    LIMIT 1;

    -- Check locker availability
    IF v_locker_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No lockers are currently available';
    ELSE

        -- Allocate the locker to the member
        INSERT INTO locker_allocations
        (locker_id, member_id, allocated_on, released_on)
        VALUES
        (v_locker_id, p_member_id, CURDATE(), NULL);

        SELECT v_locker_id AS allocated_locker_id,
               'Locker allocated successfully' AS message;

    END IF;

END //

DELIMITER ;


-- =====================================================
-- PROCEDURE 8: RECORD MEASUREMENT
-- Purpose: Record a member's weight and BMI
-- =====================================================

DROP PROCEDURE IF EXISTS sp_record_measurement;

DELIMITER //

CREATE PROCEDURE sp_record_measurement(
    IN p_member_id INT,
    IN p_weight DECIMAL(5,2),
    IN p_bmi DECIMAL(5,2)
)
BEGIN

    -- Validate weight and BMI
    IF p_weight <= 0 OR p_bmi <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Weight and BMI must be greater than zero';
    END IF;

    -- Check whether the member exists
    IF NOT EXISTS (
        SELECT 1 FROM members
        WHERE member_id = p_member_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member not found';
    END IF;

    -- Insert the measurement record
    INSERT INTO measurements
    (member_id, measured_on, weight, bmi)
    VALUES
    (p_member_id, CURDATE(), p_weight, p_bmi);

    SELECT 'Measurement recorded successfully' AS message;

END //

DELIMITER ;

SHOW PROCEDURE STATUS
WHERE Db = 'GYM_FITNESS_DB';

-- FUNCTIONS

DELIMITER //

CREATE FUNCTION fn_membership_days_left(p_member_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_days INT DEFAULT NULL;

    -- Find the remaining membership days
    SELECT DATEDIFF(end_date, CURDATE())
    INTO v_days
    FROM subscriptions
    WHERE member_id = p_member_id
      AND status = 'Active'
    ORDER BY end_date DESC
    LIMIT 1;

    -- Return zero if no active subscription exists
    RETURN COALESCE(GREATEST(v_days, 0), 0);

END //

DELIMITER ;
-- Test Function 1
SELECT
    member_id,
    fn_membership_days_left(member_id) AS days_remaining
FROM members;

-- Remove the function if it already exists
DROP FUNCTION IF EXISTS fn_attendance_percent;

DELIMITER //

CREATE FUNCTION fn_attendance_percent(
    p_member_id INT,
    p_month INT
)
RETURNS DECIMAL(5,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_bookings INT DEFAULT 0;
    DECLARE v_attended INT DEFAULT 0;

    -- Count all bookings for the selected month
    SELECT COUNT(*)
    INTO v_total_bookings
    FROM class_bookings cb
    JOIN classes c ON cb.class_id = c.class_id
    WHERE cb.member_id = p_member_id
      AND MONTH(c.class_date) = p_month
      AND YEAR(c.class_date) = YEAR(CURDATE());

    -- Count attended classes
    SELECT COUNT(*)
    INTO v_attended
    FROM class_bookings cb
    JOIN classes c ON cb.class_id = c.class_id
    WHERE cb.member_id = p_member_id
      AND cb.status = 'Attended'
      AND MONTH(c.class_date) = p_month
      AND YEAR(c.class_date) = YEAR(CURDATE());

    -- Calculate attendance percentage
    IF v_total_bookings = 0 THEN
        RETURN 0;
    ELSE
        RETURN ROUND((v_attended / v_total_bookings) * 100, 2);
    END IF;

END //

DELIMITER ;

-- Test Function 2
SELECT
    member_id,
    fn_attendance_percent(member_id, MONTH(CURDATE()))
    AS attendance_percentage
FROM members;

CREATE OR REPLACE VIEW v_active_members AS
SELECT
    m.member_id,
    m.first_name,
    m.last_name,
    m.phone,
    s.subscription_id,
    s.end_date
FROM members m
JOIN subscriptions s
    ON m.member_id = s.member_id
WHERE s.status = 'Active';
CREATE OR REPLACE VIEW v_expiring_subscriptions AS
SELECT
    s.subscription_id,
    m.member_id,
    m.first_name,
    m.last_name,
    s.end_date,
    DATEDIFF(s.end_date, CURDATE()) AS days_remaining
FROM subscriptions s
JOIN members m
    ON s.member_id = m.member_id
WHERE s.status = 'Active'
  AND s.end_date BETWEEN CURDATE()
  AND DATE_ADD(CURDATE(), INTERVAL 7 DAY);
  CREATE OR REPLACE VIEW v_class_occupancy AS
SELECT
    c.class_id,
    c.class_name,
    c.capacity,
    COUNT(cb.booking_id) AS total_bookings,
    ROUND(
        COUNT(cb.booking_id) * 100.0 / NULLIF(c.capacity, 0),
        2
    ) AS occupancy_percentage
FROM classes c
LEFT JOIN class_bookings cb
    ON c.class_id = cb.class_id
    AND cb.status = 'Booked'
GROUP BY c.class_id, c.class_name, c.capacity;
CREATE OR REPLACE VIEW v_trainer_workload AS
SELECT
    t.trainer_id,
    t.trainer_name,
    COUNT(tc.member_id) AS active_clients
FROM trainers t
LEFT JOIN trainer_clients tc
    ON t.trainer_id = tc.trainer_id
    AND tc.status = 'Active'
GROUP BY t.trainer_id, t.trainer_name;
CREATE OR REPLACE VIEW v_member_progress AS
SELECT
    m.member_id,
    m.first_name,
    m.last_name,
    ms.measured_on,
    ms.weight,
    ms.bmi
FROM members m
JOIN measurements ms
    ON m.member_id = ms.member_id;
    CREATE OR REPLACE VIEW v_trainer_clients AS
SELECT
    t.trainer_id,
    t.trainer_name,
    m.member_id,
    m.first_name,
    m.last_name,
    tc.assigned_date,
    tc.status
FROM trainer_clients tc
JOIN trainers t
    ON tc.trainer_id = t.trainer_id
JOIN members m
    ON tc.member_id = m.member_id;
    CREATE OR REPLACE VIEW v_frozen_memberships AS
SELECT
    f.freeze_id,
    f.subscription_id,
    s.member_id,
    f.freeze_start,
    f.freeze_days,
    s.end_date
FROM freezes f
JOIN subscriptions s
    ON f.subscription_id = s.subscription_id;
   USE GYM_FITNESS_DB;

CREATE OR REPLACE VIEW v_locker_status AS
SELECT
    l.locker_id,

    CASE
        WHEN la.allocation_id IS NOT NULL
        THEN 'Occupied'
        ELSE 'Available'
    END AS locker_status,

    la.member_id,
    la.assigned_on,
    la.released_on

FROM lockers l

LEFT JOIN locker_allocations la
    ON l.locker_id = la.locker_id
    AND la.released_on IS NULL;
    SELECT * FROM v_locker_status;
    
    -- Verify the two functions
SHOW FUNCTION STATUS
WHERE Db = 'GYM_FITNESS_DB';

-- Verify all eight views
SHOW FULL TABLES
WHERE Table_type = 'VIEW';
SELECT * FROM v_active_members;
SELECT * FROM v_expiring_subscriptions;
SELECT * FROM v_class_occupancy;
SELECT * FROM v_trainer_workload;
SELECT * FROM v_member_progress;
SELECT * FROM v_trainer_clients;
SELECT * FROM v_frozen_memberships;
SELECT * FROM v_locker_status;
USE GYM_FITNESS_DB;

-- ==========================================
-- INDEX 1: SUBSCRIPTIONS
-- Search subscriptions by member and end date
-- ==========================================

CREATE INDEX idx_subscription_member_enddate
ON subscriptions(member_id, end_date);


-- ==========================================
-- INDEX 2: CLASS BOOKINGS
-- Search bookings by class and member
-- ==========================================

CREATE INDEX idx_class_member
ON class_bookings(class_id, member_id);


-- ==========================================
-- INDEX 3: CHECK-INS
-- Search attendance history by member and time
-- ==========================================

CREATE INDEX idx_checkin_member_time
ON check_ins(member_id, check_in_time);


-- ==========================================
-- INDEX 4: MEASUREMENTS
-- Search fitness progress by member and date
-- ==========================================

CREATE INDEX idx_measurement_member_date
ON measurements(member_id, measured_on);


-- ==========================================
-- INDEX 5: TRAINER CLIENTS
-- Search trainer assignments by trainer and status
-- ==========================================

CREATE INDEX idx_trainer_status
ON trainer_clients(trainer_id, status);


-- ==========================================
-- INDEX 6: LOCKER ALLOCATIONS
-- Search locker availability and release records
-- ==========================================

CREATE INDEX idx_locker_release
ON locker_allocations(locker_id, released_on);


-- ==========================================
-- INDEX 7: SUBSCRIPTION STATUS
-- Search subscriptions by status and end date
-- ==========================================

CREATE INDEX idx_subscription_status_enddate
ON subscriptions(status, end_date);


-- ==========================================
-- VERIFY ALL INDEXES
-- ==========================================

SHOW INDEX FROM subscriptions;
SHOW INDEX FROM class_bookings;
SHOW INDEX FROM check_ins;
SHOW INDEX FROM measurements;
SHOW INDEX FROM trainer_clients;
SHOW INDEX FROM locker_allocations;

