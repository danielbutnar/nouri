#!/usr/bin/env bash
# Downloads the open food sources that app/assets/data/foods.json is built from, into a fresh folder, and checks
# every file the build reads against knowledge/food/downloads.md5 (phase 3, criterion 1; used by the CI job
# food-sources). Nothing is executed from the downloads: they are fetched, checksummed and unzipped only.
#   CIQUAL 2025 XML (Anses, doi:10.57745/RDMHWY, Etalab Licence Ouverte 2.0): the Dataverse datafile ids are those of
#     the record read on 2026-12-16 (knowledge/food/sources.yaml, files_md5).
#   USDA FoodData Central SR Legacy 2018-04 and Foundation Foods 2025-04-24 (CC0 1.0), the zips from fdc.nal.usda.gov.
# Usage: tool/fetch_food_sources.sh <empty or new folder>   (then NOURI_DOWNLOADS=<folder> dart test ...)
set -euo pipefail
out="${1:?usage: $0 <folder>}"
repo="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$out/ciqual-2025" "$out/usda/sr" "$out/usda/foundation"
fetch() { curl --fail --silent --show-error --location --retry 3 --max-time 600 -o "$2" "$1"; }
dataverse=https://entrepot.recherche.data.gouv.fr/api/access/datafile
fetch "$dataverse/666252" "$out/ciqual-2025/alim_2025_11_03.xml"
fetch "$dataverse/666250" "$out/ciqual-2025/alim_grp_2025_11_03.xml"
fetch "$dataverse/666249" "$out/ciqual-2025/compo_2025_11_03.xml"
fetch "$dataverse/666246" "$out/ciqual-2025/const_2025_11_03.xml"
fdc=https://fdc.nal.usda.gov/fdc-datasets
fetch "$fdc/FoodData_Central_sr_legacy_food_csv_2018-04.zip" "$out/usda/sr.zip"
fetch "$fdc/FoodData_Central_foundation_food_csv_2025-04-24.zip" "$out/usda/foundation.zip"
unzip -q -o "$out/usda/sr.zip" -d "$out/usda/sr"
unzip -q -o "$out/usda/foundation.zip" -d "$out/usda/foundation"
(cd "$out" && md5sum --check --strict "$repo/knowledge/food/downloads.md5")
