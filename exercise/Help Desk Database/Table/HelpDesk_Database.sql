/* creating tables */
-- role
CREATE TABLE dbo.role (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at DATETIME DEFAULT GETDATE()
);
-- department 
CREATE TABLE dbo.department (
    department_id INT IDENTITY(1,1) PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(100) NULL,
    created_at DATETIME DEFAULT GETDATE()
);
-- user
CREATE TABLE dbo.[user] (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    role_id INT NOT NULL,
    department_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NULL,
    is_active BIT DEFAULT 1,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT fk_user_role
        FOREIGN KEY (role_id) REFERENCES dbo.role(role_id),
    CONSTRAINT fk_user_department
        FOREIGN KEY (department_id) REFERENCES dbo.department(department_id)
);
-- team 
CREATE TABLE dbo.team (
    team_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    team_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT fk_team_department
        FOREIGN KEY (department_id) REFERENCES dbo.department(department_id)
);
-- team_member 
CREATE TABLE dbo.team_member (
    team_member_id INT IDENTITY(1,1) PRIMARY KEY,
    team_id INT NOT NULL,
    user_id INT NOT NULL,
    team_role VARCHAR(50),
    joined_at DATE DEFAULT GETDATE(),
    is_active BIT DEFAULT 1,
    CONSTRAINT fk_team_member_team
        FOREIGN KEY (team_id) REFERENCES dbo.team(team_id),
    CONSTRAINT fk_team_member_user
        FOREIGN KEY (user_id) REFERENCES dbo.[user](user_id),
    CONSTRAINT uq_team_member_pair UNIQUE (team_id, user_id)
);
-- asset
CREATE TABLE dbo.asset (
    asset_id INT IDENTITY(1,1) PRIMARY KEY,
    asset_tag VARCHAR(50) NOT NULL UNIQUE,
    asset_type VARCHAR(50) NOT NULL,
    serial_number VARCHAR(100),
    model VARCHAR(100),
    status VARCHAR(50) NOT NULL,
    assigned_to INT NULL,
    purchased_at DATE NULL,
    CONSTRAINT fk_asset_user
        FOREIGN KEY (assigned_to) REFERENCES dbo.[user](user_id)
);
-- ticket 
CREATE TABLE dbo.ticket (
    ticket_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_number VARCHAR(50) NOT NULL UNIQUE,
    requester_id INT NOT NULL,
    team_id INT NOT NULL,
    asset_id INT NULL,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(MAX),
    category VARCHAR(50) NOT NULL,
    priority VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Open',
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    closed_at DATETIME NULL,

    CONSTRAINT fk_ticket_requester
        FOREIGN KEY (requester_id) REFERENCES dbo.[user](user_id),
    CONSTRAINT fk_ticket_team
        FOREIGN KEY (team_id) REFERENCES dbo.team(team_id),
    CONSTRAINT fk_ticket_asset
        FOREIGN KEY (asset_id) REFERENCES dbo.asset(asset_id),

    CONSTRAINT ck_ticket_status
        CHECK (status IN ('Open', 'In Progress', 'Resolved', 'Closed')),
    CONSTRAINT ck_ticket_closed_at
        CHECK (status <> 'Closed' OR closed_at IS NOT NULL)
);
-- TICKET_SLA
CREATE TABLE dbo.ticket_sla (
    sla_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    target_response_min INT NOT NULL,
    target_resolution_min INT NOT NULL,
    first_response_at DATETIME NULL,
    resolved_at DATETIME NULL,
    breached BIT DEFAULT 0,

    CONSTRAINT fk_ticket_sla_ticket
        FOREIGN KEY (ticket_id) REFERENCES dbo.ticket(ticket_id),
    CONSTRAINT uq_ticket_sla_ticket UNIQUE (ticket_id),
    CONSTRAINT ck_sla_response CHECK (target_response_min > 0),
    CONSTRAINT ck_sla_resolution CHECK (target_resolution_min > 0)
);
-- TICKET_ASSIGNMENT
CREATE TABLE dbo.ticket_assignment (
    assignment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    technician_id INT NOT NULL,
    assigned_by INT NOT NULL,
    assigned_at DATETIME DEFAULT GETDATE(),
    responsibility VARCHAR(50),
    status VARCHAR(50) NOT NULL,

    CONSTRAINT fk_assignment_ticket
        FOREIGN KEY (ticket_id) REFERENCES dbo.ticket(ticket_id),
    CONSTRAINT fk_assignment_technician
        FOREIGN KEY (technician_id) REFERENCES dbo.[user](user_id),
    CONSTRAINT fk_assignment_assigned_by
        FOREIGN KEY (assigned_by) REFERENCES dbo.[user](user_id),
    CONSTRAINT uq_assignment_pair UNIQUE (ticket_id, technician_id)
);
-- TICKET_COMMENT
CREATE TABLE dbo.ticket_comment (
    comment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    user_id INT NOT NULL,
    content VARCHAR(MAX) NOT NULL,
    is_internal BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,

    CONSTRAINT fk_comment_ticket
        FOREIGN KEY (ticket_id) REFERENCES dbo.ticket(ticket_id),
    CONSTRAINT fk_comment_user
        FOREIGN KEY (user_id) REFERENCES dbo.[user](user_id)
);

/* createing the index */
CREATE INDEX idx_user_role
ON dbo.[user](role_id);

CREATE INDEX idx_user_department
ON dbo.[user](department_id);

CREATE INDEX idx_team_department
ON dbo.team(department_id);

CREATE INDEX idx_team_member_team
ON dbo.team_member(team_id);

CREATE INDEX idx_team_member_user
ON dbo.team_member(user_id);

CREATE INDEX idx_asset_assigned_to
ON dbo.asset(assigned_to);

CREATE INDEX idx_ticket_requester
ON dbo.ticket(requester_id);

CREATE INDEX idx_ticket_team
ON dbo.ticket(team_id);

CREATE INDEX idx_ticket_asset
ON dbo.ticket(asset_id);

CREATE INDEX idx_ticket_status
ON dbo.ticket(status);

CREATE INDEX idx_assignment_technician
ON dbo.ticket_assignment(technician_id);

CREATE INDEX idx_assignment_assigned_by
ON dbo.ticket_assignment(assigned_by);

CREATE INDEX idx_comment_ticket
ON dbo.ticket_comment(ticket_id);

CREATE INDEX idx_comment_user
ON dbo.ticket_comment(user_id);

/*Foreign key delete update rules*/

-- USER -> ROLE
ALTER TABLE dbo.[user]
DROP CONSTRAINT fk_user_role;

ALTER TABLE dbo.[user]
ADD CONSTRAINT fk_user_role
FOREIGN KEY (role_id)
REFERENCES dbo.role(role_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;


-- USER -> DEPARTMENT
ALTER TABLE dbo.[user]
DROP CONSTRAINT fk_user_department;

ALTER TABLE dbo.[user]
ADD CONSTRAINT fk_user_department
FOREIGN KEY (department_id)
REFERENCES dbo.department(department_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;

-- TEAM -> DEPARTMENT
ALTER TABLE dbo.team
DROP CONSTRAINT fk_team_department;

ALTER TABLE dbo.team
ADD CONSTRAINT fk_team_department
FOREIGN KEY (department_id)
REFERENCES dbo.department(department_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;

-- TEAM_MEMBER -> TEAM
ALTER TABLE dbo.team_member
DROP CONSTRAINT fk_team_member_team;

ALTER TABLE dbo.team_member
ADD CONSTRAINT fk_team_member_team
FOREIGN KEY (team_id)
REFERENCES dbo.team(team_id)
ON DELETE CASCADE
ON UPDATE NO ACTION;


-- TEAM_MEMBER -> USER
ALTER TABLE dbo.team_member
DROP CONSTRAINT fk_team_member_user;

ALTER TABLE dbo.team_member
ADD CONSTRAINT fk_team_member_user
FOREIGN KEY (user_id)
REFERENCES dbo.[user](user_id)
ON DELETE CASCADE
ON UPDATE NO ACTION;

-- ASSET -> USER
ALTER TABLE dbo.asset
DROP CONSTRAINT fk_asset_user;

ALTER TABLE dbo.asset
ADD CONSTRAINT fk_asset_user
FOREIGN KEY (assigned_to)
REFERENCES dbo.[user](user_id)
ON DELETE SET NULL
ON UPDATE NO ACTION;

-- TICKET -> USER (requester)
ALTER TABLE dbo.ticket
DROP CONSTRAINT fk_ticket_requester;

ALTER TABLE dbo.ticket
ADD CONSTRAINT fk_ticket_requester
FOREIGN KEY (requester_id)
REFERENCES dbo.[user](user_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;


-- TICKET -> TEAM
ALTER TABLE dbo.ticket
DROP CONSTRAINT fk_ticket_team;

ALTER TABLE dbo.ticket
ADD CONSTRAINT fk_ticket_team
FOREIGN KEY (team_id)
REFERENCES dbo.team(team_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;


-- TICKET -> ASSET
ALTER TABLE dbo.ticket
DROP CONSTRAINT fk_ticket_asset;

ALTER TABLE dbo.ticket
ADD CONSTRAINT fk_ticket_asset
FOREIGN KEY (asset_id)
REFERENCES dbo.asset(asset_id)
ON DELETE SET NULL
ON UPDATE NO ACTION;

ALTER TABLE dbo.ticket_sla
DROP CONSTRAINT fk_ticket_sla_ticket;

ALTER TABLE dbo.ticket_sla
ADD CONSTRAINT fk_ticket_sla_ticket
FOREIGN KEY (ticket_id)
REFERENCES dbo.ticket(ticket_id)
ON DELETE CASCADE
ON UPDATE NO ACTION;

-- Assignment -> TICKET
ALTER TABLE dbo.ticket_assignment
DROP CONSTRAINT fk_assignment_ticket;

ALTER TABLE dbo.ticket_assignment
ADD CONSTRAINT fk_assignment_ticket
FOREIGN KEY (ticket_id)
REFERENCES dbo.ticket(ticket_id)
ON DELETE CASCADE
ON UPDATE NO ACTION;


-- Assignment -> USER (technician)
ALTER TABLE dbo.ticket_assignment
DROP CONSTRAINT fk_assignment_technician;

ALTER TABLE dbo.ticket_assignment
ADD CONSTRAINT fk_assignment_technician
FOREIGN KEY (technician_id)
REFERENCES dbo.[user](user_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;


-- Assignment -> USER (assigned_by)
ALTER TABLE dbo.ticket_assignment
DROP CONSTRAINT fk_assignment_assigned_by;

ALTER TABLE dbo.ticket_assignment
ADD CONSTRAINT fk_assignment_assigned_by
FOREIGN KEY (assigned_by)
REFERENCES dbo.[user](user_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;

-- Comment -> TICKET
ALTER TABLE dbo.ticket_comment
DROP CONSTRAINT fk_comment_ticket;

ALTER TABLE dbo.ticket_comment
ADD CONSTRAINT fk_comment_ticket
FOREIGN KEY (ticket_id)
REFERENCES dbo.ticket(ticket_id)
ON DELETE CASCADE
ON UPDATE NO ACTION;


-- Comment -> USER
ALTER TABLE dbo.ticket_comment
DROP CONSTRAINT fk_comment_user;

ALTER TABLE dbo.ticket_comment
ADD CONSTRAINT fk_comment_user
FOREIGN KEY (user_id)
REFERENCES dbo.[user](user_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;

/* varification */
SELECT
    name AS foreign_key,
    delete_referential_action_desc AS on_delete,
    update_referential_action_desc AS on_update
FROM sys.foreign_keys
ORDER BY name;

/* check constraint */
ALTER TABLE dbo.ticket
ADD CONSTRAINT ck_ticket_priority
CHECK (priority IN ('Low', 'Medium', 'High', 'Critical'));

ALTER TABLE dbo.ticket
ADD CONSTRAINT ck_ticket_category
CHECK (category IN ('Hardware', 'Software', 'Access', 'Service'));

ALTER TABLE dbo.asset
ADD CONSTRAINT ck_asset_status
CHECK (status IN ('Available', 'Assigned', 'Under Maintenance', 'Retired'));

ALTER TABLE dbo.ticket_assignment
ADD CONSTRAINT ck_assignment_status
CHECK (status IN ('Assigned', 'In Progress', 'Completed', 'Cancelled'));

SELECT
    name AS constraint_name,
    OBJECT_NAME(parent_object_id) AS table_name
FROM sys.check_constraints
ORDER BY table_name, name;

SELECT COUNT(*) AS total_check_constraints
FROM sys.check_constraints;

/* DROP TABLE statementsn */
-- DROP TABLES (Reverse dependency order)
/*
DROP TABLE dbo.ticket_comment;
DROP TABLE dbo.ticket_assignment;
DROP TABLE dbo.ticket_sla;
DROP TABLE dbo.ticket;
DROP TABLE dbo.asset;
DROP TABLE dbo.team_member;
DROP TABLE dbo.team;
DROP TABLE dbo.[user];
DROP TABLE dbo.department;
DROP TABLE dbo.role;
*/
/* TEST 1: Insert Parent Records (Role and Department) */
IF NOT EXISTS (
    SELECT 1 FROM dbo.role
    WHERE role_name = 'Validation_Admin'
)
BEGIN
    INSERT INTO dbo.role (role_name, description)
    VALUES ('Validation_Admin', 'Validation test role');
END;

IF NOT EXISTS (
    SELECT 1 FROM dbo.department
    WHERE department_name = 'Validation_Department'
)
BEGIN
    INSERT INTO dbo.department (department_name, location)
    VALUES ('Validation_Department', 'Sohar');
END;

SELECT * FROM dbo.role
WHERE role_name = 'Validation_Admin';

SELECT * FROM dbo.department
WHERE department_name = 'Validation_Department';

/*  Test 2: Insert a User   */
INSERT INTO dbo.[user] (
    role_id,
    department_id,
    first_name,
    last_name,
    email,
    password_hash,
    phone
)
VALUES (
    1,
    1,
    'Test',
    'User',
    'test.validation@example.com',
    'hashed_password_test',
    '91234567'
);

SELECT * FROM dbo.[user]
WHERE email = 'test.validation@example.com';

/*  Test 3: Insert a Team   */
INSERT INTO dbo.team (
    department_id,
    team_name,
    description
)
VALUES (
    1,
    'Validation_Team',
    'Team for validation testing'
);

SELECT * FROM dbo.team
WHERE team_name = 'Validation_Team';
/*  Test 4: Add a Team Member   */
INSERT INTO dbo.team_member (
    team_id,
    user_id,
    team_role
)
VALUES (
    1,
    1,
    'Technician'
);

SELECT * FROM dbo.team_member
WHERE team_id = 1 AND user_id = 1;

/*  Test 5: Insert an Asset */
/* Test 5: Insert an Asset */

INSERT INTO dbo.asset (
    asset_tag,
    asset_type,
    serial_number,
    model,
    status,
    assigned_to,
    purchased_at
)
VALUES (
    'ASSET-TEST-001',
    'Laptop',
    'SN-TEST-001',
    'Dell Latitude',
    'Assigned',
    1,
    GETDATE()
);

SELECT * FROM dbo.asset
WHERE asset_tag = 'ASSET-TEST-001';

/* Test 6: Insert a Ticket */

INSERT INTO dbo.ticket (
    ticket_number,
    requester_id,
    team_id,
    asset_id,
    title,
    description,
    category,
    priority,
    status
)
VALUES (
    'TKT-TEST-001',
    1,
    1,
    1,
    'Laptop issue',
    'Laptop is running slowly',
    'Hardware',
    'Medium',
    'Open'
);

SELECT * FROM dbo.ticket
WHERE ticket_number = 'TKT-TEST-001';

/* Test 7: Insert an SLA */

INSERT INTO dbo.ticket_sla (
    ticket_id,
    target_response_min,
    target_resolution_min,
    breached
)
VALUES (
    1,
    30,
    240,
    0
);

SELECT * FROM dbo.ticket_sla
WHERE ticket_id = 1;

/* Test 8: Duplicate SLA (Expected to fail) */

INSERT INTO dbo.ticket_sla (
    ticket_id,
    target_response_min,
    target_resolution_min,
    breached
)
VALUES (
    1,
    60,
    300,
    0
);

/* Test 9: Invalid Asset FK (Expected to fail) */

INSERT INTO dbo.ticket (
    ticket_number,
    requester_id,
    team_id,
    asset_id,
    title,
    description,
    category,
    priority,
    status
)
VALUES (
    'TKT-TEST-002',
    1,
    1,
    9999,
    'Invalid asset test',
    'Testing invalid asset reference',
    'Hardware',
    'Low',
    'Open'
);

/* Test 10: Insert an Assignment */

INSERT INTO dbo.ticket_assignment (
    ticket_id,
    technician_id,
    assigned_by,
    responsibility,
    status
)
VALUES (
    1,
    1,
    1,
    'Laptop repair',
    'Assigned'
);

SELECT * FROM dbo.ticket_assignment
WHERE ticket_id = 1;

/* Test 11: Duplicate Assignment */

INSERT INTO dbo.ticket_assignment (
    ticket_id,
    technician_id,
    assigned_by,
    responsibility,
    status
)
VALUES (
    1,
    1,
    1,
    'Laptop repair',
    'Assigned'
);

/* Test 12: Insert a Comment */

INSERT INTO dbo.ticket_comment (
    ticket_id,
    user_id,
    content,
    is_internal
)
VALUES (
    1,
    1,
    'Testing comment insertion',
    0
);

SELECT * FROM dbo.ticket_comment
WHERE ticket_id = 1;

/* Test 13: Invalid Department FK (Expected to fail) */

INSERT INTO dbo.team (
    department_id,
    team_name,
    description
)
VALUES (
    9999,
    'Invalid_Team',
    'Testing invalid department'
);

/* Test 14: Duplicate User Email (Expected to fail) */

INSERT INTO dbo.[user] (
    role_id,
    department_id,
    first_name,
    last_name,
    email,
    password_hash
)
VALUES (
    1,
    1,
    'Another',
    'User',
    'test.validation@example.com',
    'another_password'
);
/*verify all 10 ntables exists */
SELECT name
FROM sys.tables
WHERE schema_id = SCHEMA_ID('dbo')
ORDER BY name;
/*  Test 15: Verify Foreign Key Constraints and Referential Actions */
SELECT
    name AS foreign_key,
    delete_referential_action_desc AS on_delete,
    update_referential_action_desc AS on_update
FROM sys.foreign_keys
ORDER BY name;

-- FINAL DATABASE VERIFICATION

SELECT 'Tables' AS item, COUNT(*) AS total
FROM sys.tables
WHERE schema_id = SCHEMA_ID('dbo')

UNION ALL

SELECT 'Foreign Keys', COUNT(*)
FROM sys.foreign_keys

UNION ALL

SELECT 'Check Constraints', COUNT(*)
FROM sys.check_constraints

UNION ALL

SELECT 'Created Indexes', COUNT(*)
FROM sys.indexes
WHERE name LIKE 'idx_%';

-- Display all tables in the database
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


