
##################
# CLDF (Cross-Linguistic Data Formats) is a standardized way of storing and sharing cross-cultural and linguistic datasets. 
#  Instead of a single flat table, CLDF organizes data into a small set of linked tables with clearly defined roles.
#  In the D-PLACE CLDF dataset, the core pieces are:
    # LanguageTable: the units of analysis (societies / ethnolinguistic groups), with names, locations, and reference years.
    # ParameterTable: the variables being measured (e.g., subsistence practices, gender relations), including metadata such as variable type (categorical vs. continuous), category, and source.
    # ValueTable: the observations—each row records a coded value of a parameter for a particular society, often with source and year information.
    # CodeTable: lookup tables for categorical variables, translating codes into human-readable categories.
    # ContributionTable: documentation of the original datasets and sources from which variables were derived.
        # A key feature of CLDF is that missing data are represented structurally: if a society–parameter combination has no row in the ValueTable, 
        # it means the variable was never coded for that society, rather than being explicitly marked as NA. This makes coverage and missingness transparent but 
        # requires explicit handling during analysis.
# Note there is a rdplace package but it is broken.

# 1) Download the D-PLACE CLDF dataset (zip)
zip <- tempfile(fileext = ".zip")
download.file(
  "https://github.com/D-PLACE/dplace-cldf/archive/refs/heads/master.zip",
  destfile = zip, mode = "wb"
)
unzip(zip, exdir = "dplace-cldf")

#2) Read it with rcldf
install.packages("rcldf")
library(rcldf)

# Find the CLDF metadata file inside the repo
meta <- list.files("dplace-cldf", pattern = "metadata\\.json$", recursive = TRUE, full.names = TRUE)[1]
d <- cldf(meta)

# See what tables exist
names(d$tables)
