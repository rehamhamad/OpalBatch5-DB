USE SupportTicketDB;
-- check roles
SELECT * FROM role;

-- check users
SELECT * FROM [user];

-- check customer profiles
SELECT * FROM customer_profile;

-- delete child records first
DELETE FROM ticket_attachment;
DELETE FROM ticket_message;
DELETE FROM ticket_tag;
DELETE FROM ticket_assignment;

-- delete parent records
DELETE FROM ticket;
DELETE FROM customer_profile;
DELETE FROM ticket_category;
DELETE FROM tag;
DELETE FROM [user];
DELETE FROM role;

-- role
INSERT INTO role (role_name, description)
VALUES
('Customer', 'Customer account'),
('Agent', 'Support agent account'),
('Administrator', 'System administrator account');

SELECT * FROM role;

-- customer user
INSERT INTO [user]
(role_id, first_name, last_name, email, password_hash, phone, is_active)
VALUES
(13, 'Laila', 'Hassan', 'laila@test.com', 'hash999', '99112299', 1);

-- get new user ID
DECLARE @new_user_id INT = SCOPE_IDENTITY();

-- customer profile
INSERT INTO customer_profile
(user_id, company_name, country, preferred_language)
VALUES
(@new_user_id, 'ABC Company', 'Oman', 'English');

-- check result
SELECT * FROM customer_profile
WHERE user_id = @new_user_id;

-- parent category
INSERT INTO ticket_category
(category_name, parent_category_id)
VALUES
('Technical Support', NULL);

-- check parent ID
SELECT * FROM ticket_category;

-- child category
INSERT INTO ticket_category
(category_name, parent_category_id)
VALUES
('Software Issues', 14);

SELECT * FROM ticket_category;


-- ticket
INSERT INTO ticket
(ticket_number, requester_id, category_id, subject, description, channel, priority, status)
VALUES
('TKT-001', 12, 15, 'Cannot open application',
 'The application is not opening.', 'Email', 'High', 'Open');

SELECT * FROM ticket;

-- insert agents
INSERT INTO [user]
(role_id, first_name, last_name, email, password_hash, phone, is_active)
VALUES
(14, 'Ahmed', 'Ali', 'ahmed.agent@test.com', 'hash111', '99112211', 1),
(14, 'Sara', 'Khalid', 'sara.agent@test.com', 'hash222', '99112222', 1);

-- check agents
SELECT user_id, first_name, last_name
FROM [user]
WHERE role_id = 14;

-- ticket assignments
INSERT INTO ticket_assignment
(ticket_id, agent_id, assigned_by, assignment_role)
VALUES
(7, 14, 14, 'Owner'),
(7, 15, 14, 'Support');

SELECT * FROM ticket_assignment;


-- check ticket_assignment columns
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ticket_assignment';

-- ticket assignments
INSERT INTO ticket_assignment
(ticket_id, agent_id, assigned_by)
VALUES
(7, 14, 14),
(7, 15, 14);

SELECT * FROM ticket_assignment;

-- check tags
SELECT * FROM tag;

-- insert tag
INSERT INTO tag (tag_name)
VALUES ('Urgent');

-- check tickets
SELECT ticket_id, ticket_number
FROM ticket;


-- create second ticket
INSERT INTO ticket
(ticket_number, requester_id, category_id, subject, description, channel, priority, status)
VALUES
('TKT-002', 12, 15, 'Password Reset Issue', 'Cannot reset password', 'Email', 'Medium', 'Open');

-- link urgent tag to both tickets
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES
(7, 1, 14),
(9, 1, 14);

-- check ticket tags
SELECT * FROM ticket_tag;

-- check message columns
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ticket_message';

-- insert public and internal messages
INSERT INTO ticket_message
(ticket_id, author_id, message_body, is_internal)
VALUES
(7, 12, 'I am still unable to open the application.', 0),
(7, 14, 'Checking the application error logs.', 1);

-- check messages
SELECT * FROM ticket_message;

-- check attachment columns
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ticket_attachment';

-- insert attachment
INSERT INTO ticket_attachment
(message_id, uploaded_by, file_name, file_path, file_type, file_size)
VALUES
(2, 12, 'error_screenshot.png', '/attachments/error_screenshot.png', 'image/png', 250000);

-- check attachment
SELECT * FROM ticket_attachment;


-- tickets with requester, category, and agent count
SELECT
    t.ticket_number,
    t.subject,
    u.email,
    c.category_name,
    COUNT(ta.agent_id) AS agent_count
FROM ticket t
JOIN [user] u ON t.requester_id = u.user_id
JOIN ticket_category c ON t.category_id = c.category_id
LEFT JOIN ticket_assignment ta ON t.ticket_id = ta.ticket_id
GROUP BY
    t.ticket_number,
    t.subject,
    u.email,
    c.category_name;

    -- tickets with tag counts
SELECT
    t.ticket_number,
    COUNT(tt.tag_id) AS tag_count
FROM ticket t
LEFT JOIN ticket_tag tt ON t.ticket_id = tt.ticket_id
GROUP BY t.ticket_number;

-- messages for ticket 7
SELECT
    message_body,
    is_internal,
    created_at
FROM ticket_message
WHERE ticket_id = 7
ORDER BY created_at ASC;

-- update closed tickets
UPDATE ticket
SET closed_at = GETDATE()
WHERE status = 'Closed'
AND closed_at IS NULL;

-- check affected rows
SELECT @@ROWCOUNT AS affected_rows;

-- check ticket_tag columns
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ticket_tag';

-- start transaction
BEGIN TRANSACTION;

-- insert test ticket
INSERT INTO ticket
(ticket_number, requester_id, category_id, subject, description, channel, priority, status)
VALUES
('TKT-TEST', 12, 15, 'Transaction Test', 'Testing rollback', 'Email', 'Low', 'Open');

-- check inserted ticket
SELECT * FROM ticket
WHERE ticket_number = 'TKT-TEST';

-- insert test assignment
INSERT INTO ticket_assignment
(ticket_id, agent_id, assigned_by)
VALUES
(10, 14, 14);

-- check assignment
SELECT * FROM ticket_assignment
WHERE ticket_id = 10;

-- insert test tag
INSERT INTO ticket_tag
(ticket_id, tag_id, tagged_by)
VALUES
(10, 1, 14);

-- check tag
SELECT * FROM ticket_tag
WHERE ticket_id = 10;

-- try to insert the same tag again
INSERT INTO ticket_tag
(ticket_id, tag_id, tagged_by)
VALUES
(10, 1, 14);

-- undo test transaction
ROLLBACK TRANSACTION;

-- verify rollback
SELECT *
FROM ticket
WHERE ticket_number = 'TKT-TEST';