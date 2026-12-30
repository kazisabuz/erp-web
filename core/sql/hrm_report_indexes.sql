-- Indexes for the HRM reports (attendance, overtime, salary, leave, bonus, PF, increment).
-- Safe to run again: each index is made only if it is missing.
-- On a big attendance table the first run can take a minute; run it outside office hours.

-- attendance: by day, and by employee + day
CREATE INDEX IF NOT EXISTS hrm_attendance_date_ix      ON hrm_attendance (attendance_date);
CREATE INDEX IF NOT EXISTS hrm_attendance_emp_date_ix  ON hrm_attendance (emp_id, attendance_date);
CREATE INDEX IF NOT EXISTS hrm_sec_attendance_emp_date_ix ON hrm_sec_attendance (emp_id, attendance_date);
CREATE INDEX IF NOT EXISTS hrm_sec_attendance_date_ix  ON hrm_sec_attendance (attendance_date);
CREATE INDEX IF NOT EXISTS hrm_attnd_log_date_ix       ON hrm_attnd_log (attnd_date);
CREATE INDEX IF NOT EXISTS hrm_absent_held_emp_ix      ON hrm_absent_held (emp_id, held_date);
CREATE INDEX IF NOT EXISTS hrm_attendance_balance_ix   ON hrm_attendance_balance (emp_id, mon_year);

-- employees: place, shift, designation, status
CREATE INDEX IF NOT EXISTS hrm_employee_cur_place_ix   ON hrm_employee (curr_unit_dept_sec_line_id);
CREATE INDEX IF NOT EXISTS hrm_employee_place_ix       ON hrm_employee (unit_dept_sec_line_id);
CREATE INDEX IF NOT EXISTS hrm_employee_cur_desig_ix   ON hrm_employee (curr_desig_code);
CREATE INDEX IF NOT EXISTS hrm_employee_display_ix     ON hrm_employee (emp_display_id);
CREATE INDEX IF NOT EXISTS hrm_employee_inactive_ix    ON hrm_employee (inactive_date);
CREATE INDEX IF NOT EXISTS hrm_employee_join_ix        ON hrm_employee (join_date);

-- leave
CREATE INDEX IF NOT EXISTS hrm_leave_register_emp_ix   ON hrm_leave_register (emp_id, leave_start_date);
CREATE INDEX IF NOT EXISTS hrm_leave_register_dates_ix ON hrm_leave_register (leave_start_date, leave_end_date);
CREATE INDEX IF NOT EXISTS hrm_leave_register_rule_ix  ON hrm_leave_register (emp_id, lv_rule_id, lv_sl_no);
CREATE INDEX IF NOT EXISTS hrm_opening_leave_emp_ix    ON hrm_opening_leave (emp_id, fiscal_year_id);
CREATE INDEX IF NOT EXISTS hrm_el_payment_emp_ix       ON hrm_el_payment (emp_id, fiscal_year_id);
CREATE INDEX IF NOT EXISTS hrm_emp_inactive_emp_ix     ON hrm_emp_inactive (emp_id, inactive_from_date);
CREATE INDEX IF NOT EXISTS hrm_holiday_dates_ix        ON hrm_holiday (holiday_from_date, holiday_end_date);
CREATE INDEX IF NOT EXISTS hrm_weekday_emp_ix          ON hrm_weekday (emp_id, week_day);
CREATE INDEX IF NOT EXISTS hrm_weekday_day_ix          ON hrm_weekday (week_day);

-- salary, overtime, bonus
CREATE INDEX IF NOT EXISTS hrm_salary_sheet_month_ix   ON hrm_salary_sheet (month_of_pay, emp_id);
CREATE INDEX IF NOT EXISTS hrm_salary_sheet_emp_ix     ON hrm_salary_sheet (emp_id, month_of_pay);
CREATE INDEX IF NOT EXISTS hrm_bal_salary_month_ix     ON hrm_balance_salary_sheet (month_of_pay, emp_id);
CREATE INDEX IF NOT EXISTS hrm_bal_salary_emp_ix       ON hrm_balance_salary_sheet (emp_id, month_of_pay);
CREATE INDEX IF NOT EXISTS hrm_delete_sheet_emp_ix     ON hrm_delete_sheet (emp_id);
CREATE INDEX IF NOT EXISTS hrm_delete_sheet_date_ix    ON hrm_delete_sheet (actual_delete);
CREATE INDEX IF NOT EXISTS hrm_ex_ot_month_ix          ON hrm_ex_ot (ex_ot_mon_year, emp_id);
CREATE INDEX IF NOT EXISTS hrm_ex_ot_emp_ix            ON hrm_ex_ot (emp_id, ex_ot_mon_year);
CREATE INDEX IF NOT EXISTS hrm_conveyance_emp_ix       ON hrm_conveyance (emp_id, mon_year);
CREATE INDEX IF NOT EXISTS hrm_bonus_detail_emp_ix     ON hrm_bonus_detail (emp_id, bonus_date);
CREATE INDEX IF NOT EXISTS hrm_bonus_detail_date_ix    ON hrm_bonus_detail (bonus_date);
CREATE INDEX IF NOT EXISTS hrm_production_bonus_emp_ix ON hrm_production_bonus (emp_id, prod_date);
CREATE INDEX IF NOT EXISTS hrm_other_allowance_emp_ix  ON hrm_other_allowance (emp_id);
CREATE INDEX IF NOT EXISTS hrm_other_deduction_emp_ix  ON hrm_other_deduction (emp_id);

-- provident fund, increment, transfer
CREATE INDEX IF NOT EXISTS hrm_pf_paid_emp_ix          ON hrm_pf_paid (emp_id, paid_date);
CREATE INDEX IF NOT EXISTS hrm_pf_profit_emp_ix        ON hrm_pf_profit (emp_id, mon_year);
CREATE INDEX IF NOT EXISTS hrm_increament_emp_ix       ON hrm_increament (emp_id, incr_date);
CREATE INDEX IF NOT EXISTS hrm_increament_date_ix      ON hrm_increament (incr_date);
CREATE INDEX IF NOT EXISTS hrm_normal_increment_emp_ix ON hrm_normal_increment (emp_id, incr_date);
CREATE INDEX IF NOT EXISTS hrm_transfer_emp_ix         ON hrm_transfer (emp_id, transfer_date);
CREATE INDEX IF NOT EXISTS hrm_ml_info_emp_ix          ON hrm_ml_info (emp_id);
CREATE INDEX IF NOT EXISTS hrm_emp_picture_emp_ix      ON hrm_emp_picture (emp_id);

-- fresh statistics so the planner knows the table sizes
ANALYZE hrm_attendance;
ANALYZE hrm_employee;
ANALYZE hrm_leave_register;
ANALYZE hrm_salary_sheet;
ANALYZE hrm_balance_salary_sheet;
ANALYZE hrm_ex_ot;
ANALYZE hrm_bonus_detail;
ANALYZE hrm_weekday;
ANALYZE hrm_holiday;
