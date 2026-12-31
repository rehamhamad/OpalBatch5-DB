USE HelpDeskDB;


-- 1. Count all tickets.
SELECT COUNT(*) AS ticket_count
FROM TICKET;

-- 2. Count open tickets.
SELECT COUNT(*) AS ticket_count
FROM TICKET
WHERE status = 'Open';

-- 3. Count different requesters.
SELECT COUNT(DISTINCT requester_id) AS requester_count
FROM TICKET;

-- 4. Count tickets per team.
SELECT
    team_id,
    COUNT(*) AS ticket_count
FROM TICKET
GROUP BY team_id
ORDER BY ticket_count, team_id;

-- 5. Find minimum and maximum response time.
SELECT
    MIN(target_response_min) AS minimum_response,
    MAX(target_response_min) AS maximum_response
FROM ticket_sla;

-- 6. Find tickets with more than one assignment.
SELECT
    ticket_id,
    COUNT(*) AS assignment_count
FROM ticket_assignment
GROUP BY ticket_id
HAVING COUNT(*) > 1;

-- 8. Find teams with more than one ticket.
SELECT
    team_id,
    COUNT(*) AS ticket_count
FROM TICKET
GROUP BY team_id
HAVING CO0UNT(*) > 1;

-- 9. Sort teams by ticket count.
SELECT
    team_id,
    COUNT(*) AS ticket_count
FROM TICKET
GROUP BY team_id
ORDER BY ticket_count DESC, team_id;


-- 10. LEFT JOIN using WHERE.
SELECT
    tm.team_id,
    t.ticket_id,
    t.status
FROM TEAM tm
LEFT JOIN TICKET t
    ON tm.team_id = t.team_id
WHERE t.status = 'Open';

-- 11. Show the top two teams by ticket count.
SELECT TOP 2
    team_id,
    COUNT(*) AS ticket_count
FROM TICKET
GROUP BY team_id
ORDER BY ticket_count DESC, team_id ASC;

-- 12. Find teams with more than one ticket.
SELECT
    t.team_id,
    COUNT(*) AS ticket_count
FROM TICKET t
GROUP BY t.team_id
HAVING COUNT(*) > 1;
