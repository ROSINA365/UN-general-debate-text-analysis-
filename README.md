# Hunger, Refugees and Climate: What 2,128 UN Speeches Reveal

**How countries talked about these issues at the UN General Debate, 2015 to 2025**

![R](https://img.shields.io/badge/Language-R-276DC3) ![Text Analytics](https://img.shields.io/badge/Course-DSCI%20784%20Text%20Analytics-6a1b9a) ![Speeches](https://img.shields.io/badge/Speeches-2%2C128-2e7d32)

Every September, world leaders come to New York for the UN General Assembly, and each country gives a speech. These speeches show what each country wants the world to care about. This project uses text analytics in R to study how countries talked about three global issues during the first ten years of the Sustainable Development Goals (SDGs).

Final project for **DSCI 784 Text Analytics**, MS in Business Analytics, Beacom School of Business, University of South Dakota (Fall 2026), under the guidance of **Dr. Tiahrt**.

---

## Contents

- [Why I chose this topic](#why-i-chose-this-topic)
- [Research questions](#research-questions)
- [Data](#data)
- [Methodology](#methodology)
- [Results](#results)
- [Surprising results](#surprising-results)
- [Recommendations](#recommendations)
- [Limitations](#limitations)
- [Repository contents](#repository-contents)
- [How to run the code](#how-to-run-the-code)

---

## Why I chose this topic

Over the past ten years, three issues kept coming up because of what was happening in the world.

| Refugees | Hunger | Climate |
|---|---|---|
| 2015: more than 1 million people crossed the Mediterranean into Europe, many fleeing the war in Syria. | COVID-19 and the war in Ukraine (2022) pushed food prices up. | 2015: almost every country signed the Paris Agreement, to keep warming well below 2°C, ideally 1.5°C. |
| Today: more than 100 million people are forced from their homes (Sudan, Gaza, Ukraine). | A long drought hit the Horn of Africa, 2020 to 2023. | 2021: COP26 in Glasgow, where leaders met to raise their emissions targets. |
| No SDG of its own: target 10.7 and the promise to "leave no one behind" | **SDG 2: Zero Hunger** | **SDG 13: Climate Action** |

The **Sustainable Development Goals (SDGs)** are 17 goals that all UN countries agreed to in 2015 to end poverty, protect the planet and improve people's lives by 2030. The SDGs started in 2015, so I studied 2015 to 2025.

## Research questions

| # | Question | Method |
|---|---|---|
| 1 | What main topics do countries talk about? | Topic modeling (LDA) groups words that often appear together into topics. |
| 2 | How often do they mention hunger, refugees and climate, and how has it changed? | Keyword counts per 1,000 words, so long and short speeches are compared fairly. |
| 3 | What tone do they use? | Sentiment analysis (AFINN and bing) scores words as positive or negative. |

Each question is also answered **by UN subregion**, to compare parts of the world.

## Data

| 11,141 | 2015 to 2025 | 2,128 | 196 |
|:---:|:---:|:---:|:---:|
| speeches in the full UN General Debate Corpus | the years I selected: the SDG period | speeches in my data, one per country per year | speakers: 195 countries plus the European Union |

- **Source:** [UN General Debate Corpus 1946–2025, Version 14](https://doi.org/10.7910/DVN/0TJX8Y), created by Slava Jankin, Alexander Baturo and Niheer Dasandi, shared on Harvard Dataverse.
- **Balanced years:** every year has 190 to 196 speeches.
- **Regions:** countries were grouped with the UN M49 standard (5 regions, 22 subregions) using each speech's three-letter country code and the `countrycode` package. Subregions differ in size (2 to 18 countries), so I compare averages, not totals.

<p align="center">
  <img src="figures/fig00_map_subregions.png" alt="Map of the 22 UN M49 subregions" width="750">
</p>

## Methodology

| Step | What I did |
|---|---|
| 1. Load | Read the 2,128 speeches (2015 to 2025) into R. |
| 2. Group | Added each country's UN region and subregion. |
| 3. Tokenize | Split each speech into single words, and into sentences for tone. |
| 4. Clean | Removed stop words ("the", "and"), UN routine words ("assembly", "president"), numbers and country names: **4.39M → 1.76M words**. |
| 5. Explore | Counted how often each word is used: word cloud and top 20 words. |
| 6. Analyse | Q1: topic modeling (10 topics). Q2: keyword mentions per 1,000 words. Q3: sentiment score for each sentence. |
| 7. Compare | Looked at the results by year and by subregion, and drew the charts. |

**Tools:** R and RStudio · `tidyverse` (data) · `tidytext` (words and sentences) · `countrycode` (UN regions) · `topicmodels` (topics) · `ggplot2` (charts) · `wordcloud`

---

## Results

### First look: development, peace and security lead

The top words are **development, peace and security**, the main pillars of the UN's work. **Climate is already fifth** (used 9,590 times).

<p align="center">
  <img src="figures/fig01_wordcloud.png" alt="Word cloud of the most used words" width="45%">
  <img src="figures/fig02_top20_words.png" alt="Bar chart of the 20 most frequent words" width="50%">
</p>

### Q1: What main topics do countries talk about?

<p align="center">
  <img src="figures/fig08_topics_by_year.png" alt="Area chart of the share of each topic by year" width="800">
</p>

- **Top 3 topics overall:** development commitments (18%), history and stories (15%), climate and oceans (11%).
- **Working together (multilateralism) grew from 4% to 29%** and is now the biggest topic. The UN has faced funding cuts and calls for reform, and it turned 80 in 2025.
- **COVID-19** was almost zero before 2020, about 21% in 2021, and almost gone by 2025.

<details>
<summary><b>See topics by subregion</b></summary>
<p align="center">
  <img src="figures/fig09_topics_by_subregion.png" alt="Heatmap of average topic share by subregion" width="800">
</p>
</details>

### Q2: Climate is mentioned most, ahead since 2019

<p align="center">
  <img src="figures/fig03_trend_by_issue.png" alt="Line chart of mentions per 1,000 words by year" width="800">
</p>

| Issue | Mentions per 1,000 words | What happened |
|---|:---:|---|
| **Climate** | **3.17** (in 87% of speeches) | 2019 spike: UN Climate Action Summit and youth climate strikes. 2020 dip: COVID-19. 2021 peak: COP26. |
| **Refugees** | 1.84 | Peak in 2016 (Syrian war, first UN refugee summit). Fell after the 2018 Global Compact. |
| **Hunger** | 0.92 | Low until 2022, then about 4×: the Ukraine war blocked grain exports; Horn of Africa drought. |

*Mentions per 1,000 words = (mentions ÷ words in the speech) × 1,000*

### Q2 by subregion: small islands talk about climate the most

<p align="center">
  <img src="figures/fig04c_heatmap_climate.png" alt="Heatmap of climate mentions by subregion and year" width="700">
</p>

| Climate mentions per 1,000 words | |
|---|:---:|
| Polynesia (Tuvalu, Samoa, Tonga) | **10.60** |
| Micronesia (Kiribati, Marshall Islands) | 7.26 |
| Melanesia (Fiji, Vanuatu) | 7.21 |
| Average, all speeches | 3.17 |
| Western Asia (Saudi Arabia, UAE, Iraq) | 0.98 |

Many Pacific islands sit only a few metres above the sea. The surprise is **Western Asia**: it faces extreme heat but rarely talks about climate.

<details>
<summary><b>See hunger and refugee heatmaps</b></summary>
<p align="center">
  <img src="figures/fig04a_heatmap_hunger.png" alt="Heatmap of hunger mentions by subregion and year" width="48%">
  <img src="figures/fig04b_heatmap_refugees.png" alt="Heatmap of refugee mentions by subregion and year" width="48%">
</p>
</details>

### Q3: Hunger is most negative; climate is slightly positive

<p align="center">
  <img src="figures/fig05_tone_by_issue.png" alt="Share of positive, neutral and negative sentences by issue" width="750">
</p>

| Issue | Average AFINN score per sentence |
|---|:---:|
| Hunger | **−0.73** |
| Refugees | −0.47 |
| Climate | **+0.12** |

Below 0 = negative, above 0 = positive. AFINN scores about 2,500 words from −5 to +5; the bing dictionary gave the same order. I expected all three to be negative, since they are crises. Climate was the surprise: leaders talk about it with action and solutions.

### Q3 by subregion

<p align="center">
  <img src="figures/fig06_tone_by_subregion.png" alt="Average tone by subregion for each issue" width="800">
</p>

- **Hunger** is negative in 21 of 22 subregions. Most negative: **Eastern Europe (−1.88)**, where hunger comes up with war and blocked grain exports. Only positive: **Western Africa**.
- **Refugees** are negative almost everywhere. Most negative: Middle Africa (DR Congo, Central African Republic).
- **Climate** is positive in most subregions. Most positive: **Western Asia (+0.68)**. Negative where disasters hit: the Caribbean (hurricanes) and Southern Asia (Pakistan floods, 2022).

### Most distinctive words by subregion (TF-IDF)

<p align="center">
  <img src="figures/fig07_tfidf_subregions.png" alt="Most distinctive words for six subregions" width="800">
</p>

---

## Surprising results

1. **Climate overtook refugees in 2019.** Refugee crises didn't stop (Rohingya, people leaving Venezuela), but they got less attention.
2. **Eastern Europe sounds more negative about hunger than Eastern Africa** (−1.88 vs −0.38).
3. **Climate is the only issue with a positive tone.**
4. **Western Asia talks least about climate, but most positively** (0.98 mentions per 1,000 words, tone +0.68).
5. **Western Africa is the only subregion positive about hunger.**
6. **The topic model found COVID-19 by itself.** No one told it there was a pandemic.

## Recommendations

| From Q2 | From Q3 |
|---|---|
| **Keep hunger and refugees on the agenda before a crisis.** Mentions rose only in crisis years (refugees 2016, hunger 2022). Groups like WFP and UNHCR can push for steady attention. | **Talk about hunger and refugees with solutions.** Climate stays on the agenda with a hopeful, action-focused tone. Linking hunger and refugees to clear solutions may keep leaders engaged. |

## Limitations

- **Words, not actions:** a country can talk about hunger without acting on it. The results do not show causes.
- **General dictionaries:** AFINN and bing were not built for diplomatic language, so some words may be misread.
- Some subregions have only two countries, and some speeches are English translations.

---

## Repository contents

| File / folder | What it is |
|---|---|
| `Speech_Analysis.R` | R script for the full analysis: cleaning, word frequency, keyword rates, sentiment, TF-IDF, topic modeling and all charts |
| `Text_Analytics_Project_Report_Revised.docx` | Final project report (Word) |
| `UN_Debate_Presentation_Plain_final.pptx` | Class presentation slides (PowerPoint) |
| `figures/` | Charts used in this README |

## How to run the code

1. Download the corpus from the [Harvard Dataverse page](https://doi.org/10.7910/DVN/0TJX8Y), keep the speeches from 2015 to 2025, add each country's UN region and subregion with the `countrycode` package, and save the result as `ungdc_2015_2025.rds` in a `data` folder.
2. Install the packages:
   ```r
   install.packages(c("tidyverse", "tidytext", "topicmodels",
                      "wordcloud", "RColorBrewer"))
   ```
3. At the top of `Speech_Analysis.R`, change `project_path` to the folder on your computer that contains the `data` folder.
4. Run the script from top to bottom. Charts are saved to a `figures` folder and tables to an `output` folder.

## Author

**Sharon Rosina Wamalwa**, MS in Business Analytics, University of South Dakota

## Acknowledgments

Thank you to Dr. Tiahrt for guidance and feedback throughout this project.

## References

- Blei, D. M., Ng, A. Y., & Jordan, M. I. (2003). Latent Dirichlet allocation. *Journal of Machine Learning Research, 3*, 993–1022.
- Grün, B., & Hornik, K. (2011). topicmodels: An R package for fitting topic models. *Journal of Statistical Software, 40*(13), 1–30.
- Jankin, S., Baturo, A., & Dasandi, N. (2017). *United Nations General Debate Corpus 1946–2025* (Version 14) [Data set]. Harvard Dataverse. https://doi.org/10.7910/DVN/0TJX8Y
- Silge, J., & Robinson, D. (2016). tidytext: Text mining and analysis using tidy data principles in R. *Journal of Open Source Software, 1*(3), 37.
