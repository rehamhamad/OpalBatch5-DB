/* create the database */
CREATE DATABASE SupportTicketDB;
GO
/* tell SQL that we are using this database */
USE SupportTicketDB;
GO

/* Drop tables in reverse dependency order */

DROP TABLE IF EXISTS ticket_attachment;
DROP TABLE IF EXISTS ticket_message;
DROP TABLE IF EXISTS ticket_tag;
DROP TABLE IF EXISTS tag;
DROP TABLE IF EXISTS ticket_assignment;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS ticket_category;
DROP TABLE IF EXISTS customer_profile;
DROP TABLE IF EXISTS [user];
DROP TABLE IF EXISTS role;
GO
/* Create table */
-- role
CREATE TABLE role (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL,
    description VARCHAR(255) NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT uq_role_role_name UNIQUE (role_name),

    CONSTRAINT ck_role_role_name
        CHECK (role_name IN ('Customer', 'Agent', 'Administrator'))
);
GO
--user
CREATE TABLE [user] (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    role_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT uq_user_email UNIQUE (email),

    CONSTRAINT fk_user_role
        FOREIGN KEY (role_id)
        REFERENCES role (role_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);
-- customer profile 
CREATE TABLE customer_profile (
    profile_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    company_name VARCHAR(150) NULL,
    country VARCHAR(80) NULL,
    preferred_language VARCHAR(30) NOT NULL DEFAULT 'English',
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT uq_customer_profile_user_id
        UNIQUE (user_id),

    CONSTRAINT fk_customer_profile_user
        FOREIGN KEY (user_id)
        REFERENCES [user] (user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
-- ticket_category

CREATE TABLE ticket_category (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description VARCHAR(255) NULL,
    parent_category_id INT NULL,
    is_active BIT NOT NULL DEFAULT 1,

    CONSTRAINT uq_ticket_category_category_name
        UNIQUE (category_name)
);
-- ticket
CREATE TABLE ticket (
    ticket_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_number VARCHAR(30) NOT NULL,
    requester_id INT NOT NULL,
    category_id INT NOT NULL,
    subject VARCHAR(150) NOT NULL,
    description VARCHAR(MAX) NOT NULL,
    channel VARCHAR(20) NOT NULL DEFAULT 'Web',
    priority VARCHAR(20) NOT NULL DEFAULT 'Medium',
    status VARCHAR(20) NOT NULL DEFAULT 'Open',
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    updated_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    closed_at DATETIME2 NULL,

    CONSTRAINT uq_ticket_ticket_number
        UNIQUE (ticket_number),

    CONSTRAINT ck_ticket_channel
        CHECK (channel IN ('Web', 'Email', 'Phone', 'Chat')),

    CONSTRAINT ck_ticket_priority
        CHECK (priority IN ('Low', 'Medium', 'High', 'Urgent')),

    CONSTRAINT ck_ticket_status
        CHECK (status IN ('Open', 'In Progress', 'Pending', 'Resolved', 'Closed')),

    CONSTRAINT fk_ticket_requester
        FOREIGN KEY (requester_id)
        REFERENCES [user] (user_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE,

    CONSTRAINT fk_ticket_category
        FOREIGN KEY (category_id)
        REFERENCES ticket_category (category_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);
-- ticket_assignment

CREATE TABLE ticket_assignment (
    assignment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    agent_id INT NOT NULL,
    assigned_by INT NOT NULL,
    assigned_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT uq_ticket_assignment_ticket_agent
        UNIQUE (ticket_id, agent_id),

    CONSTRAINT fk_assignment_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    CONSTRAINT fk_assignment_agent
        FOREIGN KEY (agent_id)
        REFERENCES [user] (user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_assignment_assigned_by
        FOREIGN KEY (assigned_by)
        REFERENCES [user] (user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
-- tag
CREATE TABLE tag (
    tag_id INT IDENTITY(1,1) PRIMARY KEY,
    tag_name VARCHAR(50) NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT uq_tag_tag_name
        UNIQUE (tag_name)
);
-- ticket_tag
CREATE TABLE ticket_tag (
    ticket_tag_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    tag_id INT NOT NULL,
    tagged_by INT NOT NULL,
    tagged_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT uq_ticket_tag
        UNIQUE (ticket_id, tag_id),

    CONSTRAINT fk_ticket_tag_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    CONSTRAINT fk_ticket_tag_tag
        FOREIGN KEY (tag_id)
        REFERENCES tag (tag_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_ticket_tag_user
        FOREIGN KEY (tagged_by)
        REFERENCES [user] (user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
-- ticket_message

CREATE TABLE ticket_message (
    message_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    author_id INT NOT NULL,
    message_body VARCHAR(MAX) NOT NULL,
    is_internal BIT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT fk_ticket_message_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    CONSTRAINT fk_ticket_message_author
        FOREIGN KEY (author_id)
        REFERENCES [user] (user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
-- ticket_attachment

CREATE TABLE ticket_attachment (
    attachment_id INT IDENTITY(1,1) PRIMARY KEY,
    message_id INT NOT NULL,
    uploaded_by INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type VARCHAR(100) NULL,
    file_size BIGINT NOT NULL,
    uploaded_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT ck_ticket_attachment_file_size
        CHECK (file_size > 0),

    CONSTRAINT fk_ticket_attachment_message
        FOREIGN KEY (message_id)
        REFERENCES ticket_message (message_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    CONSTRAINT fk_ticket_attachment_user
        FOREIGN KEY (uploaded_by)
        REFERENCES [user] (user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
-- ticket_category parent relationship

ALTER TABLE ticket_category
ADD CONSTRAINT fk_ticket_category_parent
FOREIGN KEY (parent_category_id)
REFERENCES ticket_category (category_id)
ON DELETE NO ACTION
ON UPDATE NO ACTION;

ALTER TABLE ticket_category
ADD CONSTRAINT ck_ticket_category_no_self_parent
CHECK (
    parent_category_id IS NULL
    OR parent_category_id <> category_id
);
-- ticket closed_at constraint

ALTER TABLE ticket
ADD CONSTRAINT ck_ticket_closed_at
CHECK (
    (status = 'Closed' AND closed_at IS NOT NULL)
    OR
    (status <> 'Closed' AND closed_at IS NULL)
);
-- ticket
/*ondex*/
-- user

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_user_role_id'
    AND object_id = OBJECT_ID('[user]')
)
CREATE INDEX idx_user_role_id
ON [user] (role_id);


-- ticket_category

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_category_parent'
    AND object_id = OBJECT_ID('ticket_category')
)
CREATE INDEX idx_ticket_category_parent
ON ticket_category (parent_category_id);


-- ticket

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_requester'
    AND object_id = OBJECT_ID('ticket')
)
CREATE INDEX idx_ticket_requester
ON ticket (requester_id);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_category'
    AND object_id = OBJECT_ID('ticket')
)
CREATE INDEX idx_ticket_category
ON ticket (category_id);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_status'
    AND object_id = OBJECT_ID('ticket')
)
CREATE INDEX idx_ticket_status
ON ticket (status);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_priority'
    AND object_id = OBJECT_ID('ticket')
)
CREATE INDEX idx_ticket_priority
ON ticket (priority);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_created_at'
    AND object_id = OBJECT_ID('ticket')
)
CREATE INDEX idx_ticket_created_at
ON ticket (created_at);


-- ticket_assignment

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_assignment_agent'
    AND object_id = OBJECT_ID('ticket_assignment')
)
CREATE INDEX idx_assignment_agent
ON ticket_assignment (agent_id);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_assignment_assigned_by'
    AND object_id = OBJECT_ID('ticket_assignment')
)
CREATE INDEX idx_assignment_assigned_by
ON ticket_assignment (assigned_by);


-- ticket_tag

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_tag_tag'
    AND object_id = OBJECT_ID('ticket_tag')
)
CREATE INDEX idx_ticket_tag_tag
ON ticket_tag (tag_id);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_tag_user'
    AND object_id = OBJECT_ID('ticket_tag')
)
CREATE INDEX idx_ticket_tag_user
ON ticket_tag (tagged_by);


-- ticket_message

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_message_ticket'
    AND object_id = OBJECT_ID('ticket_message')
)
CREATE INDEX idx_ticket_message_ticket
ON ticket_message (ticket_id);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_message_author'
    AND object_id = OBJECT_ID('ticket_message')
)
CREATE INDEX idx_ticket_message_author
ON ticket_message (author_id);


-- ticket_attachment

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_attachment_message'
    AND object_id = OBJECT_ID('ticket_attachment')
)
CREATE INDEX idx_ticket_attachment_message
ON ticket_attachment (message_id);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'idx_ticket_attachment_user'
    AND object_id = OBJECT_ID('ticket_attachment')
)
CREATE INDEX idx_ticket_attachment_user
ON ticket_attachment (uploaded_by);

-- Check all foreign keys

SELECT
    name AS foreign_key_name,
    OBJECT_NAME(parent_object_id) AS table_name,
    OBJECT_NAME(referenced_object_id) AS referenced_table
FROM sys.foreign_keys

ORDER BY table_name;

/*INSERT*/
-- Insert test roles

INSERT INTO role (role_name, description)
VALUES
('Customer', 'Customer account'),
('Agent', 'Support agent account'),
('Administrator', 'System administrator account');

-- Display inserted roles

SELECT * FROM role;
-- Insert test users

INSERT INTO [user]
(role_id, first_name, last_name, email, password_hash, phone)
VALUES
(1, 'Ahmed', 'Ali', 'ahmed@test.com', 'hash123', '99112233'),
(2, 'Sara', 'Khalid', 'sara@test.com', 'hash456', '99223344'),
(3, 'Mona', 'Salim', 'mona@test.com', 'hash789', '99334455'),
(3, 'mohammed','yehya','mohdy@test.com','hash888','771200541');
-- Display inserted users
SELECT * FROM [user];
-- Display users with their roles
SELECT
    u.user_id,
    u.first_name,
    u.last_name,
    u.email,
    r.role_name
FROM [user] u
INNER JOIN role r
    ON u.role_id = r.role_id;
-- customer_profile
SELECT user_id, first_name, last_name
FROM [user]
WHERE first_name = 'mohammed';
-- insert to customer_profile
INSERT INTO customer_profile
(user_id, company_name, country, preferred_language)
VALUES
(4, 'ABC Company', 'Oman', 'English');

SELECT * FROM customer_profile;

-- test unique customer_profile
INSERT INTO customer_profile
(user_id, company_name, country, preferred_language)
VALUES
(2, 'XYZ Company', 'Oman', 'Arabic');
-- check customer_profile
SELECT * FROM customer_profile;
-- ticket_category
INSERT INTO ticket_category
(category_name, description)
VALUES
('Technical Support', 'Technical issues and troubleshooting'),
('Billing', 'Payment and invoice issues'),
('Account Management', 'Account-related requests');

SELECT * FROM ticket_category;

-- ticket
INSERT INTO ticket
(ticket_number, requester_id, category_id, subject, description)
VALUES
('TKT-001', 1, 1, 'Login problem', 'I cannot log in to my account');

SELECT * FROM ticket;

-- ticket_assignment
INSERT INTO ticket_assignment
(ticket_id, agent_id, assigned_by)
VALUES
(1, 2, 3);

SELECT * FROM ticket_assignment;
-- ticket_message
INSERT INTO ticket_message
(ticket_id, author_id, message_body, is_internal)
VALUES
(1, 2, 'We are checking the login issue.', 0);

SELECT * FROM ticket_message;
-- ticket_attachment
INSERT INTO ticket_attachment
(message_id, uploaded_by, file_name, file_path, file_type, file_size)
VALUES
(1, 2, 'screenshot.png', '/uploads/screenshot.png', 'image/png', 1024);

SELECT * FROM ticket_attachment;
-- test duplicate email
INSERT INTO [user]
(role_id, first_name, last_name, email, password_hash, phone)
VALUES
(1, 'Test', 'User', 'ahmed@test.com', 'test123', '99000000');
