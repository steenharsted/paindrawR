# Stencils for the Archimedes spiral drawing test

Stencils for quantifying a drawn Archimedes spiral, as used in the
well-known spiral drawing test for Parkinson's disease. Each pixel of
the image is classified by its distance from the template spiral, so
that the amount drawn on, near, or far from the line can be quantified
with
[`pdr_summarize_rgba()`](https://steenharsted.github.io/paindrawR/reference/pdr_summarize_rgba.md).

## Usage

``` r
pdr_stencil_spiral
```

## Format

A pdr_tibble (tibble) with 8 rows and 2 columns:

- pdr_data:

  pdr_list column with one pdr_drawing per stencil, including `.rgba`,
  `.stencil` and `.stencil_inverted` (see
  [`pdr_add_stencil()`](https://steenharsted.github.io/paindrawR/reference/pdr_add_stencil.md)).

- id:

  Character. Stencil name: `"spiral_line"` (the template spiral),
  `"spiral_near"`, `"spiral_mid"` and `"spiral_far"` (equal-area
  distance bands), `"spiral_outside"` (everything beyond the far band),
  and `"spiral_within_near"`, `"spiral_within_mid"` and
  `"spiral_within_far"` (line plus bands up to the named one).

## Source

Generated from code in `stencils/bg_spiral/create_spirals_distance.R`.

## Details

`spiral_line` is the template spiral line itself. The area between the
line and the midpoint to the neighbouring turn is split into three bands
by distance from the line: `spiral_near`, `spiral_mid` and `spiral_far`.
The band boundaries are chosen so the three bands cover the same number
of pixels, which makes their values directly comparable; the bands
therefore have equal area, not equal width. `spiral_outside` is
everything farther away, mainly the area beyond the outermost turn and
the image corners. Together these five stencils cover every pixel
exactly once.

The cumulative stencils `spiral_within_near`, `spiral_within_mid` and
`spiral_within_far` contain the line plus all bands up to and including
the named band. `spiral_within_far` is thus everything except
`spiral_outside`.

The matching background image is `bg_spiral.png` in
`system.file("extdata", package = "paindrawR")`.

The stencil approach to quantifying spiral drawings is specific to
paindrawR and has not been clinically validated.
