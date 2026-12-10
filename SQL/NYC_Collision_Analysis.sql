/* =====================================================================
   NYC DOT - Motor Vehicle Collisions analysis (SQL Server / SSMS)
   Source : NYC Open Data "Motor Vehicle Collisions - Crashes" (NYPD)
   Input  : dbo.NYCMotorCollision  (raw import, all columns as text,
            2,206,393 rows, underscore column names)
   Output : dbo.crashes_clean + the analysis queries used in the report

   Run order: PART 1 (prepare) once, then PART 2 (analysis) in any order.
   Trend comparisons use full years 2013-2024 (2012 and 2025 are partial).
   "Severe" = any injury or death (the data has no serious-injury level).
   ===================================================================== */
USE NYCMotorCollision;
GO

/* ---------------------------------------------------------------------
   PART 1 - DATA PREPARATION
   --------------------------------------------------------------------- */

-- 1.0 Confirm the import (expect 2,206,393)
SELECT COUNT(*) AS total_rows FROM dbo.NYCMotorCollision;
GO

-- 1.1 Standardize vehicle types into 13 groups
--     (source labels are often cut off at 4-5 characters, e.g. AMBU, E-SCO)
CREATE OR ALTER FUNCTION dbo.fn_vehicle_group (@v NVARCHAR(255))
RETURNS TABLE
AS
RETURN
(
    SELECT vehicle_group =
        CASE
            WHEN u IS NULL OR u = '' OR u LIKE 'UNK%'                       THEN 'UNKNOWN'
            WHEN u LIKE '%E-BIK%' OR u LIKE '%EBIK%' OR u LIKE '%E BIK%'
              OR u LIKE '%E-SC%' OR u LIKE '%ESCO%' OR u LIKE '%E SCO%'
              OR u LIKE 'STANDING S%'                                       THEN 'E-BIKE/E-SCOOTER'
            WHEN u LIKE '%MOPED%' OR u LIKE '%SCOOT%'                       THEN 'MOPED/SCOOTER'
            WHEN u LIKE '%MOTORCYCLE%' OR u LIKE '%MOTORBIKE%'
              OR u LIKE '%MINIBIKE%' OR u LIKE '%DIRT%'                     THEN 'MOTORCYCLE'
            WHEN u IN ('BIKE','BICYCLE') OR u LIKE 'BICYC%'                 THEN 'BICYCLE'
            WHEN u LIKE 'AMB%' OR u LIKE '%FIRE%' OR u LIKE '%FDNY%'        THEN 'EMERGENCY VEHICLE'
            WHEN u LIKE '%BUS%' OR u LIKE 'SCHOO%'                          THEN 'BUS'
            WHEN u LIKE '%TAXI%' OR u LIKE '%LIVERY%' OR u LIKE '%LIMO%'
              OR u LIKE '%UBER%' OR u LIKE '%LYFT%' OR u LIKE '%CAB%'       THEN 'TAXI/FOR-HIRE'
            WHEN u LIKE '%SPORT UTIL%' OR u = 'SUV' OR u LIKE '%SUBURBAN%'
              OR u LIKE 'SUBN%' OR u LIKE '%STATION WAG%'
              OR u = 'CARRY ALL'                                            THEN 'SUV/STATION WAGON'
            WHEN u LIKE '%PICK%' OR u = 'PK'                                THEN 'PICKUP TRUCK'
            WHEN u LIKE '%VAN%' OR u LIKE 'DELIV%' OR u LIKE 'DELV%'        THEN 'VAN'
            WHEN u LIKE '%TRUCK%' OR u LIKE '%TRACT%' OR u LIKE '%DUMP%'
              OR u LIKE '%FLAT%' OR u LIKE '%TANK%' OR u LIKE '%BOX%'
              OR u LIKE '%REFRIG%' OR u LIKE '%CONCRETE%' OR u LIKE 'COM%'
              OR u LIKE 'TRAIL%' OR u LIKE 'GARBAGE%' OR u LIKE 'LIFT%'
              OR u LIKE 'STAKE%' OR u LIKE 'SNOW%' OR u LIKE 'TOW%'
              OR u LIKE 'USPS%' OR u LIKE 'FORKL%' OR u LIKE 'PALLET%'
              OR u LIKE 'UTIL%' OR u LIKE 'OPEN BODY%' OR u LIKE 'BULK%'    THEN 'TRUCK/COMMERCIAL'
            WHEN u LIKE '%SEDAN%' OR u LIKE '%PASSENGER%' OR u LIKE '%2 DR%'
              OR u LIKE '%4 DR%' OR u LIKE '3-DOOR%' OR u LIKE 'PAS%'
              OR u LIKE '%COUPE%' OR u LIKE '%CONVERT%'                     THEN 'SEDAN/PASSENGER CAR'
            ELSE 'OTHER'
        END
    FROM (SELECT u = UPPER(LTRIM(RTRIM(@v)))) AS x
);
GO

-- 1.2 Build the cleaned table (proper types, datetime, derived columns)
DROP TABLE IF EXISTS dbo.crashes_clean;
GO

SELECT
    TRY_CAST(r.COLLISION_ID AS BIGINT)                               AS collision_id,
    d.crash_date,
    DATEADD(SECOND, DATEDIFF(SECOND, 0, t.crash_time), CAST(d.crash_date AS DATETIME2(0))) AS crash_datetime,
    YEAR(d.crash_date)                                               AS crash_year,
    MONTH(d.crash_date)                                              AS crash_month,
    DATENAME(WEEKDAY, d.crash_date)                                  AS crash_weekday,
    DATEPART(HOUR, t.crash_time)                                     AS crash_hour,

    NULLIF(LTRIM(RTRIM(UPPER(r.BOROUGH))), '')                       AS borough,
    NULLIF(LTRIM(RTRIM(r.ZIP_CODE)), '')                             AS zip_code,

    -- coordinates outside NYC's bounding box (including 0,0) become NULL
    CASE WHEN la.v BETWEEN 40.4 AND 41.0 AND lo.v BETWEEN -74.3 AND -73.6
         THEN la.v END                                               AS latitude,
    CASE WHEN la.v BETWEEN 40.4 AND 41.0 AND lo.v BETWEEN -74.3 AND -73.6
         THEN lo.v END                                               AS longitude,

    NULLIF(LTRIM(RTRIM(UPPER(r.ON_STREET_NAME))), '')                AS on_street,
    NULLIF(LTRIM(RTRIM(UPPER(r.CROSS_STREET_NAME))), '')             AS cross_street,
    NULLIF(LTRIM(RTRIM(UPPER(r.OFF_STREET_NAME))), '')               AS off_street,

    ISNULL(TRY_CAST(r.NUMBER_OF_PERSONS_INJURED     AS INT), 0)      AS persons_injured,
    ISNULL(TRY_CAST(r.NUMBER_OF_PERSONS_KILLED      AS INT), 0)      AS persons_killed,
    ISNULL(TRY_CAST(r.NUMBER_OF_PEDESTRIANS_INJURED AS INT), 0)      AS pedestrians_injured,
    ISNULL(TRY_CAST(r.NUMBER_OF_PEDESTRIANS_KILLED  AS INT), 0)      AS pedestrians_killed,
    ISNULL(TRY_CAST(r.NUMBER_OF_CYCLIST_INJURED     AS INT), 0)      AS cyclists_injured,
    ISNULL(TRY_CAST(r.NUMBER_OF_CYCLIST_KILLED      AS INT), 0)      AS cyclists_killed,
    ISNULL(TRY_CAST(r.NUMBER_OF_MOTORIST_INJURED    AS INT), 0)      AS motorists_injured,
    ISNULL(TRY_CAST(r.NUMBER_OF_MOTORIST_KILLED     AS INT), 0)      AS motorists_killed,

    NULLIF(LTRIM(RTRIM(r.CONTRIBUTING_FACTOR_VEHICLE_1)), '')        AS factor_1,
    NULLIF(LTRIM(RTRIM(r.CONTRIBUTING_FACTOR_VEHICLE_2)), '')        AS factor_2,

    v1.vehicle_group                                                 AS vehicle_group_1,
    v2.vehicle_group                                                 AS vehicle_group_2,
    NULLIF(LTRIM(RTRIM(UPPER(r.VEHICLE_TYPE_CODE_1))), '')           AS vehicle_raw_1
INTO dbo.crashes_clean
FROM dbo.NYCMotorCollision AS r
CROSS APPLY (SELECT crash_date = TRY_CONVERT(DATE, r.CRASH_DATE, 101)) AS d
CROSS APPLY (SELECT crash_time = TRY_CONVERT(TIME(0), r.CRASH_TIME))   AS t
CROSS APPLY (SELECT v = TRY_CAST(r.LATITUDE  AS FLOAT))                AS la
CROSS APPLY (SELECT v = TRY_CAST(r.LONGITUDE AS FLOAT))                AS lo
CROSS APPLY dbo.fn_vehicle_group(r.VEHICLE_TYPE_CODE_1) AS v1
CROSS APPLY dbo.fn_vehicle_group(r.VEHICLE_TYPE_CODE_2) AS v2;
GO

-- 1.3 Severity flags and index
ALTER TABLE dbo.crashes_clean ADD
    has_injury      AS CAST(CASE WHEN persons_injured > 0 THEN 1 ELSE 0 END AS BIT),
    has_fatality    AS CAST(CASE WHEN persons_killed  > 0 THEN 1 ELSE 0 END AS BIT),
    is_ped_involved AS CAST(CASE WHEN pedestrians_injured + pedestrians_killed > 0 THEN 1 ELSE 0 END AS BIT),
    is_cyc_involved AS CAST(CASE WHEN cyclists_injured    + cyclists_killed    > 0 THEN 1 ELSE 0 END AS BIT),
    factor_1_known  AS CAST(CASE WHEN factor_1 IS NOT NULL AND factor_1 <> 'Unspecified' THEN 1 ELSE 0 END AS BIT);
GO
CREATE CLUSTERED INDEX ix_crashes_clean_year ON dbo.crashes_clean (crash_year, borough);
GO

-- 1.4 Recover missing boroughs from location (ESTIMATE - label as such).
--     A crash with coordinates but no borough takes the borough of its
--     ~100 m grid cell, only if the cell has >= 5 reported crashes and
--     >= 95% of them agree. Original borough column is left untouched.
ALTER TABLE dbo.crashes_clean ADD borough_filled NVARCHAR(50), borough_source VARCHAR(10);
GO
UPDATE dbo.crashes_clean
SET borough_filled = borough,
    borough_source = CASE WHEN borough IS NOT NULL THEN 'REPORTED' END;
GO
WITH cell AS (
    SELECT CAST(ROUND(latitude,3)  AS DECIMAL(7,3)) AS lat3,
           CAST(ROUND(longitude,3) AS DECIMAL(7,3)) AS lon3,
           borough, COUNT(*) AS n
    FROM dbo.crashes_clean
    WHERE borough IS NOT NULL AND latitude IS NOT NULL
    GROUP BY CAST(ROUND(latitude,3) AS DECIMAL(7,3)),
             CAST(ROUND(longitude,3) AS DECIMAL(7,3)), borough
),
ranked AS (
    SELECT lat3, lon3, borough, n,
           SUM(n) OVER (PARTITION BY lat3, lon3) AS cell_total,
           ROW_NUMBER() OVER (PARTITION BY lat3, lon3 ORDER BY n DESC) AS rn
    FROM cell
)
UPDATE c
SET c.borough_filled = r.borough, c.borough_source = 'INFERRED'
FROM dbo.crashes_clean AS c
JOIN ranked AS r
  ON r.lat3 = CAST(ROUND(c.latitude,3)  AS DECIMAL(7,3))
 AND r.lon3 = CAST(ROUND(c.longitude,3) AS DECIMAL(7,3))
WHERE c.borough IS NULL AND c.latitude IS NOT NULL
  AND r.rn = 1 AND r.cell_total >= 5 AND 1.0 * r.n / r.cell_total >= 0.95;
GO

/* ---------------------------------------------------------------------
   PART 2 - VALIDATION
   Expected: 2,206,393 rows; 0 bad dates/times; ~677,444 missing borough;
   yearly crashes 2012=100,545 ... 2024=91,305 ... 2025=59,195
   --------------------------------------------------------------------- */

-- V1. Row count and failed conversions
SELECT COUNT(*) AS rows_total,
       SUM(CASE WHEN crash_date IS NULL THEN 1 ELSE 0 END) AS bad_dates,
       SUM(CASE WHEN crash_hour IS NULL THEN 1 ELSE 0 END) AS bad_times,
       SUM(CASE WHEN borough    IS NULL THEN 1 ELSE 0 END) AS missing_borough,
       SUM(CASE WHEN latitude   IS NULL THEN 1 ELSE 0 END) AS missing_or_invalid_coords,
       SUM(CASE WHEN on_street  IS NULL THEN 1 ELSE 0 END) AS missing_on_street
FROM dbo.crashes_clean;

-- V2. Borough source (expect REPORTED 1,528,949 / INFERRED 320,035 / missing 357,409)
SELECT ISNULL(borough_source,'STILL MISSING') AS source, COUNT(*) AS crashes
FROM dbo.crashes_clean GROUP BY borough_source;

-- V3. Missing borough by year (shows why raw borough trends mislead)
SELECT crash_year, COUNT(*) AS crashes,
       SUM(CASE WHEN borough IS NULL THEN 1 ELSE 0 END) AS missing_borough,
       CAST(100.0 * SUM(CASE WHEN borough IS NULL THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS pct_missing
FROM dbo.crashes_clean GROUP BY crash_year ORDER BY crash_year;

-- V4. Vehicle grouping check, and raw labels still landing in OTHER
SELECT vehicle_group_1, COUNT(*) AS n FROM dbo.crashes_clean GROUP BY vehicle_group_1 ORDER BY n DESC;
SELECT TOP (30) vehicle_raw_1, COUNT(*) AS n FROM dbo.crashes_clean
WHERE vehicle_group_1 = 'OTHER' GROUP BY vehicle_raw_1 ORDER BY n DESC;

/* ---------------------------------------------------------------------
   PART 3 - COLLISION TRENDS
   --------------------------------------------------------------------- */

-- 3.1 Crashes per year with year-over-year change (full years)
WITH y AS (
    SELECT crash_year, COUNT(*) AS crashes,
           SUM(persons_injured) AS injured, SUM(persons_killed) AS killed
    FROM dbo.crashes_clean
    WHERE crash_year BETWEEN 2013 AND 2024
    GROUP BY crash_year
)
SELECT crash_year, crashes,
       CAST(100.0 * (crashes - LAG(crashes) OVER (ORDER BY crash_year))
            / NULLIF(LAG(crashes) OVER (ORDER BY crash_year), 0) AS DECIMAL(6,1)) AS yoy_pct,
       injured, killed,
       CAST(100.0 * injured / crashes AS DECIMAL(5,1)) AS injured_per_100_crashes
FROM y ORDER BY crash_year;

-- 3.2 Crashes by borough per year (uses recovered boroughs)
SELECT crash_year,
       SUM(CASE WHEN borough_filled = 'BROOKLYN'      THEN 1 ELSE 0 END) AS brooklyn,
       SUM(CASE WHEN borough_filled = 'QUEENS'        THEN 1 ELSE 0 END) AS queens,
       SUM(CASE WHEN borough_filled = 'MANHATTAN'     THEN 1 ELSE 0 END) AS manhattan,
       SUM(CASE WHEN borough_filled = 'BRONX'         THEN 1 ELSE 0 END) AS bronx,
       SUM(CASE WHEN borough_filled = 'STATEN ISLAND' THEN 1 ELSE 0 END) AS staten_island,
       SUM(CASE WHEN borough_filled IS NULL           THEN 1 ELSE 0 END) AS unknown,
       CAST(100.0 * SUM(CASE WHEN borough_filled IS NULL THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS pct_unknown
FROM dbo.crashes_clean
WHERE crash_year BETWEEN 2013 AND 2024
GROUP BY crash_year ORDER BY crash_year;

-- 3.3 Top 10 streets by crash count (all years; street names, not single locations)
SELECT TOP (10) on_street, COUNT(*) AS crashes,
       SUM(persons_injured) AS injured, SUM(persons_killed) AS killed
FROM dbo.crashes_clean
WHERE on_street IS NOT NULL
GROUP BY on_street ORDER BY crashes DESC;

-- 3.4 Top 10 intersections by crash count (A/B and B/A counted as one)
SELECT TOP (10)
       CASE WHEN on_street <= cross_street THEN on_street ELSE cross_street END AS street_1,
       CASE WHEN on_street <= cross_street THEN cross_street ELSE on_street END AS street_2,
       COUNT(*) AS crashes,
       SUM(persons_injured) AS injured, SUM(persons_killed) AS killed
FROM dbo.crashes_clean
WHERE on_street IS NOT NULL AND cross_street IS NOT NULL
GROUP BY CASE WHEN on_street <= cross_street THEN on_street ELSE cross_street END,
         CASE WHEN on_street <= cross_street THEN cross_street ELSE on_street END
ORDER BY crashes DESC;

-- 3.5 Intersections ranked by SEVERITY (min 150 crashes, 2013-2024).
--     Score = killed * 10 + injured (analyst weighting, confirm with leadership).
--     Uses borough_filled, so it may fill boroughs the report marked with *.
SELECT TOP (15)
       CASE WHEN on_street <= cross_street THEN on_street ELSE cross_street END AS street_1,
       CASE WHEN on_street <= cross_street THEN cross_street ELSE on_street END AS street_2,
       MIN(borough_filled) AS borough, COUNT(*) AS crashes,
       SUM(persons_injured) AS injured, SUM(persons_killed) AS killed,
       CAST(100.0 * SUM(persons_injured) / COUNT(*) AS DECIMAL(5,1)) AS injured_per_100,
       SUM(pedestrians_injured + pedestrians_killed) AS ped_casualties,
       SUM(cyclists_injured + cyclists_killed)       AS cyclist_casualties
FROM dbo.crashes_clean
WHERE on_street IS NOT NULL AND cross_street IS NOT NULL AND crash_year BETWEEN 2013 AND 2024
GROUP BY CASE WHEN on_street <= cross_street THEN on_street ELSE cross_street END,
         CASE WHEN on_street <= cross_street THEN cross_street ELSE on_street END
HAVING COUNT(*) >= 150
ORDER BY SUM(persons_killed) * 10 + SUM(persons_injured) DESC;

/* ---------------------------------------------------------------------
   PART 4 - CONTRIBUTING FACTORS
   --------------------------------------------------------------------- */

-- 4.1 Factor mentions across vehicles 1 and 2 (2013-2024)
SELECT TOP (15) factor, COUNT(*) AS mentions,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,1)) AS pct_of_all_mentions
FROM dbo.crashes_clean
CROSS APPLY (VALUES (factor_1), (factor_2)) v(factor)
WHERE factor IS NOT NULL AND crash_year BETWEEN 2013 AND 2024
GROUP BY factor ORDER BY mentions DESC;

-- 4.2 Causes by borough: share of crashes (with a recorded cause) citing each factor
SELECT borough_filled AS borough,
       COUNT(*) AS crashes_with_cause,
       CAST(100.0*SUM(CASE WHEN factor_1='Driver Inattention/Distraction' OR factor_2='Driver Inattention/Distraction' THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS distraction_pct,
       CAST(100.0*SUM(CASE WHEN factor_1='Failure to Yield Right-of-Way'  OR factor_2='Failure to Yield Right-of-Way'  THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS yield_pct,
       CAST(100.0*SUM(CASE WHEN factor_1='Following Too Closely'          OR factor_2='Following Too Closely'          THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS following_pct,
       CAST(100.0*SUM(CASE WHEN factor_1='Backing Unsafely'               OR factor_2='Backing Unsafely'               THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS backing_pct,
       CAST(100.0*SUM(CASE WHEN factor_1='Passing or Lane Usage Improper' OR factor_2='Passing or Lane Usage Improper' THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS lane_pct,
       CAST(100.0*SUM(CASE WHEN factor_1='Unsafe Speed'                   OR factor_2='Unsafe Speed'                   THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS speed_pct,
       CAST(100.0*SUM(CASE WHEN factor_1='Alcohol Involvement'            OR factor_2='Alcohol Involvement'            THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS alcohol_pct,
       CAST(100.0*SUM(CASE WHEN factor_1='Traffic Control Disregarded'    OR factor_2='Traffic Control Disregarded'    THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(5,1)) AS signal_pct
FROM dbo.crashes_clean
WHERE borough_filled IS NOT NULL
  AND crash_year BETWEEN 2013 AND 2024
  AND ( (factor_1 IS NOT NULL AND factor_1 <> 'Unspecified')
     OR (factor_2 IS NOT NULL AND factor_2 <> 'Unspecified') )
GROUP BY borough_filled
ORDER BY crashes_with_cause DESC;

-- 4.3 Which causes appear in fatal, pedestrian and cyclist crashes?
WITH c AS (
    SELECT collision_id, factor_1, factor_2,
           CASE WHEN persons_killed > 0 THEN 1 ELSE 0 END AS fatal,
           CASE WHEN pedestrians_injured + pedestrians_killed > 0 THEN 1 ELSE 0 END AS ped,
           CASE WHEN cyclists_injured + cyclists_killed > 0 THEN 1 ELSE 0 END AS cyc
    FROM dbo.crashes_clean
    WHERE crash_year BETWEEN 2013 AND 2024
      AND ( (factor_1 IS NOT NULL AND factor_1 <> 'Unspecified')
         OR (factor_2 IS NOT NULL AND factor_2 <> 'Unspecified') )
)
SELECT f.factor,
  CAST(100.0 * SUM(CASE WHEN c.factor_1 = f.factor OR c.factor_2 = f.factor THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS all_crashes_pct,
  CAST(100.0 * SUM(CASE WHEN c.fatal = 1 AND (c.factor_1 = f.factor OR c.factor_2 = f.factor) THEN 1 ELSE 0 END) / NULLIF(SUM(c.fatal),0) AS DECIMAL(5,1)) AS fatal_crashes_pct,
  CAST(100.0 * SUM(CASE WHEN c.ped = 1 AND (c.factor_1 = f.factor OR c.factor_2 = f.factor) THEN 1 ELSE 0 END) / NULLIF(SUM(c.ped),0) AS DECIMAL(5,1)) AS pedestrian_crashes_pct,
  CAST(100.0 * SUM(CASE WHEN c.cyc = 1 AND (c.factor_1 = f.factor OR c.factor_2 = f.factor) THEN 1 ELSE 0 END) / NULLIF(SUM(c.cyc),0) AS DECIMAL(5,1)) AS cyclist_crashes_pct
FROM c
CROSS JOIN (VALUES ('Driver Inattention/Distraction'), ('Failure to Yield Right-of-Way'),
                   ('Unsafe Speed'), ('Alcohol Involvement'), ('Traffic Control Disregarded'),
                   ('Following Too Closely'), ('Fatigued/Drowsy'), ('Driver Inexperience')) AS f(factor)
GROUP BY f.factor
ORDER BY fatal_crashes_pct DESC;

/* ---------------------------------------------------------------------
   PART 5 - INJURIES AND FATALITIES
   --------------------------------------------------------------------- */

-- 5.1 By borough and road-user group (2013-2024)
SELECT borough_filled AS borough, COUNT(*) AS crashes,
       SUM(persons_injured) AS injured, SUM(persons_killed) AS killed,
       CAST(100.0 * SUM(persons_injured) / COUNT(*) AS DECIMAL(5,1)) AS injured_per_100_crashes,
       CAST(1000.0 * SUM(persons_killed) / COUNT(*) AS DECIMAL(5,2)) AS killed_per_1000_crashes,
       SUM(pedestrians_injured) AS ped_inj, SUM(pedestrians_killed) AS ped_killed,
       SUM(cyclists_injured)    AS cyc_inj, SUM(cyclists_killed)    AS cyc_killed,
       SUM(motorists_injured)   AS mot_inj, SUM(motorists_killed)   AS mot_killed
FROM dbo.crashes_clean
WHERE borough_filled IS NOT NULL AND crash_year BETWEEN 2013 AND 2024
GROUP BY borough_filled ORDER BY killed DESC;

-- 5.2 Which group is most at risk (citywide, 2013-2024)
SELECT grp, injured, killed,
       CAST(1000.0 * killed / NULLIF(injured + killed, 0) AS DECIMAL(5,1)) AS deaths_per_1000_casualties
FROM (
    SELECT 'Pedestrians' AS grp, SUM(pedestrians_injured) AS injured, SUM(pedestrians_killed) AS killed
      FROM dbo.crashes_clean WHERE crash_year BETWEEN 2013 AND 2024
    UNION ALL
    SELECT 'Cyclists', SUM(cyclists_injured), SUM(cyclists_killed)
      FROM dbo.crashes_clean WHERE crash_year BETWEEN 2013 AND 2024
    UNION ALL
    SELECT 'Motorists', SUM(motorists_injured), SUM(motorists_killed)
      FROM dbo.crashes_clean WHERE crash_year BETWEEN 2013 AND 2024
) g ORDER BY deaths_per_1000_casualties DESC;

-- 5.3 Trends by group over time
SELECT crash_year,
       SUM(pedestrians_injured) AS ped_inj, SUM(pedestrians_killed) AS ped_killed,
       SUM(cyclists_injured)    AS cyc_inj, SUM(cyclists_killed)    AS cyc_killed,
       SUM(motorists_injured)   AS mot_inj, SUM(motorists_killed)   AS mot_killed
FROM dbo.crashes_clean
WHERE crash_year BETWEEN 2013 AND 2024
GROUP BY crash_year ORDER BY crash_year;

-- 5.4 Time of day: crashes and deaths by hour (2013-2024)
SELECT crash_hour, COUNT(*) AS crashes,
       SUM(persons_injured) AS injured, SUM(persons_killed) AS killed,
       CAST(1000.0 * SUM(persons_killed) / COUNT(*) AS DECIMAL(5,2)) AS killed_per_1000_crashes
FROM dbo.crashes_clean
WHERE crash_year BETWEEN 2013 AND 2024
GROUP BY crash_hour ORDER BY crash_hour;

/* ---------------------------------------------------------------------
   PART 6 - VEHICLE TYPES
   --------------------------------------------------------------------- */

-- 6.1 Involvement and severity (each crash counted once per vehicle group involved)
WITH v AS (
    SELECT DISTINCT collision_id, vg, persons_injured, persons_killed,
           pedestrians_injured, pedestrians_killed, cyclists_injured, cyclists_killed
    FROM dbo.crashes_clean
    CROSS APPLY (VALUES (vehicle_group_1), (vehicle_group_2)) x(vg)
    WHERE crash_year BETWEEN 2013 AND 2024 AND vg <> 'UNKNOWN'
)
SELECT vg AS vehicle_group,
       COUNT(*) AS crashes_involved,
       SUM(persons_injured) AS injured, SUM(persons_killed) AS killed,
       CAST(100.0 * SUM(persons_injured) / COUNT(*) AS DECIMAL(5,1)) AS injured_per_100_crashes,
       CAST(1000.0 * SUM(persons_killed) / COUNT(*) AS DECIMAL(5,2)) AS killed_per_1000_crashes,
       CAST(100.0 * SUM(CASE WHEN persons_injured + persons_killed > 0 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS pct_crashes_with_casualty,
       SUM(pedestrians_injured + pedestrians_killed) AS ped_casualties,
       SUM(cyclists_injured + cyclists_killed)       AS cyc_casualties
FROM v GROUP BY vg ORDER BY crashes_involved DESC;

-- 6.2 First-listed vehicle only (cross-check for double counting in 6.1)
SELECT vehicle_group_1 AS vehicle_group, COUNT(*) AS crashes,
       CAST(100.0 * SUM(persons_injured) / COUNT(*) AS DECIMAL(5,1)) AS injured_per_100,
       CAST(1000.0 * SUM(persons_killed) / COUNT(*) AS DECIMAL(5,2)) AS killed_per_1000
FROM dbo.crashes_clean
WHERE crash_year BETWEEN 2013 AND 2024 AND vehicle_group_1 <> 'UNKNOWN'
GROUP BY vehicle_group_1 ORDER BY crashes DESC;

/* ---------------------------------------------------------------------
   PART 7 - OPTIONAL: export-ready view for Power BI (connect directly)
   --------------------------------------------------------------------- */
CREATE OR ALTER VIEW dbo.vw_crashes_powerbi AS
SELECT collision_id, crash_date, crash_year, crash_month, crash_weekday, crash_hour,
       borough_filled AS borough, borough_source, zip_code, latitude, longitude,
       on_street, cross_street,
       persons_injured, persons_killed,
       pedestrians_injured, pedestrians_killed,
       cyclists_injured, cyclists_killed,
       motorists_injured, motorists_killed,
       factor_1, factor_2, vehicle_group_1, vehicle_group_2
FROM dbo.crashes_clean
WHERE crash_year BETWEEN 2013 AND 2024;
GO
