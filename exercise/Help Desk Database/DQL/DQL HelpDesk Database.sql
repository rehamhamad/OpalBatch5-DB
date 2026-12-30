--Db
USE HelpDeskDB;

-- 1. Display all tickets
SELECT *
FROM ticket;

-- 2. Display ticket numbers
SELECT ticket_number AS ticket_no
FROM ticket
ORDER BY ticket_number ASC;

-- 3. Display open tickets
SELECT *
FROM ticket
WHERE status = 'Open';

-- 4. Display open tickets with High or Critical priority
SELECT *
FROM ticket
WHERE status = 'Open'
AND (priority = 'High' OR priority = 'Critical');

-- 5. Display tickets without an asset
SELECT *
FROM ticket
WHERE asset_id IS NULL;

-- 6. Display tickets starting with INC
SELECT *
FROM ticket
WHERE ticket_number LIKE 'INC%';

-- 7. Display assets ending with 02
SELECT *
FROM asset
WHERE asset_tag LIKE '%02';

-- 8. Display users whose first name contains a
SELECT *
FROM [user]
WHERE first_name LIKE '%a%';

-- 9. Display available assets that are not assigned
SELECT *
FROM asset
WHERE status = 'Available'
AND assigned_to IS NULL;

-- 10. Display breached SLA records
SELECT ticket_id, target_response_min, target_resolution_min
FROM ticket_sla
WHERE breached = 1;

-- 11. Display the 2 newest tickets
SELECT TOP 2 *
FROM ticket
ORDER BY ticket_id DESC;

-- 12. Display the SLA with the lowest response target
SELECT TOP 1 *
FROM ticket_sla
WHERE target_response_min IS NOT NULL
ORDER BY target_response_min ASC;