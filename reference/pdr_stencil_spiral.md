# Stencils for the Archimedes spiral drawing test

Stencils for quantifying a drawn Archimedes spiral, as used in the
well-known spiral drawing test for Parkinson's disease. Pixels drawn
outside the template spiral are stratified by their distance from it
into regions 1, 2 and 3, plus a region `spiral_out` covering everything
farther away. These can then be quantified with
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

  Character. Stencil name: `"spiral_0"` (the template spiral),
  `"spiral_1"` to `"spiral_3"` (individual regions), `"spiral_out"`
  (everything outside region 3), and `"spiral_1_and_below"` to
  `"spiral_3_and_below"` (cumulative regions).

## Source

Generated from code in `stencils/bg_spiral/create_spirals.R`.

## Details

The template spiral is `spiral_0`. Regions 1 to 3 are progressively
wider bands around it, so the further a pixel is from the template, the
higher the region number. Each region is provided both as a band on its
own (`spiral_1`, `spiral_2`, `spiral_3`) and cumulatively, including all
regions below it (`spiral_1_and_below`, `spiral_2_and_below`,
`spiral_3_and_below`). `spiral_out` is the remainder of the image
outside region 3. The matching background image is `bg_spiral.png` in
`system.file("extdata", package = "paindrawR")`.

The stencil approach to quantifying spiral drawings is specific to
paindrawR and has not been clinically validated.
