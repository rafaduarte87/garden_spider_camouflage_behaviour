
# Loading the packages ----------------------------------------------------

library(tidyverse)
library(readxl)
library(lme4)
library(lmerTest)
library(emmeans)
library(rstatix)
library(colorspace)
library(munsell)
library(patchwork)

# RNL colour space -------------------------------------------------------------

## Importing data --------------------------------------------------------------

data_spider_rnl <-
  read_excel("background_matching_data.xlsx", sheet = 1,
             range = "A1:O236") |> 
  mutate(roi = factor(roi),
         batch = factor(batch))

## First panel -----------------------------------------------------------------

data_spider_rnl_1 <-
  data_spider_rnl |> 
  filter(batch == "1")

graph_background_matching_1 <-
  ggplot(data_spider_rnl_1,
         aes(x = X_mean, y = Y_mean, fill = roi))+
  geom_point(shape = 21, size = 5) +
  stat_ellipse(aes(colour = roi),
               type = "norm", linewidth = 0.8, linetype = "dashed") +
  scale_fill_manual(values = c("#CCCCCC", "#996633", "#009900"),
                    name = "",
                    labels = c("spider", "brown leaf", "green leaf")) +
  scale_colour_manual(values = c("#CCCCCC", "#996633", "#009900"),
                      name = "",
                      labels = c("spider", "brown leaf", "green leaf")) +
  scale_x_continuous(name = "RNL X mw:lw",
                     breaks = seq(-5, 10, by = 2.5),
                     limits = c(-5, 10.1)) +
  scale_y_continuous(name = "",
                     breaks = seq(-25, -5, by = 5),
                     limits = c(-26, -3)) +
  theme_bw()+
  theme(legend.position = "inside",
        legend.position.inside = c(0.85, 0.9),
        legend.text = element_text(colour = "black", size = 10),
        legend.background = element_blank(),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_rect(linetype = "solid",
                                    colour = "black"),
        axis.title.x = element_text(face = "bold", colour = "black", size = 12,
                                    margin = 
                                      margin(t = 10, r = 20, b = 0, l = 20)),
        axis.title.y = element_text(face = "bold", colour = "black", size = 12,
                                  margin = 
                                    margin(t = 10, r = 30, b = 10, l = 10)),
        axis.text.x = element_text(colour = "black", size = 10),
        axis.text.y = element_text(colour = "black", size = 10))

graph_background_matching_1

## Second panel ----------------------------------------------------------------

# removing all green leaves

data_spider_rnl_2_a <-
  data_spider_rnl |> 
  filter(roi != "g")

# obtaining RGB data to create the colour scale

data_spider_rnl_2_b <-
  data_spider_rnl_2_a |> 
  dplyr::select(R, G, B, roi)

RGBdata <-
  with(data_spider_rnl_2_b[,c(1:3)], rgb(R, G, B, maxColorValue = 255))

ROI_labs <- c("Leaves", "Spiders")

names(ROI_labs) <- c("b", "a")

graph_background_matching_2 <-
  ggplot(data_spider_rnl_2_a,
         aes(x = X_mean, y = Y_mean)) +
  geom_point(fill = RGBdata,
             shape = 21, size = 5) +
  facet_grid(~ roi,
             labeller = labeller(roi = ROI_labs)) +
  scale_x_continuous(name = "RNL X mw:lw",
                     breaks = seq(0, 15, by = 2.5),
                     limits = c(0, 15)) +
  scale_y_continuous(name = "",
                     breaks = seq(-25, 0, by = 5),
                     limits = c(-26, -3)) +
  theme_bw() +
  theme(legend.position = "none",
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_rect(linetype = "solid",
                                    colour = "black"),
        axis.title.x = element_text(face = "bold", colour = "black", size = 12,
                                    margin = 
                                      margin(t = 10, r = 20, b = 0, l = 20)),
        axis.title.y = element_text(face = "bold", colour = "black", size = 12,
                                    margin = 
                                      margin(t = 10, r = 30, b = 10, l = 10)),
        axis.text.x = element_text(colour = "black", size = 10),
        axis.text.y = element_text(colour = "black", size = 10),
        strip.text.x = element_text(size = 12, face = "bold"),
        strip.background = element_rect(colour = "black", linewidth = 1),
        panel.spacing = unit(0.5, "cm"))

graph_background_matching_2

## Joining the panels ----------------------------------------------------------

final_figure_background_matching <-
  graph_background_matching_1 +
  graph_background_matching_2 +
  plot_layout(ncol = 1)

# remove title of x and y axes for plot 1 and title of the y axis for plot 2

final_figure_background_matching[[1]] <-
  final_figure_background_matching[[1]] +
  theme(plot.margin = margin(0.5, 0.5, 0, 0.5, "cm"),
        axis.title.x = element_blank())

final_figure_background_matching[[2]] <-
  final_figure_background_matching[[2]] +
  theme(plot.margin = margin(0.5, 0.5, 0, 0.5, "cm"))

ggsave("Figure 2.png", final_figure_background_matching,
       height = 22.5, width = 22.5, units = "cm", dpi = 600)

# Spider camouflage ------------------------------------------------------------

## Importing data --------------------------------------------------------------

data_spider_jnd <-
  read_excel("background_matching_data.xlsx", sheet = 2,
             range = "A1:D77") |> 
  mutate(spider = factor(spider),
         site = factor(site, levels = c("local", "general")))

## Statistical analyses --------------------------------------------------------

# colour JND

model_1 <-
  lmer(colour ~ site + (1|spider),
       data = data_spider_jnd)

qqnorm(residuals(model_1))
qqline(residuals(model_1))

data_spider_jnd  |> 
  levene_test(colour ~ site)

anova(model_1)

pairs(emmeans(model_1, "site"))

# luminance jnd 

model_2 <-
  lmer(lum ~ site + (1|spider),
       data = data_spider_jnd)

qqnorm(residuals(model_2))
qqline(residuals(model_2))

data_spider_jnd  |> 
  levene_test(lum ~ site)

anova(model_2)

pairs(emmeans(model_2, "site"))

## Creating the figures --------------------------------------------------------

### Colour JNDs ----------------------------------------------------------------

colour_distance_brown <- 
  ggplot(data_spider_jnd,
         aes(x = site, y = colour, fill = site)) +
  geom_boxplot(alpha = 0.6, width = 0.5, outlier.shape = NA) +
  geom_jitter(aes(fill = site), shape = 21, width = 0.1, size = 3) +
  geom_text(label = "***", x = 1.5, y = 7, size = 4, fontface = "bold") +
  labs(x = "Background", y = "Colour JNDs") +
  scale_x_discrete(labels = c("Local", "General")) +
  scale_y_continuous(breaks = seq(0, 8, by = 2),
                     limits = c(0, 8)) +
  scale_fill_manual(values = c("#CC9933", "#996633")) +
  theme_bw() +
  theme(axis.title.x = element_text(face = "bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 20, b = 0, l = 20)),
        axis.title.y = element_text(face = "bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 10, b = 10, l = 10)),
        axis.text = element_text(size = 10),
        legend.position = "none",
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_rect(linetype = "solid", colour = "black"))

### Luminance JNDs -------------------------------------------------------------

luminance_distance_brown <- 
  ggplot(data_spider_jnd,
         aes(x = site, y = lum, fill = site)) +
  geom_boxplot(alpha = 0.6, width = 0.5, outlier.shape = NA) +
  geom_jitter(aes(fill = site), shape = 21, width = 0.1, size = 3) +
  geom_text(label = "*", x = 1.5, y = 18, size = 4, fontface = "bold") +
  labs(x = "Background", y = "Luminance JNDs") +
  scale_x_discrete(labels = c("Local", "General")) +
  scale_y_continuous(breaks = seq(0, 20, by = 5),
                     limits = c(0, 21)) +
  scale_fill_manual(values = c("#CC9933", "#996633")) +
  theme_bw() +
  theme(axis.title.x = element_text(face = "bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 20, b = 0, l = 20)),
        axis.title.y = element_text(face = "bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 10, b = 10, l = 10)),
        axis.text = element_text(size = 10),
        legend.position = "none",
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_rect(linetype = "solid", colour = "black"))

### Joining the panels ---------------------------------------------------------

final_figure_jnd <-
  colour_distance_brown +
  luminance_distance_brown +
  plot_layout(ncol = 1)

# Remove title and text of x axis for plot 1

final_figure_jnd[[1]] <-
  final_figure_jnd[[1]] +
  theme(plot.margin = margin(0.5, 0.5, 0, 0.5, "cm"),
        axis.title.x = element_blank(),
        axis.text.x = element_blank())

final_figure_jnd[[2]] <-
  final_figure_jnd[[2]] +
  theme(plot.margin = margin(0.5, 0.5, 0, 0.5, "cm"))

ggsave("Figure 3.png", final_figure_jnd,
       height = 25, width = 20, units = "cm", dpi = 600)

# Behavioural choices ---------------------------------------------------------

## Statistical analyses --------------------------------------------------------

# foraging position (center of the web)

binom.test(18, 30, p = 0.5)

# camouflage site (host leaf)

binom.test(28, 30, p = 0.5)

## Creating the figure ---------------------------------------------------------

# creating the dataset

data_choice <-
  tibble(choice = c(60, 40, 93.33, 6.66),
         background = rep(c("brown", "green"), 2),
         position = c(rep("spider", 2), rep("leaf", 2))) |> 
  mutate(background = factor(background),
         position = factor(position,
                           levels = c("spider", "leaf")))

position_labs <- c("Web hub", "Host leaf")

names(position_labs)<- c("spider", "leaf")

graph_choice_a <-
  ggplot(data = data_choice, aes(x = background, y = choice)) +
  geom_bar(aes(fill = background), stat = "identity", position = "dodge",
           alpha = 0.8, color = "black") +
  facet_grid(~ position,
             labeller = labeller(position = position_labs)) +
  labs(x = "Background", y = "Frequency (%)") +
  scale_x_discrete(labels = c("Brown", "Green")) +
  scale_y_continuous(breaks = seq(0, 100, by = 20),
                     limits = c(0, 100),
                     expand = c(0, 0)) +
  scale_fill_manual(values = c("#663300", "#336600")) +
  theme_bw() +
  theme(legend.position = "none",
        axis.title.x = element_text(face = "bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 20, b = 0, l = 20)),
        axis.title.y = element_text(face="bold", size=12,
                                  margin = 
                                    margin(t = 10, r = 10, b = 10, l = 10)),
        axis.text = element_text(size = 10),
        strip.text.x = element_text(size = 12, face = "bold"),
        strip.background = element_rect(colour = "black", linewidth = 1),
        panel.spacing = unit(0.5, "cm"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank())

text_stat <-
  data.frame(label = c("ns", "***"),
             position = as.factor(c("spider", "leaf")),
             x = c(1.5, 1.5), y = c(65, 95.5))

graph_choice_b <-
  graph_choice_a +
  geom_text(data = text_stat,
            aes(x = x, y = y, label = label),
            fontface = "bold", size = 4)

ggsave("Figure 4.png", graph_choice_b,
       units = "cm", height = 15, width = 17, dpi = 600)

# Colour change -----------------------------------------------------------

data_spider_colour_change <-
  read_excel("colour_change_rnl_data.xlsx", sheet = 1,
             range = "A1:N181") |> 
  mutate(roi = factor(roi),
         day = factor(day),
         substrate = factor(substrate))

## Statistical analyses --------------------------------------------------------

# filter for spiders

data_spider_colour_change_filtered <-
  data_spider_colour_change |> 
  filter(roi=="a")
  
# removing data for spider 9 (day 0 and 7) and spider 10 (day 0) due to problems in the photos

data_spider_colour_change_filtered_2 <-
  data_spider_colour_change_filtered |> 
  filter(X_mean > 3)

### Luminance change -----------------------------------------------------------

model_lum <-
  lmer(log(lum_mean) ~ day * substrate + (1|spider_id),
       na.action = na.omit,
       data = data_spider_colour_change_filtered_2)

qqnorm(residuals(model_lum))
qqline(residuals(model_lum))

data_spider_colour_change_filtered_2  |> 
  levene_test(log(lum_mean) ~ day * substrate)

anova(model_lum) # no changes in spider luminance 

### Green-red change -----------------------------------------------------------

model_x <-
  lmer(X_mean ~ day * substrate + (1|spider_id),
       na.action = na.omit,
       data = data_spider_colour_change_filtered_2)

qqnorm(residuals(model_x))
qqline(residuals(model_x))

data_spider_colour_change_filtered_2 |> 
  levene_test(X_mean ~ day * substrate)

anova(model_x) # no changes in spider X colour channel 

### Yellow-blue change ---------------------------------------------------------

model_y <-
  lmer(Y_mean ~ day * substrate + (1|spider_id),
       na.action = na.omit,
       data = data_spider_colour_change_filtered_2)

qqnorm(residuals(model_y))
qqline(residuals(model_y))

data_spider_colour_change_filtered_2 |> 
  levene_test(Y_mean~day*substrate)

anova(model_y) # no changes in spider Y colour channel

### Saturation change ----------------------------------------------------------

model_saturation <-
  lmer(log(saturation_mean) ~ day * substrate + (1|spider_id),
       na.action = na.omit,
       data = data_spider_colour_change_filtered_2)

qqnorm(residuals(model_saturation))
qqline(residuals(model_saturation))

data_spider_colour_change_filtered_2 |> 
  levene_test(log(saturation_mean) ~ day * substrate)

anova(model_saturation) # no changes in spider saturation

### JND change ----------------------------------------------------------

# importing the JND data 

data_spider_colour_change_jnd <-
  read_excel("colour_change_rnl_data.xlsx", sheet = 2,
             range = "A1:D88") |> 
  mutate(day = factor(day),
         substrate = factor(substrate))

model_jnd <-
  lmer(jnd ~ day * substrate + (1|spider_id),
       na.action = na.omit,
       data = data_spider_colour_change_jnd)

qqnorm(residuals(model_jnd))
qqline(residuals(model_jnd))

data_spider_colour_change_jnd |> 
  levene_test(jnd ~ day * substrate)

anova(model_jnd)

pairs(emmeans(model_jnd,"substrate"))

## Creating the graphics -------------------------------------------------------

substrate_labs <- c("Brown", "Green")

names(substrate_labs) <- c("brown", "green")

### Panel 1 - colour -----------------------------------------------------------

# let's use the X channel of the RNL colour space

graph_colour_change_colour <-
  ggplot(data_spider_colour_change_filtered_2,
         aes(x = day, y = X_mean, colour = substrate)) +
  geom_point(size = 3) +
  geom_line(aes(group = spider_id), linewidth = 0.8) +
  facet_grid(~ substrate,
             labeller = labeller(substrate = substrate_labs)) +
  scale_colour_manual(values = c("#996633", "#009900")) +
  scale_x_discrete(name = "Days",
                   breaks = c(0, 7, 14)) +
  scale_y_continuous(name = "RNL X mw:lw",
                     breaks = seq(4, 12, by = 2),
                     limits = c(4, 12)) +
  theme_bw() +
  theme(legend.position = "none",
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_rect(linetype = "solid", colour = "black"),
        axis.title.x = element_text(face = "bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 20, b = 0, l = 20)),
        axis.title.y = element_text(face = "bold", size = 12,
                                  margin = 
                                    margin(t = 10, r = 10, b = 10, l = 10)),
        axis.text.x = element_text(colour = "black", size = 10),
        axis.text.y = element_text(colour = "black", size = 10),
        strip.text.x = element_text(size = 12, face = "bold"),
        strip.background = element_rect(colour = "black", linewidth = 1),
        panel.spacing = unit(0.5, "cm"))

### Panel 2 - colour JND -------------------------------------------------------

graph_colour_change_jnd <-
  ggplot(data_spider_colour_change_jnd,
         aes(x = day, y = jnd, colour = substrate)) +
  geom_point(size = 3) +
  geom_line(aes(group = spider_id), linewidth = 0.8) +
  facet_grid(~ substrate,
             labeller = labeller(substrate = substrate_labs)) +
  scale_colour_manual(values = c("#996633", "#009900")) +
  scale_x_discrete(name = "Days",
                   breaks = c(0, 7, 14)) +
  scale_y_continuous(name = "Colour JNDs",
                     breaks= seq(0, 20, by = 5),
                     limits = c(0, 20)) +
  theme_bw() +
  theme(legend.position = "none",
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_rect(linetype = "solid", colour="black"),
        axis.title.x = element_text(face="bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 20, b = 0, l = 20)),
        axis.title.y = element_text(face = "bold", size = 12,
                                    margin = 
                                      margin(t = 10, r = 10, b = 10, l = 10)),
        axis.text.x = element_text(size = 10),
        axis.text.y = element_text(size = 10),
        strip.text.x = element_text(size = 12, face = "bold"),
        strip.background = element_rect(colour = "black", linewidth = 1),
        panel.spacing = unit(0.5, "cm"))

### Joining the panels ---------------------------------------------------------

final_figure_colour_change <-
  graph_colour_change_colour +
  graph_colour_change_jnd +
  plot_layout(ncol = 1)

# Remove title and text for plot 1 and facets for plot 2

final_figure_colour_change[[1]] <-
  final_figure_colour_change[[1]] +
  theme(plot.margin = margin(0.5, 0.5, 0, 0.5, "cm"),
        axis.title.x = element_blank(),
        axis.text.x = element_blank())

final_figure_colour_change[[2]] <-
  final_figure_colour_change[[2]] +
  theme(plot.margin = margin(0.5, 0.5, 0, 0.5, "cm"),
        strip.text.x = element_blank(),
        strip.background = element_blank())

ggsave("Figure 5.png", final_figure_colour_change,
       height = 20, width = 20, units = "cm", dpi = 600)
