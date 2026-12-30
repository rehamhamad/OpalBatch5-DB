USE SupportTicketDB;

-- check database
SELECT DB_NAME() AS current_database;

-- 1. display all tickets
SELECT *
FROM ticket;

-- 2. display company names A to Z
SELECT company_name AS company_name
FROM customer_profile
ORDER BY company_name ASC;

-- 3. display open tickets
SELECT *
FROM ticket
WHERE status = 'Open';

-- 4. display Email or Chat tickets
SELECT *
FROM ticket
WHERE channel = 'Email'
   OR channel = 'Chat';

-- 5. display top-level categories
SELECT *
FROM ticket_category
WHERE parent_category_id IS NULL;

-- 6. display messages of ticket TKT-001
SELECT *
FROM ticket_message
WHERE ticket_id = 7
ORDER BY created_at ASC;

-- 7. display internal messages
SELECT *
FROM ticket_message
WHERE is_internal = 1;


-- 8. display categories starting with L
SELECT *
FROM ticket_category
WHERE category_name LIKE 'L%';

-- 9. display companies containing e
SELECT *
FROM customer_profile
WHERE company_name LIKE '%e%';



-- 10. display PNG attachments
SELECT *
FROM ticket_attachment
WHERE file_name LIKE '%.png';

-- 11. display top 2 tickets
SELECT TOP 2 *
FROM ticket
ORDER BY ticket_number DESC;


-- 12. display top 3 users A to Z
SELECT TOP 3 first_name, last_name
FROM [user]
ORDER BY first_name ASC;