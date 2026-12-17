# Bellabeat Data Analysis Case Study
**Tools Used:** SQL (BigQuery), Tableau

## Project Overview
An analysis of smart device fitness data to unlock new growth opportunities for Bellabeat, a high-tech manufacturer of health-focused products for women.

## The Process
**Prepare:** Used the FitBit Fitness Tracker Data (CC0 Public Domain): 33 users, 940 user-days, April 12 – May 12, 2016.

**Process** ([`process_data.sql`](process_data.sql)): Cleaned activity, sleep and heart-rate data in **SQL**: parsed dates, removed duplicate records, and left missing sleep and heart-rate values as NULL so they don't count as zeros in averages.

**Analyze** ([`analyze_aggregate_data.sql`](analyze_aggregate_data.sql), [`dashboard_views.sql`](dashboard_views.sql)): Joined daily activity, sleep, heart rate and weight into one row per user per day, then built one summary table per chart (weekday averages, hourly averages, 10,000-step goal, steps vs. sleep).

**Share:** Built a dashboard of daily, weekly and hourly activity patterns, using averages per user-day so that days with more users or more calendar occurrences don't count extra.

## Key Insights & Dashboard
<!-- Add your Tableau Public link here:
[View the Interactive Tableau Dashboard](https://public.tableau.com/...)
-->

![Bellabeat analysis dashboard: average daily steps, users reaching 10,000 steps, peak hour and least active day, with charts of steps over time, by weekday, by step range and by hour](images/dashboard.png)

**Key Findings:**
* **Most users fall short of 10,000 steps.** Average daily steps are 7,638, and only 7 of 33 users average 10,000 or more.
* **Activity peaks in the early evening.** Average steps are highest from 5 to 7 PM (peak at 6 PM, 599 steps per hour), with a smaller peak at noon.
* **Sunday is the least active day** (6,933 average steps); Saturday is the most active (8,153).
* **Users log long sedentary periods.** Every user averages more than 10 hours a day of recorded sedentary time. This figure likely includes some time the device was not worn or the user was asleep, so it is an upper bound.

## Recommendations
* **Notification Strategy:** Send "Evening Push" alerts around 4:30 PM, just before the natural activity peak, to help users reach their step goals before the day ends.
* **Sunday Engagement:** Target Sunday, the least active day, with challenges or reminders in the app.
* **Sleep Integration:** Market the "Leaf" tracker's ability to show how daily activity relates to sleep and recovery.

## Limitations
* Small sample (33 users) over one month, with no demographic data, so results may not represent Bellabeat's female customer base.
* Fewer users logged sleep and heart rate than activity, so analyses using those fields cover a subset of users.
