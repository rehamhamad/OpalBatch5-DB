USE DocumentManagementDB;

SELECT DB_NAME() AS current_database;


-- 1. display document titles and folder names
SELECT
    d.title AS document_title,
    f.folder_name
FROM document d
INNER JOIN folder f
    ON d.folder_id = f.folder_id
ORDER BY d.title;


-- 2. display documents with their folders and departments
SELECT
    d.title AS document_title,
    f.folder_name,
    dep.department_name
FROM document d
INNER JOIN folder f
    ON d.folder_id = f.folder_id
INNER JOIN department dep
    ON f.department_id = dep.department_id
ORDER BY d.title;


-- 3. display all folders and their documents
SELECT
    f.folder_name,
    d.title AS document_title
FROM folder f
LEFT JOIN document d
    ON f.folder_id = d.folder_id
ORDER BY f.folder_id;


-- 4. display folders without documents
SELECT
    f.folder_name
FROM folder f
LEFT JOIN document d
    ON f.folder_id = d.folder_id
WHERE d.document_id IS NULL
ORDER BY f.folder_id;

-- 5. display all users and their received share permissions
SELECT
    u.email,
    ds.permission_level
FROM document_share ds
RIGHT JOIN [user] u
    ON ds.user_id = u.user_id
ORDER BY u.user_id;

-- 6. display all folders and all documents
SELECT
    f.folder_name,
    d.title AS document_title
FROM folder f
FULL OUTER JOIN document d
    ON f.folder_id = d.folder_id
ORDER BY f.folder_id;=

-- 7. display every role and department combination
SELECT
    r.role_name,
    d.department_name
FROM role r
CROSS JOIN department d
ORDER BY r.role_name, d.department_name;


-- 8. display child folders and their parent folders
SELECT
    child.folder_name AS child_folder,
    parent.folder_name AS parent_folder
FROM folder child
INNER JOIN folder parent
    ON child.parent_folder_id = parent.folder_id
ORDER BY child.folder_name;


-- 9. display groups with their members and group roles
SELECT
    g.group_name,
    u.email AS member_email,
    gm.group_role
FROM group_member gm
INNER JOIN user_group g
    ON gm.group_id = g.group_id
INNER JOIN [user] u
    ON gm.user_id = u.user_id
ORDER BY g.group_name;

-- 10. display document versions with uploader and department
SELECT
    d.title AS document_title,
    dv.version_number,
    u.email AS uploader_email,
    dep.department_name
FROM document_version dv
INNER JOIN document d
    ON dv.document_id = d.document_id
INNER JOIN [user] u
    ON dv.uploaded_by = u.user_id
INNER JOIN department dep
    ON u.department_id = dep.department_id
ORDER BY d.title, dv.version_number;


-- 11. display documents with share recipients and lock holders
SELECT
    d.title AS document_title,
    share_user.email AS share_recipient,
    lock_user.email AS lock_holder
FROM document d
LEFT JOIN document_share ds
    ON d.document_id = ds.document_id
LEFT JOIN [user] share_user
    ON ds.user_id = share_user.user_id
LEFT JOIN document_lock dl
    ON d.document_id = dl.document_id
LEFT JOIN [user] lock_user
    ON dl.locked_by = lock_user.user_id
ORDER BY d.title;


-- 12. display documents with active shares and permissions
SELECT
    d.title AS document_title,
    u.email AS share_recipient,
    ds.permission_level
FROM document d
LEFT JOIN document_share ds
    ON d.document_id = ds.document_id
    AND ds.is_active = 1
LEFT JOIN [user] u
    ON ds.user_id = u.user_id
ORDER BY d.title;