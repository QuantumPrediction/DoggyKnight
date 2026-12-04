class_name JourneyRules
extends Resource
@export var first_clear_shards: int = 10
@export var repeat_clear_shards: int = 2
@export var mastery_thresholds: Array[int] = [0, 3, 8, 16, 28, 45]
@export var mastery_keys: Array[String] = ["UI_JOURNEY_RANK_0", "UI_JOURNEY_RANK_1", "UI_JOURNEY_RANK_2", "UI_JOURNEY_RANK_3", "UI_JOURNEY_RANK_4", "UI_JOURNEY_RANK_5"]
