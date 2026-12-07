# DSCI 784 Text Analytics Project - Step 1: Text Preparation and Keyword Analysis
# Sharon Rosina Wamalwa

# Load packages
library(tidyverse)
library(tidytext)

# Set the file paths and create folders for figures and output tables
project_path <- "D:/Fall 2026/2026 Fall Project Capstone DSCI 784/Project"
data_path <- file.path(project_path, "data")
fig_path <- file.path(project_path, "figures")
out_path <- file.path(project_path, "output")
dir.create(fig_path, showWarnings = FALSE)
dir.create(out_path, showWarnings = FALSE)

# Load the saved 2015-2025 corpus
speeches <- readRDS(file.path(data_path, "ungdc_2015_2025.rds"))

# Check the number of rows and the column names
dim(speeches)
names(speeches)

# Check the first rows
speeches %>%
  select(doc_id, country, country_name, year, post, region, subregion) %>%
  head(10)

# Check speeches per region
speeches %>%
  count(region)




# Store the number of speeches
n_docs <- nrow(speeches)

# Check the share of speeches that use each procedural word
tokens_raw %>%
  filter(word %in% custom_stop$word) %>%
  distinct(doc_id, word) %>%
  count(word, name = "n_speeches") %>%
  mutate(pct_of_speeches = round(100 * n_speeches / n_docs, 1)) %>%
  arrange(desc(pct_of_speeches)) %>%
  print(n = 30)

# Remove standard stop words, procedural words, numbers, and words shorter than 3 letters
tokens_clean <- tokens_raw %>%
  anti_join(stop_words, by = "word") %>%
  anti_join(custom_stop, by = "word") %>%
  filter(!str_detect(word, "\\d"), nchar(word) >= 3)

# Compare token counts at each cleaning stage
tokens_no_stop <- anti_join(tokens_raw, stop_words, by = "word")
cleaning_summary <- tibble(
  Stage = c("Raw tokens", "After removing standard stop words",
            "After removing procedural words, numbers, and short words"),
  `Total tokens` = c(nrow(tokens_raw), nrow(tokens_no_stop), nrow(tokens_clean)),
  `Unique tokens` = c(n_distinct(tokens_raw$word), n_distinct(tokens_no_stop$word),
                      n_distinct(tokens_clean$word))
)
print(cleaning_summary)
write_csv(cleaning_summary, file.path(out_path, "cleaning_summary.csv"))

# Save the cleaned tokens and speech lengths for the next steps
saveRDS(tokens_clean, file.path(data_path, "tokens_clean.rds"))
saveRDS(doc_length, file.path(data_path, "doc_length.rds"))





# Install the word cloud packages
install.packages(c("wordcloud", "RColorBrewer"))

# Load packages for the word cloud
library(wordcloud)
library(RColorBrewer)

# Question 1 (first look): What words do countries use most often?
# Count words across all speeches
word_counts <- tokens_clean %>%
  count(word, sort = TRUE)

# Show the 20 most frequent words
print(head(word_counts, 20))

# Figure 1: word cloud of the 100 most frequent words
set.seed(784)
png(file.path(fig_path, "fig01_wordcloud_overall.png"), width = 2400, height = 1800, res = 300)
wordcloud(words = word_counts$word, freq = word_counts$n, max.words = 100,
          random.order = FALSE, rot.per = 0.15, scale = c(3.5, 0.5),
          colors = brewer.pal(8, "Dark2"))
dev.off()

# Figure 2: bar chart of the 20 most frequent words
p_top <- word_counts %>%
  slice_max(n, n = 20) %>%
  ggplot(aes(x = n, y = reorder(word, n))) +
  geom_col(fill = "steelblue") +
  scale_x_continuous(labels = scales::comma) +
  labs(title = "20 most frequent words in UN General Debate speeches, 2015-2025",
       x = "Number of times used", y = NULL) +
  theme_minimal(base_size = 11)
p_top
ggsave(file.path(fig_path, "fig02_top20_words.png"), p_top, width = 8, height = 5.5, dpi = 300)







# Question 2: How often do countries mention hunger, refugees, and climate?
# Define the keyword list for each issue
keywords <- bind_rows(
  tibble(issue = "Hunger and food security",
         word = c("hunger", "hungry", "famine", "food", "malnutrition", "starvation",
                  "drought", "droughts", "crops", "agriculture", "agricultural",
                  "harvest", "harvests")),
  tibble(issue = "Refugees and displacement",
         word = c("refugee", "refugees", "displaced", "displacement", "migrant",
                  "migrants", "migration", "asylum", "humanitarian", "camps")),
  tibble(issue = "Climate change",
         word = c("climate", "warming", "emissions", "carbon", "flood", "floods",
                  "flooding", "cyclone", "cyclones", "adaptation", "resilience"))
)
issue_order <- c("Hunger and food security", "Refugees and displacement", "Climate change")

# Find every keyword in the cleaned tokens
keyword_hits <- tokens_clean %>%
  inner_join(keywords, by = "word")

# Count how often each keyword is used
keyword_counts <- keyword_hits %>%
  count(issue, word, sort = TRUE)
print(keyword_counts, n = 40)

# Calculate mentions per 1,000 words for each speech and issue
doc_rates <- speeches %>%
  select(doc_id, country, country_name, year, region, subregion) %>%
  crossing(issue = issue_order) %>%
  left_join(count(keyword_hits, doc_id, issue, name = "mentions"), by = c("doc_id", "issue")) %>%
  left_join(doc_length, by = "doc_id") %>%
  mutate(mentions = replace_na(mentions, 0),
         rate = mentions / total_words * 1000)

# Table: total mentions, share of speeches, and rate per 1,000 words by issue
issue_summary <- doc_rates %>%
  group_by(issue) %>%
  summarise(
    total_mentions = sum(mentions),
    speeches_mentioning = sum(mentions > 0),
    pct_of_speeches = round(100 * mean(mentions > 0), 1),
    rate_per_1000_words = round(sum(mentions) / sum(total_words) * 1000, 2)
  ) %>%
  arrange(factor(issue, levels = issue_order))
print(issue_summary)

# Table: rate per 1,000 words by issue and year
year_rates <- doc_rates %>%
  group_by(issue, year) %>%
  summarise(rate = round(sum(mentions) / sum(total_words) * 1000, 2), .groups = "drop") %>%
  pivot_wider(names_from = issue, values_from = rate) %>%
  select(year, all_of(issue_order))
print(year_rates)

# Save the tables and keyword data for the next parts
write_csv(keyword_counts, file.path(out_path, "q2_keyword_counts.csv"))
write_csv(issue_summary, file.path(out_path, "q2_issue_summary.csv"))
write_csv(year_rates, file.path(out_path, "q2_year_rates.csv"))
saveRDS(keywords, file.path(data_path, "keywords.rds"))
saveRDS(doc_rates, file.path(data_path, "doc_rates.rds"))




# Question 2: How has attention to each issue changed from year to year?
# Calculate the rate per 1,000 words for each issue and year
trend_all <- doc_rates %>%
  group_by(issue, year) %>%
  summarise(rate = sum(mentions) / sum(total_words) * 1000, .groups = "drop") %>%
  mutate(issue = factor(issue, levels = issue_order))

# Figure 3: trend lines of mentions per 1,000 words, 2015-2025
p_trend <- ggplot(trend_all, aes(x = year, y = rate, color = issue)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 2.5) +
  scale_x_continuous(breaks = 2015:2025) +
  scale_color_manual(values = c("Hunger and food security" = "#D55E00",
                                "Refugees and displacement" = "#0072B2",
                                "Climate change" = "#009E73")) +
  labs(title = "Mentions of hunger, refugees, and climate in UN General Debate speeches",
       x = "Year", y = "Mentions per 1,000 words", color = NULL) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
p_trend
ggsave(file.path(fig_path, "fig03_trend_by_issue.png"), p_trend, width = 8, height = 5, dpi = 300)





# Question 4: How do UN subregions compare on hunger, refugees, and climate?
# Set the order of subregions by region
region_order <- c("Africa", "Americas", "Asia", "Europe", "Oceania", "Other")
subregion_order <- speeches %>%
  distinct(region, subregion) %>%
  arrange(factor(region, levels = region_order), subregion) %>%
  pull(subregion)

# Table: mentions per 1,000 words by subregion and issue, 2015-2025
subregion_rates <- doc_rates %>%
  group_by(region, subregion, issue) %>%
  summarise(rate = round(sum(mentions) / sum(total_words) * 1000, 2), .groups = "drop") %>%
  pivot_wider(names_from = issue, values_from = rate) %>%
  select(region, subregion, all_of(issue_order)) %>%
  arrange(factor(subregion, levels = subregion_order))
print(subregion_rates, n = 25)
write_csv(subregion_rates, file.path(out_path, "q4_subregion_rates.csv"))

# Calculate the rate for each subregion, year, and issue (European Union left out)
subregion_year <- doc_rates %>%
  filter(subregion != "Other") %>%
  group_by(issue, subregion, year) %>%
  summarise(rate = sum(mentions) / sum(total_words) * 1000, .groups = "drop") %>%
  mutate(subregion = factor(subregion, levels = rev(subregion_order)))

# Figures 4a-4c: heatmap of mentions per 1,000 words by subregion and year for each issue
for (i in seq_along(issue_order)) {
  p_heat <- subregion_year %>%
    filter(issue == issue_order[i]) %>%
    ggplot(aes(x = factor(year), y = subregion, fill = rate)) +
    geom_tile(color = "white") +
    scale_fill_viridis_c(option = "magma", direction = -1, name = "Mentions per\n1,000 words") +
    labs(title = paste0(issue_order[i], ": mentions per 1,000 words by UN subregion"),
         x = "Year", y = NULL) +
    theme_minimal(base_size = 11) +
    theme(panel.grid = element_blank())
  print(p_heat)
  ggsave(file.path(fig_path, paste0("fig04", letters[i], "_heatmap_",
                                    c("hunger", "refugees", "climate")[i], ".png")),
         p_heat, width = 9, height = 7, dpi = 300)
}



# Show the climate change rate for each subregion
print(select(subregion_rates, subregion, `Climate change`), n = 25)





# Question 2: How are the keywords used in context?
# Make a lowercase copy of each speech with single spaces
speeches_kwic <- speeches %>%
  mutate(text_lower = str_squish(str_to_lower(text)))

# Function to show a keyword with up to 8 words before and after it
kwic <- function(term, data = speeches_kwic, n = 5, seed = 784) {
  pattern <- paste0("(?:\\S+\\s+){0,8}\\b", term, "\\b(?:\\s+\\S+){0,8}")
  set.seed(seed)
  data %>%
    filter(str_detect(text_lower, paste0("\\b", term, "\\b"))) %>%
    slice_sample(n = n) %>%
    mutate(context = str_extract(text_lower, pattern)) %>%
    select(country_name, year, subregion, context)
}

# Function to print KWIC results as readable lines
show_kwic <- function(tbl, term) {
  cat("\n=====", toupper(term), "=====\n")
  writeLines(paste0(tbl$country_name, " (", tbl$year, "): ...", tbl$context, "..."))
}

# Check how often "change" is part of the phrase "climate change"
change_check <- speeches_kwic %>%
  summarise(change_total = sum(str_count(text_lower, "\\bchange\\b")),
            climate_change = sum(str_count(text_lower, "\\bclimate change\\b"))) %>%
  mutate(pct_climate_change = round(100 * climate_change / change_total, 1))
print(change_check)

# Find the words that most often follow "humanitarian"
humanitarian_next <- speeches_kwic %>%
  mutate(next_word = str_match_all(text_lower, "\\bhumanitarian\\s+([a-z]+)")) %>%
  pull(next_word) %>%
  map_dfr(~ tibble(word = .x[, 2])) %>%
  count(word, sort = TRUE)
print(head(humanitarian_next, 10))

# Show 5 random examples for each main keyword
for (term in c("food", "humanitarian", "refugees", "climate", "famine")) {
  show_kwic(kwic(term), term)
}

# Show examples from Eastern Africa for drought and refugees
eastern_africa <- filter(speeches_kwic, subregion == "Eastern Africa")
show_kwic(kwic("drought", data = eastern_africa), "drought (Eastern Africa)")
show_kwic(kwic("refugees", data = eastern_africa), "refugees (Eastern Africa)")

# Save the KWIC examples and checks
kwic_all <- map_dfr(c("food", "humanitarian", "refugees", "climate", "famine"),
                    ~ mutate(kwic(.x), keyword = .x))
write_csv(kwic_all, file.path(out_path, "q2_kwic_examples.csv"))
write_csv(humanitarian_next, file.path(out_path, "q2_humanitarian_next_word.csv"))




# Step 2: Sentiment Analysis
#

# Load packages
library(tidyverse)
library(tidytext)

# Set the file paths
project_path <- "D:/Fall 2026/2026 Fall Project Capstone DSCI 784/Project"
data_path <- file.path(project_path, "data")
fig_path <- file.path(project_path, "figures")
out_path <- file.path(project_path, "output")

# Load the saved corpus and keyword list
speeches <- readRDS(file.path(data_path, "ungdc_2015_2025.rds"))
keywords <- readRDS(file.path(data_path, "keywords.rds"))
issue_order <- c("Hunger and food security", "Refugees and displacement", "Climate change")

# Question 3: Is the language around hunger, refugees, and climate positive or negative?
# Split each speech into sentences and number them
sentences <- speeches %>%
  select(doc_id, country, country_name, year, region, subregion, text) %>%
  unnest_tokens(sentence, text, token = "sentences") %>%
  group_by(doc_id) %>%
  mutate(sentence_id = row_number()) %>%
  ungroup()

# Store and show the total number of sentences
n_sentences <- nrow(sentences)
n_sentences

# Build one search pattern per issue from the keyword list
issue_patterns <- keywords %>%
  group_by(issue) %>%
  summarise(pattern = paste0("\\b(", paste(word, collapse = "|"), ")\\b"))
print(issue_patterns)

# Keep the sentences that mention each issue (a sentence can belong to more than one issue)
issue_sentences <- map_dfr(seq_len(nrow(issue_patterns)), function(i) {
  sentences %>%
    filter(str_detect(sentence, issue_patterns$pattern[i])) %>%
    mutate(issue = issue_patterns$issue[i])
})

# Table: number of sentences for each issue
sentence_summary <- issue_sentences %>%
  count(issue, name = "issue_sentences") %>%
  mutate(pct_of_all_sentences = round(100 * issue_sentences / n_sentences, 2)) %>%
  arrange(factor(issue, levels = issue_order))
print(sentence_summary)

# Show 3 example sentences for each issue
set.seed(784)
issue_sentences %>%
  group_by(issue) %>%
  slice_sample(n = 3) %>%
  ungroup() %>%
  mutate(line = paste0("[", issue, "] ", country_name, " (", year, "): ", str_trunc(sentence, 200))) %>%
  pull(line) %>%
  writeLines()

# Save the sentences for the sentiment step
saveRDS(issue_sentences, file.path(data_path, "issue_sentences.rds"))
write_csv(sentence_summary, file.path(out_path, "q3_sentence_summary.csv"))








install.packages("textdata")
# Load the bing and AFINN sentiment lexicons (type 1 to download AFINN if asked)
bing <- get_sentiments("bing")
# Load the AFINN-111 lexicon from the author's GitHub page (the original server timed out)
afinn <- read_tsv("https://raw.githubusercontent.com/fnielsen/afinn/master/afinn/data/AFINN-111.txt",
                  col_names = c("word", "value"), show_col_types = FALSE)

# Check the lexicon
nrow(afinn)
head(afinn)

# Question 3: Is the language around hunger, refugees, and climate positive or negative?
# Split the issue sentences into words and remove the keywords so they do not score themselves
sentence_words <- issue_sentences %>%
  unnest_tokens(word, sentence, drop = FALSE) %>%
  anti_join(keywords %>% select(word), by = "word")

# Score each sentence with bing (positive words minus negative words)
bing_scores <- sentence_words %>%
  inner_join(bing, by = "word") %>%
  count(issue, doc_id, sentence_id, sentiment) %>%
  pivot_wider(names_from = sentiment, values_from = n, values_fill = 0) %>%
  mutate(bing_score = positive - negative)

# Score each sentence with AFINN (sum of word scores)
afinn_scores <- sentence_words %>%
  inner_join(afinn, by = "word") %>%
  group_by(issue, doc_id, sentence_id) %>%
  summarise(afinn_score = sum(value), .groups = "drop")

# Join the scores to all issue sentences (sentences with no sentiment words score 0)
sentence_scores <- issue_sentences %>%
  left_join(select(bing_scores, issue, doc_id, sentence_id, bing_score),
            by = c("issue", "doc_id", "sentence_id")) %>%
  left_join(afinn_scores, by = c("issue", "doc_id", "sentence_id")) %>%
  mutate(bing_score = replace_na(bing_score, 0),
         afinn_score = replace_na(afinn_score, 0),
         tone = case_when(bing_score > 0 ~ "Positive",
                          bing_score < 0 ~ "Negative",
                          TRUE ~ "Neutral"))

# Table: share of positive, negative, and neutral sentences and average scores by issue
tone_summary <- sentence_scores %>%
  group_by(issue) %>%
  summarise(
    sentences = n(),
    pct_positive = round(100 * mean(tone == "Positive"), 1),
    pct_negative = round(100 * mean(tone == "Negative"), 1),
    pct_neutral = round(100 * mean(tone == "Neutral"), 1),
    mean_bing = round(mean(bing_score), 2),
    mean_afinn = round(mean(afinn_score), 2)
  ) %>%
  arrange(factor(issue, levels = issue_order))
print(tone_summary, width = Inf)

# Table: 10 most common positive and negative words for each issue (bing)
top_sentiment_words <- sentence_words %>%
  inner_join(bing, by = "word") %>%
  count(issue, sentiment, word, sort = TRUE) %>%
  group_by(issue, sentiment) %>%
  slice_max(n, n = 10, with_ties = FALSE) %>%
  ungroup() %>%
  arrange(factor(issue, levels = issue_order), sentiment, desc(n))
print(top_sentiment_words, n = 60)

# Save the scores and tables for the next part
saveRDS(sentence_scores, file.path(data_path, "sentence_scores.rds"))
write_csv(tone_summary, file.path(out_path, "q3_tone_summary.csv"))
write_csv(top_sentiment_words, file.path(out_path, "q3_top_sentiment_words.csv"))







# Question 3 (check): Does the result hold when misleading words are removed?
# Define words that the lexicons score wrongly in UN speeches
misleading_words <- tibble(word = c("well", "like", "compact", "insecurity", "issue", "issues"))

# Remove the misleading words from the sentence words
sentence_words_adj <- sentence_words %>%
  anti_join(misleading_words, by = "word")

# Score each sentence again with bing
bing_scores_adj <- sentence_words_adj %>%
  inner_join(bing, by = "word") %>%
  count(issue, doc_id, sentence_id, sentiment) %>%
  pivot_wider(names_from = sentiment, values_from = n, values_fill = 0) %>%
  mutate(bing_score = positive - negative)

# Score each sentence again with AFINN
afinn_scores_adj <- sentence_words_adj %>%
  inner_join(afinn, by = "word") %>%
  group_by(issue, doc_id, sentence_id) %>%
  summarise(afinn_score = sum(value), .groups = "drop")

# Join the adjusted scores to all issue sentences
sentence_scores_adj <- issue_sentences %>%
  left_join(select(bing_scores_adj, issue, doc_id, sentence_id, bing_score),
            by = c("issue", "doc_id", "sentence_id")) %>%
  left_join(afinn_scores_adj, by = c("issue", "doc_id", "sentence_id")) %>%
  mutate(bing_score = replace_na(bing_score, 0),
         afinn_score = replace_na(afinn_score, 0),
         tone = case_when(bing_score > 0 ~ "Positive",
                          bing_score < 0 ~ "Negative",
                          TRUE ~ "Neutral"))

# Table: adjusted share of positive, negative, and neutral sentences and average scores
tone_summary_adj <- sentence_scores_adj %>%
  group_by(issue) %>%
  summarise(
    sentences = n(),
    pct_positive = round(100 * mean(tone == "Positive"), 1),
    pct_negative = round(100 * mean(tone == "Negative"), 1),
    pct_neutral = round(100 * mean(tone == "Neutral"), 1),
    mean_bing = round(mean(bing_score), 2),
    mean_afinn = round(mean(afinn_score), 2)
  ) %>%
  arrange(factor(issue, levels = issue_order))
print(tone_summary_adj, width = Inf)

# Table: compare the original and adjusted average scores
tone_compare <- tone_summary %>%
  select(issue, bing_original = mean_bing, afinn_original = mean_afinn) %>%
  left_join(select(tone_summary_adj, issue, bing_adjusted = mean_bing, afinn_adjusted = mean_afinn),
            by = "issue")
print(tone_compare, width = Inf)

# Save the adjusted scores and tables for the subregion charts
saveRDS(sentence_scores_adj, file.path(data_path, "sentence_scores_adj.rds"))
write_csv(tone_summary_adj, file.path(out_path, "q3_tone_summary_adjusted.csv"))
write_csv(tone_compare, file.path(out_path, "q3_tone_compare.csv"))








# Set the order of subregions by region
region_order <- c("Africa", "Americas", "Asia", "Europe", "Oceania", "Other")
subregion_order <- speeches %>%
  distinct(region, subregion) %>%
  arrange(factor(region, levels = region_order), subregion) %>%
  pull(subregion)

# Question 3: What share of sentences about each issue is positive, neutral, or negative?
tone_share <- sentence_scores_adj %>%
  count(issue, tone) %>%
  group_by(issue) %>%
  mutate(pct = 100 * n / sum(n)) %>%
  ungroup() %>%
  mutate(issue = factor(issue, levels = rev(issue_order)),
         tone = factor(tone, levels = c("Negative", "Neutral", "Positive")))

# Figure 5: stacked bar chart of sentence tone by issue
p_tone <- ggplot(tone_share, aes(x = pct, y = issue, fill = tone)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = paste0(round(pct, 1), "%")),
            position = position_stack(vjust = 0.5), color = "white", size = 3.8) +
  scale_fill_manual(values = c("Negative" = "#C0392B", "Neutral" = "grey60", "Positive" = "#2E86C1")) +
  labs(title = "Tone of sentences about hunger, refugees, and climate (bing lexicon)",
       x = "Percent of sentences", y = NULL, fill = NULL) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom", panel.grid = element_blank())
p_tone
ggsave(file.path(fig_path, "fig05_tone_by_issue.png"), p_tone, width = 8, height = 4, dpi = 300)

# Question 4: How does the tone differ between subregions?
subregion_tone <- sentence_scores_adj %>%
  filter(subregion != "Other") %>%
  group_by(issue, region, subregion) %>%
  summarise(sentences = n(), mean_afinn = mean(afinn_score), .groups = "drop") %>%
  mutate(issue = factor(issue, levels = issue_order),
         subregion = factor(subregion, levels = rev(subregion_order)),
         direction = if_else(mean_afinn >= 0, "More positive", "More negative"))

# Table: number of sentences and average AFINN score by subregion and issue
subregion_tone_table <- subregion_tone %>%
  mutate(mean_afinn = round(mean_afinn, 2)) %>%
  select(region, subregion, issue, sentences, mean_afinn) %>%
  pivot_wider(names_from = issue, values_from = c(sentences, mean_afinn)) %>%
  arrange(factor(subregion, levels = subregion_order))
print(subregion_tone_table, n = 25, width = Inf)
write_csv(subregion_tone_table, file.path(out_path, "q4_subregion_tone.csv"))

# Figure 6: diverging bar chart of average tone by subregion for each issue
p_sub_tone <- ggplot(subregion_tone, aes(x = mean_afinn, y = subregion, fill = direction)) +
  geom_col(width = 0.7) +
  geom_vline(xintercept = 0, color = "black", linewidth = 0.4) +
  facet_wrap(~ issue) +
  scale_fill_manual(values = c("More negative" = "#C0392B", "More positive" = "#2E86C1")) +
  labs(title = "Average tone of sentences by UN subregion (AFINN lexicon)",
       x = "Average AFINN score per sentence (below 0 = negative, above 0 = positive)",
       y = NULL, fill = NULL) +
  theme_minimal(base_size = 10) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
p_sub_tone
ggsave(file.path(fig_path, "fig06_tone_by_subregion.png"), p_sub_tone, width = 11, height = 7, dpi = 300)





# Question 4 : Remove names so TF-IDF shows themes instead of countries
# Find the share of times each word is written with a capital letter in the original text
capital_share <- speeches %>%
  select(doc_id, text) %>%
  unnest_tokens(word_original, text, to_lower = FALSE) %>%
  mutate(word = str_remove(str_to_lower(word_original), "['’]s$"),
         is_capital = str_detect(word_original, "^[A-Z]")) %>%
  group_by(word) %>%
  summarise(pct_capital = mean(is_capital), .groups = "drop")

# Treat words capitalized in more than half of their uses as names
name_words <- capital_share %>%
  filter(pct_capital > 0.5)
nrow(name_words)
head(arrange(name_words, desc(pct_capital)), 15)

# Count each word in each subregion without names and contractions (European Union left out)
subregion_words <- tokens_clean %>%
  filter(subregion != "Other") %>%
  semi_join(shared_words, by = "word") %>%
  anti_join(name_words, by = "word") %>%
  filter(!str_detect(word, "['’.]")) %>%
  count(subregion, word, name = "n")

# Calculate TF-IDF with each subregion as one document
subregion_tfidf <- subregion_words %>%
  bind_tf_idf(word, subregion, n) %>%
  arrange(desc(tf_idf))

# Table: 8 most distinctive words for every subregion
tfidf_top_table <- subregion_tfidf %>%
  group_by(subregion) %>%
  slice_max(tf_idf, n = 8, with_ties = FALSE) %>%
  summarise(top_words = paste(word, collapse = ", ")) %>%
  arrange(factor(subregion, levels = subregion_order))
print(tfidf_top_table, n = 25, width = Inf)
write_csv(tfidf_top_table, file.path(out_path, "q4_tfidf_top_words.csv"))

# Figure 7: 10 most distinctive words for the six selected subregions
p_tfidf <- subregion_tfidf %>%
  filter(subregion %in% tfidf_regions) %>%
  group_by(subregion) %>%
  slice_max(tf_idf, n = 10, with_ties = FALSE) %>%
  ungroup() %>%
  mutate(subregion = factor(subregion, levels = tfidf_regions),
         word = reorder_within(word, tf_idf, subregion)) %>%
  ggplot(aes(x = tf_idf, y = word, fill = subregion)) +
  geom_col(show.legend = FALSE) +
  scale_y_reordered() +
  facet_wrap(~ subregion, scales = "free_y", ncol = 3) +
  labs(title = "Most distinctive words by UN subregion (TF-IDF), 2015-2025",
       x = "TF-IDF", y = NULL) +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_blank())
p_tfidf
ggsave(file.path(fig_path, "fig07_tfidf_subregions.png"), p_tfidf, width = 10, height = 7, dpi = 300)






# Question 4 (check): Confirm the meaning of distinctive words with real sentences
tfidf_check <- tribble(
  ~subregion,         ~term,
  "Eastern Africa",   "cyclones",
  "Eastern Africa",   "transitional",
  "Eastern Africa",   "marriages",
  "Eastern Africa",   "piracy",
  "Caribbean",        "correspondent",
  "Caribbean",        "reparations",
  "Polynesia",        "seabed",
  "Polynesia",        "unreported",
  "Northern America", "patriots",
  "Western Europe",   "smugglers"
)
for (i in seq_len(nrow(tfidf_check))) {
  sub_data <- filter(speeches_kwic, subregion == tfidf_check$subregion[i])
  show_kwic(kwic(tfidf_check$term[i], data = sub_data, n = 2),
            paste0(tfidf_check$term[i], " (", tfidf_check$subregion[i], ")"))
}



install.packages("topicmodels")
# Load the topic modeling package
library(topicmodels)

# Question 1: What main topics do countries discuss in their speeches?
# Count how many speeches use each word
word_doc_freq <- tokens_clean %>%
  distinct(doc_id, word) %>%
  count(word, name = "n_speeches")

# Keep words used in at least 20 speeches but not in more than 80% of speeches
lda_vocab <- word_doc_freq %>%
  filter(n_speeches >= 20, n_speeches <= 0.8 * nrow(speeches)) %>%
  anti_join(name_words, by = "word") %>%
  filter(!str_detect(word, "['’.]"))
nrow(lda_vocab)

# Count each word in each speech using only the kept words
lda_counts <- tokens_clean %>%
  semi_join(lda_vocab, by = "word") %>%
  count(doc_id, word, name = "n")

# Build the document-term matrix (rows = speeches, columns = words)
dtm <- lda_counts %>%
  cast_dtm(document = doc_id, term = word, value = n)
dtm

# Fit an LDA model with 10 topics (this can take several minutes)
lda_time <- system.time(
  lda_model <- LDA(dtm, k = 10, control = list(seed = 784))
)
lda_time

# Get the probability of each word in each topic
lda_beta <- tidy(lda_model, matrix = "beta")

# Table: 12 top words for each topic
lda_top_words <- lda_beta %>%
  group_by(topic) %>%
  slice_max(beta, n = 12, with_ties = FALSE) %>%
  summarise(top_words = paste(term, collapse = ", "))
print(lda_top_words, width = Inf)

# Save the model and top words for naming the topics
saveRDS(lda_model, file.path(data_path, "lda_model_k10.rds"))
write_csv(lda_top_words, file.path(out_path, "q1_lda_top_words.csv"))







# Question 1: Rank topic words by relevance so each topic shows its distinctive words
# Calculate how common each word is in the whole corpus
word_share <- lda_counts %>%
  group_by(word) %>%
  summarise(total = sum(n), .groups = "drop") %>%
  mutate(p_word = total / sum(total)) %>%
  select(term = word, p_word)

# Calculate relevance (lambda = 0.6, as recommended by Sievert and Shirley, 2014)
lambda <- 0.6
lda_relevance <- lda_beta %>%
  left_join(word_share, by = "term") %>%
  mutate(relevance = lambda * log(beta) + (1 - lambda) * log(beta / p_word))

# Table: 12 most relevant words for each topic
lda_top_relevant <- lda_relevance %>%
  group_by(topic) %>%
  slice_max(relevance, n = 12, with_ties = FALSE) %>%
  summarise(top_words = paste(term, collapse = ", "))

# Print each topic on its own line so no words are cut off
writeLines(paste0("Topic ", lda_top_relevant$topic, ": ", lda_top_relevant$top_words))

# Save the relevance table
write_csv(lda_top_relevant, file.path(out_path, "q1_lda_top_relevant_words.csv"))







# Load the topic modeling package
library(topicmodels)

# Question 1: Fit LDA with 10 topics using Gibbs sampling and a low alpha (progress every 50 passes)
lda_time2 <- system.time(
  lda_model2 <- LDA(dtm2, k = 10, method = "Gibbs",
                    control = list(seed = 784, alpha = 0.1, delta = 0.1,
                                   burnin = 100, iter = 500, verbose = 50))
)
lda_time2

# Get the word probabilities and rank words by relevance (lambda = 0.6)
lambda <- 0.6
lda_beta2 <- tidy(lda_model2, matrix = "beta")
word_share2 <- lda_counts2 %>%
  group_by(word) %>%
  summarise(total = sum(n), .groups = "drop") %>%
  mutate(p_word = total / sum(total)) %>%
  select(term = word, p_word)
lda_relevance2 <- lda_beta2 %>%
  left_join(word_share2, by = "term") %>%
  mutate(relevance = lambda * log(beta) + (1 - lambda) * log(beta / p_word))

# Show the 12 most relevant words for each topic
lda_top_relevant2 <- lda_relevance2 %>%
  group_by(topic) %>%
  slice_max(relevance, n = 12, with_ties = FALSE) %>%
  summarise(top_words = paste(term, collapse = ", "))
writeLines(paste0("Topic ", lda_top_relevant2$topic, ": ", lda_top_relevant2$top_words))

# Save the model and word table
saveRDS(lda_model2, file.path(data_path, "lda_model2_k10.rds"))
write_csv(lda_top_relevant2, file.path(out_path, "q1_lda_top_relevant_words_v2.csv"))













# Step 3: Topic Modeling (Question 1)


# Load packages
library(tidyverse)
library(tidytext)
library(topicmodels)

# Set the file paths
project_path <- "D:/Fall 2026/2026 Fall Project Capstone DSCI 784/Project"
data_path <- file.path(project_path, "data")
fig_path <- file.path(project_path, "figures")
out_path <- file.path(project_path, "output")

# Load the saved corpus, cleaned tokens, and name words
speeches <- readRDS(file.path(data_path, "ungdc_2015_2025.rds"))
tokens_clean <- readRDS(file.path(data_path, "tokens_clean.rds"))
name_words <- readRDS(file.path(data_path, "name_words.rds"))

# Set the order of subregions by region
region_order <- c("Africa", "Americas", "Asia", "Europe", "Oceania", "Other")
subregion_order <- speeches %>%
  distinct(region, subregion) %>%
  arrange(factor(region, levels = region_order), subregion) %>%
  pull(subregion)

# Question 1: What main topics do countries discuss in their speeches?
# Keep words used in at least 50 speeches and in at most 90% of speeches, without names
word_doc_freq <- tokens_clean %>%
  distinct(doc_id, word) %>%
  count(word, name = "n_speeches")
lda_vocab2 <- word_doc_freq %>%
  filter(n_speeches >= 50, n_speeches <= 0.9 * nrow(speeches)) %>%
  anti_join(name_words, by = "word") %>%
  filter(!str_detect(word, "['’.]"))
nrow(lda_vocab2)

# Build the document-term matrix (rows = speeches, columns = words)
lda_counts2 <- tokens_clean %>%
  semi_join(lda_vocab2, by = "word") %>%
  count(doc_id, word, name = "n")
dtm2 <- lda_counts2 %>%
  cast_sparse(doc_id, word, n)
dim(dtm2)

# Fit LDA with 10 topics using Gibbs sampling and a low alpha (progress every 50 passes)
lda_time2 <- system.time(
  lda_model2 <- LDA(dtm2, k = 10, method = "Gibbs",
                    control = list(seed = 784, alpha = 0.1, delta = 0.1,
                                   burnin = 100, iter = 500, verbose = 50))
)
lda_time2

# Get the word probabilities and rank words by relevance (lambda = 0.6)
lambda <- 0.6
lda_beta2 <- tidy(lda_model2, matrix = "beta")
word_share2 <- lda_counts2 %>%
  group_by(word) %>%
  summarise(total = sum(n), .groups = "drop") %>%
  mutate(p_word = total / sum(total)) %>%
  select(term = word, p_word)
lda_relevance2 <- lda_beta2 %>%
  left_join(word_share2, by = "term") %>%
  mutate(relevance = lambda * log(beta) + (1 - lambda) * log(beta / p_word))

# Show the 12 most relevant words for each topic
lda_top_relevant2 <- lda_relevance2 %>%
  group_by(topic) %>%
  slice_max(relevance, n = 12, with_ties = FALSE) %>%
  summarise(top_words = paste(term, collapse = ", "))
writeLines(paste0("Topic ", lda_top_relevant2$topic, ": ", lda_top_relevant2$top_words))
write_csv(lda_top_relevant2, file.path(out_path, "q1_lda_top_relevant_words_v2.csv"))
saveRDS(lda_model2, file.path(data_path, "lda_model2_k10.rds"))

# Name the 10 topics (short names for charts)
topic_labels <- c("1" = "Development commitments",
                  "2" = "Human rights & gender",
                  "3" = "COVID-19 & recovery",
                  "4" = "Regional cooperation",
                  "5" = "Terrorism & stability",
                  "6" = "History & stories",
                  "7" = "Social & economic development",
                  "8" = "Multilateralism & shared future",
                  "9" = "War & sovereignty",
                  "10" = "Climate & oceans")

# Get the share of each topic in each speech and add speech details
doc_topic <- tidy(lda_model2, matrix = "gamma") %>%
  mutate(doc_id = as.integer(document),
         topic_name = topic_labels[as.character(topic)]) %>%
  left_join(select(speeches, doc_id, country_name, year, region, subregion), by = "doc_id")

# Table: average share of each topic across all speeches
topic_overall <- doc_topic %>%
  group_by(topic, topic_name) %>%
  summarise(share_pct = round(100 * mean(gamma), 1), .groups = "drop") %>%
  arrange(desc(share_pct))
print(topic_overall)
write_csv(topic_overall, file.path(out_path, "q1_topic_overall.csv"))

# Order topics from largest to smallest share for the charts
topic_order <- topic_overall$topic_name

# Table: average share of each topic by year (percent)
topic_year <- doc_topic %>%
  group_by(year, topic_name) %>%
  summarise(share = mean(gamma), .groups = "drop") %>%
  mutate(topic_name = factor(topic_name, levels = topic_order))
topic_year_table <- topic_year %>%
  mutate(share = round(100 * share, 1)) %>%
  pivot_wider(names_from = year, values_from = share) %>%
  arrange(topic_name)
print(topic_year_table, width = Inf)
write_csv(topic_year_table, file.path(out_path, "q1_topic_by_year.csv"))

# Figure 8: stacked area chart of topic shares by year
p_topic_year <- ggplot(topic_year, aes(x = year, y = 100 * share, fill = topic_name)) +
  geom_area(color = "white", linewidth = 0.2) +
  scale_x_continuous(breaks = 2015:2025) +
  scale_fill_brewer(palette = "Paired") +
  labs(title = "Share of each topic in UN General Debate speeches, 2015-2025 (LDA)",
       x = "Year", y = "Average share of speech (%)", fill = "Topic") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank())
p_topic_year
ggsave(file.path(fig_path, "fig08_topics_by_year.png"), p_topic_year, width = 10, height = 6, dpi = 300)

# Question 4: Which topics does each subregion focus on?
topic_subregion <- doc_topic %>%
  filter(subregion != "Other") %>%
  group_by(subregion, topic_name) %>%
  summarise(share = mean(gamma), .groups = "drop") %>%
  mutate(subregion = factor(subregion, levels = rev(subregion_order)),
         topic_name = factor(topic_name, levels = topic_order))

# Figure 9: heatmap of topic shares by subregion (numbers show percent)
p_topic_sub <- ggplot(topic_subregion, aes(x = topic_name, y = subregion, fill = 100 * share)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(100 * share)), size = 2.8) +
  scale_fill_viridis_c(option = "magma", direction = -1, name = "Share (%)") +
  labs(title = "Average topic share by UN subregion, 2015-2025 (LDA)", x = NULL, y = NULL) +
  theme_minimal(base_size = 10) +
  theme(axis.text.x = element_text(angle = 40, hjust = 1), panel.grid = element_blank())
p_topic_sub
ggsave(file.path(fig_path, "fig09_topics_by_subregion.png"), p_topic_sub, width = 11, height = 8, dpi = 300)

# Table: topic shares for Eastern Africa, Northern America, and Western Europe (percent)
topic_compare <- topic_subregion %>%
  filter(subregion %in% c("Eastern Africa", "Northern America", "Western Europe")) %>%
  mutate(share = round(100 * share, 1)) %>%
  pivot_wider(names_from = subregion, values_from = share) %>%
  arrange(topic_name)
print(topic_compare, width = Inf)
write_csv(topic_compare, file.path(out_path, "q4_topic_compare.csv"))

# Save the topic shares for later use
saveRDS(doc_topic, file.path(data_path, "doc_topic.rds"))











# Figure 9: heatmap of topic shares by subregion (white numbers on dark squares)
p_topic_sub <- ggplot(topic_subregion, aes(x = topic_name, y = subregion, fill = 100 * share)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(100 * share), color = 100 * share > 35), size = 2.8, show.legend = FALSE) +
  scale_color_manual(values = c("FALSE" = "black", "TRUE" = "white")) +
  scale_fill_viridis_c(option = "magma", direction = -1, name = "Share (%)") +
  labs(title = "Average topic share by UN subregion, 2015-2025 (LDA)", x = NULL, y = NULL) +
  theme_minimal(base_size = 10) +
  theme(axis.text.x = element_text(angle = 40, hjust = 1), panel.grid = element_blank())
p_topic_sub
ggsave(file.path(fig_path, "fig09_topics_by_subregion.png"), p_topic_sub, width = 11, height = 8, dpi = 300)

# Show the Polynesia share for the climate topic
topic_subregion %>% filter(subregion == "Polynesia", topic_name == "Climate & oceans")







# Install the map data package (run once)
install.packages("maps")



# Set a clearly different colour for each subregion
sub_colours <- c(
  "Eastern Africa" = "#E41A1C", "Middle (Central) Africa" = "#6A3D9A",
  "Northern Africa" = "#FFD92F", "Southern Africa" = "#1F78B4", "Western Africa" = "#F781BF",
  "Caribbean" = "#17BECF", "Central America" = "#B2DF8A", "Northern America" = "#8C510A",
  "South America" = "#FF7F00", "Central Asia" = "#33A02C", "Eastern Asia" = "#D95F02",
  "South-eastern Asia" = "#CAB2D6", "Southern Asia" = "#A6761D", "Western Asia" = "#BDBDBD",
  "Eastern Europe" = "#FDBF6F", "Northern Europe" = "#66C2A5", "Southern Europe" = "#A6D854",
  "Western Europe" = "#7570B3", "Australia and New Zealand" = "#A6CEE3",
  "Melanesia" = "#E7298A", "Micronesia" = "#1B9E77", "Polynesia" = "#253494")

# Set label positions for the small island subregions
island_labels <- tibble(
  label = c("Caribbean", "Melanesia", "Micronesia", "Polynesia"),
  long = c(-68, 166, 158, -165),
  lat = c(24, -14, 14, -20))

# Figure 1: world map coloured by UN subregion with labels for small island groups
p_map <- ggplot(filter(world, !is.na(subregion)),
                aes(x = long, y = lat, group = group, fill = subregion)) +
  geom_polygon(color = "white", linewidth = 0.1) +
  geom_label(data = island_labels, aes(x = long, y = lat, label = label),
             inherit.aes = FALSE, size = 2.8, label.size = 0.2, fill = "white") +
  coord_quickmap(ylim = c(-56, 84)) +
  scale_fill_manual(values = sub_colours) +
  labs(title = "UN M49 subregions used in this project", fill = "Subregion") +
  theme_void(base_size = 10) +
  theme(legend.position = "bottom", legend.text = element_text(size = 7)) +
  guides(fill = guide_legend(ncol = 4))
p_map
ggsave(file.path(fig_path, "fig00_map_subregions.png"), p_map, width = 10, height = 6.5, dpi = 300)












