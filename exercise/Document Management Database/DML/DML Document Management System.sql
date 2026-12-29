-- database
USE DocumentManagementDB;
-- check database
SELECT DB_NAME() AS current_database;
-- department
INSERT INTO department (department_name, location)
VALUES
('Finance', 'Muscat'),
('IT', 'Muscat');

SELECT * FROM department;
-- role
INSERT INTO role (role_name)
VALUES
('Admin'),
('Manager'),
('Viewer');

SELECT * FROM role;
-- user
INSERT INTO [user]
(role_id, department_id, first_name, last_name, email, password_hash, is_active)
VALUES
(2, 2, 'Ana', 'Ali', 'ana@test.com', 'hash123', 1),
(3, 3, 'Ben', 'Ahmed', 'ben@test.com', 'hash456', 1),
(4, 2, 'Cara', 'Salim', 'cara@test.com', 'hash789', 1);

SELECT * FROM [user];
-- user_group
SELECT COLUMN_NAME, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'user_group'
ORDER BY ORDINAL_POSITION;
-- user_group
INSERT INTO user_group
(group_name, department_id, description)
VALUES
('Finance', 2, 'Finance department group'),
('Auditors', 3, 'Auditors group');

SELECT * FROM user_group;

-- group_member
SELECT COLUMN_NAME, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'group_member'
ORDER BY ORDINAL_POSITION;

-- group_member
INSERT INTO group_member
(group_id, user_id, group_role, is_active)
VALUES
(2, 8, 'Lead', 1),
(3, 10, 'Member', 1);

SELECT * FROM group_member;

-- folder
INSERT INTO folder
(department_id, parent_folder_id, created_by, folder_name, folder_path, is_public)
VALUES
(2, NULL, 8, 'Projects', '/Projects', 0);

SELECT * FROM folder;

-- folder
SELECT folder_id, folder_name
FROM folder;

-- folder
INSERT INTO folder
(department_id, parent_folder_id, created_by, folder_name, folder_path, is_public)
VALUES
(2, 7, 8, '2026', '/Projects/2026', 0);

SELECT * FROM folder;

-- document
INSERT INTO document
(folder_id, created_by, title, description, status)
VALUES
(8, 9, 'Annual Report', 'Annual report for 2026', 'draft');

SELECT * FROM document;

-- document_version
INSERT INTO document_version
(document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum, change_note)
VALUES
(4, 9, 1, 'AnnualReport_v1.pdf', '/files/AnnualReport_v1.pdf', 'pdf', 1024, 'abc123', 'First version'),
(4, 9, 2, 'AnnualReport_v2.pdf', '/files/AnnualReport_v2.pdf', 'pdf', 2048, 'def456', 'Updated version');

SELECT * FROM document_version;


-- document
UPDATE document
SET current_version_no = 2
WHERE document_id = 4;

SELECT document_id, title, current_version_no
FROM document;

-- document_share
INSERT INTO document_share
(document_id, user_id, permission_level, shared_by, shared_at, expires_at, is_active)
VALUES
(4, 8, 'view', 9, GETDATE(), NULL, 1),
(4, 10, 'edit', 9, GETDATE(), NULL, 1);

SELECT * FROM document_share;

-- document_lock
INSERT INTO document_lock
(document_id, locked_by, locked_at, expires_at, reason)
VALUES
(4, 9, GETDATE(), NULL, 'Editing the annual report');

SELECT * FROM document_lock;

-- folder hierarchy
SELECT
    child.folder_name AS child_folder,
    parent.folder_name AS parent_folder
FROM folder child
LEFT JOIN folder parent
    ON child.parent_folder_id = parent.folder_id;

    -- documents and version count
SELECT
    d.title,
    f.folder_name,
    COUNT(v.version_id) AS version_count
FROM document d
JOIN folder f
    ON d.folder_id = f.folder_id
LEFT JOIN document_version v
    ON d.document_id = v.document_id
GROUP BY d.title, f.folder_name;

-- latest document version
SELECT
    d.title,
    v.version_number,
    v.file_name
FROM document d
JOIN document_version v
    ON d.document_id = v.document_id
WHERE v.version_number = (
    SELECT MAX(v2.version_number)
    FROM document_version v2
    WHERE v2.document_id = d.document_id
);

-- documents shared with Ana
SELECT
    d.title,
    ds.permission_level,
    ds.shared_at
FROM document_share ds
JOIN document d
    ON ds.document_id = d.document_id
WHERE ds.user_id = 8
AND ds.is_active = 1;

-- locked documents
SELECT
    d.title,
    u.first_name,
    u.last_name,
    dl.locked_at
FROM document_lock dl
JOIN document d
    ON dl.document_id = d.document_id
JOIN [user] u
    ON dl.locked_by = u.user_id;

    -- transaction commit
BEGIN TRANSACTION;

INSERT INTO document
(folder_id, created_by, title, description, status)
VALUES
(7, 9, 'Transaction Test', 'Testing commit', 'draft');

COMMIT TRANSACTION;

SELECT * FROM document
WHERE title = 'Transaction Test';

-- update document
UPDATE document
SET description = 'Updated transaction test'
WHERE document_id = 5;

SELECT document_id, title, description
FROM document
WHERE document_id = 5;

-- delete document
DELETE FROM document
WHERE document_id = 5;

SELECT * FROM document
WHERE document_id = 5;