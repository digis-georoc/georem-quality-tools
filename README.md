# Pilot-Template

Welcome to the [NFDI4Earth](https://www.nfdi4earth.de/) community!

This template is designed to assist you in adhering to the FAIR principles and showcasing your project within the NFDI4Earth community.

## Getting Started

**Step 1**: Get acess to the RWTH-AACHEN GitLab! Use a browser to access https://git.rwth-aachen.de and login either via the DFN AAI Single Sign-On if your institution supports this, or authenticate via Github (if you don't have DFN Login and no Github accound, please create an account under https://github.com/ and use this one). After you have initially logged in once into the RWTH Aachen Gitlab, send an email with your account name and the name of your Pilot to nfdi4earth-incubators@tu-dresden.de. You will then be granted access rights to the Gitlab project for your Pilot.

**Step 2**:
Adapt the meta files, specifically the _nfdi4earth-meta.yaml_ and the _CITATION.cff_, to ensure the findability of your project. _nfdi4earth-meta.yaml_ is used to collect all metadata on your research project itself and the produced outcomes. _CITATION.cff_ is used to collect metadata on one specific software and make it citable. You can either use this Gitlab project to host your software source code or if you are committing to an existing, external code repository please make sure there is a _CITATION.cff_ and add the link to the _nfdi4earth-meta.yaml_. You can make the changes using the WEB-IDE or by [cloning](https://docs.gitlab.com/ee/tutorials/make_first_git_commit/) this repository.

**Step 3**:
Update the _README.md_ and _lhb-article.md_ files.
Initially, both files will be identical, but they may diverge as your project progresses. The content of the _lhb-article.md_ will be highligthed through the [Living Handbook (LHB)](https://nfdi4earth.pages.rwth-aachen.de/livinghandbook/livinghandbook/#N4E_Pilots/). Begin by addressing the TODO items in the _lhb-article.md_, copying your proposal text to both files, and adapting links and headings using [Markdown syntax](https://www.markdownguide.org/basic-syntax/). Later, the Living Handbook Article should providen an easy-to-understand overview of the project and your results. In contrast, the _README.md_ may also be part of your final project report and for software projects, the _README.md_ should highlight how to install and use the software.

## References

Checkout the [GitLab repositories](https://git.rwth-aachen.de/nfdi4earth/pilotsincubatorlab) and [LHB articles](https://nfdi4earth.pages.rwth-aachen.de/livinghandbook/livinghandbook/) of other (already completed) NFDI4Earth projects to get a sense of how to design your the README and article. Utilize the feature to evaluate repositories that serve as sources of inspiration.

## Funding

This work has been funded by the German Research Foundation (NFDI4Earth,
DFG project no. 460036893, https://www.nfdi4earth.de/).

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
