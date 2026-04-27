# ***An adaptable quality evaluation tool for geochemical data***
# Introduction
We present three tools integrated into the GeoReM database, which are made available to through the newly developed free and open GeoReM API. The three tools include two outlier tools: 1) allows users to check if a measured value for a reference material is within range of the recommended available value in GeoReM based the Horwitz outlier criteria (Horwitz & Albert, 1995). 2) Allows users to check if a measured value for a reference material is within the expected distribution of values in GeoReM based the interquartile outlier criteria (Tukey, 1977). 3) The third tool is a data quality report tool, which dynamically calculates and returns the inter-study bias based on reference material values in GeoReM for user provided paper identifiers (DOIs) for example from GEOROC or any geochemical compilation.

This Git repository shows how to use the GeoReM API to run inter-study bias quality tools directly into a R or python work environment, presented in detail in the two demo R markdown and jupyter notebooks of this repository.

All documentation on the possible tool end-points are also documented
here:
<https://georem-database-api.d.sub.uni-goettingen.de/api/v1/swagger/index.html>

Please note: The API is still under development and the performance will
be continuously improved.


## Get your API key

In order to access the quality tools in the GeoReM database, you need to
obtain and use an API key. This API key acts as an access credential,
functioning as both a unique identifier and a secure means of accessing
the API.

You can contact us with your request for a key here:
[digis-info\@uni-goettingen.de](mailto:digis-info@uni-goettingen.de){.email}.

Once you have obtained your API key, you must store it securely and keep
it confidential. Exposure can lead to unauthorized access to the GeoReM
database, data corruption or even denial of access if the provider
detects misuse.

## The tool functions

For ease of use we setup two tool wrapper functions, one for the quality
report and one for the outlier tools. They use the httr PUT command to
call the API, and export the result in a "machine friendly" format, e.g. data
frame. The tools accept input in the JSON format.

### Inter-study bias quality report

This function performs a inter-study bias data quality report, where
based on a list of references (DOIs or GeoReM ids). It returns a table
with relative and absolute offsets to certified or recommended reference
material values for each reference (paper) incl. method metadata.

Requirements:

-   doi_list: A single text string containing DOIs (or any PID)
    separated by commas

-   georem_list: Optional. An integer array of GeoReM IDs. A more direct
    entry path and a little faster.

### Outlier tools

These tools perform either the interquartile (boxplot) outlier check
("bot" end-point) (Tukey, 1977) or the Horwitz outlier check ("hot"
end-point) (Horwitz & Albert, 1995) on a user provided value to check if
it falls within the range of GeoReMs best values. If the end-point is
not specified in the function call, it uses the interquartile (boxplot)
outlier check (bot).

Requirements:

-   value: the value to be tested

-   ref_mat: the reference material name (as per GeoReM vocabulary)

-   analyte: the analyte (compound/substance/element/isotope) to check
    the values for.

-   unit: Optional unit name (as per GeoReM vocabulary). When not given,
    the search does not consider units, which works well for unitless
    parameters like ratios and isotopes or parameters where the unit is
    always the same.

-   k factor (hot only): Optional Horwitz test parameter, set between
    0.01 and 0.02, 0.02 is default.

Furthermore, out notebooks include examples of how to use the tools and include some visualization options.

For more details on use cases and relevance of the tools, please refer to our related repository information here:
10.5281/zenodo.19181918

## Funding

This work has been funded by the German Research Foundation (NFDI4Earth,
DFG project no. 460036893, https://www.nfdi4earth.de/).
