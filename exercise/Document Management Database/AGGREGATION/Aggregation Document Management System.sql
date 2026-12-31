USE DocumentManagementDB;

-- 1. Count all documents.
SELECT COUNT(*) AS document_count
FROM document;

-- 2. Count documents with versions.
SELECT COUNT(*) AS document_count
FROM document
WHERE current_version_no > 0;

-- 3. Count different document creators.
SELECT COUNT(DISTINCT created_by) AS creator_count
FROM document;

-- 4. Count documents in each folder.
SELECT folder_id, COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count, folder_id;

-- 5. Find minimum, maximum, and average versions.
SELECT
    MIN(current_version_no) AS minimum_version,
    MAX(current_version_no) AS maximum_version
FROM document;

SELECT
    AVG(version_number) AS average_version
FROM document_version;


-- 6. Find document with an average version above 1 
SELECT document_id, 
AVG (CAST(version_number AS DECIMAL (10,2))) AS average_version
FROM document_version
GROUP BY document_id
HAVING AVG(CAST(version_number AS DECIMAL (10,2)))>1;

-- 7. Count versions greater than or equal to 2.
SELECT document_id, COUNT(*) AS version_count
FROM document_version
WHERE version_number >= 2
GROUP BY document_id;


-- 8. Find documents with more than one version.
SELECT document_id, COUNT(*) AS version_count
FROM document_version
GROUP BY document_id
HAVING COUNT(*) > 1;


-- 9. Count documents in each folder and sort descending.
SELECT
    folder_id,
    COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count DESC, folder_id;


-- 10. Compare LEFT JOIN using WHERE and ON.
SELECT f.folder_id, d.title
FROM folder f
LEFT JOIN document d
    ON f.folder_id = d.folder_id
WHERE d.title LIKE 'A%';


-- 11. Find the top two folders by document count.
SELECT TOP 2
    folder_id,
    COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count DESC, folder_id ASC;


-- 12. Use HAVING to filter grouped results.
SELECT
    folder_id,
    COUNT(*) AS document_count
FROM document
GROUP BY folder_id
HAVING COUNT(*) > 0;

