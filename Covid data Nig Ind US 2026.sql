--A look at African biggest nation, ASIA biggest population and the United States of AMerica fights against the 
--Covid-19 from 2020 to 2026

select Top (1000) * from PortfolioProject..CovidDeath2026$ 
where continent is not null
order by 3 

--select * from PortfolioProject..CovidVaccination order by 3 

-- Select data that we need
select country, date,total_cases, new_cases,total_deaths,population
from PortfolioProject..CovidDeath2026$ order by 1,2

-- looking at Total class vs total Deaths
-- USA and Nigeria and India
select country, date,total_cases, total_deaths, (total_deaths/NULLIF (total_cases, 0)) *100 as DeathPercentage
from PortfolioProject..CovidDeath2026$ 
where country like 'Nigeria'
order by 1,2

select country, date,total_cases, total_deaths, (total_deaths/NULLIF (total_cases, 0)) *100 as DeathPercentage
from PortfolioProject..CovidDeath2026$ 
where country like '%states'
order by 1,2

select country, date,total_cases, total_deaths, (total_deaths/NULLIF (total_cases, 0)) *100 as DeathPercentage
from PortfolioProject..CovidDeath2026$ 
where country like 'India'
order by 1,2

-- looking at Total cases vs Population
-- Nigeria vs USA vs India

select country, date,population, total_cases, (total_cases/population) *100 as CasesPopulationPercentage
from PortfolioProject..CovidDeath2026$ 
where country like 'Nigeria'
order by 1,2

select country, date,population, total_cases, (total_cases/population) *100 as CasesPopulationPercentage
from PortfolioProject..CovidDeath2026$ 
where country like 'India'
order by 1,2

select country, date,population, total_cases, (total_cases/population) *100 as CasesPopulationPercentage
from PortfolioProject..CovidDeath2026$ 
where country like '%states'
order by 1,2

-- Looking at country with Highest percentage rate to find if these big population are in it

select country,population, Max(total_cases) as HighestInfection, max((total_cases/population)) * 100 as CasesPopulationPercentage
from PortfolioProject..CovidDeath2026$ 
group by country,population
order by CasesPopulationPercentage desc

-- from our data, None of our countries are in top 50 by 2026
-- NIgeria - 235th
-- India 177th
-- United States - 72nd

-- showing country with highest death count per population

select country, max(total_deaths)  as TotalDaethMaxCount
from PortfolioProject..CovidDeath2026$ 
where continent is not null
group by country
order by TotalDaethMaxCount desc

-- usa -1st
-- Nigeria - 104th
-- india 3rd

-- breaking by continents
select continent, max(total_deaths)  as TotalDaethMaxCount
from PortfolioProject..CovidDeath2026$ 
where continent is not null
group by continent
order by TotalDaethMaxCount desc

-- booster uptake rate over time per country
select country, date, total_boosters,
	convert(float,total_boosters) -lag(convert(float,total_boosters)) over (partition by country order by date) as newBoosters
from PortfolioProject..CovidVaccination
where continent is not null
	and total_boosters is not null
	and country IN ('Nigeria','india', 'United states')
order by country, date

-- GDP vs vaccination rate (correlation test)
-- hypo; I think high GDP == high vaccination rate

select vac.country, 
	max(vac.gdp_per_capita) as gdp_per_capita,
	max(vac.people_fully_vaccinated_per_hundred) as fully_vaccinated_pct
from PortfolioProject..CovidVaccination vac
where vac.continent is not null
group by vac.country
order by gdp_per_capita desc

-- NIgeria, US and India

select dea.country, dea.date, dea.population, dea.total_deaths,
    vac.people_fully_vaccinated, vac.gdp_per_capita,
    (vac.people_fully_vaccinated / dea.population) * 100 as pct_fully_vaccinated
from PortfolioProject..CovidDeath2026$ dea
join PortfolioProject..CovidVaccination vac
    on dea.country = vac.country and dea.date = vac.date
where dea.country in ('Nigeria', 'United States', 'India')
order by dea.country, dea.date;

--Global NUmbers
select sum(new_cases) as total_cases, sum(new_deaths) as total_death,  sum(new_deaths)/sum(New_cases) *100 as DeathPercentage
from PortfolioProject..CovidDeath2026$ 
where continent is not null
order by 1,2

-- 700m+ got covid19
-- 7m+ died from it

-- joining death and vaccination table
-- vaccinated population percent

-- Using CTE
with PopuVSVac (continent, country, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.country,dea.date, dea.population, vac.new_vaccinations, 
sum(convert(float,vac.new_vaccinations)) over (Partition by dea.country order by dea.Date)
as RollingPeopleVaccinated
from PortfolioProject..CovidDeath2026$ dea
join PortfolioProject..CovidVaccination VAC
	ON dea.country = vac.country
	and dea.date = vac.date
where dea.continent is not null
and dea.country IN ('Nigeria','india', 'United states')

)
select *,(RollingPeopleVaccinated/population) *100 as rollingpercent from PopuVSVac

-- temp table
Drop table if exists #PercentPopulationVaccinated;

create table #PercentPopulationVaccinated
(continent nvarchar(255),
country nvarchar(255),
date datetime,
population numeric,
new_vaccination numeric,
RollingPeopleVaccinated numeric
)

insert into #PercentPopulationVaccinated
select dea.continent, dea.country,dea.date, dea.population, 
convert(float,vac.new_vaccinations) as new_vaccinations, 
sum(convert(float,vac.new_vaccinations)) over (Partition by dea.country order by dea.Date)
as RollingPeopleVaccinated
from PortfolioProject..CovidDeath2026$ dea
join PortfolioProject..CovidVaccination VAC
	ON dea.country = vac.country
	and dea.date = vac.date
where dea.continent is not null
-- and dea.country IN ('Nigeria','india', 'United states')

select *, (RollingPeopleVaccinated/Population)*100 from 
#PercentPopulationVaccinated



-- creating view to store data for later visual
Drop View if exists PercentPopulationVaccinated;
GO
create view PercentPopulationVaccinated as

select dea.continent, dea.country,dea.date, dea.population, 
convert(float,vac.new_vaccinations) as new_vaccinations, 
sum(convert(float,vac.new_vaccinations)) over (Partition by dea.country order by dea.Date)
as RollingPeopleVaccinated
from PortfolioProject..CovidDeath2026$ dea
join PortfolioProject..CovidVaccination VAC
	ON dea.country = vac.country
	and dea.date = vac.date
where dea.continent is not null;
GO
select * from PercentPopulationVaccinated