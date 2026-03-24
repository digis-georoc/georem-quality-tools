CREATE OR REPLACE FUNCTION georem.horwitz_outlier_test(p_value float, p_refmat text, p_analyte text, p_unit text DEFAULT NULL, p_k float DEFAULT 0.02) RETURNS boolean
AS $$

DECLARE 
v_z_score float;
v_count integer;
v_pass_test boolean;

/* Howitz outlier test (ref)
 * By MKT 27/10-2025
 * 
 * This code performs the classic Howitz outlier test (Horwitz & Albert, 1995) on a user provided value to check if it falls within the range of a certified/recommend/reference value.
 * The logic for Howits test is:
 * 
 * H_a = p_k*certi_value^0.8495
 * z = (p_value - certi_value)/H_a
 * z within -2 to 2
 * 
 * Where k factor is a number ranging from 0.01 to 0.02, with 0.02 being more conservative and the default value.
 * H_a is the estimated standard deviation, and z is the standardized z-score.
 * The best recommendation value is looked up dynamically in GeoReM when specifying the reference material and analyte and optionally the unit.
 * The most recent recommendation value is used as the comparison value if there are multiple high recommendation values.
 * 
 * Requirements:
 * - p_value: the value to be tested
 * - p_refmat: the reference material name (as per GeoReM vocabulary, the georen.refmat_alias table)
 * - p_analyte: the analyte (compound/substance/element/isotope) to check the values for.
 * - p_unit: Optional unit name (as per GeoReM vocabulary). When not given, the search does not consider units, 
 * 			works well for unitless parameters like ratios and isotopes or parameters where the unit is always the same.
 * - k factor: Optional Howitz test parameter, set between 0.01 and 0.02, 0.02 is default.
 */

BEGIN
--RAISE NOTICE 'Performing a Howitz Outlier test. Input value: %, reference_material: %, Analyte: %, k value: %, unit (optional): %', p_value, p_refmat, p_analyte, p_k, p_unit;

IF p_unit IS NULL THEN 
	-- select the entity ids for reference material and analyte
	WITH refmat as (
	SELECT min(reference_material_id) as refmat_id FROM georem.refmat_alias
	WHERE alias_name = p_refmat
	),
	analyte as (
	SELECT analyte_id FROM georem.analyte
	WHERE analyte = p_analyte
	),
	best_certi as (
	-- select the best values to compare to for that reference material and analyte based on recommendation level
	SELECT avg(value) as value FROM georem.value
	LEFT JOIN georem.citation USING(georem_cite_id)
	WHERE reference_material_id = (SELECT refmat_id FROM refmat) AND analyte_id = (SELECT analyte_id FROM analyte) AND value IS NOT NULL
	-- Choose the most recent option in case there are multiple matches
	GROUP BY recommendation_id, pub_year
	ORDER BY recommendation_id ASC, pub_year DESC
	LIMIT 1
	)
	SELECT (p_value - b.value)/(p_k*abs(b.value)^0.8495) AS z INTO v_z_score FROM best_certi b;
	
	-- Check the unknown user given value's z score fall within the interval range -2 to 2. 
	-- In case it does (good value, passes the test), the return is True, if not it is an outlier it returns False. 
	-- If it could not find a match in the query, it returns null.
	SELECT (CASE WHEN v_z_score IS NULL THEN NULL 
						WHEN v_z_score >= -2 AND v_z_score <= 2 THEN TRUE 
						ELSE FALSE END) as pass_test INTO v_pass_test;
	RETURN v_pass_test;

ELSE
--RAISE NOTICE 'Detected a unit, running the check with a unit match:';
	-- select the entity ids for reference material, analyte and unit
	WITH refmat as (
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
	best_certi as (
	-- select the best values to compare to for that reference material and analyte based on recommendation level
	SELECT avg(value) as value FROM georem.value
	LEFT JOIN georem.citation USING(georem_cite_id)
	WHERE reference_material_id = (SELECT refmat_id FROM refmat) AND analyte_id = (SELECT analyte_id FROM analyte) 
	AND unit_id = (SELECT unit_id FROM unit) AND value IS NOT NULL
	-- Choose the most recent option in case there are multiple matches
	GROUP BY recommendation_id, pub_year	
	ORDER BY recommendation_id ASC, pub_year DESC
	LIMIT 1
	)
	SELECT (p_value - b.value)/(p_k*abs(b.value)^0.8495) AS z INTO v_z_score FROM best_certi b;
	
	-- Check the unknown user given value's z score fall within the interval range -2 to 2. 
	-- In case it does (good value, passes the test), the return is True, if not it is an outlier it returns False. 
	-- If it could not find a match in the query, it returns null.
	SELECT (CASE WHEN v_z_score IS NULL THEN NULL 
						WHEN v_z_score >= -2 AND v_z_score <= 2 THEN TRUE 
						ELSE FALSE END) as pass_test INTO v_pass_test;

	RETURN v_pass_test;

END IF;
END;
$$ LANGUAGE plpgsql;


-- test return true
SELECT georem.horwitz_outlier_test(6.4,'JB-2','Ce','µg/g',0.02);
-- test return false
SELECT georem.horwitz_outlier_test(6.9,'JB-2','Ce');
-- test return null
SELECT georem.horwitz_outlier_test(5.9,'xxx','Ce');


SELECT georem.horwitz_outlier_test(49.6,'CRPG BR','Rb','µg/g');
