extends Control
## Layered silhouettes sized in the same 1920 x 1080 space as the menu.
const INK := Color("100e20")
const BRASS := Color("bd8345")
const LIGHT := Color("ffd084")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func _box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x,y,w,h),color)

func _spire(x: float, y: float, width: float, color: Color) -> void:
	_box(x-width/2,y,width,1080-y,color)
	_box(x-width*.6,y,width*1.2,16,color)
	draw_colored_polygon(PackedVector2Array([Vector2(x-width*.6,y),Vector2(x,y-width*1.7),Vector2(x+width*.6,y)]),color)
	_box(x-2,y-width*1.9,4,width*.6,color)
	for floor_index in range(2):
		for side: int in [-1,1]:
			var point := Vector2(x+side*width*.18,y+width*(.4+floor_index*.7))
			var fill := LIGHT if floor_index == 1 else BRASS
			draw_circle(point,width*.04,fill)
			_box(point.x-width*.04,point.y,width*.08,width*.23,fill)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1920,1080))
	for i in 45:
		var sky := Color("111027").lerp(Color("9c435c"),smoothstep(0,37,i))
		_box(0,24*i,1920,24,sky)
	var moon := Vector2(1330,336)
	for r in range(400,140,-12):
		draw_circle(moon,r,Color(1,.55,.27,.015))
	draw_circle(moon,146,Color("ffe1a2"))
	for i in 46:
		draw_circle(Vector2(fmod(i*347.6,1920),fmod(i*87.45,640)),1+i%3,Color(1,.8,.5,.65))
	for i in 17:
		var height := 665 + 74*sin(i*7.9)
		_box(i*168,height,169,1080-height,Color("492343"))
		_spire(i*168,height-67,68,Color("492343"))
	for side: int in [-1,1]:
		var x := 960+side*595
		_spire(x,505,105,Color("251731"))
		_spire(x-side*101,650,72,Color("251731"))
		_spire(x+side*125,454,138,Color("251731"))
		for i in 5:
			_box(x-210+i*98,712,76,88,Color("251731"))
		_box(x-210,757,470,325,Color("251731"))
		# Foreground arch, hanging crimson pennants and riveted iron bands.
		var edge := 960+side*876
		_box(edge-94,0,188,1080,INK)
		draw_arc(Vector2(960,930),863,PI,TAU,128,INK,90,true)
		draw_arc(Vector2(960,930),812,PI,TAU,128,BRASS,3,true)
		for i in 6:
			_box(edge-110,i*192,220,28,Color("272039"))
			_box(edge-104,i*192+28,208,3,BRASS)
		var pole := 960+side*705
		draw_colored_polygon(PackedVector2Array([Vector2(pole-58,0),Vector2(pole+58,0),Vector2(pole+58,360),Vector2(pole,434),Vector2(pole-58,360)]),Color("931b41"))
		_box(pole-45,0,3,352,BRASS)
		_box(pole+42,0,3,352,BRASS)
		draw_circle(Vector2(pole,307),28,LIGHT)
		_box(pole-17,313,34,30,LIGHT)
		for eye in [-1,1]:
			draw_circle(Vector2(pole+eye*11,308),7,INK)
		for i in 2:
			var candle := Vector2(edge-side*(112+54*i),810+49*i)
			for r in range(126,10,-8):
				draw_circle(candle,r,Color(1,.4,.05,.031))
			_box(candle.x-16,candle.y+34,32,176,LIGHT)
			draw_circle(candle,14,Color("ff7f20"))
			draw_circle(candle+Vector2(0,3),9,Color("fff3b1"))
	_box(0,960,1920,120,INK)
	_box(0,961,1920,3,BRASS)
