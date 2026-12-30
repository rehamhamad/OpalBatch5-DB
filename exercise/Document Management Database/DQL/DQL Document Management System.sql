-- 1. display all users
SELECT *
FROM [user];

-- 2. display folder names in alphabetical order
SELECT folder_name AS folder_name
FROM folder
ORDER BY folder_name ASC;

-- 3. display root folders
SELECT *
FROM folder
WHERE parent_folder_id IS NULL;

-- 4. display folders in department 2
SELECT *
FROM folder
WHERE department_id = 2;


-- 5. display documents created by Ben
SELECT *
FROM document
WHERE created_by = 9
ORDER BY title ASC;

-- 6. display documents with current version greater than 0
SELECT *
FROM document
WHERE current_version_no > 0;


-- 7. display documents whose title starts with A
SELECT *
FROM document
WHERE title LIKE 'A%';

-- 8. display documents whose title contains o
SELECT *
FROM document
WHERE title LIKE '%o%';

-- 9. display users whose first name ends with n
SELECT *
FROM [user]
WHERE first_name LIKE '%n';

-- 10. display shares with view permission
SELECT *
FROM document_share
WHERE permission_level = 'view'
ORDER BY document_id ASC;

-- 11. display top 2 documents with highest version number
SELECT TOP 2 *
FROM document
ORDER BY current_version_no DESC;

-- 12. display latest version of Annual Report
SELECT TOP 1 *
FROM document_version
WHERE document_id = 4
ORDER BY version_number DESC;



