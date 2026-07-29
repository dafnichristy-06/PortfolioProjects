select*
from ProjectPortfolio..CovidDeaths$
order by 3,4

--select*
--from ProjectPortfolio..CovidVaccinations$
--order by 3,4

--select data that we are going to be using

select location, date, total_cases, new_cases, total_deaths, population
from ProjectPortfolio..CovidDeaths$
where continent is not null
order by 1,2

--looking at total cases vs total deaths
--shows likelihood of dying if you contract covid in your country

select location, date, total_cases, total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
from ProjectPortfolio..CovidDeaths$
where location like '%states%'
and continent is not null
order by 1,2

--looking at total cases vs population
--shows what percentage of population got covid

select location, date, population, total_cases, (total_cases/population)*100 as PercentPopulationInfected
from ProjectPortfolio..CovidDeaths$
where location like '%states%'
order by 1,2


--looking at countries with highest infection rate compared to population

select location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as PercentPopulationInfected
from ProjectPortfolio..CovidDeaths$
--where location like '%states%'
group by location, population
order by PercentPopulationInfected desc


--showing countries with highest death count per population

select location,MAX(CAST(total_deaths as int))as TotalDeathCount
from ProjectPortfolio..CovidDeaths$
--where location like '%states%'
where continent is not null
group by location
order by TotalDeathCount desc

--let's break things down by continent

select location, MAX(CAST(total_deaths as int))as TotalDeathCount
from ProjectPortfolio..CovidDeaths$
--where location like '%states%'
where continent is null
group by location
order by TotalDeathCount desc

--let's break things down by continent

--showing continents with the highest death counts

select continent, MAX(CAST(total_deaths as int))as TotalDeathCount
from ProjectPortfolio..CovidDeaths$
--where location like '%states%'
where continent is null
group by continent
order by TotalDeathCount desc


--GLOBAL NUMBERS

select SUM(new_cases) as total_cases, SUM(CAST(new_deaths as int))as total_deaths,SUM(CAST(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
from ProjectPortfolio..CovidDeaths$
--where location like '%states%'
where continent is not null
--group by date
order by 1,2

--looking at total population vs vaccinations

select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,SUM(CONVERT(int,vac.new_vaccinations))over(partition by dea.location order by dea.location,dea.date)as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths$ dea
join ProjectPortfolio..CovidVaccinations$ vac
on dea.location=vac.location
and dea.date=vac.date
where dea.continent is not null
order by 2,3

--USE CTE

with PopvsVac (continent, location, date, population, new_vaccinations,RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths$ dea
join ProjectPortfolio..CovidVaccinations$ vac
on dea.location=vac.location
and dea.date=vac.date
where dea.continent is not null
)
SELECT*
FROM PopvsVac
order by 2,3

--TEMP TABLE

drop table if exists #PercentPopulationVaccinated
create table #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)

insert into #PercentPopulationVaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths$ dea
join ProjectPortfolio..CovidVaccinations$ vac
on dea.location=vac.location
and dea.date=vac.date
where dea.continent is not null
--order by 2,3

select*,(RollingPeopleVaccinated/population)*100
from #PercentPopulationVaccinated



--creating view to store data for later visualizations

create view PercentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths$ dea
join ProjectPortfolio..CovidVaccinations$ vac
on dea.location=vac.location
and dea.date=vac.date
where dea.continent is not null
--order by 2,3

select*
from PercentPopulationVaccinated

