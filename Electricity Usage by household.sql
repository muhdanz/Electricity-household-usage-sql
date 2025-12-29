create database finalproject;
use finalproject;

-- Project Task 1: Update the payment_status in the billing_info table based on the cost_usd value. Use CASE...END logic.
-- Hint:  
-- Cost_usd > 200 set “high”
-- Cost_usd >  100 and 200  set “medium”
-- Else “Low”
--  Use the UPDATE statement along with CASE to set values conditionally.

select*from billing_info;
describe billing_info;

update billing_info
set payment_status=
case
when cost_usd >200 then "High"
when cost_usd >100 and cost_usd <=200 then "Medium"
else "low"
end;


-- Project Task 2: (Using Group by) For each household, show the monthly electricity usage, rank of usage within each year, and classify usage level.
-- Hint: Use SUM, MONTHNAME, Date_format, RANK() OVER, and CASE.
-- Hint2: update Usage level criteria using total Kwh 
-- Sum(total kwh > 500 then “High”
-- Else “Low” 


with monthly_useage as
 (Select month,year,round(sum(total_Kwh),2)as m_usage from billing_info group by month,year)
 select month,year,m_usage, rank() over(partition by year order by m_usage desc) as result ,
 case  when  m_usage >500 then 'high' else 'Low'    end  as  results
 from monthly_useage;
 
 
    Select total_kwh from billing_info ;



-- Project Task 3: 
-- Create a monthly usage pivot table showing usage for January, February, and March.
-- Hint: Use conditional aggregation using Pivot concept with CASE WHEN.


SELECT household_id, month,
       IF(month='jan', total_kwh, NULL) AS Jan,
       IF(month='feb', total_kwh, NULL) AS Feb,
       IF(month='mar', total_kwh, NULL) AS Mar
FROM billing_info
WHERE month IN ('jan','feb','mar');



select household_id,month,
case when month="Jan" then round(total_kwh) else 0 end  as Jan,
case when month="Feb" then round(total_kwh) else 0  end as Feb,
case when month="Mar" then round(total_kwh) else 0 end as Mar
from billing_info where month in ('jan','feb','mar');







-- Project Task 6: Create a procedure to return billing info for a given region.
-- Hint: Use IN parameter in a CREATE PROCEDURE.

select *from household_info;
select*from billing_info;
delimiter //
create procedure billing_region (in b_region varchar(50))
begin
select b.*,h.region from billing_info b join household_info h on h.household_id=b.household_id
where h.region=b_region;
end //
delimiter ;
drop procedure billing_region;

call billing_region('east');


-- Project Task 4: Show average monthly usage per household with city name.
-- Hint: Use a subquery grouped by household and month.

select *from household_info;
select * from billing_info;

select a.month,h.city,round(avg(a.total_kwh)) from household_info h
join billing_info a
 on h.household_id = a.household_id group by h.city,a.month order by h.city;

-- Project Task 5: Retrieve AC usage and outdoor temperature for households where AC usage is high.
-- Hint: Use a subquery to filter AC usage above 100.(High)
select *from appliance_usage;
select * from environmental_data;
select e.household_id, a.kwh_usage_AC,e.avg_outdoor_temp from environmental_data e,
 (select kwh_usage_AC, household_id from appliance_usage where kwh_usage_AC >100) a
 where e.household_id=a.household_id order by  a.kwh_usage_AC asc;
 
 
 -- Project Task 6: Create a procedure to return billing info for a given region.
-- Hint: Use IN parameter in a CREATE PROCEDURE.

select *from household_info;
select*from billing_info;
delimiter //
create procedure billing_region (in b_region varchar(50))
begin
select b.*,h.region from billing_info b join household_info h on h.household_id=b.household_id
where h.region=b_region;
end //
delimiter ;
drop procedure billing_region;

call billing_region('east');
 


-- Project Task 7: Create a procedure to calculate total usage for a household and return it.
-- Hint: Use INOUT parameter and assign with SELECT INTO.

delimiter //
create procedure total_usage(in h_id varchar(50),inout tol_usage int)
begin 
set tol_usage=( select round(total_kwh) from billing_info where household_id=h_id);
select *,tol_usage from billing_info where household_id=h_id;
end //
delimiter ;
call total_usage('h0002',@tol_usage);


-- Project Task 8: Automatically calculate cost_usd before inserting into billing_info.
-- Hint: Use BEFORE INSERT trigger and assign NEW.cost_usd

delimiter //
create trigger cal_usd  before insert on billing_info for each row
begin
set new.cost_usd= (new.rate_per_kwh*new.total_kwh);
end //
delimiter ;

insert into billing_info values
('H0000','Jan',	2025,'2025-01-01 to 2025-01-30','High',0.18,0,1885.94);


select*from billing_info where household_id='h0000';

select * from billing_info;	


-- Project Task 9 : After a new billing entry, insert calculated metrics into calculated_metrics.
-- Hint1: Use AFTER INSERT trigger and NEW keyword.
-- Hint 2:  Calculations(metrics)
-- House hold_id = new.house_hold_id
-- KWG per_occupant = total_kwh /Num_occupants
-- Usage category = total_kwh > 600 set “High” else “Moderate”

delimiter //
create trigger calc_metric after insert  on billing_info for each row
begin

insert into calculated_metrics(household_id,kwh_per_occupant,kwh_per_sqft,usage_category) values(
new.household_id,
new.total_kwh/(select num_occupants from household_info where household_id=new.household_id),
new.total_kwh/(select floor_area_sqft from household_info where household_id=new.household_id),
case when new.total_kwh>600 then 'High' else 'Moderate' end

);

end //
delimiter ;

insert into billing_info values
('H0100','may',2025,'2025-01-01 to 2025-01-30','Unpaid',0.18,319.47,1885.95),
('H0101','jun',2025,'2025-01-01 to 2025-01-30','Unpaid',0.18,543.43,1485.95),
('H0102','aug',2025,'2025-01-01 to 2025-01-30','Unpaid',0.18,294.12,1655.95),
('H0103','nov',2025,'2025-01-01 to 2025-01-30','Unpaid',0.18,154.7,1543.95);

select*from calculated_metrics;




create database erd;
use erd;
-- PARENT TABLE

create table `Household_info(Parent)`
(household_id varchar(50) primary key,
constraint h_fk1 foreign key (household_id) references house_info(household_id),
constraint h_fk2 foreign key (household_id) references billing_info(household_id),
constraint h_fk3 foreign key (household_id) references environmental_det(household_id),
constraint h_fk4 foreign key (household_id) references appliance_usage(household_id),
region_id int, constraint r_fk1 foreign key (region_id) references region_info(region_id),
city_id int, constraint c_fk1 foreign key (city_id) references city_info(city_id),
postal_code int,
house_type_id int, constraint ht_fk1 foreign key (house_type_id) references house_type(house_type_id),
floor_area_sqft int,
num_occupants int,
has_solar_id int,
constraint hs_fk1 foreign key (has_solar_id) references solar_panel(has_solar_id),
year date,
month_id int, constraint m_fk1 foreign key (month_id) references month_info(month_id),
payment_id int, constraint p_fk1 foreign key (payment_id) references payment_info(payment_id),
rate_per_kwh double,
cost_usd double,
total_kwh double,
avg_outdoor_temp double,
humidity_percen double,
Energy_sav_ID int, constraint e_fk1 foreign key (Energy_sav_ID) references Energy_sav_info(Energy_sav_ID),
kwh_usage_fridge double,
kwh_usage_AC double,
kwh_per_occupant double,
kwh_per_sqft double);

-- CHILD TABLE
 
create table solar_panel(
has_solar_id int primary key ,
has_solar varchar(10));

create table house_info
(household_id varchar(50) primary key,
postal_code int,
floor_area_sqft int);

create table billing_info
(household_id varchar(50) primary key,
total_kwh double,
cost_usd double);



create table environmental_det
(household_id varchar(50) primary key,
avg_outdoor_temp double,
humidity_percen double);

create table appliance_usage
(household_id varchar(50) primary key,
kwh_usage_fridge double,
kwh_usage_AC double,
kwh_per_occupant double,
kwh_per_sqft double
);

create table region_info
(region_id int primary key,
 region_name varchar(50));
 
 -- CHILD TABLE
 
create table city_info
(city_id int primary key,
 city_name varchar(50));

create table house_type
(house_type_id int primary key,
 house_name varchar(50));
 
create table month_info
(month_id int primary key,
 month_name varchar(50)); 
 
 create table payment_info
(payment_id int primary key,
 payment_status varchar(50)); 
 
  create table Energy_sav_info
(Energy_sav_ID int primary key,
 has_saving varchar(50));









