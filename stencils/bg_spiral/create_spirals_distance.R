# Distance-based spiral stencils
#
# Alternative to the linewidth/PNG approach in create_spirals.R.
#
# Overview:
# 1. Render the spiral line itself (spiral_line). All anti-aliased pixels count
#    as part of the line (pdr_add_stencil() default: alpha > 0).
# 2. For every other pixel, compute its Euclidean distance (in data units) to
#    the true mathematical spiral curve.
# 3. Split the region between the line and the midpoint to the neighbouring
#    turn into three bands (spiral_near, spiral_mid, spiral_far) with equal pixel
#    counts, so the bands are directly comparable in area.
# 4. Pixels further away than the midpoint between turns form spiral_outside
#    (in practice the area outside the spiral's outer turn, incl. corners).
# 5. Cumulative stencils ("spiral_within_*") combine the line with all bands up to
#    a given distance.

library(tidyverse)
library(devtools)
load_all()

# Spiral and canvas parameters ----------------------------------------------
# Archimedean spiral r = a + b * theta. With b = 3, consecutive turns are
# 2 * pi * b (~18.8 data units) apart. xlim/ylim define the drawing canvas in
# data units and must match the background image so pixels line up.
a <- 2
b <- 3
theta_max <- 6 * pi # three full turns
xlim <- c(-65, 75)
ylim <- c(-70, 65)
img_px <- 500 # output images are img_px x img_px pixels
line_lw <- 0.5 # ggplot2 linewidth of the spiral line

# Render background image spiral and spiral_line (with transparent background) --
theta <- seq(0, theta_max, 0.01)
r <- a + b * theta
df <- tibble(x = r * cos(theta), y = r * sin(theta))

# Background image shown to participants: black spiral on white background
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
  width = img_px,
  height = img_px,
  units = "px"
)

# Same spiral on a transparent background. Used only to find which pixels
# belong to the drawn line, so it must use identical geometry and size.
spiral_line <- ggplot(df, aes(x, y)) +
  geom_path(col = "black", linewidth = line_lw, lineend = "round") +
  coord_equal(xlim = xlim, ylim = ylim, expand = FALSE) +
  theme_void()

spiral_line_file <- tempfile(fileext = ".png")
ggsave(
  filename = spiral_line_file,
  plot = spiral_line,
  width = img_px,
  height = img_px,
  units = "px"
)

# Import the PNG into pdr_data format and convert it to a stencil. The result
# also serves as a template object for the other stencils (see make_stencil).
spiral_line_pdr <- pdr_import_png(spiral_line_file)$pdr_data[[1]] |>
  list() |>
  pdr_add_stencil() |>
  pluck(1)

# Logical img_px x img_px matrix: TRUE where a pixel is part of the line
line_mask <- spiral_line_pdr$.stencil == 1

# Pixel -> data mapping -----------------------------------------------------
# Convert each pixel's (row, col) position to (x, y) in data units, so that
# distances can be measured against the spiral equation.
# coord_equal() in a square image: the wider axis fills the image and the
# other axis is centred with padding.
px_per_unit <- img_px / max(diff(xlim), diff(ylim))
x_off <- (img_px - diff(xlim) * px_per_unit) / 2
y_off <- (img_px - diff(ylim) * px_per_unit) / 2

# Use pixel centres (-0.5); rows count from the top, so y is flipped.
grid <- expand_grid(row = 1:img_px, col = 1:img_px) |>
  mutate(
    x = xlim[1] + (col - 0.5 - x_off) / px_per_unit,
    y = ylim[2] - (row - 0.5 - y_off) / px_per_unit
  )

# Distance from each pixel centre to the spiral -----------------------------
# Approximate the curve by a densely sampled spiral (step 0.003 rad, max chord
# ~0.17 units) and take the distance to the nearest sample point. The error
# from this approximation is far below one pixel. Computed in chunks of 2000
# pixels to limit memory (each chunk builds a 2000 x length(th) matrix).
th <- seq(0, theta_max, by = 0.003)
sx <- (a + b * th) * cos(th)
sy <- (a + b * th) * sin(th)

chunks <- split(seq_len(nrow(grid)), ceiling(seq_len(nrow(grid)) / 2000))
grid$d <- unlist(lapply(chunks, \(idx) {
  dx <- outer(grid$x[idx], sx, "-")
  dy <- outer(grid$y[idx], sy, "-")
  sqrt(apply(dx^2 + dy^2, 1, min))
}))

# Back to image layout (grid is ordered row by row)
d_mat <- matrix(grid$d, img_px, img_px, byrow = TRUE)

# Band cutoffs --------------------------------------------------------------
# Midpoint between consecutive turns of an Archimedean spiral: turns are
# 2 * pi * b apart, so no pixel between turns is further than pi * b from
# the line. This is the outer limit of the banded region.
outer <- pi * b

# Distances of all non-line pixels inside that limit; their tertiles give
# three bands with equal pixel counts.
band_d <- d_mat[!line_mask & d_mat <= outer]
cuts <- c(
  max(d_mat[line_mask]),
  quantile(band_d, c(1 / 3, 2 / 3), names = FALSE),
  outer
)

# Cutoffs in data units; multiply by (template width in mm / 140) for mm.
# cuts[1] is the outermost anti-aliased line pixel, for reference only.
cuts

# Build stencils in the pdr_data format -------------------------------------
# Exclusive stencils (spiral_line to spiral_outside) partition the image: each pixel
# belongs to exactly one. Cumulative stencils (spiral_within_*) include the line
# plus all bands up to the given cutoff.
masks <- list(
  spiral_line = line_mask,
  spiral_near = !line_mask & d_mat <= cuts[2],
  spiral_mid = !line_mask & d_mat > cuts[2] & d_mat <= cuts[3],
  spiral_far = !line_mask & d_mat > cuts[3] & d_mat <= cuts[4],
  spiral_outside = !line_mask & d_mat > cuts[4],
  spiral_within_near = line_mask | d_mat <= cuts[2],
  spiral_within_mid = line_mask | d_mat <= cuts[3],
  spiral_within_far = line_mask | d_mat <= cuts[4]
)

# Turn a logical mask into a pdr_data object. spiral_line_pdr is used as a
# template so all metadata fields match; only the pixel data and id change.
# The stencil is stored as a black image whose alpha channel is the mask.
make_stencil <- function(mask, id) {
  m <- mask * 1
  rgba <- array(0, dim = c(img_px, img_px, 4))
  rgba[,, 4] <- m

  p <- spiral_line_pdr
  p$.id <- id
  p$.file <- NA_character_
  p$.rgba <- rgba
  p$.stencil <- m
  p$.stencil_inverted <- 1 - m
  p
}

pdr_stencil_spiral <- tibble(
  pdr_data = imap(masks, make_stencil) |> unname(),
  id = names(masks)
)

# Checks --------------------------------------------------------------------
# Visual check of every stencil, and the share of the image each covers
# (spiral_near, spiral_mid and spiral_far should have near-identical area_prop).
pdr_stencil_spiral |> pdr_plot_stencil(include_id = TRUE)

pdr_stencil_spiral |> pdr_summarize_rgba(summary_stat = "area_prop")

usethis::use_data(pdr_stencil_spiral, overwrite = TRUE, compress = "bzip2")
