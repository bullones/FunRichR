# parsing -> RSeqFlow
# 2024/02/09

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
# FUNCTIONAL DATA FOR REFERENCE ORGANISM ####
# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

# construct a table with the options available for REFERENCE_ORG ####
# https://bioconductor.org/packages/release/BiocViews.html#___OrgDb
OrgDb_custom <- data.frame("number" = 1:3,
                           "org_name" = c("A.thaliana", "Zebrafish", "Human"),
                           "package" = c("org.At.tair.db", "org.Dr.eg.db", "org.Hs.eg.db"), # package needed for enrichment
                           "kegg" = c("ath", "dre", "hsa")) # tag needed for KEGG analysis
# study organism
if (exists("ORG_ORIG")) {
  ORG_ORIG <- paste0("ID_", ORG_ORIG)
} else ORG_ORIG <- paste0("ID_", OrgDb_custom$org_name[REFERENCE_ORG])
# organism for enrichment
ORG_ENRICH <- paste0("ID_", OrgDb_custom$org_name[REFERENCE_ORG])
organism <- OrgDb_custom$package[REFERENCE_ORG]
# más organismos disponibles en
# http://bioconductor.org/packages/release/BiocViews.html#___OrgDb
kegg_organism <- OrgDb_custom$kegg[REFERENCE_ORG]
# más organismos disponibles en
# https://www.genome.jp/kegg/catalog/org_list.html

rm(OrgDb_custom)

# variable to customise each working directory created ####
HOY <- format(Sys.time(), "%F_%H.%M.%S")

# directory to save results ####
SUB_DIR <- paste0(WD_DIR, "/results_enrichment_", HOY, "/")

# create directory to save results ####
dir.create(file.path(SUB_DIR), showWarnings = FALSE)

# define function for treeplots
# sometimes treeplots fail with the NCLUST value I calculate, so I defined this function to check if treeplot will fail and change NCLUST value to addapt to it
make_treeplot <- function(tmp_tree, preferred_n,
                          user_locked = FALSE,
                          min_n = 2, max_n = 15) {
  clamped <- max(min_n, min(preferred_n, max_n))
  if (clamped != preferred_n) {
    msg <- sprintf("nCluster adjusted from %d to %d (allowed range %d-%d).",
                   preferred_n, clamped, min_n, max_n)
    if (user_locked) warning(msg, call. = FALSE) else message(msg)
  }
  preferred_n <- clamped
  
  up   <- seq(preferred_n + 1, max_n)
  down <- seq(preferred_n - 1, min_n)
  others <- c(rbind(up, down))
  others <- others[!is.na(others) & others >= min_n & others <= max_n]
  candidates <- c(preferred_n, others)
  
  last_err <- NULL
  for (k in candidates) {
    p <- tryCatch(
      treeplot(tmp_tree,
               showCategory       = nrow(tmp_tree),
               fontsize_tiplab    = 3,
               fontsize_cladelab  = 3,
               nCluster           = k,
               label_format       = 30),
      error = function(e) { last_err <<- e; NULL }
    )
    if (!is.null(p)) {
      if (k != preferred_n) {
        msg <- sprintf("treeplot failed with nCluster = %d; using nCluster = %d instead.",
                       preferred_n, k)
        if (user_locked) warning(msg, call. = FALSE) else message(msg)
      }
      return(p)
    }
  }
  stop("treeplot failed for all candidate nCluster values (",
       min_n, "-", max_n, "). Last error: ", conditionMessage(last_err))
}

#shinyAppFile("~/datos_bullones/Bioinformatica/Script/Script_R/FunRichR/Rmd/30_Shiny_TF_plot.R")
# render(input = "~/datos_bullones/Bioinformatica/Script/Script_R/FunRichR/Rmd/shiny.R",
#        output_dir = SUB_DIR,
#        output_file = " TF_report.html",
#        runtime = "shinyrmd")