-- 1.	How many npi numbers appear in the prescriber table but not in the prescription table?
--npi numbers
--FROM prescriber and prescription
SELECT 
	COUNT(p.npi)
FROM prescriber p
LEFT JOIN prescription p1
USING (npi)
WHERE p1.npi IS NULL;--4458

----------------------------------------------------------------------------------------------
-- 2.	a. Find the top five drugs (generic_name) prescribed by prescribers with the 
--specialty of Family Practice.

--generic_name, specialty
--drug, prescriber 
--"METFORMIN HCL"			2296
--"ALBUTEROL SULFATE"		2246
--"LEVOTHYROXINE SODIUM"	2084
--"POTASSIUM CHLORIDE"		1992
--"DILTIAZEM HCL"			1881
 
SELECT
	d.generic_name, 
	COUNT(d.generic_name) AS drug_count
FROM drug d
LEFT JOIN prescription 
USING (drug_name)
LEFT JOIN prescriber
ON prescriber.npi = prescription.npi
WHERE prescriber.specialty_description ILIKE 'Family Practice'
GROUP BY d.generic_name
ORDER BY drug_count DESC
LIMIT 5;
----------------------------------------------------------------------------------------------
-- b. Find the top five drugs (generic_name) prescribed by prescribers with the specialty 
--of Cardiology.
--"DILTIAZEM HCL"	961
--POTASSIUM CHLORIDE"	634
--"NITROGLYCERIN"	502
--"WARFARIN SODIUM"	501
--"DIGOXIN"	480

--SELECT DISTINCT specialty_description
--FROM prescriber

SELECT
	d.generic_name, 
	COUNT(d.generic_name) AS drug_count
FROM drug d
LEFT JOIN prescription 
USING (drug_name)
LEFT JOIN prescriber
ON prescriber.npi = prescription.npi
WHERE prescriber.specialty_description ILIKE 'Cardiology'
GROUP BY d.generic_name
ORDER BY drug_count DESC
LIMIT 5;
----------------------------------------------------------------------------------------------
-- c. Which drugs are in the top five prescribed by Family Practice prescribers 
--and Cardiologists? Combine what you did for parts a and b into a single query to 
--answer this question.

--"DILTIAZEM HCL"		961	1881
--"POTASSIUM CHLORIDE"	634	1992
--"NITROGLYCERIN"		502	522
--"WARFARIN SODIUM"		501	1174
--"DIGOXIN"				480	538
SELECT
	d.generic_name, 
	COUNT(CASE WHEN prescriber.specialty_description ILIKE 'Cardiology' THEN 1 END) AS "Cardiology_count",
	COUNT(CASE WHEN prescriber.specialty_description ILIKE 'Family Practice' THEN 1 END) AS "Family_Practice_count"			
FROM drug d
INNER JOIN prescription 
USING (drug_name)
INNER JOIN prescriber
ON prescriber.npi = prescription.npi
GROUP BY d.generic_name
ORDER BY "Cardiology_count" DESC, "Family_Practice_count" DESC;--how to order by both at the same time?
----------------------------------------------------------------------------------------------
-- 3.	Your goal in this question is to generate a list of the top prescribers in each 
--of the major metropolitan areas of Tennessee.
-- a. First, write a query that finds the top 5 prescribers in Nashville in terms of 
--the total number of claims (total_claim_count) across all drugs.
--Report the npi, the total number of claims, and include a column showing the city.

--prescriber.npi, prescriber.provider name, SUM(precription.total_claim_count), 
--prescriber.nppes_provider_city

SELECT
	prescriber.npi AS npi,
	CONCAT(nppes_provider_first_name, ' ', nppes_provider_last_org_name) AS provider_name,
	SUM(prescription.total_claim_count) AS total_claim_count, 
	prescriber.nppes_provider_city AS city
FROM prescriber
LEFT JOIN prescription
USING(npi)
WHERE prescriber.nppes_provider_city ILIKE 'Nashville'
AND total_claim_count IS NOT NULL
GROUP BY  npi, city, provider_name
ORDER BY total_claim_count DESC
LIMIT 5;
----------------------------------------------------------------------------------------------
-- b. Now, report the same for Memphis.
SELECT
	prescriber.npi AS npi,
	CONCAT(nppes_provider_first_name, ' ', nppes_provider_last_org_name) AS provider_name,
	SUM(prescription.total_claim_count) AS total_claim_count, 
	prescriber.nppes_provider_city AS city
FROM prescriber
LEFT JOIN prescription
USING(npi)
WHERE prescriber.nppes_provider_city ILIKE 'Memphis'
AND total_claim_count IS NOT NULL
GROUP BY  npi, city, provider_name
ORDER BY total_claim_count DESC
LIMIT 5;

----------------------------------------------------------------------------------------------
-- c. Combine your results from a and b, along with the results for Knoxville 
--and Chattanooga.
SELECT
	prescriber.npi AS npi,
	CONCAT(nppes_provider_first_name, ' ', nppes_provider_last_org_name) AS provider_name,
	SUM(CASE WHEN prescriber.nppes_provider_city ILIKE 'Nashville' 
		THEN (prescription.total_claim_count)END) AS "Nashville_claim_count", 
	SUM(CASE WHEN prescriber.nppes_provider_city ILIKE 'Memphis' 
		THEN (prescription.total_claim_count) END) AS "Memphis_claim_count",
	SUM(CASE WHEN prescriber.nppes_provider_city ILIKE 'Knoxville' 
		THEN (prescription.total_claim_count) END) AS "Knoxville_claim_count", 
	SUM(CASE WHEN prescriber.nppes_provider_city ILIKE 'Chattanooga' 
		THEN (prescription.total_claim_count) END) AS "Chattanooga_claim_count"
FROM prescriber
LEFT JOIN prescription
USING(npi)
WHERE prescription.total_claim_count IS NOT NULL
GROUP BY  npi, provider_name
ORDER BY "Nashville_claim_count" DESC
LIMIT 5;----how to order by both at the same time?


----------------------------------------------------------------------------------------------
-- 4.	Find all counties which had an above-average number of overdose deaths. 
--Report the county name and number of overdose deaths.
--fips_county.county,AVG(overdose_deaths.overdose_deaths)

SELECT 
	f.county, 
	ROUND(AVG(od.overdose_deaths),2) AS avg_overdose_deaths,
	COUNT(od.overdose_deaths) AS no_of_overdose_deaths
FROM fips_county f
LEFT JOIN overdose_deaths od
ON f.fipscounty::INT = od.fipscounty 
GROUP BY f.county
HAVING COUNT(od.overdose_deaths) > AVG(od.overdose_deaths)

----------------------------------------------------------------------------------------------
-- 5.	a. Write a query that finds the total population of Tennessee.
--6597381

SELECT 
	f.state,
	SUM(p.population) AS population
FROM population p
LEFT JOIN fips_county f
USING (fipscounty)
WHERE STATE = 'TN'
GROUP BY f.state;

----------------------------------------------------------------------------------------------
-- b. Build off of the query that you wrote in part a to write a query that returns 
--for each county that county's name, its population, and the percentage of the total 
--population of Tennessee that is contained in that county.

WITH tn AS (
	SELECT 
		SUM(p.population) AS tn_total_population
	FROM population p
	LEFT JOIN fips_county f
	USING (fipscounty)
	WHERE STATE = 'TN'		
)
SELECT 
	f.county AS county_name,
	f.state,
	p.population AS county_population,
	tn_total_population,
	ROUND((p.population*100)/tn_total_population,2) AS percentage_population
FROM population p
LEFT JOIN fips_county f
USING (fipscounty)
LEFT JOIN tn ON TRUE
WHERE STATE = 'TN'
GROUP BY f.county, f.state, p.population, tn_total_population;
--------------------------------------------------------------------------------------------