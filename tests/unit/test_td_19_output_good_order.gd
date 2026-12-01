extends GutTest

var _saved_building_defs: Dictionary = {}


func before_each() -> void:
	_saved_building_defs = BuildingEconomy._building_defs


func after_each() -> void:
	BuildingEconomy._building_defs = _saved_building_defs


func test_TD_19_output_good_definition_uses_lowest_building_id() -> void:
	for insertion_order in [
		["IB-02", "IB-01"],
		["IB-01", "IB-02"],
	]:
		BuildingEconomy._building_defs = {}
		for building_id in insertion_order:
			var definition := BuildingDef.new()
			definition.type = building_id
			definition.output_good_id = "GD-001"
			definition.build_class = "IND1" if building_id == "IB-01" else "IND2"
			BuildingEconomy._building_defs[building_id] = definition

		var selected: BuildingDef = BuildingEconomy._def_for_output_good("GD-001")
		assert_ne(selected, null)
		assert_eq(selected.type, "IB-01", "selection must not depend on insertion order")
