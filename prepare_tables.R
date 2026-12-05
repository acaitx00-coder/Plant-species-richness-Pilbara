# Rebuild a separate set of tables from a downloaded TERN snapshot.
d <- readRDS("data/pilbara.rds")
a <- d$info
v <- d$vouchers
p <- d$points
a$date <- as.Date(substr(a$visit_start_date, 1, 10))
stopifnot(!anyDuplicated(a$site_unique), !anyNA(a$date),
          all(v$site_unique %in% a$site_unique), all(p$site_unique %in% a$site_unique))
valid <- function(x) !is.na(x) & !tolower(trimws(x)) %in% c("", "na", "n/a", "indeterminate")
resolved <- function(x) x$rank %in% c("Species","Subspecies","Varietas") &
  valid(x$standardised_name) & valid(x$genus_species)
n_by_visit <- function(ids) tabulate(match(ids, a$site_unique), nbins=nrow(a))
vnames <- unique(v[resolved(v), c("site_unique","genus_species")])
a$richness <- n_by_visit(vnames$site_unique)
points <- unique(p[valid(p$hits_unique), c("site_unique","hits_unique")])
a$positions <- n_by_visit(points$site_unique)
live <- p$in_canopy_sky %in% FALSE & p$dead %in% FALSE
hits <- unique(p[live & resolved(p) & valid(p$hits_unique),
                 c("site_unique","hits_unique","genus_species")])
a$usable <- a$richness > 0 & a$positions > 0 & a$site_unique %in% hits$site_unique
a$vouchers <- n_by_visit(v$site_unique)
a$voucher_named <- n_by_visit(v$site_unique[valid(v$standardised_name)])
a$voucher_herbarium <- n_by_visit(v$site_unique[valid(v$herbarium_determination)])
a$points_named <- n_by_visit(p$site_unique[valid(p$standardised_name)])
a$point_herbarium <- n_by_visit(p$site_unique[valid(p$herbarium_determination)])
a <- a[order(a$visit_start_date, a$site_unique, decreasing=TRUE), ]
latest <- a[!duplicated(a$site_location_name), ]
b <- a[a$usable, ]
b <- b[!duplicated(b$site_location_name), ]
b$earlier <- !b$site_unique %in% latest$site_unique
stopifnot(nrow(b)>0, !anyDuplicated(b$site_location_name))
hits <- hits[hits$site_unique %in% b$site_unique, ]
counts <- as.matrix(table(factor(hits$site_unique, levels=b$site_unique), hits$genus_species))
cover <- sweep(counts, 1, b$positions, "/")*100
stopifnot(all(cover>=0 & cover<=100), identical(rownames(cover),as.character(b$site_unique)))
audit <- a[,c("site_location_name","site_unique","date","vouchers","voucher_named",
             "voucher_herbarium","points_named","point_herbarium","positions","usable")]
audit$selected <- audit$site_unique %in% b$site_unique
dir.create("refresh/tables", recursive=TRUE, showWarnings=FALSE)
write.csv(audit, "refresh/tables/visit_audit.csv", row.names=FALSE)
write.csv(b, "refresh/tables/selected_plots.csv", row.names=FALSE)
write.csv(cover, "refresh/tables/plot_by_species_cover.csv")
species <- data.frame(Species=colnames(cover), Mean=colMeans(cover), Plots=colSums(cover>0))
write.csv(species[order(-species$Mean,species$Species), ], "refresh/tables/species_cover.csv", row.names=FALSE)
