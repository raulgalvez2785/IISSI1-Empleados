#solution
SELECT * FROM departments;

SELECT * FROM employees;

DELIMITER //
CREATE OR REPLACE PROCEDURE p_end_contract(p_employee_id INT, p_end_date DATE)
BEGIN 
	DECLARE v_jefe INT;
	DECLARE v_fecha DATE;
	
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	
	START TRANSACTION;
	
	SELECT boss_id, end_date INTO v_jefe, v_fecha
	FROM employees
	WHERE employee_id = p_employee_id;
	
	IF v_fecha IS NOT NULL OR ROW_COUNT() = 0 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT= 'El empleado no existe o ya ha terminado';
	END IF; 
	
	UPDATE employees
	SET end_date = p_end_date
	WHERE employee_id = p_employee_id;
	
	UPDATE employees
	SET boss_id = v_jefe
	WHERE boss_id = p_employee_id AND end_date IS NULL;
	
	COMMIT;
END//

DELIMITER ;


DELIMITER //
CREATE OR REPLACE FUNCTION f_num_subordinates(p_employee_id INT) RETURNS INT
BEGIN
	RETURN(
	SELECT COUNT(*)
	FROM employees
	WHERE boss_id = p_employee_id AND end_date IS NULL);
END//
DELIMITER ;

CALL p_populate();

SELECT f_num_subordinates(1);
CALL p_end_contract(1, '2026-12-31');

SELECT * FROM employees;
SELECT f_num_subordinates(1);

CALL p_end_contract(4, '2026-12-31');
CALL p_end_contract(99, '2026-12-31');


DELIMITER //
CREATE OR REPLACE PROCEDURE p_raise_department_salaries(p_department_id INT, p_percentage DOUBLE)
BEGIN
	DECLARE v_activos INT DEFAULT 0;
	
	IF p_percentage <= 0 OR p_percentage > 10 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El porcentaje debe ser mayor que 0 y como mucho 10';
	END IF;
	
	SELECT COUNT(*) INTO v_activos
	FROM employees
	WHERE department_id = p_department_id AND end_date IS NULL;
	
	IF v_activos = 0 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No hay activos en este departamento';
	END IF;
	
	UPDATE employees
	SET salary = salary * ( 1 + p_percentage / 100 )
	WHERE department_id = p_department_id AND end_date IS NULL;

END //
DELIMITER ;