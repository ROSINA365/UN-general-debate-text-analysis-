# How UN Member States Talk About Hunger, Refugees, and Climate

**A text analysis of 2,128 UN General Debate speeches, 2015–2025**

Every September, world leaders speak at the UN General Assembly. Their speeches show which problems each country wants the world to care about. This project uses text analytics in R to study how countries talked about three global issues during the first ten years of the Sustainable Development Goals (SDGs):

- **Hunger and food security** (SDG 2: Zero Hunger)
- **Refugees and displacement** (SDG target 10.7 and the promise to "leave no one behind")
- **Climate change** (SDG 13: Climate Action)

Final project for **DSCI 784 Text Analytics**, MS in Business Analytics, Beacom School of Business, University of South Dakota (Fall 2026), under the guidance of Dr. Tiahrt.

---

## Research questions

1. **Main topics:** What main topics do countries talk about? *(topic modeling, LDA)*
2. **Frequency:** How often do countries mention hunger, refugees, and climate, and how has this changed over time? *(keyword counts per 1,000 words, keyword in context)*
3. **Tone:** Is the language around these issues mostly positive or negative? *(sentiment analysis, bing and AFINN lexicons)*
4. **Regional differences:** How do UN subregions compare, especially Eastern Africa against Northern America and Western Europe? *(TF-IDF, and questions 1–3 by subregion)*

## Data

- **Source:** [UN General Debate Corpus 1946–2025, Version 14](https://doi.org/10.7910/DVN/0TJX8Y) (Jankin, Baturo & Dasandi), Harvard Dataverse.
- **Selection:** the 2,128 speeches from 2015 to 2025, given by 196 speakers (195 countries and the European Union).
- **Balance:** every year has 190 to 196 speeches. Subregions differ in size (2 to 18 countries), so results are reported as rates and averages, not totals.
- **Regions:** countries were grouped with the UN M49 standard (5 regions, 22 subregions) using the `countrycode` package.

## Methods

1. **Tokenization:** speeches split into single words, and into sentences for the tone analysis (`tidytext`).
2. **Cleaning:** removed stop words, 27 UN procedural words (such as "assembly" and "president"), numbers, short words, and country names. 4.39 million words became 1.76 million.
3. **Exploratory analysis:** word frequencies, a word cloud, and the top 20 words.
4. **Frequency:** keyword mentions per 1,000 words, so long and short speeches are compared fairly, plus keyword-in-context checks.
5. **Sentiment:** sentence-level scores with the bing and AFINN lexicons, after removing the issue keywords and misleading words such as "well" and "compact".
6. **TF-IDF:** the most distinctive words for each subregion, treating each subregion as one document.
7. **Topic modeling:** LDA with Gibbs sampling (10 topics) using the `topicmodels` package.

## Key findings

- **Climate is mentioned most** (3.17 mentions per 1,000 words, in 87% of speeches), ahead of refugees (1.84) and hunger (0.92).
- **Climate overtook refugees in 2019**, the year of the UN Climate Action Summit and the youth climate strikes, and stayed ahead every year after. It peaked in 2021, ahead of COP26.
- **Hunger mentions peaked in 2022**, at about four times their 2015 level, when the war in Ukraine blocked grain exports and the Horn of Africa faced a severe drought.
- **Small Pacific island states talk about climate the most.** Polynesia's rate (10.60) is more than three times the average.
- **Hunger is described in the most negative tone.** Climate is the only issue with a slightly positive tone.
- **Eastern Europe sounds more negative about hunger than Eastern Africa** (−1.88 vs −0.38 on the AFINN scale).
- **The topic model found COVID-19 on its own**, without being told about the pandemic. The topic rose to about 21% of speech content in 2021 and almost disappeared by 2025.
- **Multilateralism (countries working together) grew from 4% to 29%** of speech content between 2015 and 2025.

## Repository contents

| File | What it is |
|---|---|
| `Speech_Analysis.R` | R script for the full analysis: cleaning, word frequency, keyword rates, sentiment, TF-IDF, topic modeling and all charts |
| `Text_Analytics_Project_Report_Revised.docx` | Final project report (Word) |
| `UN_Debate_Presentation_Plain_final.pptx` | Class presentation slides (PowerPoint) |

## How to run the code

1. Download the corpus from the [Harvard Dataverse page](https://doi.org/10.7910/DVN/0TJX8Y), keep the speeches from 2015 to 2025, add each country's UN region and subregion with the `countrycode` package, and save the result as `ungdc_2015_2025.rds` in a `data` folder.
2. Install the packages:
   ```r
   install.packages(c("tidyverse", "tidytext", "topicmodels",
                      "wordcloud", "RColorBrewer"))
   ```
3. At the top of `Speech_Analysis.R`, change `project_path` to the folder on your computer that contains the `data` folder.
4. Run the script from top to bottom. Charts are saved to a `figures` folder and tables to an `output` folder.

## Limitations

- The analysis measures words, not actions, and the counts do not show causes.
- The sentiment lexicons were not built for diplomatic language.
- Some subregions have only two countries, and some speeches are English translations.

## Author

**Sharon Rosina Wamalwa**, MS in Business Analytics, University of South Dakota

## Acknowledgments

Thank you to Dr. Tiahrt for guidance and feedback throughout this project.

## References

- Blei, D. M., Ng, A. Y., & Jordan, M. I. (2003). Latent Dirichlet allocation. *Journal of Machine Learning Research, 3*, 993–1022.
- Grün, B., & Hornik, K. (2011). topicmodels: An R package for fitting topic models. *Journal of Statistical Software, 40*(13), 1–30.
- Jankin, S., Baturo, A., & Dasandi, N. (2017). *United Nations General Debate Corpus 1946–2025* (Version 14) [Data set]. Harvard Dataverse. https://doi.org/10.7910/DVN/0TJX8Y
- Silge, J., & Robinson, D. (2016). tidytext: Text mining and analysis using tidy data principles in R. *Journal of Open Source Software, 1*(3), 37.
