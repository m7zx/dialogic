extends GdUnitTestSuite

const PORTRAITS_INFO := {"unit_test_character": {"portrait": "", "position_id": "right"}}


func after_test() -> void:
	DialogicUtil.autoload().Portraits.portraits = {}


## A packed state is a snapshot: changing or clearing the subsystem afterwards
## (load_full_state() clears all subsystems first) must not change it.
func test_packed_state_is_a_copy() -> void:
	var portraits_subsystem = DialogicUtil.autoload().Portraits
	portraits_subsystem.portraits = PORTRAITS_INFO.duplicate(true)

	var state: Dictionary = portraits_subsystem.get_state()
	portraits_subsystem.portraits["unit_test_character"]["portrait"] = "happy"
	portraits_subsystem.portraits.clear()

	assert_dict(state["portraits"]).is_equal(PORTRAITS_INFO)


## Unpacking a state must not tie the subsystem to it,
## so the same state can be loaded again later (e.g. for a rollback).
func test_unpacked_state_is_a_copy() -> void:
	var portraits_subsystem = DialogicUtil.autoload().Portraits
	var state := {"portraits": PORTRAITS_INFO.duplicate(true)}

	portraits_subsystem.unpack_state(state)
	portraits_subsystem.portraits["unit_test_character"]["portrait"] = "happy"
	portraits_subsystem.portraits.clear()

	assert_dict(state["portraits"]).is_equal(PORTRAITS_INFO)


func test_full_state_is_a_copy() -> void:
	var dialogic := DialogicUtil.autoload()
	dialogic.Portraits.portraits = PORTRAITS_INFO.duplicate(true)

	var state := dialogic.get_full_state()
	dialogic.Portraits.portraits.clear()

	assert_dict(state.subsystems["Portraits"]["portraits"]).is_equal(PORTRAITS_INFO)
