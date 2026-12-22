# COVID-19 Data Report: Nigeria, India and the United States

Tobenna Okeke | SQL Server portfolio project

## Summary

The United States recorded the highest infection rate and death toll of the three. India ranks third in the world for total reported deaths. Nigeria’s recorded figures are very low relative to its population, and its vaccination coverage was the lowest of the three. Low recorded figures may reflect limited testing and reporting, so they should not be read as proof of low spread.

## Data and method

Source: Our World in Data, project workbooks (1 January 2020 to 30 August 2026). Figures were recalculated in Python (pandas) from the project’s two workbooks. Vaccination data ends earlier: Nigeria November 2023, United States May 2023 (boosters September 2022), India August 2024. Aggregate rows without a continent are excluded.

## Country comparison

| Measure | Nigeria | India | United States |
|---|---:|---:|---:|
| Population (millions) | 223.2 | 1,425.4 | 341.5 |
| Recorded cases | 267,237 | 45,056,221 | 103,436,829 |
| Cases, % of population | 0.12 | 3.16 | 30.29 |
| Reported deaths | 3,155 | 533,849 | 1,239,049 |
| Deaths per million | 14 | 375 | 3,628 |
| Deaths, % of cases | 1.18 | 1.18 | 1.20 |
| Fully vaccinated, % | 36.4 | 66.8 | 67.5 |
| Boosters per 100 | 7.5 | 16.0 | 39.0 |
| Peak GDP per capita | 8,145 | 10,039 | 76,931 |

## Continents

Totals are the sum of each country’s latest total.

| Continent | Deaths | Per million |
|---|---:|---:|
| Europe | 2,111,788 | 2,822 |
| North America | 1,717,813 | 2,842 |
| Asia | 1,637,916 | 345 |
| South America | 1,358,335 | 3,155 |
| Africa | 258,290 | 179 |
| Oceania | 33,173 | 736 |

## GDP and vaccination

Across 193 countries with both values, Pearson r = 0.49 and Spearman rho = 0.56. This supports a moderate association, not the claim that high GDP equals high vaccination. India reached nearly US coverage with about one eighth of its GDP per capita.

## Query corrections

**Continent deaths.** `MAX(total_deaths)` grouped by continent returns only the largest country in each (Africa gives South Africa’s 102,595, not 258,290). Sum per country first:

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

**Rolling vaccinations.** Summing `new_vaccinations` counts doses, not people, so it can pass 100%. It also misses gaps: for Nigeria the daily values add to about 1.4 doses per 100 people, while `total_vaccinations` reaches 59.6. Use `people_fully_vaccinated` for coverage.

**Booster changes.** `LAG` over non-null rows can span several days, so label the result as change since the previous report.
