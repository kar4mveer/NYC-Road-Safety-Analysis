<div align="center">

<img src="Images/banner.png" alt="NYC Road Safety Analysis" width="100%">

<br>

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Excel](https://img.shields.io/badge/Excel-Tables-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)
![Python](https://img.shields.io/badge/Python-Profiling-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Data](https://img.shields.io/badge/Data-NYC%20Open%20Data-1F3A5F?style=for-the-badge)

**What do 2 million crash records say about road safety in New York City?**

[Key findings](#-key-findings) · [Dashboard](#dashboard-design) · [Dataset](#dataset) · [Method](#methodology) · [Reproduce](#-how-to-reproduce) · [Recommendations](#-recommendations)

</div>

---

## 🎯 About the project

A full data analysis of motor vehicle collisions in New York City, 2013–2024, written from the point of view of an **NYC Department of Transportation data analyst** preparing a report for the Mayor's Office. The raw NYPD data is imported into **SQL Server**, cleaned and analysed with T-SQL, exported to **Excel** tables, and designed as a **Power BI** dashboard.

The project answers four questions:

| # | Question | Short answer |
|---|---|---|
| 1 | Are crashes rising or falling? | Falling (-61% since 2018), but injuries and deaths are not |
| 2 | Which boroughs, streets and intersections are most dangerous? | Brooklyn overall; Belt Parkway; Brookville / Rockaway Blvd |
| 3 | What causes crashes, and does it vary by borough? | Distraction leads everywhere; speed and ignored signals drive deaths |
| 4 | Who is at highest risk? | Pedestrians: 18% of injuries, 50% of deaths |

---

## 📊 Key findings

> Full years 2013–2024: **2,046,653 crashes · 658,635 people injured · 3,182 people killed**

### 1️⃣ Crashes are falling, injuries and deaths are not

| | 2018 | 2024 | Change |
|---|---:|---:|---:|
| Reported crashes | 231,564 | 91,305 | 🟢 **-61%** |
| People injured | 61,940 | 54,024 | 🟡 -13% |
| People killed | 231 | 267 | 🔴 **+16%** |
| Injured per 100 crashes | 26.7 | 59.2 | 🔴 more than doubled |

> ⚠️ The data cannot show whether crashes became more severe or whether fewer minor crashes are being reported. The decline should not be read as streets becoming safer.

### 2️⃣ Where it is most dangerous

| Borough | Crashes | Injured | Killed | Injured per 100 crashes |
|---|---:|---:|---:|---:|
| Brooklyn | 544,965 | 192,401 | 792 | 35.3 |
| Queens | 468,313 | 150,404 | 720 | 32.1 |
| Manhattan | 369,984 | 85,732 | 430 | 23.2 |
| Bronx | 259,126 | 91,835 | 414 | **35.4** |
| Staten Island | 72,401 | 22,483 | 129 | 31.1 |

- 🛣️ **Belt Parkway** is the deadliest street: 57 deaths and 10,520 injuries.
- 📍 Ranked by severity (deaths × 10 + injuries), **Brookville Blvd / Rockaway Blvd** is the top intersection.
- 🔁 **Rockaway Boulevard** and **Atlantic Avenue** each appear three times in the top 15, which points to corridor-level problems.

### 3️⃣ What causes crashes, and what causes deaths

| Cause | Share of all crashes | Share of **fatal** crashes |
|---|---:|---:|
| Driver distraction | 32.5% | 19.6% |
| 🚨 **Unsafe speed** | 2.7% | **19.4%** |
| Failure to yield | 9.8% | 14.0% |
| 🚨 **Signal / sign disregarded** | 3.1% | **12.8%** |
| Alcohol | 1.8% | 5.3% |

- **Distraction** is the top recorded cause in every borough (30% to 36%), but it drives crash *volume* more than deaths.
- **Speed** is about 7× more common in fatal crashes than in all crashes, and is recorded most in the **Bronx (4.0%)**, nearly 3× Manhattan.
- **Failure to yield** appears in **32% of pedestrian crashes**.

### 4️⃣ Who is at risk

| Group | Injured | Killed | Share of deaths | Deaths per 1,000 casualties |
|---|---:|---:|---:|---:|
| 🚶 Pedestrians | 118,898 | 1,570 | **50%** | **13.0** |
| 🚴 Cyclists | 57,828 | 254 | 8% | 4.4 |
| 🚗 Motorists | 472,862 | 1,296 | 42% | 2.7 |

- 🏍️ **Motorcycles** are the most lethal vehicle type (about 18 deaths per 1,000 crashes, roughly 18× a sedan). 🚛 **Trucks** kill at about 3× the sedan rate.
- 🌙 Between 9pm and 5:59am, **20% of crashes account for 42% of deaths**.
- 🚴 Cyclist injuries are the only group above their 2013 level (+26%).

---

<a id="dashboard-design"></a>

## 🖥️ Dashboard design

The Power BI dashboard has four pages. The images are **design mockups** drawn with the real results. The `.pbix` file is not included yet.

<table>
<tr>
<td align="center"><b>1. Overview</b><br><img src="Images/dash1.png" width="100%"></td>
<td align="center"><b>2. Where</b><br><img src="Images/dash2.png" width="100%"></td>
</tr>
<tr>
<td align="center"><b>3. Causes and road users</b><br><img src="Images/dash3.png" width="100%"></td>
<td align="center"><b>4. Vehicles and time</b><br><img src="Images/dash4.png" width="100%"></td>
</tr>
</table>

---

<a id="dataset"></a>

## 🗂️ Dataset

| | |
|---|---|
| **Source** | [NYC Open Data: Motor Vehicle Collisions – Crashes](https://data.cityofnewyork.us/Public-Safety/Motor-Vehicle-Collisions-Crashes/h9gi-nx95) (collected by the NYPD) |
| **Size** | 2,206,393 records · 29 columns · about 465 MB |
| **Period** | July 2012 to 15 September 2025 (analysis uses full years 2013–2024) |
| **Contains** | date and time, borough, ZIP, coordinates, streets, people injured and killed (pedestrians, cyclists, motorists), up to 5 contributing factors and 5 vehicle types |

> The raw CSV is **not included** in this repository because of its size. Download it from NYC Open Data and place it in `data/`.

<details>
<summary><b>🔍 Data quality issues found (click to expand)</b></summary>

<br>

| Field | Missing | How it was handled |
|---|---:|---|
| Borough / ZIP | 30.7% | Estimated from nearby reported crashes; 16.2% still missing |
| Latitude / longitude | 10.9% | 6,180 zero or invalid coordinates set to missing |
| On-street name | 21.7% | Excluded from street rankings |
| Cross street | 38.2% | Intersection rankings need both streets |
| First contributing factor | 0.4% blank, **33.5% "Unspecified"** | Reported separately, excluded from cause rankings |
| Vehicle type | 1,819 distinct spellings | Grouped into 13 categories |

</details>

---

## 🧰 Tech stack

| Tool | Used for |
|---|---|
| 🗄️ **SQL Server (T-SQL), SSMS** | Import, cleaning, transformation and all analysis queries |
| 📗 **Excel** | Output tables with formulas, ready to load into Power BI |
| 📊 **Power BI** | Dashboard design and DAX measures |
| 🐍 **Python** (pandas, matplotlib) | Initial profiling and chart images |
| 📝 **Word** | 11-page report for non-technical readers |

---

## 📁 Project structure

```
NYC-Road-Safety-Analysis/
├── README.md
├── data/                               # place the raw CSV here (not tracked)
├── SQL/
│   └── NYC_Collision_Analysis.sql      # full pipeline: clean, validate, analyse
├── Excel/
│   └── NYC_Collision_Tables_for_PowerBI.xlsx
├── Report/
│   └── NYC_Traffic_Safety_Report.docx  # report for the Mayor's Office
└── Images/
    ├── banner.png
    ├── dash1.png ... dash4.png         # dashboard mockups
    └── chart_1.png ... chart_7.png     # charts used in the report
```

---

<a id="methodology"></a>

## ⚙️ Methodology

```mermaid
flowchart LR
    A[NYC Open Data CSV<br/>2.2M rows] --> B[SQL Server staging<br/>all columns as text]
    B --> C[crashes_clean<br/>types, dates, flags,<br/>13 vehicle groups]
    C --> D[Borough estimate<br/>from nearby crashes]
    D --> E[Analysis queries<br/>trends, causes, injuries, vehicles]
    E --> F[Excel tables]
    F --> G[Power BI dashboard]
    E --> H[Word report]
```

<details>
<summary><b>1. Import</b></summary>

<br>

The CSV is loaded with the SSMS **Import Flat File** wizard into `dbo.NYCMotorCollision`, with **every column as text** (`NVARCHAR(255)`, nulls allowed). The wizard's default type guesses fail on this file, for example `bit` for death counts and `smallint` for ZIP codes. Row count after import: **2,206,393**.

</details>

<details>
<summary><b>2. Cleaning</b></summary>

<br>

- Dates and times converted with `TRY_CONVERT`, so bad values become `NULL` instead of failing. No bad dates were found.
- Text fields trimmed and upper-cased; blanks set to `NULL`.
- Coordinates outside New York City's bounding box (including 0,0) set to `NULL`.
- Injury and death counts converted to integers.
- **Vehicle types** standardised with an inline function into 13 groups (Sedan, SUV/Station Wagon, Truck/Commercial, Motorcycle, E-bike/E-scooter and others). Many source labels are cut off at 4–5 characters (for example `AMBU`, `E-SCO`), so the patterns allow for that.
- Derived columns: year, month, weekday, hour, and flags for injury, fatality, pedestrian and cyclist involvement.

</details>

<details>
<summary><b>3. Borough estimation</b></summary>

<br>

Missing boroughs made trends misleading: the share of crashes with no borough rose from 25% in 2015 to 38% in 2017. For crashes that have coordinates but no borough, the borough is taken from the roughly 100 m grid cell around them, only when that cell holds at least 5 reported crashes and at least 95% of them agree.

| Source | Crashes | Share |
|---|---:|---:|
| Reported | 1,528,949 | 69.3% |
| **Estimated** | 320,035 | 14.5% |
| Still missing | 357,409 | 16.2% |

The original borough column is never overwritten, and each row is labelled `REPORTED` or `INFERRED`.

</details>

<details>
<summary><b>4. Analysis choices</b></summary>

<br>

- **Full years only (2013–2024).** 2012 starts in July and 2025 ends in September.
- **Severity** means any injury or death. The data has no serious-injury level.
- **Rates, not just counts.** Counts mostly follow traffic volume, so comparisons use injuries per 100 crashes and deaths per 1,000 crashes.
- **Intersection ranking** uses `deaths × 10 + injuries` for intersections with at least 150 crashes. This weighting is an analyst's choice.
- **Top causes** exclude "Unspecified" and the catch-all "Other Vehicular".
- **Vehicle involvement** counts each crash once per vehicle group involved.

</details>

---

## 🚀 How to reproduce

1. Download the CSV from NYC Open Data into `data/`.
2. In SSMS, create a database, for example `NYCMotorCollision`.
3. Right-click the database, choose **Tasks → Import Flat File**, select the CSV, and name the table `NYCMotorCollision`.
4. On the *Modify Columns* page, set **every column to `nvarchar(255)`** and tick **Allow Nulls** for all.
5. Confirm the import:
   ```sql
   SELECT COUNT(*) FROM dbo.NYCMotorCollision;   -- expect 2,206,393
   ```
6. Open `SQL/NYC_Collision_Analysis.sql` and run **Part 1** (preparation) once. It takes a few minutes.
7. Run the validation queries in Part 2, then any analysis query in Parts 3 to 6.
8. For Power BI, connect to SQL Server and import the view `dbo.vw_crashes_powerbi`, plus the sheets from the Excel workbook.

<details>
<summary><b>💡 Example query: severity-ranked intersections</b></summary>

<br>

```sql
SELECT TOP (15)
       CASE WHEN on_street <= cross_street THEN on_street ELSE cross_street END AS street_1,
       CASE WHEN on_street <= cross_street THEN cross_street ELSE on_street END AS street_2,
       COUNT(*) AS crashes,
       SUM(persons_injured) AS injured, SUM(persons_killed) AS killed
FROM dbo.crashes_clean
WHERE on_street IS NOT NULL AND cross_street IS NOT NULL
  AND crash_year BETWEEN 2013 AND 2024
GROUP BY CASE WHEN on_street <= cross_street THEN on_street ELSE cross_street END,
         CASE WHEN on_street <= cross_street THEN cross_street ELSE on_street END
HAVING COUNT(*) >= 150
ORDER BY SUM(persons_killed) * 10 + SUM(persons_injured) DESC;
```

Putting the two street names in a fixed order means "A / B" and "B / A" count as one intersection.

</details>

---

## ✅ Recommendations

| | Action | Evidence |
|---|---|---|
| 🏎️ | **Speed management** on parkways, expressways and corridors such as Belt Parkway and Rockaway Boulevard, with extra enforcement from 9pm to 6am | Speed is in 19.4% of fatal crashes; 42% of deaths occur 9pm–6am |
| 🚦 | **Signal compliance** (red-light cameras, signal timing review) at the top severity intersections | Disregarded signals are 4× more common in fatal crashes |
| 🚶 | **Pedestrian protection**: leading pedestrian intervals, daylighting, turn calming | Pedestrians are 50% of deaths; failure to yield is in 32% of pedestrian crashes |
| 🚴 | **Cycling infrastructure** in Brooklyn and Manhattan | Cyclist injuries up 26% since 2013; about 69% occur in these two boroughs |
| 🚛 | **Heavy-vehicle and motorcycle safety** | Trucks kill at about 3× and motorcycles at about 18× the sedan rate |
| 📱 | **Distracted-driving campaign** | Top recorded cause in every borough; it drives crash volume more than deaths |
| 🗃️ | **Better crash data** | 33% of causes "Unspecified"; no serious-injury, speed or traffic-volume fields |

---

## ⚠️ Limitations

- **No exposure data.** There are no traffic volumes, population or walking and cycling counts, so risk per trip cannot be calculated.
- **Causes are recorded after the fact.** Speed, alcohol and fatigue are likely under-reported.
- **Some borough data is estimated** (14.5% of crashes), and 16.2% is still unknown.
- **Falling crash counts may partly reflect reporting changes**, not only real change in road safety.
- **Street names are not locations.** Names such as Broadway or 3 Avenue run through several boroughs, so the street ranking is best read as corridors.
- **Vehicle rates describe the crash, not the vehicle.** Injuries belong to the crash, and the first-listed vehicle is not a measure of fault.

---

## 🔭 Possible next steps

- [ ] Join traffic volume, population and ridership data to calculate true risk rates
- [ ] Add a hotspot map using the cleaned coordinates
- [ ] Run before-and-after analysis for specific street redesigns or speed cameras
- [ ] Build and publish the Power BI file using the mockups as the layout
- [ ] Forecast crashes and deaths with a time-series model

---

<div align="center">

### 👤 Author

**Karamveer Singh** · [LinkedIn](https://www.linkedin.com/in/kar4mveer) · [Email](mailto:karamveersingh0804@gmail.com)

⭐ If you found this project useful, consider giving it a star.

<sub>Data: NYC Open Data / NYPD, subject to the [NYC Open Data terms of use](https://www.nyc.gov/html/data/terms.html). Add a license for your own code (for example MIT).</sub>

</div>
