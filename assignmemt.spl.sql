-- ============================================
-- 1. Create Tables
-- ============================================

-- Projects Table
CREATE TABLE Projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(50),
    start_date DATE,
    end_date DATE,
    budget DECIMAL(12,2),
    manager VARCHAR(50)
);

-- Tasks Table
CREATE TABLE Tasks (
    task_id INT PRIMARY KEY,
    project_id INT,
    task_name VARCHAR(50),
    assigned_to VARCHAR(50),
    due_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (project_id) REFERENCES Projects(project_id)
);

-- Teams Table
CREATE TABLE Teams (
    team_id INT PRIMARY KEY,
    team_name VARCHAR(50),
    team_lead VARCHAR(50),
    members_count INT,
    department VARCHAR(50)
);

-- Additional Table: Model_Training
CREATE TABLE Model_Training (
    training_id INT PRIMARY KEY,
    project_id INT,
    model_name VARCHAR(50),
    accuracy DECIMAL(5,2),
    training_date DATE,
    FOREIGN KEY (project_id) REFERENCES Projects(project_id)
);

-- Additional Table: Data_Sets
CREATE TABLE Data_Sets (
    dataset_id INT PRIMARY KEY,
    project_id INT,
    dataset_name VARCHAR(50),
    size_gb DECIMAL(10,2),
    last_updated DATE,
    FOREIGN KEY (project_id) REFERENCES Projects(project_id)
);

-- ============================================
-- 2. Insert Sample Data
-- ============================================

-- Projects
INSERT INTO Projects VALUES
(1, 'AI Chatbot', '2025-08-01', '2025-12-01', 50000, 'Alice'),
(2, 'Website Redesign', '2025-07-15', '2025-10-30', 30000, 'Bob'),
(3, 'Data Analysis Tool', '2025-09-01', '2025-11-30', 45000, 'Charlie'),
(4, 'Mobile App', '2025-06-10', '2025-09-20', 20000, 'David'),
(5, 'Cloud Migration', '2025-08-15', '2025-12-31', 60000, 'Eva');

-- Tasks
INSERT INTO Tasks VALUES
(101, 1, 'Collect Data', 'John', '2025-08-15', 'Completed'),
(102, 1, 'Train Model', 'Sara', '2025-09-01', 'In Progress'),
(103, 2, 'Design UI', 'Mike', '2025-08-25', 'Completed'),
(104, 2, 'Implement Backend', 'John', '2025-09-05', 'In Progress'),
(105, 3, 'Data Cleaning', 'Sara', '2025-09-10', 'Completed'),
(106, 3, 'Visualization', 'Mike', '2025-09-20', 'Not Started'),
(107, 4, 'Prototype App', 'John', '2025-07-30', 'Completed'),
(108, 4, 'Testing', 'Sara', '2025-08-15', 'In Progress'),
(109, 5, 'Setup Cloud', 'Mike', '2025-09-10', 'Not Started'),
(110, 5, 'Migration', 'Eva', '2025-09-30', 'In Progress');

-- Teams
INSERT INTO Teams VALUES
(1, 'AI Team', 'Alice', 5, 'AI'),
(2, 'Web Team', 'Bob', 4, 'Web'),
(3, 'Data Team', 'Charlie', 3, 'Data');

-- Model_Training
INSERT INTO Model_Training VALUES
(201, 1, 'GPT-5 Mini', 92.5, '2025-08-20'),
(202, 1, 'BERT AI', 88.3, '2025-08-25'),
(203, 3, 'DecisionTree', 85.0, '2025-09-01'),
(204, 3, 'RandomForest', 89.2, '2025-09-05'),
(205, 5, 'CloudPredict', 90.0, '2025-08-28');

-- Data_Sets
INSERT INTO Data_Sets VALUES
(301, 1, 'ChatData', 12.5, '2025-08-22'),
(302, 2, 'WebLogs', 8.0, '2025-08-15'),
(303, 3, 'SalesData', 15.0, '2025-08-30'),
(304, 4, 'AppUsage', 9.5, '2025-08-25'),
(305, 5, 'CloudMetrics', 20.0, '2025-08-28');

-- ============================================
-- 3. Queries
-- ============================================

-- 3.1 Using CTE: Projects with total and completed tasks
WITH TaskSummary AS (
    SELECT project_id,
           COUNT(*) AS total_tasks,
           SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS completed_tasks
    FROM Tasks
    GROUP BY project_id
)
SELECT p.project_name, t.total_tasks, t.completed_tasks
FROM Projects p
JOIN TaskSummary t ON p.project_id = t.project_id;

-- 3.2 Top 2 team members with highest tasks assigned
WITH TaskCount AS (
    SELECT assigned_to, COUNT(*) AS task_count
    FROM Tasks
    GROUP BY assigned_to
)
SELECT assigned_to, task_count
FROM (
    SELECT assigned_to, task_count,
           RANK() OVER (ORDER BY task_count DESC) AS rnk
    FROM TaskCount
) AS ranked
WHERE rnk <= 2;

-- 3.3 Tasks with due_date earlier than project average
SELECT *
FROM Tasks t1
WHERE t1.due_date < (
    SELECT AVG(t2.due_date)
    FROM Tasks t2
    WHERE t2.project_id = t1.project_id
);

-- 3.4 Project(s) with maximum budget
SELECT *
FROM Projects
WHERE budget = (SELECT MAX(budget) FROM Projects);

-- 3.5 Percentage of completed tasks per project
SELECT p.project_name,
       ROUND(100.0 * SUM(CASE WHEN t.status='Completed' THEN 1 ELSE 0 END)/COUNT(*),2) AS completed_percentage
FROM Projects p
LEFT JOIN Tasks t ON p.project_id = t.project_id
GROUP BY p.project_name;

-- 3.6 Tasks with count of tasks per person using window function
SELECT task_name, assigned_to,
       COUNT(*) OVER (PARTITION BY assigned_to) AS tasks_per_person
FROM Tasks
ORDER BY assigned_to;

-- 3.7 Tasks assigned to team leads, not completed, due in next 15 days
SELECT t.*
FROM Tasks t
JOIN Teams tm ON t.assigned_to = tm.team_lead
WHERE t.status <> 'Completed'
  AND t.due_date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '15' DAY;

-- 3.8 Projects with no tasks assigned
SELECT *
FROM Projects p
WHERE NOT EXISTS (
    SELECT 1 FROM Tasks t WHERE t.project_id = p.project_id
);

-- 3.9 Best AI model per project (highest accuracy)
SELECT mt.project_id, p.project_name, mt.model_name, mt.accuracy
FROM Model_Training mt
JOIN Projects p ON mt.project_id = p.project_id
WHERE mt.accuracy = (
    SELECT MAX(accuracy)
    FROM Model_Training
    WHERE project_id = mt.project_id
);

-- 3.10 Projects with datasets >10GB and updated in last 30 days
SELECT DISTINCT p.project_id, p.project_name, ds.dataset_name, ds.size_gb, ds.last_updated
FROM Projects p
JOIN Data_Sets ds ON p.project_id = ds.project_id
WHERE ds.size_gb > 10
  AND ds.last_updated >= CURRENT_DATE - INTERVAL '30' DAY;
