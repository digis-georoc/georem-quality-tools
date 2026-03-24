---
name: An adaptable quality evaluation tool for geochemical data

description: 
Geochemical data composes compositional measurements like concentrations and isotope ratios of a wide selection of analytes. It is long tail data, with a highly complex set of analytical procedures bind each data point. This leads the data vulnerable to biases between analytical methods effects the quality of data compilations caused by these biases. In this pilot, we developed quality tools for cross checking metadata information and bias offsets using the knowledge databases GEOROC and GeoReM. These three tools are directly implemented into the databases in SQL and work on any set of sources from geochemical data compilation that a user supplies. The tools are made accessible through API and notebooks, making it easy for users to evaluate the quality and impact of metadata on geochemical data compilations. The tools is an important step in increased metadata awareness and critical for improving future geochemical big data applications.

author: 
  - name: Marie Katrine Traun
    orcidId: https://orcid.org/0000-0001-6667-2633

inLanguage: ENG

about:
  - nfdi4earth pilot
  - publication

additionalType: article

subjectArea: 
  - dfgfo:316
  - unesco:concept5039
# A list of controlled terms describing the subject of the article, given as their identifiers. Acceptable are any terms from: 
# DFG subject ontology: https://terminology.tib.eu/ts/ontologies/dfgfo/terms
# UNESCO thesaurus: https://vocabularies.unesco.org/browser/thesaurus/en/

keywords:
  - geochemical data
  - quality tool
  - reference material
  - GeoReM
  - GEOROC
# A list of terms to describe the article's topic more precisely. 

audience: 
  - data user

identifier: 10.5281/zenodo.19181918

version: 0.1

license: CC-BY-4.0
---

# An adaptable quality evaluation tool for geochemical data

***Contributions to the community:*** *Geochemical data composes compositional measurements like concentrations and isotope ratios of a wide selection of analytes. It is long tail data, with a highly complex set of analytical procedures bind each data point. This leads the data vulnerable to biases between analytical methods effects the quality of data compilations caused by these biases. In this pilot, we developed quality tools for cross checking metadata information and bias offsets using the knowledge databases GEOROC and GeoReM. These three tools are directly implemented into the databases in SQL and work on any set of sources from geochemical data compilation that a user supplies. The tools are made accessible through API and notebooks, making it easy for users to evaluate the quality and impact of metadata on geochemical data compilations. The tools is an important step in increased metadata awareness and critical for improving future geochemical big data applications.*

Data quality control represents a significant challenge within Earth Sciences, for example concerning geochemical datasets within the GEOROC database (Geochemistry of Rocks of the Oceans and Continents), due to the complex and heterogeneous acquisition and analytical procedures employed. Future utilization of geochemical and compositional data for addressing pertinent research questions hinges on the capacity of users to evaluate, quantify, and rectify analytical biases inherent within these datasets. At the start of this pilot, there existed no consensus within the geochemistry community on standardized to establish a robust inter-laboratory quality control system although there was a well-accepted awareness of the problem in the communities. Furthermore, the application of established protocols for assessing data comparability across different analytical methods, laboratories, or measurement series remained largely unexplored. To address this, this pilot project sought to develop a tool capable of assessing method- and laboratory-dependent bias and comparability of datasets, thereby enhancing the quality and reusability of geochemical data. This solution leveraged knowledge from reference materials and metadata within the GeoReM database (geological and environmental reference materials), and was subsequently tested on compilations from the GEOROC database (Jochum et al., 2005; Lehnert et al., 2000). Although the tool was developed using GEOROC and GeoReM’s connection, the tool was also designed for accessibility across other geochemical data compilations.

## Outcomes

We present three tools integrated into the GeoReM database, which are made available to through the newly developed free and open GeoReM API. The three tools include two outlier tools: 1) allows users to check if a measured value for a reference material is within range of the recommended available value in GeoReM based the Horwitz outlier criteria (Horwitz & Albert, 1995). 2) Allows users to check if a measured value for a reference material is within the expected distribution of values in GeoReM based the interquartile outlier criteria (Tukey, 1977). 3) The third tool is a data quality report tool, which dynamically calculates and returns the inter-study bias based on reference material values in GeoReM for user provided paper identifiers (DOIs) for example from GEOROC or any geochemical compilation.

The tools are available through our newly developed GeoReM API, and the end-points for the different tools can be found here: <https://georem-database-api.d.sub.uni-goettingen.de/api/v1/swagger/index.html>

Demonstrations on how to use the tools is demonstrated in both python (jupyter) and R notebooks, available at the GitHub page: <https://git.rwth-aachen.de/nfdi4earth/pilotsincubatorlab/pilots/GEOROC> .

Furthermore, we demonstrate use cases of how to work with in tools in concrete research problems and gain insights into the inter-study bias and metadata trends behind geochemical compilations ([10.5281/zenodo.19181918](file:///Users/marietraun/Documents/Admin/NFDI4Earth/10.5281/zenodo.19181918)).

The tools are published under creative commons 4.0 license, others are free to share and adapt the work as long as attribution is given to our work and no additional restrictions are added.

[![Variation in reference material BCR-2 (inter-study bias) for Ce and changing methods for analysing trace elements through time (source: GeoReM).](https://git.rwth-aachen.de/nfdi4earth/pilotsincubatorlab/pilots/GEOROC/-/blob/main/F1_BCR_method_time.jpg)](https://git.rwth-aachen.de/nfdi4earth/pilotsincubatorlab/pilots/GEOROC/-/blob/main/F1_BCR_method_time.jpg)

## References

@article{horwitz_precision_1995, title = {Precision in analytical measurements: {Expected} values and consequences in geochemical analyses}, volume = {351}, issn = {1432-1130}, shorttitle = {Precision in analytical measurements}, url = {<https://doi.org/10.1007/BF00322724>}, doi = {10.1007/BF00322724}, language = {en}, number = {6}, urldate = {2025-11-03}, journal = {Fresenius' Journal of Analytical Chemistry}, author = {Horwitz, William and Albert, Richard}, month = jan, year = {1995}, keywords = {Random Error, Reference Material, Reference Point, Relative Standard Deviation, Systematic Error}, pages = {507--513}, file = {Full Text PDF:/Users/marietraun/Zotero/storage/HB3HJTCC/Horwitz and Albert - 1995 - Precision in analytical measurements Expected values and consequences in geochemical analyses.pdf:application/pdf}, }

@article{jochum_georem_2005, title = {{GeoReM}: {A} {New} {Geochemical} {Database} for {Reference} {Materials} and {Isotopic} {Standards}}, volume = {29}, issn = {1751-908X}, shorttitle = {{GeoReM}}, url = {<https://onlinelibrary.wiley.com/doi/abs/10.1111/j.1751-908X.2005.tb00904.x>}, doi = {10.1111/j.1751-908X.2005.tb00904.x}, language = {en}, number = {3}, urldate = {2025-08-22}, journal = {Geostandards and Geoanalytical Research}, author = {Jochum, Klaus Peter and Nohl, Uwe and Herwig, Kirstin and Lammel, Esin and Stoll, Brigitte and Hofmann, Albrecht W.}, year = {2005}, note = {\_eprint: <https://onlinelibrary.wiley.com/doi/pdf/10.1111/j.1751-908X.2005.tb00904.x>}, keywords = {database, base de données, geochemical, géochimique, GeoReM, isotopic standards, matériaux de référence, metadata, reference materials, relational, relationnel, standard isotopique}, pages = {333--338}, file = {Full Text PDF:/Users/marietraun/Zotero/storage/X28RG8GR/Jochum et al. - 2005 - GeoReM A New Geochemical Database for Reference Materials and Isotopic Standards.pdf:application/pdf;Snapshot:/Users/marietraun/Zotero/storage/MJVYQ64P/j.1751-908X.2005.tb00904.html:text/html}, }

@article{lehnert_global_2000, title = {A global geochemical database structure for rocks}, volume = {1}, copyright = {[http://onlinelibrary.wiley.com/termsAndConditions\\#vor](http://onlinelibrary.wiley.com/termsAndConditions#vor){.uri}}, issn = {1525-2027, 1525-2027}, url = {<https://agupubs.onlinelibrary.wiley.com/doi/10.1029/1999GC000026>}, doi = {10.1029/1999GC000026}, language = {en}, number = {5}, urldate = {2025-02-21}, journal = {Geochemistry, Geophysics, Geosystems}, author = {Lehnert, K. and Su, Y. and Langmuir, C. H. and Sarbas, B. and Nohl, U.}, month = may, year = {2000}, pages = {1999GC000026}, }

@book{tukey_exploratory_1977, address = {Reading, MA}, title = {Exploratory {Data} {Analysis}}, publisher = {Addison-Wesley}, author = {Tukey, J. W.}, year = {1977}, }
