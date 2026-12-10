#Basic analysis
#1 Monthly  Cost Analysis
SELECT 
DATE_FORMAT(transaction_date,'%Y-%m') as order_date,
sum(total_cost) as  Monthly_cost
FROM actual_costs
GROUP BY order_date 
ORDER BY  order_date  DESC;

#2  Top  10 Most expensive  resources 
SELECT 
resource_name,
ROUND(SUM(total_cost)) as total_cost_per_resource
FROM actual_costs 
GROUP BY resource_name  
ORDER  BY total_cost_per_resource desc
LIMIT 10 ; 

#3 Cost Contribution %
SELECT
resource_name,
ROUND((sum(total_cost)/(SELECT  SUM(total_cost) FROM actual_costs))*100,
2
)AS cost_dis_perc
FROM actual_costs
GROUP BY resource_name
ORDER BY  cost_dis_perc desc
LIMIT 10;

#4 High Value Transactions
SELECT
total_cost,resource_name
FROM actual_costs
WHERE total_cost  >  10000
ORDER BY total_cost DESC ;
#Count of high value transactions  and  %  of the total costs
SELECT  
(SELECT COUNT(total_cost)  FROM actual_costs WHERE total_cost > 10000 ) as count_high_val,
(SELECT  SUM(total_cost) FROM  actual_costs WHERE total_cost > 10000)/SUM(total_cost)*100 as  percentage_of_total_costs
FROM actual_costs;

#Budget VS Actual costs
SELECT
ac.project_id,
pw.description,
pw.budget_at_completion as budget,
sum(ac.total_cost) as actual_cost,
sum(ac.total_cost)-pw.budget_at_completion as Cost_var
FROM actual_costs  ac
JOIN portfolio_wbs pw  
     ON ac.project_id = pw.project_id
     AND ac.portfolio_wbs = pw.portfolio_wbs
GROUP BY ac.project_id,ac.portfolio_wbs,pw.project_id,pw.portfolio_wbs
;
#Only show when  actual  cost - Budget > 0 and cost percentage
SELECT
ac.project_id,pw.description,
sum(ac.total_cost)-pw.budget_at_completion as Cost_var,
ROUND(
    ((sum(ac.total_cost)-pw.budget_at_completion)
    /NULLIF(pw.budget_at_completion,0)) * 100,
    2
)as cost_var_percentage
FROM actual_costs  ac
JOIN portfolio_wbs pw  
     ON ac.project_id = pw.project_id
     AND ac.portfolio_wbs = pw.portfolio_wbs
GROUP BY ac.project_id,ac.portfolio_wbs,pw.project_id,pw.portfolio_wbs
HAVING Cost_var > 0 
ORDER BY  Cost_var desc;

#Month over month growth  %
WITH monthly_expenses AS (
    SELECT
        DATE_FORMAT(transaction_date, '%Y-%m') AS month_,
        SUM(total_cost) AS monthly_cost
    FROM actual_costs
    GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
),
previous_costs AS (
    SELECT
        month_,
        monthly_cost,
        LAG(monthly_cost) OVER (ORDER BY month_)
            AS previous_month_cost
    FROM monthly_expenses
)
SELECT
    month_,
    ROUND(monthly_cost, 2) AS monthly_cost,
    ROUND(previous_month_cost, 2) AS previous_month_cost,
    ROUND(
        (monthly_cost - previous_month_cost)
        / NULLIF(previous_month_cost, 0) * 100,
        2
    ) AS growth_percentage
FROM previous_costs
ORDER BY month_;

#Are the 20% of the resourses  responsible  for 80%  of the total cost
#cumulative COST
WITH resource_Cost AS (
     SELECT
        resource_name,
        SUM(total_cost) as total_cost
	FROM actual_costs
    GROUP BY resource_name
)
SELECT
resource_name, total_cost,
SUM(total_cost)OVER (
ORDER BY total_cost desc
ROWS between  unbounded preceding AND  current row
)AS cumulative_cost
FROM resource_Cost
ORDER BY total_cost desc,resource_name;

#    cumulative %

WITH resource_Cost AS (
    SELECT
        resource_name,
        SUM(total_cost) AS total_cost
    FROM actual_costs
    GROUP BY resource_name
)
SELECT
    resource_name,
    total_cost,

    SUM(total_cost) OVER (
        ORDER BY total_cost DESC, resource_name
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_cost,

    ROUND(
        SUM(total_cost) OVER (
            ORDER BY total_cost DESC, resource_name
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) / NULLIF(SUM(total_cost) OVER (), 0) * 100,
        2
    ) AS cumulative_percentage

FROM resource_Cost
ORDER BY total_cost DESC, resource_name;

#Cost Distribution Analysis    low(<1k),high(10kor more),medium(10k less) level
WITH count_transactions_lvl AS  (
      SELECT 
      total_cost,
      CASE  
         WHEN total_cost < 1000 THEN 'Low'
         WHEN total_cost BETWEEN 1000 AND  10000  THEN 'Medium'
         ELSE 'High'
	  END AS cost_categories
	FROM  actual_costs
)
SELECT 
cost_categories,
COUNT(cost_categories)as  Count_per_category,
SUM(total_cost) as  cost_per_category
FROM count_transactions_lvl
GROUP BY cost_categories;

#Unusual Cost Detection
WITH  unusual_code_de AS ( 
     SELECT 
	 ac.resource_name,
	 AVG(total_cost)as average_C,
     STDDEV_POP(total_cost) as std_,
     avg(total_cost)+  2 * stddev_pop(total_cost) as upper_limit
     FROM actual_costs  ac 
     JOIN portfolio_wbs wp
          ON wp.portfolio_wbs = ac.portfolio_wbs
          AND wp.project_id = ac.project_id
     GROUP BY resource_name
)
SELECT 
unc.resource_name,
ac.project_id,
ac.transaction_date,
ROUND(ac.total_cost,2),
ROUND(unc.upper_limit,2),
round((ac.total_cost - unc.upper_limit)) as excess_cost
FROM actual_costs ac
JOIN unusual_code_de unc
     ON unc.resource_name = ac.resource_name
WHERE ac.total_cost > unc.upper_limit
ORDER BY excess_cost DESC 
;
