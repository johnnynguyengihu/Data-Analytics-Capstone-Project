-- =====================================================================
-- DASHBOARD SOURCE TABLES
-- One small table per Tableau sheet, so Tableau never has to join
-- daily and hourly data itself (that join repeated every daily row
-- once per hour and inflated totals, counts and averages).
--
-- Inputs:
--   master_daily_summary  -> built in analyze_aggregate_data.sql
--                            (one row per user per day)
--   hourlySteps_merged    -> hourlySteps_merged.csv uploaded as-is
-- =====================================================================


-- ---------------------------------------------------------------------
-- 0. CHECK: master_daily_summary must have exactly one row per user-day.
--    Expected result: 940 rows, 0 duplicate keys.
-- ---------------------------------------------------------------------
SELECT
  COUNT(*)                                             AS total_rows,
  COUNT(*) - COUNT(DISTINCT FORMAT('%d|%t', Id, ActivityDay)) AS duplicate_keys
FROM `bold-momentum-471601-r3.bellabeat_dataset.master_daily_summary`;


-- ---------------------------------------------------------------------
-- 1. DAILY TABLE FOR TABLEAU (one row per user per day)
--    Use this as the only data source for the daily sheets and KPI tiles.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily` AS
SELECT
  Id,
  ActivityDay,
  FORMAT_DATE('%A', ActivityDay)           AS day_name,
  EXTRACT(DAYOFWEEK FROM ActivityDay)      AS day_num,      -- 1 = Sunday
  TotalSteps,
  CASE
    WHEN TotalSteps < 5000  THEN 'Low Activity (<5k)'
    WHEN TotalSteps < 10000 THEN 'Moderate Activity (5k-10k)'
    ELSE 'High Activity (10k+)'
  END                                      AS activity_level,
  DailySedentaryMinutes,
  DailyTotalMinutesAsleep,                 -- NULL when no sleep was logged
  TotalSteps = 0                           AS is_non_wear_day
FROM `bold-momentum-471601-r3.bellabeat_dataset.master_daily_summary`;


-- ---------------------------------------------------------------------
-- 2. AVERAGE STEPS BY WEEKDAY
--    Use AVG, not SUM: the date range (Apr 12 - May 12, 2016) contains
--    five Tuesdays, Wednesdays and Thursdays but only four of the other days,
--    so totals make mid-week look busier than it is.
--    Expected: Saturday 8,153 (highest) ... Sunday 6,933 (lowest).
-- ---------------------------------------------------------------------
SELECT
  day_num,
  day_name,
  COUNT(DISTINCT ActivityDay)   AS calendar_days,
  ROUND(AVG(TotalSteps), 0)     AS avg_steps
FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily`
GROUP BY day_num, day_name
ORDER BY day_num;


-- ---------------------------------------------------------------------
-- 3. AVERAGE STEPS PER USER OVER TIME
--    Average, not total: fewer users log data near the end of the period,
--    which makes a total line drop even when activity hasn't changed.
-- ---------------------------------------------------------------------
SELECT
  ActivityDay,
  COUNT(DISTINCT Id)            AS users_logging,
  ROUND(AVG(TotalSteps), 0)     AS avg_steps
FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily`
GROUP BY ActivityDay
ORDER BY ActivityDay;


-- ---------------------------------------------------------------------
-- 4. 10,000-STEP GOAL
--    a) share of user-days in each activity band
--       Expected: <5k 303 days, 5k-10k 334, 10k+ 303 (940 total)
--    b) users whose average is at least 10,000 steps
--       Expected: 7 of 33
-- ---------------------------------------------------------------------
SELECT
  activity_level,
  COUNT(*)                                            AS user_days,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)    AS pct_of_days
FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily`
GROUP BY activity_level
ORDER BY activity_level;

SELECT
  COUNTIF(avg_steps >= 10000)   AS users_reaching_10k,
  COUNT(*)                      AS total_users
FROM (
  SELECT Id, AVG(TotalSteps) AS avg_steps
  FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily`
  GROUP BY Id
);


-- ---------------------------------------------------------------------
-- 5. STEPS VS SLEEP (one point per user, for the scatter plot)
--    Only days with both a sleep record and some steps are used.
--    Run the CORR query below before stating a relationship on the
--    dashboard: report the r value it returns, whatever it is.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE `bold-momentum-471601-r3.bellabeat_dataset.dashboard_steps_sleep` AS
SELECT
  Id,
  COUNT(*)                                  AS days_with_sleep,
  ROUND(AVG(TotalSteps), 0)                 AS avg_steps,
  ROUND(AVG(DailyTotalMinutesAsleep), 0)    AS avg_minutes_asleep
FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily`
WHERE DailyTotalMinutesAsleep IS NOT NULL
  AND NOT is_non_wear_day
GROUP BY Id;

SELECT
  ROUND(CORR(TotalSteps, DailyTotalMinutesAsleep), 2)       AS r_user_days,
  (SELECT ROUND(CORR(avg_steps, avg_minutes_asleep), 2)
     FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_steps_sleep`) AS r_per_user,
  (SELECT ROUND(CORR(TotalSteps, DailySedentaryMinutes), 2)
     FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily`
     WHERE NOT is_non_wear_day)                              AS r_steps_vs_sedentary,
  ROUND(CORR(DailySedentaryMinutes, DailyTotalMinutesAsleep), 2) AS r_sedentary_vs_sleep
FROM `bold-momentum-471601-r3.bellabeat_dataset.dashboard_daily`
WHERE DailyTotalMinutesAsleep IS NOT NULL
  AND NOT is_non_wear_day;


-- ---------------------------------------------------------------------
-- 6. AVERAGE STEPS BY HOUR OF DAY (backs the "5-7 PM peak" finding)
--    Expected peak: 6 PM (599), then 7 PM (583) and 5 PM (550);
--    noon (549) is a close fourth.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE `bold-momentum-471601-r3.bellabeat_dataset.dashboard_hourly` AS
SELECT
  EXTRACT(HOUR FROM CAST(ActivityHour AS TIMESTAMP)) AS hour_of_day,
  ROUND(AVG(StepTotal), 0)                           AS avg_steps
FROM `bold-momentum-471601-r3.bellabeat_dataset.hourlySteps_merged`
GROUP BY hour_of_day
ORDER BY hour_of_day;
