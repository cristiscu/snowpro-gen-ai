-- customer --> orders (1-n) --> lineitem (1-n)
-- https://docs.snowflake.com/en/user-guide/sample-data-tpch
use SNOWFLAKE_SAMPLE_DATA.TPCH_SF1;

-- top 10 customers with most number of orders
select c_name, count(o_orderkey) as tot
from customer
join orders on o_custkey = c_custkey
group by c_name
order by tot desc
limit 10;

-- top 10 customers with most total sold
select c_name, sum(o_totalprice) as tot
from customer
join orders on o_custkey = c_custkey
group by c_name
order by tot desc
limit 10;

-- top 10 customers that ordered most items
select c_name, count(l_partkey) as tot
from customer
join orders on o_custkey = c_custkey
join lineitem on o_orderkey = l_orderkey
group by c_name
order by tot desc
limit 10;

-- total sales per year
select year(o_orderdate) as y, sum(o_totalprice) as tot
from orders
group by y
order by y;
