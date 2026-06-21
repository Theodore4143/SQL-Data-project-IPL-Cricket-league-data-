use [SQL Case Studies]
select * from iplplayers
-- Q1: Find the total spending on players for each team
select team,sum(price_in_cr) as total_price_in_cr 
from iplplayers
group by team
order by total_price_in_cr desc

-- Q2: Find the top 3 highest paid 'All rounders' across all teams.
select top 3 player,team,price_in_cr as money_paid_in_cr
from iplplayers
where role = 'all-rounder'
order by money_paid_in_cr desc

-- Q3: Find the highest-priced player in each team
with cte_mp as 
(select team,max(price_in_cr) as max_price 
from iplplayers
group by team)

select i.player,i.team,m.max_price 
from iplplayers i
inner join cte_mp m
on i.team = m.team
where i.price_in_cr = m.max_price

-- Q4 Rank players by their price with in each team and list the top 2 for every team
with ranked_players as(
select Player,Team,Price_in_cr,
ROW_NUMBER() over (partition by team order by price_in_cr desc) as playerwithrank
from IPLPlayers
)
select Player,Team,Price_in_cr,playerwithrank
from ranked_players
where playerwithrank<=2
/*Q5 Find the most expensive player from each team, along with the second most expensive player's
name and price*/
with rankedplayer as(
select team,Player,Price_in_cr,
ROW_NUMBER() over(partition by team order by price_in_cr desc) as playerrank
from IPLPlayers
)
select team,
max(case when playerrank=1 then Player end) as mostexpensiveplayer,
max(case when playerrank=1 then Price_in_cr end) as highestprice,
max(case when playerrank=2 then Player end) as secondmostexpensiveplayer,
max(case when playerrank=2 then Price_in_cr end) as secondhighestprice
from rankedplayer
group by team

-- Q6 Calculate the percentage contribution of each plaer's price to their's teams total spending.
select player,team,price_in_cr,
cast(Price_in_cr/sum(price_in_cr) over(partition by team) * 100 as decimal(10,2)) as contribution_percentage
from IPLPlayers

-- Q7 Classify players as 'High','Medium', or 'Low' priced based on the following rules:
-- High: Price > 15cr
-- Medium: Price> Price between 5cr and 15cr
-- Low: Price < 5cr
-- Find the number of players for each bracket
with cte_pb as(
select team,Player,Price_in_cr,
case
    when Price_in_cr>15 then 'High'
	when Price_in_cr between 5 and 15 then 'Medium'
	else 'Low'
end as pricebracket
from IPLPlayers
)
select team,pricebracket,count(*) as totalplayers 
from cte_pb
group by team,pricebracket
order by team,totalplayers

-- Q8 Find the average price for Indian players and compare it with overseas players using a subquery.
select 
      'Indian' as playertype,
(select AVG(price_in_cr) 
from IPLPlayers
where Type like 'Indian%') as avgprice
union all
select
      'Overseas' as plyertype,
(select AVG(price_in_cr) 
from IPLPlayers
where Type like 'Overseas%') as avgprice

-- Q9 Identify players who earn more than the average price of their team.
select * from IPLPlayers
select player,team,price_in_cr from IPLPlayers p
where Price_in_cr>
(select avg(price_in_cr) from IPLPlayers
where team=p.Team)

select AVG(price_in_cr) from IPLPlayers
where Team = 'gujarat titans'

-- Q10 For each role, Find the most expensive player and their price using a correlated subquery.
select player,team,role,price_in_cr
from IPLPlayers p
where Price_in_cr=
(select max(price_in_cr) from IPLPlayers
where role = p.Role)