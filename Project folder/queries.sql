-- ================== DATABASE SETUP ==================
DROP DATABASE IF EXISTS online_course_system;
CREATE DATABASE online_course_system;
USE online_course_system;
SHOW TABLES;
-- ================== TABLES ==================

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    role ENUM('Student','Instructor','Admin') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE courses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    description TEXT,
    video_url TEXT,
    instructor_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (instructor_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE modules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    title VARCHAR(100) NOT NULL,
    video_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);
CREATE TABLE video_progress (
    user_id INT,
    module_id INT,
    progress INT,
    PRIMARY KEY(user_id, module_id)
);
CREATE TABLE video_watch_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    module_id INT,
    last_time INT DEFAULT 0,
    progress INT DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE enrollments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    UNIQUE(user_id, course_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE module_quiz (
    id INT AUTO_INCREMENT PRIMARY KEY,
    module_id INT NOT NULL,
    question TEXT NOT NULL,
    option1 TEXT,
    option2 TEXT,
    option3 TEXT,
    option4 TEXT,
    answer INT NOT NULL,
    FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE
);

CREATE TABLE scores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    score INT DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);
ALTER TABLE scores ADD UNIQUE(user_id, course_id);
CREATE TABLE progress (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    progress INT DEFAULT 0,
    completed BOOLEAN DEFAULT FALSE,
    UNIQUE(user_id, course_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);
CREATE TABLE video_events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    module_id VARCHAR(50),
    event VARCHAR(50),
    current_time INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE module_completion (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    module_id INT NOT NULL,
    UNIQUE(user_id, module_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE
);
SELECT email, COUNT(*)
FROM users
GROUP BY email
HAVING COUNT(*) > 1;
-- ================== INDEXES ==================
CREATE INDEX idx_user ON enrollments(user_id);
CREATE INDEX idx_course ON enrollments(course_id);
CREATE INDEX idx_progress ON progress(user_id, course_id);
CREATE INDEX idx_module ON modules(course_id);
CREATE INDEX idx_quiz ON module_quiz(module_id);

-- ================== COURSES ==================
INSERT INTO courses (title, description, video_url) VALUES
('Python AI','Learn Python from basics to advanced','https://www.youtube.com/embed/rfscVS0vtbw'),
('Frontend','UI/UX Design and Development','https://www.youtube.com/embed/mU6anWqZJcc'),
('Java','Object-Oriented Programming in Java','https://www.youtube.com/embed/grEKMHGYyns'),
('DSA','Data Structures & Algorithms','https://www.youtube.com/embed/RBSGKlAvoiM'),
('ML','Machine Learning Fundamentals','https://www.youtube.com/embed/GwIo3gDZCVQ');

-- ================== MODULES ==================
INSERT INTO modules (course_id, title, video_url) VALUES
(1,'Python Basics','https://www.youtube.com/embed/rfscVS0vtbw'),
(1,'Data Types','https://www.youtube.com/embed/khKv-8q7YmY'),
(1,'Loops & Conditionals','https://www.youtube.com/embed/6iF8Xb7Z3wQ'),
(1,'Functions & Modules','https://www.youtube.com/embed/HGOBQPFzWKo'),
(1,'File Handling','https://www.youtube.com/embed/1pxeI3b1l8U'),

(2,'HTML Basics','https://www.youtube.com/embed/mU6anWqZJcc'),
(2,'CSS Basics','https://www.youtube.com/embed/yfoY53QXEnI'),
(2,'JavaScript Basics','https://www.youtube.com/embed/hdI2bqOjy3c'),
(2,'DOM Manipulation','https://www.youtube.com/embed/0ik6X4DJKCc'),
(2,'Responsive Design','https://www.youtube.com/embed/srvUrASNj0s'),

(3,'Java Basics','https://www.youtube.com/embed/grEKMHGYyns'),
(3,'OOP Concepts','https://www.youtube.com/embed/3u1fu6f8Hto'),
(3,'Exceptions','https://www.youtube.com/embed/2jH7O2vO5X0'),
(3,'Collections','https://www.youtube.com/embed/5u04LzFXxz0'),
(3,'File IO','https://www.youtube.com/embed/dA9E0DQ7BQY'),

(4,'Arrays','https://www.youtube.com/embed/4mLu2P7iWn4'),
(4,'Linked Lists','https://www.youtube.com/embed/1N8q0h3hCkY'),
(4,'Stacks & Queues','https://www.youtube.com/embed/wjI1WNcIntg'),
(4,'Trees','https://www.youtube.com/embed/oSWTXtMglKE'),
(4,'Graphs','https://www.youtube.com/embed/tWVWeAqZ0WU'),

(5,'ML Basics','https://www.youtube.com/embed/GwIo3gDZCVQ'),
(5,'Supervised Learning','https://www.youtube.com/embed/7eh4d6sabA0'),
(5,'Unsupervised Learning','https://www.youtube.com/embed/8z1R1gXW0mE'),
(5,'Regression','https://www.youtube.com/embed/nk2CQITm_eo'),
(5,'Classification','https://www.youtube.com/embed/zM4VZR0px8E');

-- ================== MODULE QUIZZES ==================
-- Python Module 1
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(1,'Which keyword defines a function?','func','def','function','define',2),
(1,'How to print in Python?','echo','console.log','print()','printf',3),
(1,'Which symbol is used for comments?','#','//','/*','$',1),
(1,'Which is an integer?','5','"5"','True','None',1),
(1,'Python is?','Compiled','Interpreted','Binary','Assembly',2);

-- Python Module 2
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(2,'Which stores unique values?','List','Tuple','Set','Dict',3),
(2,'Mutable type?','Tuple','List','String','Int',2),
(2,'Immutable type?','Tuple','List','Dict','Set',1),
(2,'Boolean values in Python?','True/False','Yes/No','1/0','T/F',1),
(2,'Python sequences?','List, Tuple','Dict, Set','Int, Float','All',1);

-- Python Module 3
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(3,'Loop that runs known times?','for','while','do-while','loop',1),
(3,'Loop that runs unknown times?','for','while','repeat','loop',2),
(3,'If statement syntax?','if condition:','if(){}','if condition then','all',1),
(3,'Else block usage?','Optional','Mandatory','Never','Always',1),
(3,'Break keyword?','Exit loop','Pause loop','Skip iteration','None',1);

-- Python Module 4
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(4,'How to import a module?','import module','include module','require module','load module',1),
(4,'Define function syntax?','def func():','function func()','func:','func()',1),
(4,'Return keyword?','return value','yield value','break','pass',1),
(4,'Default function arguments?','Optional','Mandatory','Invalid','All',1),
(4,'Lambda function symbol?','lambda','def','func','=>',1);

-- Python Module 5
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(5,'Open file for reading?','open(file,"r")','open(file,"w")','open(file,"a")','file.open()',1),
(5,'Write to file?','write()','print()','output()','add()',1),
(5,'Close a file?','close()','exit()','end()','done()',1),
(5,'Read all lines?','readlines()','read()','readline()','all()',1),
(5,'File modes?','r,w,a','r,r+,w','x,y,z','all',1);

-- ================== Frontend Module Quizzes ==================
-- Module 6 HTML Basics
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(6,'HTML stands for?','Hyper Text Markup Language','Home Tool Markup Language','Hyperlinks','None',1),
(6,'Tag for paragraph?','<p>','<div>','<h1>','<span>',1),
(6,'Tag for link?','<a>','<link>','<href>','<url>',1),
(6,'Bold text tag?','<b>','<strong>','<i>','Both 1 & 2',4),
(6,'HTML file extension?','.html','.htm','.txt','.php',1);

-- Module 7 CSS Basics
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(7,'CSS stands for?','Cascading Style Sheets','Computer Style Sheets','Creative Style Sheets','None',1),
(7,'Property for color?','color','background','font','text',1),
(7,'Change font size?','font-size','text-size','size','font',1),
(7,'Center text?','text-align:center','align:center','center{text}','all',1),
(7,'CSS class prefix?','.','-','#','*',1);

-- Module 8 JavaScript Basics
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(8,'JS runs on?','Server','Browser','DB','None',2),
(8,'Declare variable in JS?','var','let','const','All',4),
(8,'Function declaration?','function f(){}','func f(){}','define f(){}','f(){}, all',1),
(8,'Array in JS?','[]','()','{}','<>',1),
(8,'DOM manipulation method?','getElementById','getById','select','query',1);

-- Module 9 DOM Manipulation
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(9,'DOM stands for?','Document Object Model','Data Object','None','Wrong',1),
(9,'Event bubbling means?','Upward propagation','Downward','None','Stop',1),
(9,'Change element text?','innerText','innerHTML','textContent','All',4),
(9,'Select element by id?','getElementById','querySelector','Both','None',3),
(9,'Add event listener?','addEventListener','attachEvent','onClick','All',1);

-- Module 10 Responsive Design
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(10,'Best for responsive UI?','Flexbox','Tables','Frames','XML',1),
(10,'CSS media queries?','@media','@query','@style','None',1),
(10,'Mobile-first design?','Recommended','Not needed','Optional','All',1),
(10,'CSS grid property?','grid-template','grid-layout','grid-area','All',1),
(10,'Flexbox main property?','justify-content','align-items','flex-direction','All',4);

-- ================== Java Module Quizzes ==================
-- Module 11 Java Basics
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(11,'Which is the correct way to declare main method?','public static void main(String[] args)','void main(String[] args)','public void main()','static void main(String args)',1),
(11,'Java is platform independent because?','It uses JVM','It uses compiler','It uses interpreter','All of the above',1),
(11,'Default value of int?','0','1','null','undefined',1),
(11,'Which keyword is used to inherit a class?','implements','extends','inherits','super',2),
(11,'Which operator is for equality?','==','!=','>=','<=',1);

-- Module 12 OOP Concepts
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(12,'OOP pillar?','Encapsulation','Inheritance','Polymorphism','Abstraction',1),
(12,'Polymorphism means?','Many forms','Single form','None','All',1),
(12,'Inheritance allows?','Code reuse','Variable reuse','Function reuse','All',1),
(12,'Abstract class cannot?','Be instantiated','Have methods','Have variables','None',1),
(12,'Interface defines?','Methods','Variables','Both','None',1);

-- ================== Java Module Quizzes (Modules 13–15) ==================
-- Module 13 Exceptions
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(13,'Checked exceptions need?','Try-Catch','Nothing','Optional','Ignore',1),
(13,'Unchecked exceptions?','Runtime','Compile','Error','All',1),
(13,'Throw keyword usage?','To throw exception','To catch','To ignore','All',1),
(13,'Finally block runs?','Always','Sometimes','Never','Optional',1),
(13,'Exception superclass?','Throwable','Error','Exception','All',1);

-- Module 14 Collections
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(14,'ArrayList default capacity?','10','5','15','20',1),
(14,'HashMap stores?','Key-Value','Only Key','Only Value','None',1),
(14,'Set allows duplicates?','No','Yes','Sometimes','All',1),
(14,'Queue FIFO?','True','False','Depends','All',1),
(14,'Iterator usage?','Traversal','Modify','Delete','All',1);

-- Module 15 File IO
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(15,'Read file line by line?','BufferedReader','Scanner','FileReader','All',4),
(15,'Write to file?','FileWriter','PrintWriter','Both','None',3),
(15,'Close file stream?','Always','Optional','Never','Sometimes',1),
(15,'File exists check?','exists()','isFile()','check()','None',1),
(15,'File path separator?','/','\\','Depends OS','All',3);

-- ================== DSA Module Quizzes (Modules 16–20) ==================
-- Module 16 Arrays
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(16,'Array indexing starts at?','0','1','Depends','All',1),
(16,'Insert at index?','O(n)','O(1)','O(log n)','O(n^2)',1),
(16,'Delete element complexity?','O(n)','O(1)','O(log n)','O(n^2)',1),
(16,'Search element complexity?','O(n)','O(1)','O(log n)','O(n log n)',1),
(16,'Array is?','Fixed size','Dynamic','Both','Depends',1);

-- Module 17 Linked Lists
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(17,'Linked list node points to?','Next','Previous','Both','None',3),
(17,'Singly linked list?','Next only','Prev only','Both','None',1),
(17,'Doubly linked list?','Next & Prev','Only Next','Only Prev','None',1),
(17,'Insert at head?','O(1)','O(n)','O(log n)','O(n^2)',1),
(17,'Delete node complexity?','O(1)','O(n)','O(log n)','Depends',2);

-- Module 18 Stacks & Queues
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(18,'Stack uses?','LIFO','FIFO','Both','None',1),
(18,'Queue uses?','FIFO','LIFO','Both','None',1),
(18,'Push operation adds?','Top','Bottom','Middle','All',1),
(18,'Pop operation removes?','Top','Bottom','Middle','All',1),
(18,'Queue enqueue?','Add rear','Add front','Remove rear','All',1);

-- Module 19 Trees
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(19,'Tree root node?','Top node','Leaf','Child','None',1),
(19,'Binary tree max children?','2','1','3','Any',1),
(19,'Height of tree?','Longest path from root','Shortest path','Number of nodes','All',1),
(19,'Leaf node?','No children','Has children','Root','None',1),
(19,'Traversal Inorder?','Left-Root-Right','Root-Left-Right','Right-Root-Left','All',1);

-- Module 20 Graphs
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(20,'Graph cycle means?','Loop','Tree','None','All',1),
(20,'Directed graph edges?','One-way','Two-way','Both','None',1),
(20,'Weighted graph?','Edges have weights','Edges no weight','Both','None',1),
(20,'DFS stands for?','Depth First Search','Direct First Search','Distance FS','All',1),
(20,'BFS stands for?','Breadth First Search','Binary First Search','Basic FS','All',1);

-- ================== ML Module Quizzes (Modules 21–25) ==================
-- Module 21 ML Basics
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(21,'ML is part of?','AI','DB','OS','None',1),
(21,'Supervised learning uses?','Labels','No labels','Both','None',1),
(21,'Unsupervised learning?','No labels','Labels','Both','None',1),
(21,'Model training?','Learn patterns','Test data','Validate','None',1),
(21,'Prediction?','Output','Input','Both','None',1);

-- Module 22 Supervised Learning
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(22,'Labelled data used?','Yes','No','Sometimes','All',1),
(22,'Classification type?','Discrete','Continuous','Both','None',1),
(22,'Regression type?','Continuous','Discrete','Both','None',1),
(22,'Accuracy metric?','Correct predictions','Time','Memory','All',1),
(22,'Overfitting means?','Too complex','Too simple','Good','None',1);

-- Module 23 Unsupervised Learning
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(23,'Clustering algorithm?','K-Means','Linear Regression','Decision Tree','All',1),
(23,'Dimensionality reduction?','PCA','SVM','KNN','All',1),
(23,'Labels needed?','No','Yes','Sometimes','All',1),
(23,'Anomaly detection?','Yes','No','Sometimes','All',1),
(23,'Common algorithm?','K-Means','PCA','DBSCAN','All',3);

-- Module 24 Regression
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(24,'Regression predicts?','Continuous values','Discrete values','Both','None',1),
(24,'Linear regression line?','y=mx+c','x=y+c','y=cx','All',1),
(24,'Dependent variable?','y','x','Both','None',1),
(24,'Independent variable?','x','y','Both','None',1),
(24,'Error metric?','MSE','Accuracy','Recall','F1',1);

-- Module 25 Classification
INSERT INTO module_quiz (module_id, question, option1, option2, option3, option4, answer) VALUES
(25,'Classification predicts?','Category','Value','Both','None',1),
(25,'Decision Tree used?','Yes','No','Sometimes','All',1),
(25,'Logistic Regression?','Yes','No','Sometimes','All',1),
(25,'Random Forest?','Yes','No','Sometimes','All',1),
(25,'Confusion Matrix?','Yes','No','Maybe','None',1);

-- ================== ANALYTICS QUERIES ==================
SELECT *
FROM (
    SELECT 
        u.name AS student_name,
        c.id AS course_id,
        c.title AS course_title,
        AVG(p.progress) AS avg_progress,
        RANK() OVER (PARTITION BY c.id ORDER BY AVG(p.progress) DESC) AS rank_position
    FROM users u
    JOIN progress p ON u.id = p.user_id
    JOIN courses c ON c.id = p.course_id
    GROUP BY u.name, c.id, c.title
) ranked
WHERE rank_position <= 3;

SELECT u.name, c.title
FROM users u
JOIN enrollments e ON u.id = e.user_id
JOIN courses c ON c.id = e.course_id;

SELECT u.name, c.title, s.score
FROM users u
JOIN scores s ON u.id = s.user_id
JOIN courses c ON c.id = s.course_id;

SELECT u.name, c.title, AVG(p.progress)
FROM users u
JOIN progress p ON u.id = p.user_id
JOIN courses c ON c.id = p.course_id
GROUP BY u.name, c.title;

SELECT 
    u.name, 
    c.title,
    RANK() OVER (PARTITION BY c.id ORDER BY AVG(p.progress) DESC) AS rank_in_course
FROM users u
JOIN progress p ON u.id = p.user_id
JOIN courses c ON c.id = p.course_id
GROUP BY u.id, u.name, c.id, c.title;



