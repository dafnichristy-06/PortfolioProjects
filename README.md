#  COVID-19 Data Analysis & Tableau Dashboard

SQL and Tableau based data analysis project focused on exploring COVID-19 cases, deaths, infection rates, and vaccination progress across countries and continents.

##  Project Overview

This project analyzes global COVID-19 data using **Microsoft SQL Server** and visualizes the key findings through an interactive **Tableau Dashboard**.

The analysis focuses on understanding:

* COVID-19 cases and deaths
* Death percentage
* Percentage of population infected
* Countries with the highest infection rates
* Countries with the highest death counts
* Continent-wise death counts
* Global COVID-19 numbers
* COVID-19 vaccination progress
* Rolling vaccination counts
* Percentage of population vaccinated

The cleaned and transformed SQL data was then used for visualization in Tableau.

---

##  Tools & Technologies

* **SQL Server**
* **Microsoft SQL Server Management Studio (SSMS)**
* **Tableau Public**
* SQL
* Data Cleaning
* Data Analysis
* Data Visualization

---

##  Dataset

The project uses two datasets:

### COVID Deaths Dataset

`CovidDeaths$`

Contains information such as:

* Location
* Continent
* Date
* Population
* Total Cases
* New Cases
* Total Deaths
* New Deaths

### COVID Vaccinations Dataset

`CovidVaccinations$`

Contains vaccination-related information including:

* Location
* Date
* New Vaccinations

The two datasets were combined using **Location** and **Date**.

---

#  SQL Data Analysis

## 1. Data Exploration

The initial dataset was explored and sorted by location and date to understand the structure and available COVID-19 information.

```sql
SELECT *
FROM ProjectPortfolio..CovidDeaths$
ORDER BY 3,4;
```

A filtered dataset was then created containing only the required columns:

```sql
SELECT location, date, total_cases, new_cases,
       total_deaths, population
FROM ProjectPortfolio..CovidDeaths$
WHERE continent IS NOT NULL
ORDER BY 1,2;
```

---

## 2. Total Cases vs Total Deaths

The analysis calculates the **Death Percentage** to understand the likelihood of death after contracting COVID-19.

```sql
SELECT location, date, total_cases, total_deaths,
       (total_deaths / total_cases) * 100 AS DeathPercentage
FROM ProjectPortfolio..CovidDeaths$
WHERE location LIKE '%states%'
AND continent IS NOT NULL
ORDER BY 1,2;
```

### Insight

This helps compare COVID-19 fatality trends over time for a selected country.

---

## 3. Total Cases vs Population

The percentage of the population infected with COVID-19 was calculated using:

```text
Total Cases / Population × 100
```

```sql
SELECT location, date, population, total_cases,
       (total_cases / population) * 100 AS PercentPopulationInfected
FROM ProjectPortfolio..CovidDeaths$
WHERE location LIKE '%states%'
ORDER BY 1,2;
```

---

## 4. Countries with Highest Infection Rate

Countries were compared based on their highest recorded infection count and percentage of population infected.

```sql
SELECT location,
       population,
       MAX(total_cases) AS HighestInfectionCount,
       MAX((total_cases / population)) * 100
       AS PercentPopulationInfected
FROM ProjectPortfolio..CovidDeaths$
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;
```

This identifies countries with the highest COVID-19 infection rate relative to their population.

---

## 5. Countries with Highest Death Count

The maximum total deaths were calculated for each country.

```sql
SELECT location,
       MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM ProjectPortfolio..CovidDeaths$
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;
```

This helps identify countries with the highest recorded COVID-19 death counts.

---

## 6. Continent-wise Death Analysis

Death counts were also analyzed at the continent level.

```sql
SELECT continent,
       MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM ProjectPortfolio..CovidDeaths$
WHERE continent IS NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;
```

---

#  Global COVID-19 Numbers

Global cases and deaths were calculated using aggregate functions.

```sql
SELECT
    SUM(new_cases) AS total_cases,
    SUM(CAST(new_deaths AS INT)) AS total_deaths,
    SUM(CAST(new_deaths AS INT))
    / SUM(new_cases) * 100 AS DeathPercentage
FROM ProjectPortfolio..CovidDeaths$
WHERE continent IS NOT NULL;
```

This provides an overall view of the global COVID-19 situation.

---

#  COVID-19 Vaccination Analysis

The COVID deaths and vaccination datasets were joined using **Location** and **Date**.

```sql
SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CONVERT(INT, vac.new_vaccinations))
    OVER (
        PARTITION BY dea.location
        ORDER BY dea.location, dea.date
    ) AS RollingPeopleVaccinated
FROM ProjectPortfolio..CovidDeaths$ dea
JOIN ProjectPortfolio..CovidVaccinations$ vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2,3;
```

###  Window Function

A **Window Function** was used to calculate the cumulative number of people vaccinated over time.

```sql
SUM(CONVERT(INT, vac.new_vaccinations))
OVER (
    PARTITION BY dea.location
    ORDER BY dea.location, dea.date
)
```

This creates a **RollingPeopleVaccinated** value for each country.

---

#  CTE – Common Table Expression

A **CTE (Common Table Expression)** was created to organize the vaccination analysis.

```sql
WITH PopvsVac
(continent, location, date, population,
 new_vaccinations, RollingPeopleVaccinated)
AS
(
    SELECT
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CONVERT(INT, vac.new_vaccinations))
        OVER (
            PARTITION BY dea.location
            ORDER BY dea.location, dea.date
        ) AS RollingPeopleVaccinated
    FROM ProjectPortfolio..CovidDeaths$ dea
    JOIN ProjectPortfolio..CovidVaccinations$ vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT *
FROM PopvsVac
ORDER BY 2,3;
```

---

#  Temporary Table

A temporary table was created to store the vaccination analysis results.

```sql
DROP TABLE IF EXISTS #PercentPopulationVaccinated;

CREATE TABLE #PercentPopulationVaccinated
(
    continent NVARCHAR(255),
    location NVARCHAR(255),
    date DATETIME,
    population NUMERIC,
    new_vaccinations NUMERIC,
    RollingPeopleVaccinated NUMERIC
);
```

The calculated vaccination data was then inserted into the temporary table.

The percentage of population vaccinated was calculated using:

```text
Rolling People Vaccinated / Population × 100
```

---

#  SQL View

A SQL **View** was created to store the vaccination analysis for later visualization.

```sql
CREATE VIEW PercentPopulationVaccinated AS
SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CONVERT(INT, vac.new_vaccinations))
    OVER (
        PARTITION BY dea.location
        ORDER BY dea.location, dea.date
    ) AS RollingPeopleVaccinated
FROM ProjectPortfolio..CovidDeaths$ dea
JOIN ProjectPortfolio..CovidVaccinations$ vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
```

This view was used as a reusable data source for further analysis and visualization.

---

#  Tableau Dashboard

The processed COVID-19 data was visualized using **Tableau Public**.

The dashboard provides an interactive way to explore:

* Total COVID-19 Cases
* Total Deaths
* Death Percentage
* Infection Rate
* Population Infection Trends
* Country-wise Analysis
* Continent-wise Death Analysis
* Global COVID-19 Statistics
* Vaccination Progress
* Rolling Vaccination Trends

##  Live Dashboard

**Tableau Public:**
https://public.tableau.com/app/profile/christy.dafni.v/viz/CovidDashboard_17854883803650/Dashboard1?publish=yes

---

#  Key SQL Concepts Used

This project demonstrates practical knowledge of:

* `SELECT`
* `WHERE`
* `GROUP BY`
* `ORDER BY`
* `MAX()`
* `SUM()`
* `CAST()`
* `CONVERT()`
* `JOIN`
* `CASE/Conditional Filtering`
* **Window Functions**
* **CTE**
* **Temporary Tables**
* **SQL Views**
* Aggregate Functions
* Data Filtering
* Data Transformation

---

#  Project Objectives

The main objectives of this project were to:

1. Analyze COVID-19 cases and deaths.
2. Calculate death percentages.
3. Identify countries with high infection rates.
4. Compare infections with population.
5. Analyze country and continent-level death counts.
6. Calculate global COVID-19 statistics.
7. Analyze vaccination progress.
8. Calculate rolling vaccination counts.
9. Transform SQL analysis into meaningful Tableau visualizations.
10. Build an interactive dashboard for data-driven insights.

---

#  Skills Demonstrated

* SQL Data Analysis
* Data Cleaning & Transformation
* Microsoft SQL Server
* Complex SQL Queries
* Joins
* CTEs
* Temporary Tables
* Window Functions
* SQL Views
* Tableau
* Data Visualization
* Dashboard Development
* Exploratory Data Analysis
* Business Intelligence

---

#  Author

**Christy Dafni V**

B.Sc. Computer Science
Aspiring Data Analyst

---
 **Thank you for checking out my COVID-19 Data Analysis & Tableau Dashboard project!**
