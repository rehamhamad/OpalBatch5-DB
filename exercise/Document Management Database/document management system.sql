/* create the database */
CREATE DATABASE DocumentManagementDB;
GO
/* tell SQL that we are using this database */
USE DocumentManagementDB;
GO
/*Add DROP TABLE statements*/
DROP TABLE IF EXISTS document_lock;
DROP TABLE IF EXISTS document_share;
DROP TABLE IF EXISTS document_version;
DROP TABLE IF EXISTS document;
DROP TABLE IF EXISTS folder;
DROP TABLE IF EXISTS group_member;
DROP TABLE IF EXISTS user_group;
DROP TABLE IF EXISTS [user];
DROP TABLE IF EXISTS department;
DROP TABLE IF EXISTS role;
GO
/* create the table */ 
-- role table 
CREATE TABLE role (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL CONSTRAINT uq_role_role_name UNIQUE,
    description VARCHAR(255) NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE()
);
-- department table 
CREATE TABLE department (
    department_id INT IDENTITY(1,1) PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL CONSTRAINT uq_department_department_name UNIQUE,
    location VARCHAR(100) NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE()
);
-- user table
CREATE TABLE [user] (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    role_id INT NOT NULL,
    department_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL CONSTRAINT uq_user_email UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT fk_user_role
        FOREIGN KEY (role_id)
        REFERENCES role(role_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_user_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
-- user_group table 
CREATE TABLE user_group (
    group_id INT IDENTITY(1,1) PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL CONSTRAINT uq_user_group_group_name UNIQUE,
    department_id INT NOT NULL,
    description VARCHAR(255) NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT fk_user_group_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
-- group member table 
CREATE TABLE group_member (
    group_member_id INT IDENTITY(1,1) PRIMARY KEY,
    group_id INT NOT NULL,
    user_id INT NOT NULL,
    group_role VARCHAR(50) NOT NULL,
    joined_at DATE NOT NULL DEFAULT GETDATE(),
    is_active BIT NOT NULL DEFAULT 1,

    CONSTRAINT fk_group_member_group
        FOREIGN KEY (group_id)
        REFERENCES user_group(group_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    CONSTRAINT fk_group_member_user
        FOREIGN KEY (user_id)
        REFERENCES [user](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT uq_group_member_pair
        UNIQUE (group_id, user_id)
);
-- folder taable 
CREATE TABLE folder (
    folder_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    parent_folder_id INT NULL,
    created_by INT NOT NULL,
    folder_name VARCHAR(150) NOT NULL,
    folder_path VARCHAR(500) NOT NULL,
    is_public BIT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    updated_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT fk_folder_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_folder_user
        FOREIGN KEY (created_by)
        REFERENCES [user](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_folder_parent
        FOREIGN KEY (parent_folder_id)
        REFERENCES folder(folder_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT uq_folder_name_parent
        UNIQUE (parent_folder_id, folder_name)
);
-- document table 
CREATE TABLE document (
    document_id INT IDENTITY(1,1) PRIMARY KEY,
    folder_id INT NOT NULL,
    created_by INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description VARCHAR(MAX) NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'draft',
    current_version_no INT NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    updated_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT fk_document_folder
        FOREIGN KEY (folder_id)
        REFERENCES folder(folder_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_document_user
        FOREIGN KEY (created_by)
        REFERENCES [user](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT ck_document_status
        CHECK (status IN ('draft', 'published', 'archived'))
);
--  document version table 
CREATE TABLE document_version (
    version_id INT IDENTITY(1,1) PRIMARY KEY,
    document_id INT NOT NULL,
    uploaded_by INT NOT NULL,
    version_number INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    file_size_bytes BIGINT NOT NULL,
    checksum VARCHAR(64) NOT NULL,
    change_note VARCHAR(MAX) NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT fk_document_version_document
        FOREIGN KEY (document_id)
        REFERENCES document(document_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_document_version_user
        FOREIGN KEY (uploaded_by)
        REFERENCES [user](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT uq_document_version
        UNIQUE (document_id, version_number),

    CONSTRAINT ck_document_version_number
        CHECK (version_number > 0),

    CONSTRAINT ck_document_version_file_size
        CHECK (file_size_bytes >= 0)
);
-- document shared table 
CREATE TABLE document_share (
    share_id INT IDENTITY(1,1) PRIMARY KEY,
    document_id INT NOT NULL,
    user_id INT NOT NULL,
    permission_level VARCHAR(20) NOT NULL,
    shared_by INT NOT NULL,
    shared_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    expires_at DATETIME2 NULL,
    is_active BIT NOT NULL DEFAULT 1,

    CONSTRAINT fk_document_share_document
        FOREIGN KEY (document_id)
        REFERENCES document(document_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    CONSTRAINT fk_document_share_user
        FOREIGN KEY (user_id)
        REFERENCES [user](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT fk_document_share_shared_by
        FOREIGN KEY (shared_by)
        REFERENCES [user](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT uq_document_share_pair
        UNIQUE (document_id, user_id),

    CONSTRAINT ck_document_share_permission
        CHECK (permission_level IN ('view', 'comment', 'edit'))
);
-- document lock table 
CREATE TABLE document_lock (
    lock_id INT IDENTITY(1,1) PRIMARY KEY,
    document_id INT NOT NULL,
    locked_by INT NOT NULL,
    locked_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    expires_at DATETIME2 NULL,
    reason VARCHAR(255) NULL,

    CONSTRAINT fk_document_lock_document
        FOREIGN KEY (document_id)
        REFERENCES document(document_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    CONSTRAINT fk_document_lock_user
        FOREIGN KEY (locked_by)
        REFERENCES [user](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT uq_document_lock_document
        UNIQUE (document_id)
);

/* Add a CHECK constraint for the allowed group roles */
ALTER TABLE group_member
ADD CONSTRAINT ck_group_member_group_role
    CHECK (group_role IN ('Member', 'Manager'));
GO

/* Check that all tables exist */
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

/* Check the primary keys and foreign keys */ 
SELECT
    fk.name AS foreign_key_name,
    OBJECT_NAME(fk.parent_object_id) AS table_name,
    OBJECT_NAME(fk.referenced_object_id) AS referenced_table
FROM sys.foreign_keys fk
ORDER BY table_name;

/* Check the primary keys */ 
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE CONSTRAINT_NAME IN (
    SELECT CONSTRAINT_NAME
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'PRIMARY KEY'
)
ORDER BY TABLE_NAME;
/* Check UNIQUE constraints */
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_TYPE = 'UNIQUE'
ORDER BY TABLE_NAME;
/* Check CHECK constraints */ 
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_TYPE = 'CHECK'
ORDER BY TABLE_NAME;
/* Check DEFAULT constraints */
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE COLUMN_DEFAULT IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;
 /* Check the indexes */
 SELECT
    t.name AS table_name,
    i.name AS index_name,
    i.type_desc AS index_type
FROM sys.indexes i
INNER JOIN sys.tables t
    ON i.object_id = t.object_id
WHERE i.name IS NOT NULL
ORDER BY t.name, i.name;
/* Create additional indexes */
-- USER indexes
CREATE INDEX idx_user_role
ON [user](role_id);

CREATE INDEX idx_user_department
ON [user](department_id);

-- USER_GROUP index
CREATE INDEX idx_user_group_department
ON user_group(department_id);

-- GROUP_MEMBER index
CREATE INDEX idx_group_member_user
ON group_member(user_id);

-- FOLDER indexes
CREATE INDEX idx_folder_department
ON folder(department_id);

CREATE INDEX idx_folder_created_by
ON folder(created_by);

-- DOCUMENT indexes
CREATE INDEX idx_document_folder
ON document(folder_id);

CREATE INDEX idx_document_created_by
ON document(created_by);

CREATE INDEX idx_document_status
ON document(status);

CREATE INDEX idx_document_created_at
ON document(created_at);

-- DOCUMENT_VERSION index
CREATE INDEX idx_document_version_uploaded_by
ON document_version(uploaded_by);

-- DOCUMENT_SHARE indexes
CREATE INDEX idx_document_share_user
ON document_share(user_id);

CREATE INDEX idx_document_share_shared_by
ON document_share(shared_by);

-- DOCUMENT_LOCK index
CREATE INDEX idx_document_lock_locked_by
ON document_lock(locked_by);
/* Verify the new indexes */
SELECT
    t.name AS table_name,
    i.name AS index_name
FROM sys.indexes i
INNER JOIN sys.tables t
    ON i.object_id = t.object_id
WHERE i.name LIKE 'idx_%'
ORDER BY t.name, i.name;
/*insert test data */
-- role 
INSERT INTO role (role_name, description)
VALUES ('Admin', 'System administrator');
-- department
INSERT INTO department (department_name, location)
VALUES ('IT', 'Muscat');
-- user 
INSERT INTO [user] (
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
    'Reham',
    'Test',
    'reham.test@example.com',
    'hashed_password_123'
);
-- user group 
INSERT INTO user_group (
    group_name,
    department_id,
    description
)
VALUES (
    'IT Team',
    1,
    'Information Technology team'
);
-- group member 
INSERT INTO group_member (
    group_id,
    user_id,
    group_role
)
VALUES (
    1,
    1,
    'Member'
);
-- folder 
INSERT INTO folder (
    department_id,
    parent_folder_id,
    created_by,
    folder_name,
    folder_path
)
VALUES (
    1,
    NULL,
    1,
    'Company Documents',
    '/Company Documents'
);
-- sub folder
INSERT INTO folder (
    department_id,
    parent_folder_id,
    created_by,
    folder_name,
    folder_path
)
VALUES (
    1,
    1,
    1,
    'Policies',
    '/Company Documents/Policies'
);
-- document
INSERT INTO document (
    folder_id,
    created_by,
    title,
    description,
    status,
    current_version_no
)
VALUES (
    2,
    1,
    'Company Policy',
    'Company rules and policies',
    'draft',
    1
);
--document version 
INSERT INTO document_version (
    document_id,
    uploaded_by,
    version_number,
    file_name,
    file_path,
    file_type,
    file_size_bytes,
    checksum,
    change_note
)
VALUES (
    1,
    1,
    1,
    'company_policy.pdf',
    '/documents/company_policy.pdf',
    'pdf',
    102400,
    'abc123checksum',
    'Initial document version'
);
-- shared document 
INSERT INTO document_share (
    document_id,
    user_id,
    permission_level,
    shared_by
)
VALUES (
    1,
    1,
    'view',
    1
);
-- locked documents 
INSERT INTO document_lock (
    document_id,
    locked_by,
    reason
)
VALUES (
    1,
    1,
    'Updating company policy'
);

/* all the recordes */
SELECT * FROM role;
SELECT * FROM department;
SELECT * FROM [user];
SELECT * FROM user_group;
SELECT * FROM group_member;
SELECT * FROM folder;
SELECT * FROM document;
SELECT * FROM document_version;
SELECT * FROM document_share;
SELECT * FROM document_lock;

/* test for invalid inserts */
-- user
INSERT INTO [user] (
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
    'Test',
    'User',
    'reham.test@example.com',
    'password123'
);
-- document version
INSERT INTO document_version (
    document_id,
    uploaded_by,
    version_number,
    file_name,
    file_path,
    file_type,
    file_size_bytes,
    checksum
)
VALUES (
    1,
    1,
    1,
    'company_policy_copy.pdf',
    '/documents/company_policy_copy.pdf',
    'pdf',
    50000,
    'xyz789checksum'
);
-- document shared 
INSERT INTO document_share (
    document_id,
    user_id,
    permission_level,
    shared_by
)
VALUES (
    1,
    1,
    'edit',
    1
);
-- locked documents
INSERT INTO document_lock (
    document_id,
    locked_by,
    reason
)
VALUES (
    1,
    1,
    'Another update'
);
-- folder 
INSERT INTO folder (
    department_id,
    parent_folder_id,
    created_by,
    folder_name,
    folder_path
)
VALUES (
    999,
    NULL,
    1,
    'Invalid Folder',
    '/Invalid Folder'
);
-- folder
INSERT INTO folder (
    department_id,
    parent_folder_id,
    created_by,
    folder_name,
    folder_path
)
VALUES (
    1,
    999,
    1,
    'Invalid Child',
    '/Invalid Child'
);
-- document 
INSERT INTO document (
    folder_id,
    created_by,
    title,
    description,
    status
)
VALUES (
    2,
    1,
    'Permission Test Document',
    'Document for testing permissions',
    'draft'
);
/* invalid permission*/
-- shared document
INSERT INTO document_share (
    document_id,
    user_id,
    permission_level,
    shared_by
)
VALUES (
    2,
    1,
    'delete',
    1
);

/* final validation */
SELECT 'role' AS table_name, COUNT(*) AS total_records FROM role
UNION ALL
SELECT 'department', COUNT(*) FROM department
UNION ALL
SELECT '[user]', COUNT(*) FROM [user]
UNION ALL
SELECT 'user_group', COUNT(*) FROM user_group
UNION ALL
SELECT 'group_member', COUNT(*) FROM group_member
UNION ALL
SELECT 'folder', COUNT(*) FROM folder
UNION ALL
SELECT 'document', COUNT(*) FROM document
UNION ALL
SELECT 'document_version', COUNT(*) FROM document_version
UNION ALL
SELECT 'document_share', COUNT(*) FROM document_share
UNION ALL
SELECT 'document_lock', COUNT(*) FROM document_lock;