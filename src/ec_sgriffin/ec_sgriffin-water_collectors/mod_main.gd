extends Node

const PROFESSION_SCRIPTS := "res://resources/professions/scripts/"
const WATER_GUN_RESTRICTED := [
	"assassin", "barbarian", "firestarter", "internship",
	"martial_artist", "tanker", "wizard",
]
const LOWER_COLLECTOR_TIERS := [
	EmployeeLevel.EmployeeLevelNames.COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.SENIOR_COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.FAST_COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.LIGHTNING_COLLECTOR,
	EmployeeLevel.EmployeeLevelNames.STRONG_COLLECTOR,
]

var _building_restricted_shop := false


func _init() -> void:
	for profession_name in WATER_GUN_RESTRICTED:
		ModLoaderMod.add_hook(_allow_water_guns_in_shop,
			PROFESSION_SCRIPTS + profession_name + ".gd", "_profession_effect")
	ModLoaderMod.add_hook(_load_equipment_shop,
		"res://scenes/Stages/management_screen.gd", "load_equipment_shop")
	ModLoaderMod.add_hook(_initialise_employee_manager,
		"res://scripts/Gvars.gd", "initialise_employee_manager")
	ModLoaderMod.add_hook(_load_employee_save,
		"res://resources/Employees/Scripts/employee_manager.gd", "load_save")


func _allow_water_guns_in_shop(chain: ModLoaderHookChain, data: Dictionary) -> Dictionary:
	var result: Dictionary = chain.execute_next([data])
	if _building_restricted_shop and result.has("items_locked"):
		result["items_locked"].erase("water_gun")
	return result


func _load_equipment_shop(chain: ModLoaderHookChain) -> void:
	var screen = chain.reference_object
	var restrictions: Dictionary = screen.profession._profession_effect({"items_locked": []})
	if "water_gun" not in restrictions["items_locked"]:
		chain.execute_next([])
		return

	# Give the vanilla shop its usual catalog minus the highest water gun.
	var unlocks = screen.ITEM_UNLOCKS
	var original_catalog = unlocks.all_equipment_items
	var capped_catalog = original_catalog.duplicate()
	capped_catalog.erase(unlocks.WATER_GUN_4)
	unlocks.all_equipment_items = capped_catalog
	_building_restricted_shop = true
	chain.execute_next([])
	_building_restricted_shop = false
	unlocks.all_equipment_items = original_catalog


func _initialise_employee_manager(chain: ModLoaderHookChain) -> void:
	chain.execute_next([])
	_unlock_lower_collectors(chain.reference_object.employee_manager)


func _load_employee_save(chain: ModLoaderHookChain, save: Dictionary) -> void:
	chain.execute_next([save])
	_unlock_lower_collectors(chain.reference_object)


func _unlock_lower_collectors(manager: EmployeeManager) -> void:
	if EmployeeLevel.EmployeeLevelNames.COLLECTOR in manager.locked_employees:
		# The first Collector is a promotion from Intern.
		manager.locked_employees.erase(EmployeeLevel.EmployeeLevelNames.INTERN)
	for tier in LOWER_COLLECTOR_TIERS:
		manager.locked_employees.erase(tier)
