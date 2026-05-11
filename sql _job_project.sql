create database job_matching_system;
use job_matching_system;

## create tables users,companies,jobs,applications

create table Users(user_id int primary key auto_increment,
				   name varchar(50),
                   email varchar(100),
                   skills varchar(200),
                   experience int,
                   Location varchar(50));
                   
create table Companies(companies_id int primary key auto_increment,
					   company_name varchar(100),
					    location varchar(50));
                        
create table Jobs(job_id int primary key auto_increment,
				  companies_id int ,
                  job_role varchar(50),
                  required_skill varchar(200),
                  min_exp int,
                  foreign key (companies_id)
                  references companies(companies_id));
                  
create table Application(app_id int primary key auto_increment,
                          user_id int,
                          job_id int,
                          apply_date datetime,
                          foreign key(user_id) references Users(user_id),
                          foreign key(job_id) references Jobs(job_id));
                          
## insert data in table

insert into Users(name,email,skills,experience,location) values ('Rahul','rahul10@gmail.com','Java,SQL',2,'pune'),
                                                                ('priya','priya20@gmail.com','Python,SQL',4,'Mumbai'),
                                                                ('Radha','radha30@gmail.com','jira,SQL',1,'pune');
                                                                
insert into Companies(company_name,location) values ('TCS','Pune'),
                                                    ('Infosys','Bangalore'),
                                                    ('Wipro','Mumbai');
                                                    
INSERT INTO Jobs (companies_id, job_role, required_skill , min_exp) VALUES (1, 'SQL Developer', 'SQL', 2),
                                                                         (2, 'Backend Developer', 'Python', 3),
                                                                         (3, 'Java Developer', 'Java', 5);
                                                                         
SELECT u.name, j.job_role, c.company_name
FROM Applications a
JOIN Users u ON a.user_id = u.user_id
JOIN Jobs j ON a.job_id = j.job_id
JOIN Companies c ON j.companies_id = c.companies_id;

SELECT u.name, j.job_role,
CASE 
  WHEN u.skills LIKE CONCAT('%', j.required_skill, '%') THEN 'Good Match'
  ELSE 'Low Match'
END AS match_status
FROM Users u
JOIN Jobs j;

DELIMITER //

CREATE PROCEDURE ApplyJob(IN uid INT, IN jid INT)
BEGIN
  INSERT INTO Applications(user_id, job_id, apply_date)
  VALUES(uid, jid, NOW());
END //

DELIMITER ;


CALL ApplyJob(1,1);

DELIMITER //

CREATE TRIGGER prevent_duplicate
BEFORE INSERT ON Application
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM Application 
    WHERE user_id = NEW.user_id 
    AND job_id = NEW.job_id
  ) THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Already Applied';
  END IF;
END //

DELIMITER ;

CALL ApplyJob(1,1);
CALL ApplyJob(1,1); 

SHOW TABLES;

SELECT user_id, COUNT(*) as total
FROM Applications
GROUP BY user_id
ORDER BY total DESC;

SELECT c.company_name, COUNT(a.app_id)
FROM Companies c
JOIN Jobs j ON c.Companies_id = j.Companies_id
JOIN Applications a ON j.job_id = a.job_id
GROUP BY c.company_name;

CREATE VIEW top_candidates AS
SELECT user_id, COUNT(*) as total
FROM Applications
GROUP BY user_id;

CREATE INDEX idx_user ON Applications(user_id);