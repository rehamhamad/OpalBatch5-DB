USE SupportTicketDB;

SELECT DB_NAME() AS current_database;

-- 1. tickets with category names
SELECT
    t.ticket_number,
    c.category_name
FROM ticket t
INNER JOIN ticket_category c
    ON t.category_id = c.category_id
ORDER BY t.ticket_number;

-- 2. display tickets and assigned agents
SELECT
    t.ticket_number,
    u.email AS agent_email,
    a.assigned_at
FROM ticket t
INNER JOIN ticket_assignment a
    ON t.ticket_id = a.ticket_id
INNER JOIN [user] u
    ON a.agent_id = u.user_id
ORDER BY t.ticket_number;

-- 3. display all categories and linked tickets
SELECT
    c.category_name,
    t.ticket_number
FROM ticket_category c
LEFT JOIN ticket t
    ON c.category_id = t.category_id
ORDER BY c.category_id;

-- 4. display categories without tickets
SELECT
    c.category_name
FROM ticket_category c
LEFT JOIN ticket t
    ON c.category_id = t.category_id
WHERE t.ticket_id IS NULL
ORDER BY c.category_id;

-- 5. display all tags and their linked tickets
SELECT
    tg.tag_name,
    tt.ticket_id
FROM ticket_tag tt
RIGHT JOIN tag tg
    ON tt.tag_id = tg.tag_id
ORDER BY tg.tag_id;


-- 6. display all categories and all tickets
SELECT
    c.category_name,
    t.ticket_number
FROM ticket_category c
FULL OUTER JOIN ticket t
    ON c.category_id = t.category_id
ORDER BY c.category_name;

-- 7. display every tag with every role
SELECT
    tg.tag_name,
    r.role_name
FROM tag tg
CROSS JOIN role r
ORDER BY tg.tag_name, r.role_name;


-- 8. display child categories and their parent categories
SELECT
    child.category_name AS child_category,
    parent.category_name AS parent_category
FROM ticket_category child
INNER JOIN ticket_category parent
    ON child.parent_category_id = parent.category_id
ORDER BY child.category_id;


-- 9. display tickets with their linked tags
SELECT
    t.ticket_number,
    tg.tag_name
FROM ticket t
INNER JOIN ticket_tag tt
    ON t.ticket_id = tt.ticket_id
INNER JOIN tag tg
    ON tt.tag_id = tg.tag_id
ORDER BY t.ticket_number;

-- 10. display tickets with customer and category information
SELECT
    t.ticket_number,
    u.email AS customer_email,
    cp.company_name,
    c.category_name
FROM ticket t
INNER JOIN [user] u
    ON t.requester_id = u.user_id
INNER JOIN customer_profile cp
    ON u.user_id = cp.user_id
INNER JOIN ticket_category c
    ON t.category_id = c.category_id
ORDER BY t.ticket_number;

-- 11. display messages with ticket, author, and attachment information
SELECT
    t.ticket_number,
    u.email AS author_email,
    m.message_body,
    a.file_name
FROM ticket_message m
INNER JOIN ticket t
    ON m.ticket_id = t.ticket_id
INNER JOIN [user] u
    ON m.author_id = u.user_id
LEFT JOIN ticket_attachment a
    ON m.message_id = a.message_id
ORDER BY m.message_id;

-- 12. display all tickets with their public messages
SELECT
    t.ticket_number,
    m.message_body
FROM ticket t
LEFT JOIN ticket_message m
    ON t.ticket_id = m.ticket_id
    AND m.is_internal = 0
ORDER BY t.ticket_number;