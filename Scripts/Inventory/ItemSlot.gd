class_name ItemSlot extends PanelContainer

static var DefaultTexture: Texture2D = preload("res://Assets/Textures/ItemSlot.png")
@export var itemType: Item
@export var stack: int = 0
@export var texture: TextureRect
@export var label: Label
@export var useTime: float = 0
@export var uses: int = 0

func _enter_tree() -> void:
	if stack == 0:
		texture.texture = DefaultTexture
		label.visible = false
	else:
		texture.texture = itemType.icon
		label.visible = true
		label.text = "%d" % stack

func SetItem(a_type: Item, a_amount: int) -> void:
	itemType = a_type
	stack = a_amount
	if stack == 0:
		texture.texture = DefaultTexture
		label.visible = false
	else:
		texture.texture = itemType.icon
		label.visible = true
		label.text = "%d" % stack

func SetType(a_type: Item) -> void:
	itemType = a_type
	texture.texture = DefaultTexture if stack == 0 else itemType.icon
	
func SetAmount(a_amount: int) -> void:
	stack = a_amount
	if stack == 0:
		texture.texture = DefaultTexture
		label.visible = false
	else:
		label.visible = true
		label.text = "%d" % stack

func Decriment(a_amount: int) -> void:
	stack = clampi(stack - a_amount, 0, itemType.maxStack)
	if stack == 0:
		texture.texture = DefaultTexture
		label.visible = false
	else:
		label.visible = true
		label.text = "%d" % stack

func _physics_process(delta: float) -> void:
	if useTime > 0:
		useTime -= delta
