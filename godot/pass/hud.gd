extends Control

signal confirm
signal blessing(choice: String)

const FURY := Color("#ff9876")
const GRACE := Color("#72ecd4")
const OPTIONS := [Rect2(-144,-39,288,83), Rect2(-144,56,288,83)]
var can_choose := true
var hovered := -1
var preparing := false
var pulse := 0.0
var pulse_clock := 0.0
const TITLE := preload("res://pass/assets/Cinzel.ttf")
const GOLD := Color("#ffd893")
const IVORY := Color("#fffaea")
const INK := Color("#11111f")
const BLOOD := Color("#f45550")
var info := {}
var show_content := true
var font := ThemeDB.fallback_font
var fade := GradientTexture2D.new()
var unit := 1.0

func _ready() -> void:
	set_process(false)
	mouse_exited.connect(func(): _highlight(-1))
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([Color("#0a0b18fa"),Color("#0a0b1800")])
	fade.fill_to = Vector2.DOWN


# Godot retains the previous drawing commands. Only rebuild the glyphs and
# gradients when visible data changes, independently of the simulation clock.
func _choosing(state: Dictionary) -> bool:
	return state.get("phase") == "play" and state.stage == 1 and state.talent == ""


func present(state: Dictionary) -> void:
	var choosing := _choosing(state)
	if choosing != _choosing(info):
		_highlight(-1)
		set_process(choosing and show_content)
		info = state
		queue_redraw()
		return
	if not show_content:
		if info.get("phase") == state.phase:
			return
	else:
		var unchanged := info.size() == state.size()
		if unchanged:
			for key in state:
				if key != "time" and info.get(key) != state[key]:
					unchanged = false
					break
		if unchanged:
			return
	info = state
	queue_redraw()


func _process(delta: float) -> void:
	# Only the middle panel pulses. This clock never changes campaign time.
	pulse_clock += delta
	if pulse_clock < .066:
		return
	pulse_clock = 0.
	pulse = .5 + .5 * sin(Time.get_ticks_msec() * .004)
	queue_redraw()


func _highlight(index: int) -> void:
	if index == hovered:
		return
	hovered = index
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if hovered >= 0 else CURSOR_ARROW
	queue_redraw()


func _choice_at(point: Vector2) -> int:
	var local := (point - size * .5) / unit
	for i in OPTIONS.size():
		if OPTIONS[i].has_point(local):
			return i
	return -1


func _gui_input(event: InputEvent) -> void:
	if _choosing(info):
		if not can_choose or not show_content:
			return
		if event is InputEventMouseMotion:
			_highlight(_choice_at(event.position))
		elif (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			var i := _choice_at(event.position)
			if i >= 0:
				accept_event()
				blessing.emit("fury" if i == 0 else "grace")
		return
	if event is InputEventMouseButton and event.pressed and info.get("phase") != "play":
		confirm.emit()


func _label(line: String, y: float, pixels: int, color := IVORY, face: Font = null, x := 0.) -> void:
	var f := face if face else font
	# Rasterize at the actual panel density instead of magnifying small glyphs.
	var height := roundi(pixels*unit)
	var center := Vector2(size.x*.5,0)
	var point := center + Vector2(x,y)*unit
	point.x -= f.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,height).x*.5
	draw_set_transform(Vector2.ZERO)
	draw_string_outline(f,point.round(),line,HORIZONTAL_ALIGNMENT_LEFT,-1,height,ceili(unit*2),Color("#0d0915c2"))
	draw_string(f,point.round(),line,HORIZONTAL_ALIGNMENT_LEFT,-1,height,color)
	draw_set_transform(center,0,Vector2.ONE*unit)


func _diamond(x: float, y: float, r: float, tint: Color) -> void:
	var p := Vector2(x,y)
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),tint)


func _ornament(y: float) -> void:
	for d in [-1,1]:
		draw_line(Vector2(10*d,y),Vector2(90*d,y),Color("#ffcf7799"),1)
		_diamond(95*d,y,2,GOLD)
	_diamond(0,y,6,GOLD)
	_diamond(0,y,3,INK)


func _bar(x: float,y: float,w: float,h: float,value: float,tint: Color) -> void:
	draw_rect(Rect2(x-2,y-2,w+4,h+4),Color("#ad8c61"))
	draw_rect(Rect2(x-1,y-1,w+2,h+2),INK)
	var width := clampf(value,0,1)*w
	draw_rect(Rect2(x,y,width,h),tint)
	draw_rect(Rect2(x,y,width,h*.23),Color("#ffffff59"))


func _draw() -> void:
	if info.is_empty():
		return
	unit = minf(size.x/360.,size.y/560.)
	draw_set_transform(Vector2(size.x*.5,0),0,Vector2.ONE*unit)
	var h := size.y/unit
	var w := size.x/unit
	if preparing:
		draw_rect(Rect2(-w*.5,0,w,h),INK)
		if show_content:
			_ornament(h*.5-32)
			_label("Preparing Stone Pass",h*.5+8,21,GOLD,TITLE)
		return
	if info.phase != "play":
		_menu(h,w)
		return
	if _choosing(info):
		draw_rect(Rect2(-w*.5,0,w,h), Color("#080c19a8"))
		if show_content:
			_blessing(h*.5)
		return
	draw_texture_rect(fade,Rect2(-w*.5,0,w,142),false)
	if not show_content:
		return
	_diamond(-139,42,25,GOLD)
	_diamond(-139,42,23,INK)
	_diamond(-139,42,19,Color("#362533"))
	_label("I" if info.stage == 0 else "II",49,21,GOLD,TITLE,-139)
	_bar(-107,29,182,11,info.hp/100.,BLOOD)
	_bar(-107,47,153,6,info.energy/100.,Color("#4fdec1"))
	_label("%d" % info.hp,40,14,IVORY,null,98)
	_label("E  × %d" % info.flasks,57,13,GOLD,null,122)
	_label(info.goal,86,16,IVORY,TITLE)
	if info.pov:
		_diamond(0,h*.5,4,INK)
		_diamond(0,h*.5,2,IVORY)
		if info.danger > 0:
			draw_arc(Vector2(0,h*.5),24,-PI*.5,TAU*info.danger-PI*.5,36,BLOOD,4,true)
			_label("Parry",h*.5-32,15,GOLD,TITLE)
	if info.stage == 2:
		_panel(h-122)
		_label("Captain   /   Wrath" if info.rage else "Captain of the Pass",h-100,17,GOLD,TITLE)
		_bar(-131,h-90,262,7,info.boss/168.,BLOOD)
	elif info.talent != "":
		_label("Blessing of "+info.talent.capitalize(),h-85,17,GOLD,TITLE)
	if info.riposte:
		_label("Riposte   /   J",127,21,GOLD,TITLE)
	elif info.combo > 1:
		_label("Chain  × %d" % info.combo,115,17,GOLD,TITLE)


func _blessing(y: float) -> void:
	var frame := Rect2(-165,y-186,330,384)
	draw_rect(frame.grow(4),Color("#070917ba"))
	draw_rect(frame,Color("#111425fa"))
	draw_rect(frame,GOLD,false,1.4)
	draw_rect(frame.grow(-5),Color("#766047"),false,1.)
	for d in [-1,1]:
		for edge in [frame.position.y,frame.end.y]:
			_diamond(d*165,edge,4,GOLD)
	var light := Color(GOLD, .12 + .28*pulse)
	_diamond(0,y-186,33+5*pulse,light)
	_diamond(0,y-186,27,GOLD)
	_diamond(0,y-186,24,INK)
	for x in [-7,2]:
		draw_rect(Rect2(x,y-195,5,18),GOLD)
	_label("C O M B A T    P A U S E D",y-131,13,GOLD)
	_label("Choose a blessing",y-86,26,IVORY,TITLE)
	_ornament(y-64)
	for i in OPTIONS.size():
		var rect: Rect2 = OPTIONS[i]
		rect.position.y += y
		var mid := rect.get_center().y
		var tint := FURY if i == 0 else GRACE
		draw_rect(rect,INK.lerp(tint,.24 if hovered == i else .10))
		draw_rect(rect,Color(tint,1. if hovered == i else .68),false,2 if hovered == i else 1)
		draw_rect(Rect2(rect.position,Vector2(4,rect.size.y)),tint)
		_diamond(-106,mid,23,tint)
		_diamond(-106,mid,20,INK)
		_label(str(i+1),mid+8,22,tint,null,-106)
		_label("Fury" if i == 0 else "Grace",mid-3,23,tint,TITLE,22)
		_label("+30% attack damage" if i == 0 else "Faster stamina recovery",mid+21,15,IVORY,null,22)
	_label("Press 1 or 2, or click a blessing" if can_choose else "Choose on the controller",y+171,15,GOLD)


func _panel(y: float) -> void:
	draw_rect(Rect2(-153,y,306,80),Color("#0e1021e5"))
	draw_line(Vector2(-153,y),Vector2(153,y),GOLD)


func _menu(h: float,w: float) -> void:
	var card: Array = {
		"menu":["The Last","Crossing","Break the siege at the eastern gate","Begin"],
		"paused":["Stone Pass","Paused","J  Chain     K  Heavy     Shift  Parry","Resume"],
		"defeat":["The Pass","Has Fallen","Return to the shrine" if info.saved else "Return to the lookout","Retry"],
		"victory":["The Road","Is Open","Pass secured    /    %d renown" % info.score,"Play again"]
	}[info.phase]
	draw_texture_rect(fade,Rect2(-w*.5,0,w,h*.44),false)
	draw_set_transform(Vector2(size.x*.5,size.y),PI,Vector2.ONE*minf(size.x/360.,size.y/560.))
	draw_texture_rect(fade,Rect2(-w*.5,0,w,h*.36),false)
	if not show_content:
		return
	draw_set_transform(Vector2(size.x*.5,0),0,Vector2.ONE*minf(size.x/360.,size.y/560.))
	_label("S T O N E    P A S S",h*.063,13,GOLD)
	_label(card[0],h*.063+45,34,IVORY,TITLE)
	_label(card[1],h*.063+90,47,IVORY,TITLE)
	_ornament(h*.063+108)
	_label(card[2],h-139,15,IVORY)
	draw_rect(Rect2(-110,h-117,220,45),Color("#171321ef"))
	draw_rect(Rect2(-110,h-117,220,45),GOLD,false,1.5)
	for d in [-1,1]:
		_diamond(110*d,h-95,5,GOLD)
	_label(card[3]+"    /    Enter",h-88,17,GOLD,TITLE)
