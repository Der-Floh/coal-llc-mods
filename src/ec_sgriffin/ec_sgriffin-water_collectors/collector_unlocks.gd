extends Object

const LOWER_COLLECTOR_TIERS := [
	EmployeeLevel.EmployeeLevelNames.COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.SENIOR_COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.FAST_COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.LIGHTNING_COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.STRONG_COLLECTOR,
]


static func unlock_lower_collectors(manager: EmployeeManager) -> void:
	if EmployeeLevel.EmployeeLevelNames.COLLECTOR in manager.locked_employees:
		# The first Collector is a promotion from Intern.
		manager.locked_employees.erase(EmployeeLevel.EmployeeLevelNames.INTERN)
	for tier in LOWER_COLLECTOR_TIERS:
		manager.locked_employees.erase(tier)
