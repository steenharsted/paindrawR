#' Example pain drawings with clinical variables
#'
#' A simulated data set of 50 pain drawings with accompanying patient
#' variables. See [pdr_match()] for the definition of a pdr_tibble.
#'
#' @format A pdr_tibble (tibble) with 50 rows and 6 columns:
#' \describe{
#'   \item{id}{Character. Unique identifier.}
#'   \item{pdr_data}{pdr_list column with one pdr_drawing per row.}
#'   \item{sex}{Factor. `"Female"` or `"Male"`.}
#'   \item{age}{Numeric. Age in years.}
#'   \item{duration}{Factor. Pain duration category (e.g. `"Subacute"`,
#'     `"Chronic"`).}
#'   \item{pain}{Numeric. Pain intensity rating.}
#' }
#' @source Simulated; created in `data-raw/DATASET.R`.
"pdr_example_data"

#' Example pain drawings with simple geometric cases
#'
#' Ten small drawings (e.g. no area, duplicated points) useful for testing
#' geometry handling. See [pdr_match()] for the definition of a pdr_tibble.
#'
#' @format A pdr_tibble (tibble) with 10 rows and 2 columns:
#' \describe{
#'   \item{id}{Character. Name of the geometric case.}
#'   \item{pdr_data}{pdr_list column with one pdr_drawing per row.}
#' }
#' @source Created from MIRD-format strings in `data-raw/DATASET.R`.
"pdr_example_geometry"

#' Anatomical regions of the full body template, with stencils
#'
#' One drawing per anatomical region of the full body template, each with
#' `.rgba` and a `.stencil` / `.stencil_inverted` (see [pdr_add_stencil()]).
#' Intended for use as `stencils` in [pdr_summarize_rgba()] or as `stencil` in
#' [pdr_modify_rgba()]. See [pdr_match()] for the definition of a pdr_tibble.
#'
#' @format A pdr_tibble (tibble) with 46 rows and 2 columns:
#' \describe{
#'   \item{pdr_data}{pdr_list column with one pdr_drawing per region,
#'     including `.rgba`, `.stencil` and `.stencil_inverted`.}
#'   \item{id}{Character. Region name.}
#' }
#' @source Built from the files in `data-raw/regions_of_full_body_template/`
#'   by `data-raw/DATASET.R`.
"pdr_stencil_mird"

#' Example hand drawings of imagined pain (palmar view)
#'
#' A small, deliberately silly data set collected to demonstrate the paindrawEM
#' and paindrawR workflows. Participants first chose between a hammer and an
#' apple, and then a distance (10 cm or 1 m). They were then told that the
#' chosen object had fallen from that height and landed on their left hand,
#' and were asked to draw their imaginary hand pain on a palmar lower arm
#' template.
#'
#' One participant (`id` 22) has a missing drawing (and missing `tool` and
#' `distance`). The drawing is `NULL`, which is useful for demonstrating how
#' missing drawings are handled as opposed to empty drawings. File paths and
#' timestamps have been removed from the drawings. Use `pdr_add_rgba()` to
#' rasterise the drawings. The matching background image is
#' `bg_lower_arm_palmar.png` in `system.file("extdata", package = "paindrawR")`.
#'
#' @format A tibble with 30 rows and 4 columns:
#' \describe{
#'   \item{id}{Integer. Participant (record) identifier.}
#'   \item{palmar}{List column with one drawing per row (`NULL` if missing).}
#'   \item{tool}{Factor. Object that fell on the hand: `"Apple"` or
#'     `"Hammer"`.}
#'   \item{distance}{Factor. Height the object fell from: `"10 centimeters"`
#'     or `"1 meter"`.}
#' }
#' @source Collected by the package authors; created in
#'   `data-raw/pdr_example_palmar.R`.
"pdr_example_palmar"

#' Example drawings of locations on Zealand
#'
#' A small, deliberately silly data set collected to demonstrate the paindrawEM
#' and paindrawR workflows. Participants first rated their knowledge of the
#' geography of East Denmark from 0 ("I think Copenhagen is in Sweden") to 10
#' ("I can name every cobblestone in Nyhavn"). They were then asked to draw one
#' or two circles around the cities Holbæk and Præstø, as small as
#' possible while still including both cities.
#'
#' One participant (`id` 22) has a missing drawing, stored as `NULL`. File
#' paths and timestamps have been removed from the drawings. Use
#' `pdr_add_rgba()` (optionally with `polygon = "both"`) to rasterise the
#' drawings. The matching background image is `bg_zealand.png` in
#' `system.file("extdata", package = "paindrawR")`.
#'
#' @format A tibble with 30 rows and 3 columns:
#' \describe{
#'   \item{id}{Integer. Participant (record) identifier.}
#'   \item{zealand}{List column with one drawing per row (`NULL` if missing).}
#'   \item{geography}{Integer. Self-rated knowledge of the geography of east
#'     Denmark, from 0 to 10; `NA` if not answered.}
#' }
#' @source Collected by the package authors; created in
#'   `data-raw/pdr_example_zealand.R`.
"pdr_example_zealand"

#' Stencils for the Archimedes spiral drawing test
#'
#' Stencils for quantifying a drawn Archimedes spiral, as used in the
#' well-known spiral drawing test for Parkinson's disease. Each pixel of the
#' image is classified by its distance from the template spiral, so that the
#' amount drawn on, near, or far from the line can be quantified with
#' [pdr_summarize_rgba()].
#'
#' `spiral_line` is the template spiral line itself. The area between the line
#' and the midpoint to the neighbouring turn is split into three bands by
#' distance from the line: `spiral_near`, `spiral_mid` and `spiral_far`. The
#' band boundaries are chosen so the three bands cover the same number of
#' pixels, which makes their values directly comparable; the bands therefore
#' have equal area, not equal width. `spiral_outside` is everything farther
#' away, mainly the area beyond the outermost turn and the image corners.
#' Together these five stencils cover every pixel exactly once.
#'
#' The cumulative stencils `spiral_within_near`, `spiral_within_mid` and
#' `spiral_within_far` contain the line plus all bands up to and including
#' the named band. `spiral_within_far` is thus everything except
#' `spiral_outside`.
#'
#' The matching background image is `bg_spiral.png` in
#' `system.file("extdata", package = "paindrawR")`.
#'
#' The stencil approach to quantifying spiral drawings is specific to
#' paindrawR and has not been clinically validated.
#'
#' @format A pdr_tibble (tibble) with 8 rows and 2 columns:
#' \describe{
#'   \item{pdr_data}{pdr_list column with one pdr_drawing per stencil,
#'     including `.rgba`, `.stencil` and `.stencil_inverted` (see
#'     [pdr_add_stencil()]).}
#'   \item{id}{Character. Stencil name: `"spiral_line"` (the template spiral),
#'     `"spiral_near"`, `"spiral_mid"` and `"spiral_far"` (equal-area
#'     distance bands), `"spiral_outside"` (everything beyond the far band),
#'     and `"spiral_within_near"`, `"spiral_within_mid"` and
#'     `"spiral_within_far"` (line plus bands up to the named one).}
#' }
#' @source Generated from code in
#'   `stencils/bg_spiral/create_spirals_distance.R`.
"pdr_stencil_spiral"
