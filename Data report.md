# COVID-19 Data Report: Nigeria, India and the United States

Tobenna Okeke | SQL Server portfolio project

## Summary

The United States recorded the highest infection rate and death toll of the three. India ranks third in the world for total reported deaths. Nigeria’s recorded figures are very low relative to its population, and its vaccination coverage was the lowest of the three. Low recorded figures may reflect limited testing and reporting, so they should not be read as proof of low spread.

## Data and method

Source: Our World in Data (GitHub snapshot, data to 14 August 2024). The main queries were reproduced in Python (pandas) on this public snapshot, not on the author’s database, so ranks may differ from another extract. Aggregate rows without a continent are excluded.

## Country comparison

| Measure | Nigeria | India | United States |
|---|---:|---:|---:|
| Population (millions) | 218.5 | 1,417.2 | 338.3 |
| Recorded cases | 267,188 | 45,041,748 | 103,436,829 |
| Cases, % of population | 0.12 | 3.18 | 30.58 |
| Reported deaths | 3,155 | 533,623 | 1,193,165 |
| Deaths per million | 14 | 377 | 3,527 |
| Deaths, % of cases | 1.18 | 1.18 | 1.15 |
| Fully vaccinated, % | 37.2 | 67.2 | 69.5 |
| Boosters per 100 | 7.7 | 16.1 | 40.1 |
| GDP per capita | 5,338 | 6,427 | 54,225 |

## Continents

Totals are the sum of each country’s latest total.

| Continent | Deaths | Per million |
|---|---:|---:|
| Europe | 2,102,483 | 2,581 |
| North America | 1,671,178 | 2,784 |
| Asia | 1,637,249 | 347 |
| South America | 1,355,939 | 3,104 |
| Africa | 259,118 | 182 |
| Oceania | 32,918 | 731 |

## GDP and vaccination

Across 189 countries with both values, Pearson r = 0.57 and Spearman rho = 0.60. This supports a moderate association, not the claim that high GDP equals high vaccination. India reached nearly US coverage with about one ninth of its GDP per capita.

## Query corrections

**Continent deaths.** `MAX(total_deaths)` grouped by continent returns only the largest country in each (Africa gives South Africa’s 102,595, not 259,118). Sum per country first:

```sql
SELECT continent, SUM(d) AS deaths
FROM (SELECT continent, country, MAX(total_deaths) AS d
      FROM PortfolioProject..CovidDeath2026$
      WHERE continent IS NOT NULL
      GROUP BY continent, country) x
GROUP BY continent
ORDER BY deaths DESC;
```

**Deaths per population.** The query labelled this way ranks raw counts. Use:

```sql
SELECT country, MAX(total_deaths) * 1e6 / MAX(population) AS per_million
FROM PortfolioProject..CovidDeath2026$
WHERE continent IS NOT NULL
GROUP BY country
ORDER BY per_million DESC;
```

**Rolling vaccinations.** Summing `new_vaccinations` counts doses, not people, so it can pass 100%. It also misses gaps: for Nigeria the daily values add to about 1.4 doses per 100 people, while `total_vaccinations` reaches 60.9. Use `people_fully_vaccinated` for coverage.

**Booster changes.** `LAG` over non-null rows can span several days, so label the result as change since the previous report.
