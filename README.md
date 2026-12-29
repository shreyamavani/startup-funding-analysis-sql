# Indian Startup Funding Analysis (MySQL)

## Business question
Where has investor money gone in Indian startups, and how has that changed?

## Dataset
[Indian Startup Funding (Kaggle)](https://www.kaggle.com/datasets/sudalairajkumar/indian-startup-funding): 3,044 deals, mainly 2015 to early 2020. The data is not included here.

## Tools
MySQL Workbench: views, CTEs, CASE, REGEXP, LAG, DENSE_RANK, ROW_NUMBER and running totals. Built with AI assistance.

## How to run
1. Create the database `startup_project` and a table `funding_raw` with text columns: sr_no, funding_date, startup_name, industry, sub_vertical, city, investors, investment_type, amount_usd, remarks.
2. Import the CSV into it.
3. Run `startup_funding_analysis.sql` from top to bottom.

## Data cleaning
- Removed stray characters and merged city spellings (for example Bangalore and Bengaluru).
- Extracted the year from inconsistent dates.
- Converted amounts from text to numbers. Only 2,073 of 3,044 deals have a usable amount.
- Corrected a Rapido deal recorded as $3.9 billion: the figure was in rupees. It was about [$54.9 million](https://inc42.com/buzz/exclusive-rapido-closes-series-b-funding-round-at-55-mn).
- Merged selected name variants of Ola, Flipkart and OYO.

## Key findings
- Recorded deals peaked in 2016 (993), then fell to 687 in 2017 and 310 in 2018.
- Ola received the most disclosed funding in 2015 (about $1.16 billion).
- Flipkart received the most overall (about $4.76 billion).
- The top 10 startups received 42.4% of all disclosed funding.
- Bengaluru took about 42.7% of disclosed funding among deals with a city, followed by Mumbai (14.4%) and Gurugram (11.3%).

![Top 10 concentration](top10_concentration.png)

## Recommendations
- Investors: check how much of any sector or city total comes from a few very large deals.
- Founders: do not read headline totals as typical of an early-stage raise.
- Analysts: validate unusually large values before reporting them.

## Limitations
Historical data with many undisclosed amounts. Some company names may still be split. A fall in recorded deals may partly reflect how the data was collected, and 2020 is incomplete.
