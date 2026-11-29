class_name Art
## Every texture the game uses, loaded once.

const SHEEP := preload("res://assets/animals/sheep.png")
const SHEEP_WORRIED := preload("res://assets/animals/worriedsheep.png")
const SHEEP_DIZZY := preload("res://assets/animals/dizzysheep.png")
const WOLF := preload("res://assets/animals/wolf.png")
const WOLF_ANGRY := preload("res://assets/animals/angrywolf.png")
const WOLF_WORRIED := preload("res://assets/animals/worriedwolf.png")
const RABBIT := preload("res://assets/animals/rabbit.png")
const RABBIT_EAR := preload("res://assets/animals/ear.png")
const CHICKEN := preload("res://assets/animals/chicken.png")
const CHICKEN_WORRIED := preload("res://assets/animals/worriedchicken.png")
const CHICKEN_DIZZY := preload("res://assets/animals/dizzychicken.png")
const BLACK_HOLE := preload("res://assets/animals/blackhole.png")

const HAY_BALE := preload("res://assets/food/haybale.png")
const FEED := preload("res://assets/food/feed.png")

const FARM_BG := preload("res://assets/backgrounds/level1bg.png")
const SPACE_BG := preload("res://assets/backgrounds/space.png")

const CARD_LEVEL_1 := preload("res://assets/menu/lvl1.png")
const CARD_LEVEL_2 := preload("res://assets/menu/lvl2.png")
const CARD_LEVEL_3 := preload("res://assets/menu/lvl3.png")
const CARD_SPACE := preload("res://assets/menu/spacemode.png")


## Makes a sprite that covers `size` completely, cropping rather than stretching.
static func cover_sprite(texture: Texture2D, size: Vector2, center: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	var tex_size := texture.get_size()
	var k := maxf(size.x / tex_size.x, size.y / tex_size.y)
	s.scale = Vector2(k, k)
	s.position = center
	return s


## Makes a sprite that fits inside `size`, keeping its shape.
static func fit_sprite(texture: Texture2D, size: Vector2, center: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	var tex_size := texture.get_size()
	var k := minf(size.x / tex_size.x, size.y / tex_size.y)
	s.scale = Vector2(k, k)
	s.position = center
	return s
