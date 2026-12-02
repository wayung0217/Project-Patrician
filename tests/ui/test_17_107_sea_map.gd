extends GutTest
## 17-107 / 04C_SeaChart: node y increases towards the south.

const SEA_MAP := preload("res://ui/sea_map.gd")

var _map


func before_each() -> void:
	_map = SEA_MAP.new()
	_map.size = Vector2(DebugConfig.MAP_WIDTH, DebugConfig.MAP_HEIGHT)
	_map._load_nodes_from_dir(SeaLanes.NODES_DIR)
	_map._recompute_bounds()


func after_each() -> void:
	_map.free()


func _port_position(port_id: String) -> Vector2:
	var node := load("res://data/sea/nodes/%s.tres" % port_id) as SeaNode
	return _map._world_to_local(float(node.x), float(node.y))


func test_17_107_ports_follow_chart_orientation() -> void:
	var yuegang := _port_position("PT-01")
	var fuzhou := _port_position("PT-03")
	var naha := _port_position("PT-11")
	var nagasaki := _port_position("PT-12")
	var hirado := _port_position("PT-13")
	var center: Vector2 = _map.size / 2.0

	assert_lt(yuegang.x, center.x, "月港在西側")
	assert_lt(fuzhou.x, center.x, "福州在西側")
	assert_lt(fuzhou.y, yuegang.y, "福州在月港北方")
	assert_gt(nagasaki.x, center.x, "長崎在東側")
	assert_lt(nagasaki.y, center.y, "長崎在北側")
	assert_gt(hirado.x, center.x, "平戶在東側")
	assert_lt(hirado.y, center.y, "平戶在北側")
	assert_gt(naha.x, center.x, "那霸在東側")
	assert_gt(naha.y, center.y, "那霸在南側")


func test_17_107_displayed_port_positions_are_selectable() -> void:
	for port_id in ["PT-01", "PT-03", "PT-11", "PT-12", "PT-13"]:
		assert_eq(_map._hit_port(_port_position(port_id)), StringName(port_id))
