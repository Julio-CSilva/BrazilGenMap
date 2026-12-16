# Use a private, fresh directory so that failed runs cannot reuse previous plots.
new_run <- function(root, prefix) {
  Sys.umask("0077")
  if (!dir.exists(root) && !dir.create(root, recursive = TRUE, mode = "0700"))
    stop("Cannot create output directory")
  path <- tempfile(paste0(prefix, "."), tmpdir = root)
  if (!dir.create(path, mode = "0700")) stop("Cannot create run directory")
  message("Output directory: ", path)
  path
}

read_variants <- function(path, coordinates = FALSE) {
  if (!file.exists(path)) stop("Variant workbook not found")
  data <- readxl::read_excel(path, col_types = "text", .name_repair = "minimal")
  names(data) <- sub("^#CHROM$", "CHROM", names(data))
  names(data) <- sub("^REF\\.\\.\\.4$", "REF", names(data))
  required <- "Gene.refGene"
  if (coordinates) required <- c(required, "CHROM", "POS", "REF", "ALT")
  for (field in required) {
    if (sum(names(data) == field) != 1L) stop("Missing or ambiguous column: ", field)
  }
  data <- data[required]
  data$Gene.refGene <- toupper(trimws(data$Gene.refGene))
  genes <- data$Gene.refGene
  data <- data[!is.na(genes) & !genes %in% c("", ".", "INTERGENIC"), ]
  if (!nrow(data)) stop("No annotated genes found")
  data
}
