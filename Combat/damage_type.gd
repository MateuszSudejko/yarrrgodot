class_name DamageType
extends Resource

const NONE		= 0
const FIRE		= 1 << 0
const POISON	= 1 << 1
const HOLY		= 1 << 2

# annoying as hell, but gdscript has no export_flags_enum
@export_flags(
	"FIRE",
	"POISON",
	"HOLY"
) var type: int = 0
