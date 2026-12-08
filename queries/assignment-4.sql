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

    -- Task 02
SELECT
    d.Code AS [DeptCode],
    d.Name AS [Department],
    c.Code AS [CourseCode],
    COALESCE(c.Title, N'No Courses Available') AS [Course]
FROM [academic].[Departments] AS d
LEFT JOIN [academic].[Courses] AS c
    ON d.Id = c.DepartmentId
ORDER BY
    d.Name ASC,
    c.Title ASC;

    -- Task 03
SELECT
    sp.StudentNumber AS [StudentNo],
    u.FirstName + N' ' + u.LastName AS [FullName],
    u.Email AS [Email],
    COALESCE(u.PhoneNumber, N'Not Provided') AS [Phone],
    sp.AdmissionDate AS [Admitted],
    DATEDIFF(DAY, sp.AdmissionDate, CONVERT(date, SYSUTCDATETIME())) AS [DaysSinceAdmission],
    sp.CurrentGpa AS [GPA]
FROM [identity].[StudentProfiles] AS sp
INNER JOIN [identity].[Users] AS u
    ON sp.UserId = u.Id
ORDER BY
    sp.AdmissionDate DESC,
    sp.StudentNumber ASC;

    
-- Task 04
SELECT
    c.Code AS [Code],
    c.Title AS [Course],
    c.CreditHours AS [CreditHours],
    c.Price AS [Price]
FROM [academic].[Courses] AS c
WHERE
    c.IsActive = 1
    AND NOT EXISTS
    (
        SELECT 1
        FROM [content].[CourseModules] AS cm
        WHERE cm.CourseId = c.Id
    )
ORDER BY
    c.CreditHours DESC,
    c.Title ASC;

    
-- Task 05
SELECT
    sp.StudentNumber AS [StudentNo],
    i.InvoiceNumber AS [Invoice],
    i.TotalAmount AS [Total],
    i.PaidAmount AS [Paid],
    i.TotalAmount - i.PaidAmount AS [Remaining],
    i.DueAtUtc AS [DueUTC],
    DATEDIFF(
        DAY,
        CONVERT(date, SYSUTCDATETIME()),
        i.DueAtUtc
    ) AS [DaysUntilDue]
FROM [finance].[Invoices] AS i
INNER JOIN [identity].[StudentProfiles] AS sp
    ON i.StudentId = sp.Id
WHERE
    i.PaidAmount < i.TotalAmount
ORDER BY
    [Remaining] DESC,
    i.InvoiceNumber ASC;


    
-- Task 06
SELECT
    i.InvoiceNumber AS [Invoice],
    i.TotalAmount AS [InvoiceTotal],
    COALESCE(p.Amount, 0.00) AS [Payment],
    p.PaidAtUtc AS [PaidAtUTC],
    CASE
        WHEN p.Id IS NULL THEN N'No Qualifying Payment'
        ELSE N'Payment Recorded'
    END AS [Status]
FROM [finance].[Invoices] AS i
LEFT JOIN [finance].[Payments] AS p
    ON i.Id = p.InvoiceId
    AND p.Amount >= 500
ORDER BY
    i.InvoiceNumber ASC,
    p.PaidAtUtc DESC;

    
-- Task 07
SELECT
    c.Title AS [Course],
    c.Code + '-' + s.SectionCode AS [Section],
    t.Name AS [Term],
    s.Capacity AS [Seats],
    DATEDIFF(DAY, t.StartDate, t.EndDate) AS [TermLengthDays]
FROM [delivery].[Sections] AS s
INNER JOIN [academic].[Courses] AS c
    ON s.CourseId = c.Id
INNER JOIN [delivery].[AcademicTerms] AS t
    ON s.TermId = t.Id
WHERE
    c.IsActive = 1
ORDER BY
    t.StartDate DESC,
    s.SectionCode ASC;


-- Task 08
SELECT
    sp.StudentNumber AS [StudentNo],
    u.FirstName + N' ' + u.LastName AS [FullName],
    s.SectionCode AS [Section],
    e.EnrolledAtUtc AS [EnrolledAtUTC],
    e.FinalScore AS [FinalScore],
    CASE
        WHEN e.FinalGrade IS NULL THEN 'Pending'
        ELSE e.FinalGrade
    END AS [Grade]
FROM [delivery].[Enrollments] AS e
INNER JOIN [identity].[StudentProfiles] AS sp
    ON e.StudentId = sp.Id
INNER JOIN [identity].[Users] AS u
    ON sp.UserId = u.Id
INNER JOIN [delivery].[Sections] AS s
    ON e.SectionId = s.Id
ORDER BY
    e.FinalScore DESC,
    sp.StudentNumber ASC;


    -- Task 09
SELECT
    c.Title AS [Course],
    cm.Title AS [Module],
    l.Title AS [Lesson],
    COALESCE(l.EstimatedMinutes, 0) AS [Minutes],
    CASE
        WHEN cm.Id IS NULL THEN 'Module Missing'
        WHEN l.Id IS NULL THEN 'Lesson Missing'
        WHEN l.IsPublished = 0 THEN 'Draft'
        ELSE 'Ready'
    END AS [Status]
FROM [academic].[Courses] AS c
LEFT JOIN [content].[CourseModules] AS cm
    ON c.Id = cm.CourseId
LEFT JOIN [content].[Lessons] AS l
    ON cm.Id = l.ModuleId
ORDER BY
    c.Title ASC,
    cm.SortOrder ASC,
    l.SortOrder ASC;

    -- Task 10
SELECT
    ip.EmployeeNumber AS [EmployeeNo],
    u.FirstName + N' ' + u.LastName AS [Instructor],
    ip.AcademicTitle AS [Title],
    c.Title AS [Course],
    s.SectionCode AS [Section],
    DATEDIFF(
        MONTH,
        ip.HireDate,
        CONVERT(date, SYSUTCDATETIME())
    ) AS [MonthsOfService],
    CASE
        WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
        ELSE 'Supporting Instructor'
    END AS [Responsibility]
FROM [delivery].[SectionInstructors] AS si
INNER JOIN [identity].[InstructorProfiles] AS ip
    ON si.InstructorId = ip.Id
INNER JOIN [identity].[Users] AS u
    ON ip.UserId = u.Id
INNER JOIN [delivery].[Sections] AS s
    ON si.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
    ON s.CourseId = c.Id
ORDER BY
    ip.HireDate ASC,
    u.FirstName + N' ' + u.LastName ASC;


    -- Task 11
SELECT
    sp.StudentNumber AS [StudentNo],
    u.FirstName + N' ' + u.LastName AS [Name],
    c.Code AS [Code],
    c.Title AS [Course],
    s.SectionCode AS [Section],
    c.PassingScore AS [PassMark],
    e.FinalScore AS [Score],
    e.FinalScore - c.PassingScore AS [Difference],
    CASE
        WHEN e.FinalScore IS NULL THEN 'Pending'
        WHEN e.FinalScore >= c.PassingScore THEN 'Passed'
        ELSE 'Failed'
    END AS [Result]
FROM [delivery].[Enrollments] AS e
INNER JOIN [identity].[StudentProfiles] AS sp
    ON e.StudentId = sp.Id
INNER JOIN [identity].[Users] AS u
    ON sp.UserId = u.Id
INNER JOIN [delivery].[Sections] AS s
    ON e.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
    ON s.CourseId = c.Id
ORDER BY
    c.Title ASC,
    e.FinalScore DESC;

-- Task 12
SELECT
    c.Title AS [Course],
    s.SectionCode AS [Section],
    s.Capacity AS [Capacity],
    COUNT(es.Id) AS [SeatsTaken],
    s.Capacity - COUNT(es.Id) AS [SeatsLeft],
   CAST(
    100.0 * COUNT(es.Id) / NULLIF(s.Capacity, 0)
    AS DECIMAL(10, 2)
) AS [OccupancyPercent]
FROM [delivery].[Sections] AS s
INNER JOIN [academic].[Courses] AS c
    ON s.CourseId = c.Id
LEFT JOIN [delivery].[Enrollments] AS e
    ON s.Id = e.SectionId
LEFT JOIN [ref].[EnrollmentStatuses] AS es
    ON e.EnrollmentStatusId = es.Id
    AND es.CountsTowardCapacity = 1
WHERE
    c.IsActive = 1
GROUP BY
    c.Title,
    s.SectionCode,
    s.Capacity
HAVING
    COUNT(es.Id) >= 20
ORDER BY
    [OccupancyPercent] DESC,
    s.SectionCode ASC;

-- Task 13
SELECT
    c.Code AS [Code],
    c.Title AS [Course],
    COUNT(e.FinalScore) AS [Graded],
    MAX(e.FinalScore) AS [Highest],
    MIN(e.FinalScore) AS [Lowest],
    CAST(AVG(e.FinalScore) AS DECIMAL(10, 2)) AS [Average],
    SUM(
        CASE
            WHEN e.FinalScore >= c.PassingScore THEN 1
            ELSE 0
        END
    ) AS [Passed],
    SUM(
        CASE
            WHEN e.FinalScore < c.PassingScore THEN 1
            ELSE 0
        END
    ) AS [Failed]
FROM [academic].[Courses] AS c
INNER JOIN [delivery].[Sections] AS s
    ON c.Id = s.CourseId
INNER JOIN [delivery].[Enrollments] AS e
    ON s.Id = e.SectionId
WHERE
    c.IsActive = 1
    AND e.FinalScore IS NOT NULL
GROUP BY
    c.Code,
    c.Title,
    c.PassingScore
HAVING
    COUNT(e.FinalScore) >= 10
    AND AVG(e.FinalScore) >= 85
ORDER BY
    [Average] DESC,
    c.Code ASC;


    -- Task 14
SELECT
    YEAR(e.EnrolledAtUtc) AS [Year],
    MONTH(e.EnrolledAtUtc) AS [MonthNumber],
    DATENAME(MONTH, e.EnrolledAtUtc) AS [Month],
    COUNT(*) AS [Enrollments],
    COUNT(DISTINCT e.StudentId) AS [Students],
    COUNT(DISTINCT c.Id) AS [Courses]
FROM [delivery].[Enrollments] AS e
INNER JOIN [delivery].[Sections] AS s
    ON e.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
    ON s.CourseId = c.Id
WHERE
    e.EnrolledAtUtc >= DATEFROMPARTS(YEAR(SYSUTCDATETIME()), 1, 1)
    AND e.EnrolledAtUtc < DATEFROMPARTS(YEAR(SYSUTCDATETIME()) + 1, 1, 1)
GROUP BY
    YEAR(e.EnrolledAtUtc),
    MONTH(e.EnrolledAtUtc),
    DATENAME(MONTH, e.EnrolledAtUtc)
HAVING
    COUNT(*) >= 20
ORDER BY
    [Year] ASC,
    [MonthNumber] ASC;


    -- Task 15
SELECT
    c.Code AS [Code],
    c.Title AS [Course],
    c.Price AS [Price]
FROM [academic].[Courses] AS c
WHERE
    c.IsActive = 1
    AND c.Price >
    (
        SELECT AVG(c2.Price)
        FROM [academic].[Courses] AS c2
        WHERE c2.IsActive = 1
    )
ORDER BY
    c.Price DESC,
    c.Code ASC;


    -- Task 16
SELECT
    c.Code AS [Code],
    c.Title AS [Course],
    c.CreditHours AS [CreditHours],
    c.Price AS [Price]
FROM [academic].[Courses] AS c
WHERE
    c.IsActive = 1
    AND c.CreditHours IN
    (
        SELECT DISTINCT TOP (2)
            c2.CreditHours
        FROM [academic].[Courses] AS c2
        WHERE
            c2.IsActive = 1
        ORDER BY
            c2.CreditHours DESC
    )
ORDER BY
    c.CreditHours DESC,
    c.Price DESC,
    c.Code ASC;

    -- Task 17
SELECT
    c.Code AS [Code],
    c.Title AS [Course],
    c.CreditHours AS [CreditHours],
    c.Price AS [Price]
FROM [academic].[Courses] AS c
WHERE
    c.IsActive = 1
    AND c.Price =
    (
        SELECT MAX(c2.Price)
        FROM [academic].[Courses] AS c2
        WHERE
            c2.IsActive = 1
            AND c2.Price <
            (
                SELECT MAX(c3.Price)
                FROM [academic].[Courses] AS c3
                WHERE c3.IsActive = 1
            )
    )
ORDER BY
    c.CreditHours DESC,
    c.Title ASC,
    c.Code ASC;


    -- Task 18
SELECT
    d.Name AS [Department],
    c.Title AS [Course],
    c.Code AS [Code],
    c.Price AS [Price]
FROM [academic].[Courses] AS c
INNER JOIN [academic].[Departments] AS d
    ON c.DepartmentId = d.Id
WHERE
    c.IsActive = 1
    AND c.Price =
    (
        SELECT MAX(c2.Price)
        FROM [academic].[Courses] AS c2
        WHERE
            c2.DepartmentId = c.DepartmentId
            AND c2.IsActive = 1
    )
ORDER BY
    d.Name ASC,
    c.Title ASC,
    c.Code ASC;


    -- Task 19
SELECT
    CourseResults.Department AS [Department],
    COUNT(*) AS [GradedCourses],
    CAST(AVG(CourseResults.CourseAverage) AS DECIMAL(10, 2)) AS [DepartmentAverage]
FROM
(
    SELECT
        d.Id AS DepartmentId,
        d.Name AS Department,
        c.Id AS CourseId,
        AVG(e.FinalScore) AS CourseAverage
    FROM [academic].[Departments] AS d
    INNER JOIN [academic].[Courses] AS c
        ON d.Id = c.DepartmentId
    INNER JOIN [delivery].[Sections] AS s
        ON c.Id = s.CourseId
    INNER JOIN [delivery].[Enrollments] AS e
        ON s.Id = e.SectionId
    WHERE
        e.FinalScore IS NOT NULL
    GROUP BY
        d.Id,
        d.Name,
        c.Id
) AS CourseResults
GROUP BY
    CourseResults.DepartmentId,
    CourseResults.Department
ORDER BY
    [DepartmentAverage] DESC,
    [Department] ASC;


    -- Task 20
    -- Developer A: DISTINCT + INNER JOIN
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].[StudentProfiles] AS s
INNER JOIN [delivery].[Enrollments] AS e
    ON e.StudentId = s.Id
ORDER BY
    s.StudentNumber,
    s.Id;

    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

-- Developer B: EXISTS

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    s.Id,
    s.StudentNumber
FROM [identity].[StudentProfiles] AS s
WHERE EXISTS
(
    SELECT 1
    FROM [delivery].[Enrollments] AS e
    WHERE e.StudentId = s.Id
)
ORDER BY
    s.StudentNumber,
    s.Id;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;