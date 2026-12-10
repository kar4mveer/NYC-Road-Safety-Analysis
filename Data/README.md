# Data

The raw dataset is **not stored in this repository** because it is about 465 MB, above GitHub's 100 MB file limit.

## Download

1. Open **NYC Open Data: Motor Vehicle Collisions – Crashes**:
   https://data.cityofnewyork.us/Public-Safety/Motor-Vehicle-Collisions-Crashes/h9gi-nx95
2. Click **Export**, then choose **CSV**.
3. Save the file in this folder as `Motor_Vehicle_Collisions_-_Crashes.csv`.

## Notes

- The version analysed has **2,206,393 rows** and 29 columns, covering July 2012 to 15 September 2025. NYC Open Data updates the file regularly, so a newer download will have more rows.
- Import it into SQL Server with every column as text, as described in the main README, then run `SQL/NYC_Collision_Analysis.sql`.
