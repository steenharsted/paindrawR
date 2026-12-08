# The spiral background/template is different from other backgrounds/templates
# In the sense that it and the stencils are geneated purely from code
# The file
#
#  Create the bg_spiral.png and places it in inst/extdata
#  Create the .png files needed for the spiral stencils
#  These are named after pixel-width outside the base spiral

# Genereate coords for spiral
library(tidyverse)
library(devtools)
load_all()

# for some fixed real a, b
a <- 2
b <- 3
theta <- seq(0, 6 * pi, 0.01)
r <- a + b * theta
df <- tibble(x = r * cos(theta), y = r * sin(theta)) # Cartesian coords

spiral_bg <- ggplot(df, aes(x, y)) +
  geom_path(col = 'black', linewidth = 0.5, lineend = "round") +
  coord_equal(xlim = c(-65, 75), ylim = c(-70, 65), expand = FALSE) +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", color = "white"))

spiral_bg

# Save it as the background
ggsave(
  filename = "inst/extdata/bg_spiral.png",
  plot = spiral_bg,
  width = 500,
  height = 500,
  units = "px"
)

# Create same spiral, but with transparent background
# Save it in stencils/bg_spiral
spiral_0 <- ggplot(df, aes(x, y)) +
  geom_path(col = 'black', linewidth = 0.5, lineend = "round") +
  coord_equal(xlim = c(-65, 75), ylim = c(-70, 65), expand = FALSE) +
  theme_void()

spiral_0

# Save it as the background
ggsave(
  filename = "stencils/bg_spiral/spiral_0.png",
  plot = spiral_0,
  width = 500,
  height = 500,
  units = "px"
)


# Create a spiral with transparent background and a wider stroke
# Save it in stencils/bg_spiral

spiral_1 <- ggplot(df, aes(x, y)) +
  geom_path(col = 'black', linewidth = 2.833, lineend = "round") +
  coord_equal(xlim = c(-65, 75), ylim = c(-70, 65), expand = FALSE) +
  theme_void()

spiral_1

ggsave(
  filename = "stencils/bg_spiral/spiral_1.png",
  plot = spiral_1,
  width = 500,
  height = 500,
  units = "px"
)


# Create a spiral with transparent background and even wider stroke
# Save it in stencils/bg_spiral

spiral_2 <- ggplot(df, aes(x, y)) +
  geom_path(col = 'black', linewidth = 5.14, lineend = "round") +
  coord_equal(xlim = c(-65, 75), ylim = c(-70, 65), expand = FALSE) +
  theme_void()

spiral_2

ggsave(
  filename = "stencils/bg_spiral/spiral_2.png",
  plot = spiral_2,
  width = 500,
  height = 500,
  units = "px"
)


# Create a spiral with transparent background and even wider stroke
# Save it in stencils/bg_spiral

spiral_3 <- ggplot(df, aes(x, y)) +
  geom_path(col = 'black', linewidth = 7.6, lineend = "round") +
  coord_equal(xlim = c(-65, 75), ylim = c(-70, 65), expand = FALSE) +
  theme_void()

spiral_3

ggsave(
  filename = "stencils/bg_spiral/spiral_3.png",
  plot = spiral_3,
  width = 500,
  height = 500,
  units = "px"
)

# Make one with 100% coverage
spiral_99 <- ggplot(df, aes(x, y)) +
  geom_rect(
    xmin = -65,
    ymin = -70,
    xmax = 75,
    ymax = 65,
    col = 'black',
    fill = "black"
  ) +
  coord_equal(xlim = c(-65, 75), ylim = c(-70, 65), expand = FALSE) +
  theme_void()

spiral_99

# Save it as the background
ggsave(
  filename = "stencils/bg_spiral/spiral_99.png",
  plot = spiral_99,
  width = 500,
  height = 500,
  units = "px"
)

# Create Stencils
## We import the .pngs and subtract the preceding stencils from each other
## e.g.
## 0 is as is
## 0 is subtracted from 1
## 1 is then subtracted from 2 etc.

files <- list.files("stencils/bg_spiral", pattern = ".png")

pdr_stencil_scaffold <- pdr_import_png(paste0("stencils/bg_spiral/", files))

# First we trim high
pdr_stencil_scaffold <- pdr_stencil_scaffold |>
  mutate(
    pdr_data = pdr_add_stencil(pdr_data)
  )

# Tjeck stencils
pdr_stencil_scaffold |>
  pdr_plot_stencil(include_id = TRUE)


# Now we load the .pngs again
# And subtract the stencils from the level below to create the actual stencils
pdr_stencil_spiral <- pdr_import_png(paste0("stencils/bg_spiral/", files))


for (i in 1:4) {
  pdr_stencil_spiral[1 + i, ] <- pdr_stencil_spiral[1 + i, ] |>
    mutate(
      pdr_data = pdr_modify_rgba(
        pdr_data,
        op = "multiply",
        stencil = pdr_stencil_scaffold[i, ]$pdr_data,
        inverted_stencil = TRUE
      )
    )
}

pdr_stencil_spiral <- pdr_stencil_spiral |>
  mutate(
    pdr_data = pdr_add_stencil(pdr_data)
  )


pdr_stencil_spiral |> pdr_plot_stencil(include_id = TRUE)

# Check that stencils 1 2 and 3 each cover the same area
# I.e. they split the area between the spirals into three equally size groups
pdr_stencil_spiral |> pdr_summarize_rgba(summary_stat = "area_prop")


# Finally we add scaffold stencils and rename them
# They include the stecils from the regions below

pdr_stencil_scaffold <- pdr_stencil_scaffold |>
  mutate(
    id = paste0("spiral_", row_number() - 1, "_and_below")
  ) |>
  filter_out(row_number() == 1) |>
  filter_out(row_number() == max(row_number())) |>
  mutate(
    pdr_data = pdr_put_info(pdr_data, id, ".id")
  )

pdr_stencil_spiral <- pdr_stencil_spiral |>
  mutate(
    id = if_else(row_number() == max(row_number()), "spiral_out", id),
    pdr_data = pdr_put_info(pdr_data, id, ".id")
  )

pdr_stencil_spiral <- pdr_stencil_spiral |>
  full_join(pdr_stencil_scaffold)


pdr_stencil_spiral |> pdr_plot_stencil(include_id = TRUE)

pdr_stencil_spiral |> pdr_summarize_rgba(summary_stat = "area_prop")

usethis::use_data(pdr_stencil_spiral, overwrite = TRUE, compress = "bzip2")
