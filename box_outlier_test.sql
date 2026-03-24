CREATE OR REPLACE FUNCTION georem.box_outlier_test(p_value float, p_refmat text, p_analyte text, p_unit text DEFAULT NULL) RETURNS boolean
AS $$

DECLARE 
v_q1 float;
v_q3 float;
v_pass_test boolean;

/* Boxplot outlier test
 * By MKT 03/11-2025
 * 
 * This code performs the classic "boxplot" outlier test based on the or interquantile range (Tukey, 1977) on a user provided value to check if it 
	falls within the range of typically measured values in GeoReM (all values both measured and compiled/certified). 
	The test is the equivalent of the classic boxplots graph where the outliers are the points beyond the "whiskers".
 * 
	The logic for boxplot test is:

	IQR = Q3 - Q1
	p_value > Q1 - 1.5*IQR and p_value < Q3 + 1.5*IQR
	or condensed
	p_value > 2.5*Q1 - 1.5*Q3 and p_value < 2.5*Q3 - 1.5*Q1

	Where IQR is the interquantile range, Q1 is the 1st (or 25%) quantile and Q3 is the 3rd (or 75%) quantile.
	The quantile ranges are estimated based on looking up all the values for the given reference material, analyte and optionally unit in GeoReM.
	It is a more realistic test of the range of values the community are actually measuring and thus more broad than th Howitz test.
 * 
 * Requirements:
 * - p_value: the value to be tested
 * - p_refmat: the reference material name (as per GeoReM vocabulary)
 * - p_analyte: the analyte (compound/substance/element/isotope) to check the values for.
 * - p_unit: Optional unit name (as per GeoReM vocabulary). When not given, the search does not consider units, 
 * 			works well for unitless parameters like ratios and isotopes or parameters where the unit is always the same.
 */

BEGIN
--RAISE NOTICE 'Performing a Boxplot Outlier test. Input value: %, reference_material: %, Analyte: %, unit (optional): %', p_value, p_refmat, p_analyte, p_unit;

IF p_unit IS NULL THEN 
	-- select the entity ids for reference material and analyte
	WITH 
	refmat as (
	SELECT min(reference_material_id) as refmat_id FROM georem.refmat_alias
	WHERE alias_name = p_refmat
	),
	analyte as (
	SELECT analyte_id FROM georem.analyte
	WHERE analyte = p_analyte
	),
	vals as (
	-- select the best values to compare to for that reference material and analyte based on recommendation level
	SELECT value FROM georem.value
	WHERE reference_material_id = (SELECT refmat_id FROM refmat) AND analyte_id = (SELECT analyte_id FROM analyte)
	AND value IS NOT NULL
	)
	SELECT PERCENTILE_CONT(0.25) WITHIN GROUP(ORDER BY value) AS q1, 
			PERCENTILE_CONT(0.75) WITHIN GROUP(ORDER BY value) AS q3 INTO v_q1, v_q3 FROM vals;
	
	-- Check the unknown user given value fall within the inter quantile outlier criteria range. 
	-- In case it does (good value, passes the test), the return is True, if not it is an outlier it returns False. 
	-- If it could not find a match in the query, it returns null.
	SELECT (CASE WHEN v_q1 IS NULL OR v_q3 IS NULL THEN NULL 
						WHEN p_value <= (2.5*v_q3 - 1.5*v_q1) AND p_value >= (2.5*v_q1 - 1.5*v_q3) THEN TRUE 
						ELSE FALSE END) as pass_test INTO v_pass_test;
	RETURN v_pass_test;

ELSE
--RAISE NOTICE 'Detected a unit, running the check with a unit match:';

	WITH 
	-- select the entity ids for reference material, analyte and unit
	refmat as (
	SELECT min(reference_material_id) as refmat_id FROM georem.refmat_alias
	WHERE alias_name = p_refmat
	),
	analyte as (
	SELECT analyte_id FROM georem.analyte
	WHERE analyte = p_analyte
	),
	unit as (
	SELECT unit_id FROM georem.unit
	WHERE unit = p_unit
	),
	vals as (
	-- select the best values to compare to for that reference material and analyte based on recommendation level
	SELECT value FROM georem.value
	WHERE reference_material_id = (SELECT refmat_id FROM refmat) AND analyte_id = (SELECT analyte_id FROM analyte) 
	AND unit_id = (SELECT unit_id FROM unit) AND value IS NOT NULL
	)
	SELECT PERCENTILE_CONT(0.25) WITHIN GROUP(ORDER BY value) AS q1, 
			PERCENTILE_CONT(0.75) WITHIN GROUP(ORDER BY value) AS q3 INTO v_q1, v_q3 FROM vals;
	
	-- Check the unknown user given value fall within the inter quantile outlier criteria range. 
	-- In case it does (good value, passes the test), the return is True, if not it is an outlier it returns False. 
	-- If it could not find a match in the query, it returns null.
	SELECT (CASE WHEN v_q1 IS NULL OR v_q3 IS NULL THEN NULL 
						WHEN p_value <= (2.5*v_q3 - 1.5*v_q1) AND p_value >= (2.5*v_q1 - 1.5*v_q3) THEN TRUE 
						ELSE FALSE END) as pass_test INTO v_pass_test;
	RETURN v_pass_test;

END IF;
END;
$$ LANGUAGE plpgsql;

-- test return true
SELECT georem.box_outlier_test(5,'JB-2','Ce','µg/g');
-- test return false
SELECT georem.box_outlier_test(5.9,'JB-2','Ce');
-- test return null
SELECT georem.box_outlier_test(5.9,'xxx','Ce');




