
pdr_import_stencils <- function(files) {
  
  if(!all(fs::is_file(files))) {
    stop(
        paste0("Invalid file(s) -- files do not all exist. E.g. "),
    files[which(!fs::is_file(files))[1]])
  }

  if(!all(fs::path_ext(files)=="png")) {
    stop("Invalid file(s) -- files not all .png.")
  }

  
}

# Search folder for stencil*.png files
# Read the png data
# Store as rgba data with id defined by file name
# Add stencil from rgba data
