CREATE OR REPLACE FUNCTION georem.interstudy_bias_report(p_dois text, p_georem_ids integer[] DEFAULT NULL) 
RETURNS TABLE(ref_mat text, doi text, material text, analyte text, value float, unit text, ref_value float, offset_abs float, offset_rel float, method text, institution text, georem_id integer)
AS $$

DECLARE 
--v_ text;

/* Interstudy bias report
 * By MKT 03/11-2025
 * 
 * This funtion performs a inter-study bias data quality report, where based on a list of references (DOIs or GeoReM ids).
 * It returns a table with relative and absolute offsets to certified or recommended reference material values for each reference (paper) incl. method metadata.
 * 
 * Requirements:
 * - p_dois: A single text string containing DOIs (or any PID) seperated by commas
 * - p_georem_ids: Optional. An SQL integer array of GeoReM IDs. Useful for connecting GEOROC search download with a quality report internally in DIGIS architecture.
					A more direct entry path and a little faster.
 */

BEGIN
RAISE NOTICE 'Performing a Interstudy bias quality report';

IF p_georem_ids IS NULL THEN

	RETURN QUERY WITH 
	-- splits the text string to individual DOIs and removes any extra spaces, tabs or enters that might be there
	dois AS (
	SELECT DISTINCT trim(
	trim(both '	' FROM 
	trim(both '
	' from lower(d)))) AS doi FROM unnest(string_to_array(p_dois, ',')) as d
	),
	-- Matching with the dois in GeoReM. If it could not find a match in the query, it returns null for the georem_id and all subsequent data, but the original doi from the user will still be provided.
	-- Looks up all the values from the user provided references in GeoReM	
	vals AS (
	SELECT dois.doi, b.georem_cite_id, b.pub_year, v.reference_material_id, v.analyte_id, v.unit_id, v.value, rm.reference_material, a.analyte, ma.material, u.unit, m.method, i.institution FROM dois
	LEFT JOIN georem.citation b ON dois.doi = b.pid
	LEFT JOIN georem.value v ON v.georem_cite_id = b.georem_cite_id
	LEFT JOIN georem.reference_material rm ON v.reference_material_id = rm.reference_material_id
	LEFT JOIN georem.analyte a ON a.analyte_id = v.analyte_id
	LEFT JOIN georem.unit u ON u.unit_id = v.unit_id
	LEFT JOIN georem.method m ON m.method_id = v.method_id
	LEFT JOIN georem.institution i ON i.institution_id = v.institution_id
	LEFT JOIN georem.material ma ON ma.material_id = rm.material_id
	),
	-- retrieves the best recommendation values 
	recommend AS (
	SELECT DISTINCT ON (v.reference_material_id, v.analyte_id, v.unit_id) v.reference_material_id, v.analyte_id, v.unit_id, avg(v.value) AS ref_value FROM georem.value v
	LEFT JOIN georem.citation b ON b.georem_cite_id = v.georem_cite_id
	WHERE v.value IS NOT NULL
	GROUP BY v.reference_material_id, v.analyte_id, v.unit_id, v.recommendation_id, b.pub_year
	ORDER BY v.reference_material_id ASC, v.analyte_id ASC, v.unit_id ASC, v.recommendation_id ASC, b.pub_year DESC
	)
	-- Joins the certified values with the observed values based on the same reference material, analyte and unit, and calculates the relative and absolute offsets
	-- Result includes some metadata like unit, method and the original DOIs for reference
	SELECT vals.reference_material AS ref_mat, vals.doi, vals.material, vals.analyte, vals.value, vals.unit, recommend.ref_value, 
	vals.value - recommend.ref_value AS offset_abs, 
	vals.value/NULLIF(recommend.ref_value,0) AS offset_rel, 
	vals.method, vals.institution, vals.georem_cite_id as georem_id FROM vals
	LEFT JOIN recommend ON vals.reference_material_id = recommend.reference_material_id AND vals.analyte_id = recommend.analyte_id AND COALESCE(vals.unit_id,-1) = COALESCE(recommend.unit_id,-1)
	ORDER BY vals.doi, vals.reference_material_id, vals.analyte_id, vals.unit_id;

ELSE
	-- This part is for internal use only, and just lets the users use the GeoReM ID instead of matching DOI string. Output is the same format.
	RAISE NOTICE 'Detected a series of GeoReM IDs, getting the report using the ID match';
	RAISE NOTICE '%', p_georem_ids;

	RETURN QUERY WITH 
	-- Looks up all the values from the user provided references in GeoReM
	vals AS (
	SELECT b.pid as doi, refs.georem_cite_id, b.pub_year, v.reference_material_id, v.analyte_id, v.unit_id, v.value, rm.reference_material, a.analyte, ma.material, u.unit, m.method, i.institution FROM (SELECT unnest(p_georem_ids) AS georem_cite_id) AS refs
	LEFT JOIN georem.citation b ON b.georem_cite_id = refs.georem_cite_id
	LEFT JOIN georem.value v ON v.georem_cite_id = b.georem_cite_id
	LEFT JOIN georem.reference_material rm ON v.reference_material_id = rm.reference_material_id
	LEFT JOIN georem.analyte a ON a.analyte_id = v.analyte_id
	LEFT JOIN georem.unit u ON u.unit_id = v.unit_id
	LEFT JOIN georem.method m ON m.method_id = v.method_id
	LEFT JOIN georem.institution i ON i.institution_id = v.institution_id
	LEFT JOIN georem.material ma ON ma.material_id = rm.material_id
	),
	-- retrieves the best recommendation values 
	recommend AS (
	SELECT DISTINCT ON (v.reference_material_id, v.analyte_id, v.unit_id) v.reference_material_id, v.analyte_id, v.unit_id, avg(v.value) AS ref_value FROM georem.value v
	LEFT JOIN georem.citation b ON b.georem_cite_id = v.georem_cite_id
	WHERE v.value IS NOT NULL
	GROUP BY v.reference_material_id, v.analyte_id, v.unit_id, v.recommendation_id, b.pub_year
	ORDER BY v.reference_material_id ASC, v.analyte_id ASC, v.unit_id ASC, v.recommendation_id ASC, b.pub_year DESC
	)
	-- Joins the certified values with the observed values based on the same reference material, analyte and unit, and calculates the relative and absolute offsets
	-- Result includes some metadata like unit, method and the original DOIs for reference
	SELECT vals.reference_material AS ref_mat, vals.doi, vals.material, vals.analyte, vals.value, vals.unit, recommend.ref_value, 
	vals.value - recommend.ref_value AS offset_abs, 
	vals.value/NULLIF(recommend.ref_value,0) AS offset_rel, 
	vals.method, vals.institution, vals.georem_cite_id as georem_id FROM vals
	LEFT JOIN recommend ON vals.reference_material_id = recommend.reference_material_id AND vals.analyte_id = recommend.analyte_id AND COALESCE(vals.unit_id,-1) = COALESCE(recommend.unit_id,-1)
	ORDER BY vals.doi, vals.reference_material_id, vals.analyte_id, vals.unit_id;
	RETURN;

END IF;
END;
$$ LANGUAGE plpgsql;

-- tests, incl. non matches red herrings xxx and -1
SELECT * FROM georem.interstudy_bias_report('xxx, 10.1016/j.epsl.2007.02.036, 10.1093/petrology/43.7.1259, 10.1007/s004100100308');

SELECT * FROM georem.interstudy_bias_report(NULL, array[-1,248,250,2790]);


WITH 
report AS (
SELECT * FROM georem.interstudy_bias_report('10.1016/j.epsl.2007.02.036, 10.1093/petrology/43.7.1259, 10.1007/s004100100308'))
SELECT georem.horwitz_outlier_test(value,ref_mat,analyte,unit), 
georem.box_outlier_test(value,ref_mat,analyte,unit), * 
FROM report;
