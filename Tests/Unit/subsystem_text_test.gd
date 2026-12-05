extends GdUnitTestSuite

const VALID_SPEAKER_PATH := "unit_test_character"


func test_build_character_directory() -> void:
	DialogicResourceUtil.update()


## We ensure that missing a speaker will return null.
func test_missing_current_speaker() -> void:
	var null_speaker := DialogicUtil.autoload().Text.get_current_speaker()

	assert(null_speaker == null, "Current speaker is not null.")


## We ensure invalid speaker paths return the correct value.
func test_set_invalid_current_speaker() -> void:
	DialogicUtil.autoload().Text.speaker_identifier = "Invalid Speaker Path"
	var current_speaker := DialogicUtil.autoload().Text.get_current_speaker()

	assert(current_speaker == null, "Invalid speaker must be invalid, but is valid.")


## The name label is filled again each time a character speaks, also when the
## same character speaks again, so a changed display name (for example one that
## uses a variable) shows up. [signal speaker_updated] still only fires when the
## speaker changes.
func test_name_label_updates_when_same_speaker_talks_again() -> void:
	var text_subsystem := DialogicUtil.autoload().Text
	var character := DialogicResourceUtil.get_character_resource(VALID_SPEAKER_PATH)
	var original_name := character.display_name
	var label: DialogicNode_NameLabel = auto_free(DialogicNode_NameLabel.new())
	add_child(label)
	text_subsystem.update_name_label(null)

	var speaker_changes := [0]
	var count_speaker_change := func(_speaker: DialogicCharacter) -> void: speaker_changes[0] += 1
	text_subsystem.speaker_updated.connect(count_speaker_change)

	text_subsystem.update_name_label(character)
	var first_name := label.text
	character.display_name = "Renamed"
	text_subsystem.update_name_label(character)
	var second_name := label.text

	text_subsystem.speaker_updated.disconnect(count_speaker_change)
	character.display_name = original_name

	assert_str(first_name).is_equal(original_name)
	assert_str(second_name).is_equal("Renamed")
	assert_int(speaker_changes[0]).is_equal(1)


## We ensure valid speaker paths return a valid [class DialogicCharacter] and
## the path is set correctly.
func test_set_valid_current_speaker() -> void:
	DialogicUtil.autoload().Text.speaker_identifier = VALID_SPEAKER_PATH
	var current_speaker := DialogicUtil.autoload().Text.get_current_speaker()

	assert(not current_speaker == null, "Valid speaker must be valid, but is invalid.")
	assert(current_speaker.get_identifier() == VALID_SPEAKER_PATH, "Valid speaker path is not set correctly.")
