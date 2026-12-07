-- Task 01
SELECT
    c.Code AS [Code],
    c.Title AS [Course Name],
    d.Name AS [Department],
    c.CreditHours AS [Credit Hours],
    c.Price AS [Price]
FROM [academic].[Courses] AS c
INNER JOIN [academic].[Departments] AS d
    ON c.DepartmentId = d.Id
WHERE c.IsActive = 1
ORDER BY
    c.Price DESC,
    c.Code ASC;