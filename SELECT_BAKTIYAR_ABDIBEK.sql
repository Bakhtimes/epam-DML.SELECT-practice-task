with staff_revenue as (
	select p.staff_id, sum(p.amount) as revenue
	from payment p
	where extract(year from p.payment_date) = 2017
	group by p.staff_id
)
select s.store_id, s.first_name, s.last_name, sr.revenue
from staff s
join staff_revenue sr
on s.staff_id = sr.staff_id
where sr.revenue = (
	select max(sr.revenue)
	from staff s2
	join staff_revenue sr
	on s2.staff_id = sr.staff_id
	where s2.store_id = s.store_id
);

with staff_revenue as (
	select p.staff_id, sum(p.amount) as revenue
	from payment p
	where extract(year from p.payment_date) = 2017
	group by p.staff_id
), store_max_revenue as (
	select s.store_id, max(sr.revenue) as max_revenue
	from staff s
	join staff_revenue sr
	on s.staff_id = sr.staff_id
	group by s.store_id
)
select s.store_id, s.first_name, s.last_name, sr.revenue
from staff s
join staff_revenue sr
on s.staff_id = sr.staff_id
where sr.revenue = (
	select max_revenue
	from store_max_revenue smr
	where smr.store_id = s.store_id
);

with rental_count as (
	select i.film_id, count(r.rental_id) as rent_frequency
	from inventory i
	join rental r on i.inventory_id = r.inventory_id
	group by i.film_id
)
select f.title, rc.rent_frequency, f.rating
from film f
join rental_count rc on f.film_id = rc.film_id
order by rc.rent_frequency desc
limit 5;

with rental_count as (
	select i.film_id, count(r.rental_id) as rent_frequency
	from inventory i
	join rental r on i.inventory_id = r.inventory_id
	group by i.film_id
)
select distinct f.title,
	count(r.rental_id) over (partition by f.film_id) as rent_frequency,
	f.rating
from film f
join inventory i
on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
order by rent_frequency desc
limit 5;

select a.first_name, a.last_name, max(f.release_year) as latest_appearance
from actor a
join film_actor fa on a.actor_id = fa.actor_id
join film f on fa.film_id = f.film_id
group by a.first_name, a.last_name
order by latest_appearance asc;

with actor_appearance as (
	select fa.actor_id, 
		max(f.release_year) as latest_appearance
	from film_actor fa
	join film f on fa.film_id = f.film_id
	group by fa.actor_id
)
select a.first_name, a.last_name, aa.latest_appearance
from actor a
join actor_appearance aa
on a.actor_id = aa.actor_id
order by latest_appearance asc;

