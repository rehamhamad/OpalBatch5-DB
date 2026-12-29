USE HelpDeskDB;
SELECT DB_NAME() AS current_database;
SELECT *
FROM department;
-- Select the Help Desk database
USE HelpDeskDB;
GO
/* delete test values */
-- 1. Delete ticket comments
DELETE FROM ticket_comment;

-- 2. Delete ticket assignments
DELETE FROM ticket_assignment;

-- 3. Delete ticket SLA records
DELETE FROM ticket_sla;

-- 4. Delete tickets
DELETE FROM ticket;

-- 5. Delete team memberships
DELETE FROM team_member;

-- 6. Delete assets
DELETE FROM asset;

-- 7. Delete teams
DELETE FROM team;

-- 8. Delete users
DELETE FROM [user];

-- 9. Delete departments
DELETE FROM department;

-- 10. Delete roles
DELETE FROM role;

-- Check the number of remaining records
SELECT 'role' AS table_name, COUNT(*) AS total FROM role
UNION ALL
SELECT 'department', COUNT(*) FROM department
UNION ALL
SELECT 'user', COUNT(*) FROM [user]
UNION ALL
SELECT 'team', COUNT(*) FROM team
UNION ALL
SELECT 'team_member', COUNT(*) FROM team_member
UNION ALL
SELECT 'asset', COUNT(*) FROM asset
UNION ALL
SELECT 'ticket', COUNT(*) FROM ticket
UNION ALL
SELECT 'ticket_sla', COUNT(*) FROM ticket_sla
UNION ALL
SELECT 'ticket_assignment', COUNT(*) FROM ticket_assignment
UNION ALL
SELECT 'ticket_comment', COUNT(*) FROM ticket_comment;

-- Insert the four roles required by the Help Desk system
INSERT INTO role (role_name)
VALUES
('Admin'),
('Manager'),
('Technician'),
('Requester');

-- Display all inserted roles
SELECT *
FROM role;

-- Insert the three departments
INSERT INTO department (department_name, location)
VALUES
('IT', 'Muscat'),
('Finance', 'Muscat'),
('HR', 'Sohar');

-- Display all departments
SELECT *
FROM department;
-- Insert three users with their roles and departments
INSERT INTO [user]
(role_id, department_id, first_name, last_name, email, password_hash, phone)
VALUES
(2, 2, 'mohd', 'yehya', '77mohd@test.com', 'hash123', '99112233'),
(3, 3, 'Ben', 'Khalid', 'ben@test.com', 'hash456', '99223344'),
(4, 4, 'Cara', 'Salim', 'cara@test.com', 'hash789', '99334455');

-- Display all users
SELECT *
FROM [user];

-- Insert two teams under the IT department
INSERT INTO team (team_name, department_id)
VALUES
('Network', 2),
('Applications', 2);

-- Display all teams
SELECT *
FROM team;

-- Display team IDs
SELECT team_id, team_name
FROM team;

-- Display user IDs
SELECT user_id, first_name, last_name
FROM [user];

-- Insert Ben as Lead in the Network team
-- Insert Mohd as Member in the Applications team

INSERT INTO team_member
(team_id, user_id, team_role, joined_at, is_active)
VALUES
(3, 6, 'Lead', GETDATE(), 1),
(4, 5, 'Member', GETDATE(), 1);

-- Display all team members
SELECT *
FROM team_member;

-- Check the asset table columns
SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'asset';

-- Insert two assets
INSERT INTO asset
(asset_tag, asset_type, serial_number, model, status, assigned_to, purchased_at)
VALUES
('LAP-01', 'Laptop', 'SN-LAP-001', 'Dell Latitude', 'Assigned', 7, GETDATE()),
('MON-02', 'Monitor', 'SN-MON-002', 'HP Monitor', 'Available', NULL, GETDATE());

-- Display all assets
SELECT *
FROM asset;

-- Check ticket table columns
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ticket';

-- Insert the first ticket
INSERT INTO ticket
(ticket_number, requester_id, team_id, asset_id,
 title, description, category, priority, status,
 created_at, updated_at)
VALUES
('INC-100', 7, 3, 4,
 'Laptop issue', 'Laptop is not working properly',
 'Hardware', 'High', 'Open',
 GETDATE(), GETDATE());

-- Display the inserted ticket
SELECT * FROM ticket;

-- Insert a ticket without an asset
INSERT INTO ticket
(ticket_number, requester_id, team_id, asset_id,
 title, description, category, priority, status,
 created_at, updated_at)
VALUES
('REQ-101', 5, 4, NULL,
 'Software access', 'Request access to software',
 'Software', 'Low', 'Open',
 GETDATE(), GETDATE());

-- Display the tickets
SELECT * FROM ticket;
-- Insert SLA for both tickets
INSERT INTO ticket_sla
(ticket_id, target_response_min, target_resolution_min, breached)
VALUES
((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-100'), 60, 480, 0),
((SELECT ticket_id FROM ticket WHERE ticket_number = 'REQ-101'), 60, 480, 0);

-- Display SLA records
SELECT * FROM ticket_sla;

-- Insert two ticket assignments
INSERT INTO ticket_assignment
(ticket_id, technician_id, assigned_by, responsibility, status)
VALUES
(3, 6, 5, 'Owner', 'Assigned'),
(4, 6, 5, 'Helper', 'Assigned');

-- Display assignments
SELECT * FROM ticket_assignment;

-- Insert internal and public comments
INSERT INTO ticket_comment
(ticket_id, user_id, content, is_internal)
VALUES
(3, 6, 'Checking the laptop issue.', 1),
(3, 7, 'Please resolve this issue soon.', 0);

-- Display comments
SELECT * FROM ticket_comment;

-- Show open high-priority tickets
SELECT
    t.ticket_id,
    t.ticket_number,
    t.title,
    t.priority,
    u.first_name + ' ' + u.last_name AS requester_name,
    tm.team_name
FROM ticket t
JOIN [user] u ON t.requester_id = u.user_id
JOIN team tm ON t.team_id = tm.team_id
WHERE t.status = 'Open'
AND t.priority = 'High';

-- Count comments per ticket
SELECT
    ticket_id,
    COUNT(*) AS comment_count
FROM ticket_comment
GROUP BY ticket_id;

-- Find assets not linked to any ticket
SELECT
    a.asset_id,
    a.asset_tag,
    a.asset_type
FROM asset a
LEFT JOIN ticket t ON a.asset_id = t.asset_id
WHERE t.ticket_id IS NULL;

-- Count tickets assigned to each technician
SELECT
    u.user_id,
    u.first_name + ' ' + u.last_name AS technician_name,
    COUNT(ta.ticket_id) AS assigned_ticket_count
FROM [user] u
LEFT JOIN ticket_assignment ta ON u.user_id = ta.technician_id
WHERE u.role_id = 3
GROUP BY u.user_id, u.first_name, u.last_name;

-- Update ticket status and first response time
UPDATE ticket_sla
SET first_response_at = GETDATE()
WHERE ticket_id = 3;

UPDATE ticket
SET status = 'In Progress',
    updated_at = GETDATE()
WHERE ticket_id = 3;

-- Verify the update
SELECT * FROM ticket WHERE ticket_id = 3;
SELECT * FROM ticket_sla WHERE ticket_id = 3;

-- Delete ticket 4's comments
DELETE FROM ticket_comment WHERE ticket_id = 4;

-- Delete ticket 4's assignments
DELETE FROM ticket_assignment WHERE ticket_id = 4;

-- Delete ticket 4's SLA
DELETE FROM ticket_sla WHERE ticket_id = 4;

-- Delete ticket 4
DELETE FROM ticket WHERE ticket_id = 4;

-- Verify deletion
SELECT * FROM ticket WHERE ticket_id = 4;

BEGIN TRANSACTION;

-- Insert a new ticket
INSERT INTO ticket
(ticket_number, requester_id, team_id, asset_id,
 title, description, category, priority, status,
 created_at, updated_at)
VALUES
('TRX-001', 7, 3, NULL,
 'Transaction test', 'Testing rollback',
 'Software', 'Low', 'Open', GETDATE(), GETDATE());

-- Check the inserted ticket
SELECT * FROM ticket WHERE ticket_number = 'TRX-001';

-- Undo the insertion
ROLLBACK TRANSACTION;

-- Verify it was removed
SELECT * FROM ticket WHERE ticket_number = 'TRX-001';

