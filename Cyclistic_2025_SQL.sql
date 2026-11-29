-- Cyclistic Bike-Share Analysis | 2025 | SQLite
-- Original scripts 34-36 plus reconstructed analytical queries.
-- Calendar-year filter used consistently; results must be checked against report.
-- Assumes all 12 monthly files have already been imported into cyclistic_2025.

-- 01. Initial table rename (original Script-34; run only if needed)
/*
ALTER TABLE "202501_divvy_tripdata"
RENAME TO cyclistic_2025;
*/

-- 02. Missing-value validation (original Script-35)
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN started_at IS NULL THEN 1 ELSE 0 END) AS missing_start,
    SUM(CASE WHEN ended_at IS NULL THEN 1 ELSE 0 END) AS missing_end,
    SUM(CASE WHEN member_casual IS NULL THEN 1 ELSE 0 END) AS missing_member,
    SUM(CASE WHEN start_station_name IS NULL THEN 1 ELSE 0 END) AS missing_start_station,
    SUM(CASE WHEN end_station_name IS NULL THEN 1 ELSE 0 END) AS missing_end_station
FROM cyclistic_2025;

-- Additional validation (reconstructed)
SELECT ride_id, COUNT(*) AS duplicate_count
FROM cyclistic_2025 GROUP BY ride_id HAVING COUNT(*) > 1;

SELECT COUNT(*) AS invalid_duration
FROM cyclistic_2025
WHERE julianday(ended_at) <= julianday(started_at)
   OR julianday(ended_at) IS NULL OR julianday(started_at) IS NULL;

-- 03. Overall ridership (reconstructed)
SELECT member_casual, COUNT(*) AS total_rides,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS ride_percentage
FROM cyclistic_2025
WHERE started_at >= '2025-01-01' AND started_at < '2026-01-01'
GROUP BY member_casual;

-- 04. Weekday vs weekend (reconstructed)
SELECT CASE WHEN strftime('%w', started_at) IN ('0','6')
            THEN 'weekends' ELSE 'weekdays' END AS Date_Type,
    SUM(CASE WHEN member_casual = 'member' THEN 1 ELSE 0 END) AS member,
    SUM(CASE WHEN member_casual = 'casual' THEN 1 ELSE 0 END) AS casual
FROM cyclistic_2025
WHERE started_at >= '2025-01-01' AND started_at < '2026-01-01'
GROUP BY Date_Type;

-- 05. Monthly ride trends (reconstructed)
SELECT strftime('%Y-%m', started_at) AS ride_month,
    SUM(CASE WHEN member_casual = 'member' THEN 1 ELSE 0 END) AS member,
    SUM(CASE WHEN member_casual = 'casual' THEN 1 ELSE 0 END) AS casual
FROM cyclistic_2025
WHERE started_at >= '2025-01-01' AND started_at < '2026-01-01'
GROUP BY ride_month ORDER BY ride_month;

-- 06. Average monthly ride duration in minutes (reconstructed)
SELECT strftime('%Y-%m', started_at) AS ride_month,
    ROUND(AVG(CASE WHEN member_casual = 'member' THEN
        (julianday(ended_at)-julianday(started_at))*1440 END),2) AS ave_member_ride_length,
    ROUND(AVG(CASE WHEN member_casual = 'casual' THEN
        (julianday(ended_at)-julianday(started_at))*1440 END),2) AS ave_casual_ride_length
FROM cyclistic_2025
WHERE started_at >= '2025-01-01' AND started_at < '2026-01-01'
AND julianday(ended_at) > julianday(started_at)
GROUP BY ride_month ORDER BY ride_month;

-- 07. Daily riding patterns (original Script-36; date filter corrected)
SELECT 
   STRFTIME('%w', started_at) AS ride_week,
   SUM(CASE 
	   WHEN member_casual = 'member'
	   THEN 1
       ELSE 0
       END) AS member,
    SUM(CASE 
	   WHEN member_casual = 'casual'
	   THEN 1
       ELSE 0
       END) AS casual 	    
From cyclistic_2025
WHERE started_at >= '2025-01-01' AND started_at < '2026-01-01'
Group by ride_week;

-- 08. Hourly riding patterns (reconstructed)
SELECT strftime('%H', started_at) AS ride_hour,
    SUM(CASE WHEN member_casual = 'member' THEN 1 ELSE 0 END) AS member,
    SUM(CASE WHEN member_casual = 'casual' THEN 1 ELSE 0 END) AS casual
FROM cyclistic_2025
WHERE started_at >= '2025-01-01' AND started_at < '2026-01-01'
GROUP BY ride_hour ORDER BY ride_hour;
