/*
You are given a table containing match information from a tournament.
Each record represents a match between two teams and the winner of that match.

Write a SQL query to generate a points table that shows for each team:

Matches played

Wins

Losses

Points (2 points per win)

📂 Table Structure

create table icc_world_cup
(
    team_1 varchar(20),
    team_2 varchar(20),
    winner varchar(20)
);
*/

create table icc_world_cup
(
Team_1 Varchar(20),
Team_2 Varchar(20),
Winner Varchar(20)
);
INSERT INTO icc_world_cup values('India','SL','India');
INSERT INTO icc_world_cup values('SL','Aus','Aus');
INSERT INTO icc_world_cup values('SA','Eng','Eng');
INSERT INTO icc_world_cup values('Eng','NZ','NZ');
INSERT INTO icc_world_cup values('Aus','India','India');

select * from icc_world_cup;


-- My solution:

select team,
		count(team) as matches_played,
		sum(win_count) as matches_won,
		count(team) - sum(win_count) as matches_loss
from (
select team_1 as team, 
		case when team_1= winner then 1 else 0 end as win_count
		
from icc_world_cup 
union all 
select 
team_2 as team, 
case when team_2 = winner then 1 else 0 end as win_count
from icc_world_cup
) as temp1
group by temp1.team


-- Gemini Solution
SELECT 
    team,
    COUNT(*) AS matches_played,
    SUM(CASE WHEN team = winner THEN 1 ELSE 0 END) AS matches_won,
    COUNT(*) - SUM(CASE WHEN team = winner THEN 1 ELSE 0 END) AS matches_loss
FROM icc_world_cup
CROSS JOIN LATERAL (VALUES (team_1), (team_2)) AS t(team)
GROUP BY team;