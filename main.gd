extends Control
# Medieval Idle — идле-игра в стиле средневековой гравюры.

const INK := Color("1b1611")
const PAPER := Color("d8ccae")
const RED := Color("a8281b")
const MUT := Color("43392b")
const HBarS := preload("res://hbar.gd")
const DotsS := preload("res://dots.gd")

const RES := ["gold", "grain", "iron", "rune"]
const RES_NAME := {"gold": "Золото", "grain": "Зерно", "iron": "Железо", "rune": "Руны"}
const RES_GEN := {"gold": "золота", "grain": "зерна", "iron": "железа", "rune": "рун"}
const RES_SHORT := {"gold": "зол.", "grain": "зерн.", "iron": "жел.", "rune": "рун"}
const RES_ICON := {"gold": "coins", "grain": "wheat", "iron": "iron", "rune": "rune"}

const SKILLS := {
	"knight": {"n": "Рыцарство", "ic": "helmet", "kind": "war", "diff": 1.0, "str": 10.0, "cons": {"grain": 0.3}, "e": "Сила отряда +10 за ур. · зерно −0,3/с", "d": "Рыцарство: тренировка воинов. Каждый уровень даёт +10 к силе отряда. Пока идёт обучение, расходуется зерно."},
	"archery": {"n": "Стрельба", "ic": "bow", "kind": "war", "diff": 1.1, "str": 7.0, "cons": {"grain": 0.4}, "e": "Сила отряда +7 за ур. · зерно −0,4/с", "d": "Стрельба: +7 к силе отряда за уровень. Расходует зерно."},
	"siege": {"n": "Осадное дело", "ic": "trebuchet", "kind": "war", "diff": 1.4, "str": 16.0, "cons": {"grain": 0.6, "iron": 0.1}, "e": "Сила отряда +16 за ур. · зерно −0,6/с, железо −0,1/с", "d": "Осадное дело: +16 к силе отряда за уровень. Расходует зерно и железо."},
	"forge": {"n": "Ковка", "ic": "anvil", "kind": "res", "diff": 1.0, "out": {"iron": 0.5}, "e": "Железо +0,5/с за ур.", "d": "Ковка: пока вы куёте, добывается железо — по 0,5 в секунду за уровень."},
	"farm": {"n": "Земледелие", "ic": "plow", "kind": "res", "diff": 1.0, "out": {"grain": 1.0}, "e": "Зерно +1/с за ур.", "d": "Земледелие: по 1 зерну в секунду за уровень. Зерно нужно для обучения и походов."},
	"trade": {"n": "Торговля", "ic": "scales", "kind": "res", "diff": 1.0, "out": {"gold": 1.5}, "e": "Золото +1,5/с за ур. · цены на рынке лучше", "d": "Торговля: по 1,5 золота в секунду за уровень и +2% к цене продажи на рынке."},
	"alch": {"n": "Алхимия", "ic": "flask", "kind": "res", "diff": 1.6, "out": {"rune": 0.05}, "cons": {"iron": 0.2}, "e": "Руны +0,05/с за ур. · железо −0,2/с", "d": "Алхимия: превращает железо в руны."},
	"diplo": {"n": "Дипломатия", "ic": "scroll", "kind": "court", "diff": 3.0, "e": "Походы быстрее на 3% за ур. · с 5 ур. — связь умений", "d": "Дипломатия: походы короче на 3% за уровень (до 60%). С 5 уровня открывается связь: второе умение идёт параллельно на половинной скорости."},
	"heraldry": {"n": "Геральдика", "ic": "lion", "kind": "court", "diff": 3.0, "e": "+4% ко всей добыче за ур.", "d": "Геральдика: +4% ко всей добыче и доходу за уровень."},
	"chron": {"n": "Хроники", "ic": "book", "kind": "court", "diff": 3.0, "e": "Офлайн-прогресс +30 мин за ур.", "d": "Хроники: умения идут и без вас дольше — +30 минут за уровень (базово 4 часа)."},
}
const WAR := ["knight", "archery", "siege"]
const REAR := ["forge", "farm", "trade", "alch"]
const COURT := ["diplo", "heraldry", "chron"]
const BLD := {
	"acad": {"n": "Академия", "ic": "book", "cost": {"gold": 150}, "gr": 1.7, "e": "Обучение быстрее на 8% за ур."},
	"work": {"n": "Мастерские", "ic": "anvil", "cost": {"gold": 120, "iron": 20}, "gr": 1.65, "e": "Добыча умений больше на 8% за ур."},
	"barr": {"n": "Казармы", "ic": "banner", "cost": {"gold": 200, "iron": 30}, "gr": 1.7, "e": "Сила отряда больше на 8% за ур."},
}

const GRID := ["ffpmm", "fppsm", "wphse", "wwpee", "wfpse"]
const HOME := Vector2i(4, 2)
const TERRAIN := {
	"f": {"n": "Лес", "art": "hex_forest", "inc": {"gold": 0.3, "iron": 0.15}},
	"p": {"n": "Равнина", "art": "hex_plain", "inc": {"grain": 0.5}},
	"m": {"n": "Горы", "art": "hex_mountain", "inc": {"iron": 0.3}},
	"s": {"n": "Болото", "art": "hex_swamp", "inc": {"rune": 0.02}},
	"w": {"n": "Побережье", "art": "hex_water", "inc": {"gold": 0.6}},
	"e": {"n": "Земли врага", "art": "hex_enemy", "inc": {"gold": 0.8}},
	"h": {"n": "Башня на холме", "art": "hex_tower", "inc": {"gold": 1.0}},
}
const RANKS := [[0, "Оруженосец"], [60, "Рыцарь"], [200, "Барон"], [600, "Граф"], [1500, "Герцог"], [4000, "Король"]]
const MAX_SQUADS := 3

var f_reg: Font
var f_bold: Font
var f_ital: Font
var f_fraktur: Font
var tex_cache := {}

var S := {}               # состояние игры
var last_tick := 0.0
var save_t := 0.0
var ui_t := 0.0

# --- интерфейс ---
var pages: Array = []
var nav_items: Array = []
var cur_page := 0
var res_lbl := {}
var rate_lbl := {}
var rank_lbls: Array = []
var notice_box: PanelContainer
var notice_lbl: Label
var castle_tap: PanelContainer
var up_rows: Array = []
var glory_lbl: Label
var skill_ui := {}
var skill_info: Label
var craft_hdr: Label
var act_card: PanelContainer
var act_icon: TextureRect
var act_name: Label
var act_bar: Control
var act_info: Label
var bld_ui := {}
var stalled := {}
var market_ui: Array = []
var map_box: Control
var hex_nodes := {}
var hex_marks := {}
var sel_line: Line2D
var sel := Vector2i(2, 2)
var det := {}
var squads_lbl: Label
var splash: Control
var toast_box: PanelContainer
var toast_lbl: Label
var toast_tw: Tween

const MW := 56.0
var MH := MW * 420.0 / 364.0
var MSTEP := MH * 0.75

# ===================================================================== ресурсы / стили
func tex(n: String) -> Texture2D:
	if not tex_cache.has(n):
		var p := "res://art/%s.png" % n
		if not ResourceLoader.exists(p):
			p = "res://art/%s.jpg" % n
		tex_cache[n] = load(p)
	return tex_cache[n]

func lbl(t: String, size := 15, bold := false, col := INK, ital := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_font_override("font", f_bold if bold else (f_ital if ital else f_reg))
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func sbox(bg: Color, border: Color, bw: int, pad := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s

func box(bg: Color, border: Color, bw: int, pad := 0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sbox(bg, border, bw, pad))
	return p

func ignore_mouse(n: Node) -> void:
	if n is Control:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in n.get_children():
		ignore_mouse(c)

func tappable(c: Control, cb: Callable) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				c.set_meta("pp", ev.global_position)
			elif c.has_meta("pp") and (ev.global_position - (c.get_meta("pp") as Vector2)).length() < 14.0:
				cb.call())

func img(n: String, w: float, h := -1.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(w, w if h < 0.0 else h)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func vbox(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

func hbox(sep := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

func rule() -> Control:
	var v := vbox(3)
	var a := ColorRect.new()
	a.color = INK
	a.custom_minimum_size = Vector2(0, 3)
	var b := ColorRect.new()
	b.color = INK
	b.custom_minimum_size = Vector2(0, 1)
	v.add_child(a)
	v.add_child(b)
	return v

func section(t: String) -> Control:
	var h := hbox(10)
	h.add_child(lbl(t, 17, true, INK, false))
	var r := rule()
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(r)
	return h

func red_button(text: String, w: float, h: float, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = tex("btn")
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.custom_minimum_size = Vector2(w, h)
	var l := lbl(text, 17, true, Color("f6eed6"))
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 3)
	b.add_child(l)
	b.set_meta("label", l)
	b.pressed.connect(cb)
	return b

# ===================================================================== формат
func fmt(n: float) -> String:
	if n >= 1000000.0:
		return ("%.1f млн" % (n / 1000000.0)).replace(".", ",")
	if n >= 10000.0:
		return ("%.1f тыс." % (n / 1000.0)).replace(".", ",")
	var s := str(int(n))
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			out = " " + out
	return out

func fmt_rate(r: float) -> String:
	var sign := "+" if r >= 0.0 else "−"
	var a := absf(r)
	var t := ("%.2f" % a) if a < 0.1 else ("%.1f" % a)
	return "%s%s/с" % [sign, t.replace(".", ",")]

func fmt_time(sec: float) -> String:
	var s := int(ceil(sec))
	if s >= 3600:
		return "%d ч %d мин" % [s / 3600, (s % 3600) / 60]
	return "%d:%02d" % [s / 60, s % 60]

# ===================================================================== игровая логика
func key_of(c: Vector2i) -> String:
	return "%d,%d" % [c.x, c.y]

func terrain_at(c: Vector2i) -> String:
	return GRID[c.x][c.y]

func hex_dist(a: Vector2i, b: Vector2i) -> int:
	var ax := a.y - (a.x - (a.x & 1)) / 2
	var bx := b.y - (b.x - (b.x & 1)) / 2
	var ay := -ax - a.x
	var by := -bx - b.x
	return int((abs(ax - bx) + abs(a.x - b.x) + abs(ay - by)) / 2)

func tile_level(c: Vector2i) -> int:
	return maxi(1, hex_dist(c, HOME))

func tile_enemy(c: Vector2i) -> float:
	var t := terrain_at(c)
	var m := 1.0
	if t == "e":
		m = 1.8
	elif t == "h":
		m = 1.4
	return 8.0 * pow(float(tile_level(c)), 1.7) * m

func win_chance(c: Vector2i) -> float:
	return clampf(strength() / tile_enemy(c) * 0.5, 0.05, 0.97)

func march_time(c: Vector2i) -> float:
	var d := float(hex_dist(c, HOME))
	var cut := minf(0.6, 0.03 * float(S["lv"]["diplo"]))
	return (12.0 + 12.0 * d) * (1.0 - cut)

func march_cost(c: Vector2i) -> float:
	return 10.0 * float(tile_level(c))

func tile_income(c: Vector2i) -> Dictionary:
	var out := {}
	var inc: Dictionary = TERRAIN[terrain_at(c)]["inc"]
	for k in inc:
		out[k] = float(inc[k]) * float(tile_level(c))
	return out

func can_pay(cost: Dictionary) -> bool:
	for k in cost:
		if S["res"][k] < cost[k]:
			return false
	return true

func pay(cost: Dictionary) -> void:
	for k in cost:
		S["res"][k] -= cost[k]

func cost_text(cost: Dictionary) -> String:
	var parts: Array = []
	for k in cost:
		parts.append("%s %s" % [fmt(cost[k]), RES_SHORT[k]])
	return "\n".join(parts)

func rank_name() -> String:
	var n: String = RANKS[0][1]
	for r in RANKS:
		if S["glory"] >= r[0]:
			n = r[1]
	return n

func send_march() -> void:
	var c := sel
	var k := key_of(c)
	if S["owned"].has(k):
		return
	for m in S["marches"]:
		if m["key"] == k:
			toast("Отряд уже в пути")
			return
	if S["marches"].size() >= MAX_SQUADS:
		toast("Все отряды в походе")
		return
	var cost := {"grain": march_cost(c)}
	if not can_pay(cost):
		toast("Нужен провиант: %s зерна" % fmt(cost["grain"]))
		return
	pay(cost)
	var now := Time.get_unix_time_from_system()
	S["marches"].append({"key": k, "end": now + march_time(c), "chance": win_chance(c)})
	refresh_all()

func resolve_marches() -> void:
	var now := Time.get_unix_time_from_system()
	var changed := false
	for m in S["marches"].duplicate():
		if now < float(m["end"]):
			continue
		S["marches"].erase(m)
		changed = true
		var p: PackedStringArray = (m["key"] as String).split(",")
		var c := Vector2i(int(p[0]), int(p[1]))
		var L := float(tile_level(c))
		if randf() < float(m["chance"]):
			if not S["owned"].has(m["key"]):
				S["owned"].append(m["key"])
			var gold := 40.0 * pow(L, 1.5)
			S["res"]["gold"] += gold
			var extra: Dictionary = TERRAIN[terrain_at(c)]["inc"]
			for rk in extra:
				S["res"][rk] += 25.0 * L * (1.0 if rk != "rune" else 0.1)
			var g := 10.0 * L + (15.0 if terrain_at(c) == "h" else 0.0)
			S["glory"] += g
			toast("Победа! %s взят. +%s золота, +%d славы" % [TERRAIN[terrain_at(c)]["n"], fmt(gold), int(g)])
		else:
			toast("Отряд разбит у гекса «%s». Попробуйте усилить армию." % TERRAIN[terrain_at(c)]["n"])
	if changed:
		refresh_all()


func new_state() -> Dictionary:
	return {
		"res": {"gold": 100.0, "grain": 120.0, "iron": 0.0, "rune": 0.0},
		"lv": {"knight": 1, "archery": 1, "siege": 1, "forge": 1, "farm": 1, "trade": 1, "alch": 1, "diplo": 0, "heraldry": 0, "chron": 0},
		"xp": {},
		"bld": {"acad": 0, "work": 0, "barr": 0},
		"active": "trade",
		"second": "",
		"owned": ["%d,%d" % [HOME.x, HOME.y]],
		"marches": [],
		"glory": 0.0,
		"report": "",
		"last": Time.get_unix_time_from_system(),
	}

func xp_need(id: String) -> float:
	return 20.0 * float(SKILLS[id]["diff"]) * pow(1.32, float(S["lv"][id]))

func xp_mult() -> float:
	return 1.0 + 0.08 * float(S["bld"]["acad"])

func out_mult() -> float:
	return (1.0 + 0.04 * float(S["lv"]["heraldry"])) * (1.0 + 0.08 * float(S["bld"]["work"]))

func link_open() -> bool:
	return int(S["lv"]["diplo"]) >= 5

func slots() -> Array:
	var out: Array = []
	if S["active"] != "":
		out.append([S["active"], 1.0])
	if link_open() and S["second"] != "" and S["second"] != S["active"]:
		out.append([S["second"], 0.5])
	return out

func strength() -> float:
	var lv: Dictionary = S["lv"]
	var base := 5.0
	for id in WAR:
		base += float(lv[id]) * float(SKILLS[id]["str"])
	return base * (1.0 + 0.08 * float(S["bld"]["barr"]))

func passive_rates() -> Dictionary:
	var r := {"gold": 0.0, "grain": 0.0, "iron": 0.0, "rune": 0.0}
	for k in S["owned"]:
		var p: PackedStringArray = (k as String).split(",")
		var ti := tile_income(Vector2i(int(p[0]), int(p[1])))
		for rk in ti:
			r[rk] += ti[rk]
	var mult := 1.0 + 0.04 * float(S["lv"]["heraldry"])
	for k in r:
		r[k] *= mult
	return r

func net_rates() -> Dictionary:
	var r := passive_rates()
	for sl in slots():
		var id: String = sl[0]
		if stalled.has(id):
			continue
		var d: Dictionary = SKILLS[id]
		var sp: float = sl[1]
		if d.has("out"):
			for k in d["out"]:
				r[k] += float(d["out"][k]) * float(S["lv"][id]) * out_mult() * sp
		if d.has("cons"):
			for k in d["cons"]:
				r[k] -= float(d["cons"][k]) * sp
	return r

func advance(dt: float, announce: bool) -> void:
	var pr := passive_rates()
	for k in RES:
		S["res"][k] += pr[k] * dt
	stalled.clear()
	for sl in slots():
		var id: String = sl[0]
		var d: Dictionary = SKILLS[id]
		var eff: float = dt * float(sl[1])
		if d.has("cons"):
			for k in d["cons"]:
				eff = minf(eff, float(S["res"][k]) / float(d["cons"][k]))
			if eff < dt * float(sl[1]) - 0.0001:
				stalled[id] = true
			for k in d["cons"]:
				S["res"][k] = maxf(0.0, float(S["res"][k]) - float(d["cons"][k]) * eff)
		if eff <= 0.0:
			continue
		if d.has("out"):
			for k in d["out"]:
				S["res"][k] += float(d["out"][k]) * float(S["lv"][id]) * out_mult() * eff
		S["xp"][id] = float(S["xp"].get(id, 0.0)) + eff * xp_mult()
		while S["xp"][id] >= xp_need(id):
			S["xp"][id] -= xp_need(id)
			S["lv"][id] += 1
			if announce:
				toast("%s: уровень %d" % [d["n"], S["lv"][id]])

func offline_sim(dt: float) -> void:
	var cap := 4.0 * 3600.0 + 1800.0 * float(S["lv"]["chron"])
	var secs := minf(dt, cap)
	if secs < 30.0:
		return
	var before_res: Dictionary = S["res"].duplicate()
	var before_lv: Dictionary = S["lv"].duplicate()
	var t := 0.0
	while t < secs:
		var step := minf(2.0, secs - t)
		advance(step, false)
		t += step
	var parts: Array = []
	for k in RES:
		var diff: float = float(S["res"][k]) - float(before_res[k])
		if absf(diff) >= 1.0:
			parts.append("%s%s %s" % ["+" if diff > 0 else "−", fmt(absf(diff)), RES_GEN[k]])
	var lvs: Array = []
	for id in SKILLS:
		if S["lv"][id] > before_lv[id]:
			lvs.append("%s %d→%d" % [SKILLS[id]["n"], before_lv[id], S["lv"][id]])
	var txt := "Пока вас не было %s: %s" % [fmt_time(secs), ", ".join(parts.slice(0, 3))]
	if lvs.size() > 0:
		txt += ". Уровни: " + ", ".join(lvs.slice(0, 3))
	S["report"] = txt

func bld_cost(id: String) -> Dictionary:
	var d: Dictionary = BLD[id]
	var out := {}
	for k in d["cost"]:
		out[k] = ceil(float(d["cost"][k]) * pow(float(d["gr"]), float(S["bld"][id])))
	return out

func buy_bld(id: String) -> void:
	var cost := bld_cost(id)
	if can_pay(cost):
		pay(cost)
		S["bld"][id] += 1
		refresh_all()
	else:
		toast("Не хватает ресурсов")

func pick_skill(id: String) -> void:
	skill_info.text = SKILLS[id]["d"]
	if S["active"] == id:
		S["active"] = ""
	else:
		if S["second"] == id:
			S["second"] = ""
		S["active"] = id
	refresh_all()

func link_skill(id: String) -> void:
	if S["second"] == id:
		S["second"] = ""
	elif S["active"] != id:
		S["second"] = id
	refresh_all()

# ===================================================================== сохранение
func save_game() -> void:
	S["last"] = Time.get_unix_time_from_system()
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(S))

func load_game() -> void:
	S = new_state()
	if FileAccess.file_exists("user://save.json"):
		var f := FileAccess.open("user://save.json", FileAccess.READ)
		var data = JSON.parse_string(f.get_as_text())
		if data is Dictionary:
			var base := new_state()
			for k in base:
				if data.has(k):
					if base[k] is Dictionary:
						for kk in data[k]:
							base[k][kk] = data[k][kk]
					else:
						base[k] = data[k]
			S = base
			offline_sim(Time.get_unix_time_from_system() - float(S["last"]))
	last_tick = Time.get_unix_time_from_system()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

# ===================================================================== построение интерфейса
func _ready() -> void:
	f_reg = load("res://fonts/OldStandard-Regular.ttf")
	f_bold = load("res://fonts/OldStandard-Bold.ttf")
	f_ital = load("res://fonts/OldStandard-Italic.ttf")
	f_fraktur = load("res://fonts/UnifrakturCook-Bold.ttf")
	randomize()
	load_game()
	var bg := ColorRect.new()
	bg.color = PAPER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top"]:
		mc.add_theme_constant_override("margin_" + side, 8)
	mc.add_theme_constant_override("margin_bottom", 0)
	add_child(mc)
	var col := vbox(0)
	mc.add_child(col)
	var outer := box(PAPER, INK, 3, 4)
	outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(outer)
	var inner := box(PAPER, INK, 1, 0)
	outer.add_child(inner)
	var stack := Control.new()
	stack.clip_contents = true
	inner.add_child(stack)
	pages = [build_castle(), build_craft(), build_map(), build_market()]
	for p in pages:
		(p as Control).set_anchors_preset(Control.PRESET_FULL_RECT)
		stack.add_child(p)
	col.add_child(build_nav())
	build_toast()
	build_splash()
	show_page(0)
	refresh_all()
	for a in OS.get_cmdline_user_args():
		if a == "--demo":
			S["lv"].merge({"trade": 4, "forge": 3, "farm": 2, "knight": 3, "archery": 2, "diplo": 5, "alch": 2}, true)
			S["xp"] = {"forge": 14.0, "farm": 20.0, "trade": 30.0, "knight": 25.0, "diplo": 22.0}
			S["res"] = {"gold": 340.0, "grain": 85.0, "iron": 22.0, "rune": 3.0}
			S["bld"]["acad"] = 1
			S["owned"].append("3,2")
			S["owned"].append("3,1")
			S["active"] = "forge"
			S["second"] = "farm"
			S["glory"] = 70.0
			S["report"] = "Пока вас не было 3 ч 12 мин: +5 480 золота, +2 140 зерна, +380 железа. Уровни: Ковка 2→3, Торговля 3→4"
			refresh_all()
		if a.begins_with("--page="):
			splash.visible = false
			show_page(int(a.substr(7)))

func scroll_page(content: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.get_v_scroll_bar().modulate.a = 0.0
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 12)
	m.add_theme_constant_override("margin_top", 6)
	m.add_theme_constant_override("margin_bottom", 10)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_child(content)
	sc.add_child(m)
	return sc

func brand() -> Control:
	var v := vbox(3)
	var h := hbox(6)
	var t := lbl("Medieval Idle", 25, true, INK)
	t.add_theme_font_override("font", f_fraktur)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	var r := lbl("Ранг: Барон", 15, false, MUT, true)
	rank_lbls.append(r)
	h.add_child(r)
	v.add_child(h)
	v.add_child(rule())
	return v

func page_title(t: String, right := "") -> Control:
	var v := vbox(3)
	var h := hbox(6)
	var a := lbl(t, 24, true, INK)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(a)
	if right != "":
		var r := lbl(right, 14, false, MUT, true)
		h.add_child(r)
		if t == "Поход":
			squads_lbl = r
		elif t == "Ремёсла и умения":
			craft_hdr = r
	v.add_child(h)
	v.add_child(rule())
	return v

func icon_tile(ic: String, size := 46.0) -> PanelContainer:
	var p := box(PAPER, INK, 2, 4)
	p.custom_minimum_size = Vector2(size, size)
	p.add_child(img(ic, size - 14.0))
	return p

# ---------- Замок
func build_castle() -> Control:
	var v := vbox(9)
	v.add_child(brand())
	var h1 := lbl("Крепость Эльдрон", 25, true)
	h1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h1)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 4)
	for k in RES:
		var cell := vbox(0)
		var row := hbox(5)
		row.add_child(img(RES_ICON[k], 26))
		row.add_child(lbl(RES_NAME[k], 15))
		row.add_child(DotsS.new())
		var val := lbl("0", 15, true)
		res_lbl[k] = val
		row.add_child(val)
		cell.add_child(row)
		var rl := lbl("", 12, false, MUT, true)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rate_lbl[k] = rl
		cell.add_child(rl)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(cell)
	v.add_child(g)
	var pic := box(PAPER, INK, 3, 4)
	pic.add_child(img("castle", 300, 120))
	v.add_child(pic)
	notice_box = box(INK, INK, 0, 10)
	var nh := hbox(10)
	notice_lbl = lbl("", 14, false, PAPER)
	notice_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nh.add_child(notice_lbl)
	var ok := box(INK, PAPER, 2, 8)
	ok.add_child(lbl("Понятно", 14, true, PAPER))
	tappable(ok, func() -> void:
		S["report"] = ""
		update_ui())
	nh.add_child(ok)
	notice_box.add_child(nh)
	v.add_child(notice_box)
	v.add_child(section("Занятие"))
	act_card = box(INK, INK, 2, 8)
	var ah := hbox(10)
	var tile := box(PAPER, PAPER, 2, 4)
	tile.custom_minimum_size = Vector2(50, 50)
	tile.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	act_icon = img("anvil", 36)
	tile.add_child(act_icon)
	ah.add_child(tile)
	var ac := vbox(3)
	ac.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_name = lbl("", 16, true, PAPER)
	ac.add_child(act_name)
	act_bar = HBarS.new()
	act_bar.set_alt(true)
	ac.add_child(act_bar)
	act_info = lbl("", 13, false, PAPER, true)
	act_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ac.add_child(act_info)
	ah.add_child(ac)
	act_card.add_child(ah)
	tappable(act_card, show_page.bind(1))
	v.add_child(act_card)
	v.add_child(section("Постройки"))
	for id in BLD:
		var d: Dictionary = BLD[id]
		var p := box(PAPER, INK, 2, 7)
		var h := hbox(10)
		p.add_child(h)
		h.add_child(icon_tile(d["ic"], 44))
		var col := vbox(1)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var n := lbl("", 15, true)
		var e := lbl(d["e"], 12, false, MUT, true)
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(n)
		col.add_child(e)
		h.add_child(col)
		var cost := box(PAPER, INK, 2, 6)
		cost.custom_minimum_size = Vector2(76, 0)
		var cl := lbl("", 12, true)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cost.add_child(cl)
		h.add_child(cost)
		tappable(p, buy_bld.bind(id))
		bld_ui[id] = {"panel": p, "name": n, "e": e, "cost": cl, "cost_box": cost}
		v.add_child(p)
	var foot := hbox(10)
	foot.add_child(img("banner", 30))
	glory_lbl = lbl("", 15)
	foot.add_child(glory_lbl)
	v.add_child(foot)
	return scroll_page(v)

# ---------- Ремёсла
func skill_row(id: String) -> Control:
	var d: Dictionary = SKILLS[id]
	var p := box(PAPER, INK, 2, 6)
	var h := hbox(8)
	p.add_child(h)
	h.add_child(icon_tile(d["ic"], 46))
	var col := vbox(2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var top := hbox(4)
	var n := lbl(d["n"], 15, true)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lv := lbl("", 13, false, INK, true)
	top.add_child(n)
	top.add_child(lv)
	col.add_child(top)
	var bar = HBarS.new()
	bar.custom_minimum_size = Vector2(0, 12)
	col.add_child(bar)
	var e := lbl(d["e"], 11, false, MUT, true)
	e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(e)
	h.add_child(col)
	var right := vbox(4)
	var chip := box(PAPER, INK, 2, 6)
	chip.custom_minimum_size = Vector2(62, 0)
	var cl := lbl("", 13, true)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.add_child(cl)
	right.add_child(chip)
	var lk := box(PAPER, INK, 1, 3)
	var ll := lbl("связь", 11, false)
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lk.add_child(ll)
	tappable(lk, link_skill.bind(id))
	right.add_child(lk)
	h.add_child(right)
	tappable(p, pick_skill.bind(id))
	skill_ui[id] = {"panel": p, "lbls": [n, lv, e], "bar": bar, "chip": chip, "chip_l": cl, "link": lk, "link_l": ll}
	return p

func build_craft() -> Control:
	var v := vbox(8)
	v.add_child(page_title("Ремёсла и умения", " "))
	var hint := lbl("Выберите занятие: оно растёт и приносит добычу, даже когда вы не в игре.", 13, false, MUT, true)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(hint)
	v.add_child(section("Воинское дело"))
	for id in WAR:
		v.add_child(skill_row(id))
	v.add_child(section("Тыл"))
	for id in REAR:
		v.add_child(skill_row(id))
	v.add_child(section("Двор"))
	for id in COURT:
		v.add_child(skill_row(id))
	skill_info = lbl("Нажмите на умение, чтобы начать заниматься им. Ещё раз — остановить.", 14, false, MUT, true)
	skill_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(skill_info)
	return scroll_page(v)

# ---------- Поход
func hex_pos(c: Vector2i) -> Vector2:
	return Vector2(c.y * MW + (MW / 2.0 if (c.x % 2) == 1 else 0.0), c.x * MSTEP)

func hex_poly(c: Vector2i) -> PackedVector2Array:
	var o := hex_pos(c)
	var pts := PackedVector2Array()
	for p in [Vector2(MW / 2, 2), Vector2(MW - 2, MH * 0.25), Vector2(MW - 2, MH * 0.75), Vector2(MW / 2, MH - 2), Vector2(2, MH * 0.75), Vector2(2, MH * 0.25), Vector2(MW / 2, 2)]:
		pts.append(o + p)
	return pts

func build_map() -> Control:
	var v := vbox(10)
	v.add_child(page_title("Поход", "Отряды: 0 из 3"))
	var center := CenterContainer.new()
	map_box = Control.new()
	map_box.custom_minimum_size = Vector2(5.5 * MW, 4.0 * MSTEP + MH)
	center.add_child(map_box)
	v.add_child(center)
	for r in 5:
		for c in 5:
			var cell := Vector2i(r, c)
			var t := terrain_at(cell)
			var tr := TextureRect.new()
			tr.texture = tex(TERRAIN[t]["art"])
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_SCALE
			tr.position = hex_pos(cell)
			tr.size = Vector2(MW, MH)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			map_box.add_child(tr)
			hex_nodes[key_of(cell)] = tr
			var mk := TextureRect.new()
			mk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mk.size = Vector2(26, 26)
			mk.position = hex_pos(cell) + Vector2(MW / 2 - 13, MH / 2 - 10)
			mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
			map_box.add_child(mk)
			var tl := lbl("", 12, true, RED)
			tl.add_theme_color_override("font_outline_color", PAPER)
			tl.add_theme_constant_override("outline_size", 5)
			tl.position = hex_pos(cell) + Vector2(10, MH - 26)
			map_box.add_child(tl)
			hex_marks[key_of(cell)] = {"mark": mk, "time": tl}
	sel_line = Line2D.new()
	sel_line.default_color = RED
	sel_line.width = 3.5
	map_box.add_child(sel_line)
	map_box.gui_input.connect(map_input)
	map_box.mouse_filter = Control.MOUSE_FILTER_STOP
	# панель сведений
	var info := box(PAPER, INK, 3, 9)
	var ih := hbox(10)
	info.add_child(ih)
	det["icon"] = img("hex_tower", 50, 58)
	ih.add_child(det["icon"])
	var col := vbox(2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det["name"] = lbl("", 16, true)
	det["sub"] = lbl("", 13, false, MUT, true)
	det["sub"].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det["reward"] = lbl("", 14)
	det["reward"].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(det["name"])
	col.add_child(det["sub"])
	col.add_child(det["reward"])
	ih.add_child(col)
	v.add_child(info)
	var ph := hbox(8)
	ph.add_child(img("banner", 28))
	det["path"] = lbl("", 14)
	det["path"].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det["path"].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph.add_child(det["path"])
	v.add_child(ph)
	var bh := hbox(12)
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	det["btn"] = red_button("Отправить отряд", 200, 66, send_march)
	bh.add_child(det["btn"])
	var home := box(PAPER, INK, 2, 10)
	home.add_child(lbl("В замок", 14, true))
	tappable(home, show_page.bind(0))
	bh.add_child(home)
	v.add_child(bh)
	return scroll_page(v)

func map_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		var best := 9999.0
		var pick := sel
		for r in 5:
			for c in 5:
				var cell := Vector2i(r, c)
				var ctr := hex_pos(cell) + Vector2(MW / 2, MH / 2)
				var d: float = ctr.distance_to(ev.position)
				if d < best:
					best = d
					pick = cell
		if best < MW * 0.62:
			sel = pick
			refresh_map()

func refresh_map() -> void:
	var now := Time.get_unix_time_from_system()
	var squads: int = S["marches"].size()
	if squads_lbl:
		squads_lbl.text = "Отряды: %d из %d" % [MAX_SQUADS - squads, MAX_SQUADS]
	for r in 5:
		for c in 5:
			var cell := Vector2i(r, c)
			var k := key_of(cell)
			var owned: bool = S["owned"].has(k)
			(hex_nodes[k] as TextureRect).modulate = Color(1, 1, 1, 1.0 if owned else 0.62)
			var mk: TextureRect = hex_marks[k]["mark"]
			var tl: Label = hex_marks[k]["time"]
			tl.text = ""
			if cell == HOME:
				mk.texture = tex("castle")
				mk.size = Vector2(34, 22)
				mk.position = hex_pos(cell) + Vector2(MW / 2 - 17, MH / 2 - 11)
			elif owned:
				mk.texture = tex("banner")
			elif terrain_at(cell) == "e":
				mk.texture = tex("enemy")
			else:
				mk.texture = null
			for m in S["marches"]:
				if m["key"] == k:
					tl.text = fmt_time(float(m["end"]) - now)
	sel_line.points = hex_poly(sel)
	var k2 := key_of(sel)
	var t := terrain_at(sel)
	var owned2: bool = S["owned"].has(k2)
	(det["icon"] as TextureRect).texture = tex(TERRAIN[t]["art"])
	(det["name"] as Label).text = "Родной замок" if sel == HOME else TERRAIN[t]["n"]
	var btn: TextureButton = det["btn"]
	var bl: Label = btn.get_meta("label")
	if sel == HOME:
		(det["sub"] as Label).text = "Здесь стоит ваша крепость."
		(det["reward"] as Label).text = ""
		(det["path"] as Label).text = "Выберите соседний гекс для похода."
		btn.disabled = true
	elif owned2:
		var inc := tile_income(sel)
		var txt: Array = []
		for rk in inc:
			txt.append("%s %s" % [fmt_rate(inc[rk] * (1.0 + 0.04 * S["lv"]["heraldry"])), RES_GEN[rk]])
		(det["sub"] as Label).text = "Гекс под вашим знаменем."
		(det["reward"] as Label).text = "Доход: " + ", ".join(txt)
		(det["path"] as Label).text = "Поход не нужен."
		btn.disabled = true
	else:
		var L := tile_level(sel)
		(det["sub"] as Label).text = "Гекс %d·%d · враг: сила %s (ваша %s)" % [sel.x + 1, sel.y + 1, fmt(tile_enemy(sel)), fmt(strength())]
		var inc2 := tile_income(sel)
		var txt2: Array = []
		for rk in inc2:
			txt2.append("%s %s" % [fmt_rate(inc2[rk]), RES_GEN[rk]])
		(det["reward"] as Label).text = "Добыча: %s золота. Доход: %s" % [fmt(40.0 * pow(float(L), 1.5)), ", ".join(txt2)]
		(det["path"] as Label).text = "Путь займёт %s · провиант %s зерна · шанс победы %d%%" % [fmt_time(march_time(sel)), fmt(march_cost(sel)), int(win_chance(sel) * 100.0)]
		btn.disabled = false
	btn.modulate = Color(1, 1, 1, 0.45 if btn.disabled else 1.0)
	bl.text = "Отправить отряд"

# ---------- Рынок
func market_row(give: String, give_n: float, get_k: String, get_n: float, title: String) -> Control:
	var p := box(PAPER, INK, 2, 8)
	var h := hbox(10)
	p.add_child(h)
	var ig := img(RES_ICON[give], 34)
	h.add_child(ig)
	var col := vbox(0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var a := lbl(title, 15, true)
	var b := lbl("", 13, false, MUT, true)
	col.add_child(a)
	col.add_child(b)
	h.add_child(col)
	var ig2 := img(RES_ICON[get_k], 34)
	h.add_child(ig2)
	tappable(p, trade.bind(give, give_n, get_k, get_n))
	market_ui.append({"icons": [ig, ig2], "panel": p, "give": give, "n": give_n, "get": get_k, "gn": get_n, "lbls": [a, b]})
	return p

func trade(give: String, n: float, get_k: String, gn: float) -> void:
	var m: float = 1.0 + 0.02 * float(S["lv"]["trade"]) if get_k == "gold" else 1.0
	var cost := {give: n}
	if can_pay(cost):
		pay(cost)
		S["res"][get_k] += gn * m
		refresh_all()
	else:
		toast("Не хватает: %s" % RES_GEN[give])

func build_market() -> Control:
	var v := vbox(10)
	v.add_child(page_title("Рынок", ""))
	v.add_child(section("Продать"))
	v.add_child(market_row("grain", 100, "gold", 40, "100 зерна → золото"))
	v.add_child(market_row("iron", 50, "gold", 75, "50 железа → золото"))
	v.add_child(market_row("rune", 1, "gold", 90, "1 руна → золото"))
	v.add_child(section("Купить"))
	v.add_child(market_row("gold", 60, "grain", 100, "60 золота → зерно"))
	v.add_child(market_row("gold", 110, "iron", 50, "110 золота → железо"))
	v.add_child(market_row("gold", 140, "rune", 1, "140 золота → руна"))
	var n := lbl("Торговля улучшает цену продажи: +2% за уровень.", 14, false, MUT, true)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(n)
	return scroll_page(v)

# ---------- Нижнее меню, всплывашка, заставка
func build_nav() -> Control:
	var line := box(PAPER, INK, 0, 0)
	var sb := sbox(PAPER, INK, 0)
	sb.border_width_top = 3
	line.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 0)
	line.add_child(h)
	var items := [["Замок", "tab_castle"], ["Ремёсла", "tab_craft"], ["Поход", "tab_march"], ["Рынок", "tab_market"]]
	for i in items.size():
		var p := box(PAPER, INK, 0, 4)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.custom_minimum_size = Vector2(0, 64)
		var v := vbox(0)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := img(items[i][1], 32)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(ic)
		var t := lbl(items[i][0], 13, true)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
		p.add_child(v)
		tappable(p, show_page.bind(i))
		h.add_child(p)
		nav_items.append({"panel": p, "icon": ic, "lbl": t, "ic": items[i][1]})
	return line

func show_page(i: int) -> void:
	cur_page = i
	for k in pages.size():
		(pages[k] as Control).visible = k == i
	for k in nav_items.size():
		var on := k == i
		var it: Dictionary = nav_items[k]
		(it["panel"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if on else PAPER, INK, 0, 4))
		(it["icon"] as TextureRect).texture = tex(it["ic"] + ("_inv" if on else ""))
		(it["lbl"] as Label).add_theme_color_override("font_color", PAPER if on else INK)
	refresh_all()

func build_toast() -> void:
	toast_box = box(INK, PAPER, 2, 10)
	toast_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	toast_box.anchor_top = 1.0
	toast_box.anchor_bottom = 1.0
	toast_box.offset_left = 22
	toast_box.offset_right = -22
	toast_box.offset_top = -130
	toast_box.offset_bottom = -76
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_lbl = lbl("", 14, true, PAPER)
	toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_box.add_child(toast_lbl)
	toast_box.modulate.a = 0.0
	add_child(toast_box)

func toast(t: String) -> void:
	toast_lbl.text = t
	toast_box.modulate.a = 1.0
	if toast_tw:
		toast_tw.kill()
	toast_tw = create_tween()
	toast_tw.tween_interval(2.6)
	toast_tw.tween_property(toast_box, "modulate:a", 0.0, 0.5)

func build_splash() -> void:
	splash = Control.new()
	splash.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = PAPER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	splash.add_child(bg)
	var t := TextureRect.new()
	t.texture = tex("splash")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	splash.add_child(t)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_END
	col.add_theme_constant_override("separation", 6)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_bottom = -52
	var bh := HBoxContainer.new()
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	var b := red_button("Начать правление", 232, 74, func() -> void: splash.visible = false)
	bh.add_child(b)
	col.add_child(bh)
	var th := HBoxContainer.new()
	th.alignment = BoxContainer.ALIGNMENT_CENTER
	var tp := box(PAPER, INK, 1, 4)
	tp.add_child(lbl("Казна растёт, пока вас нет", 14, false, INK, true))
	th.add_child(tp)
	col.add_child(th)
	splash.add_child(col)
	add_child(splash)

# ===================================================================== обновление
func _process(_dt: float) -> void:
	var now := Time.get_unix_time_from_system()
	var dt := now - last_tick
	last_tick = now
	if dt > 3.0:
		offline_sim(dt)
	elif dt > 0.0:
		advance(dt, true)
	save_t += dt
	ui_t += dt
	if ui_t >= 0.2:
		ui_t = 0.0
		resolve_marches()
		update_ui()
	if save_t >= 5.0:
		save_t = 0.0
		save_game()

func refresh_all() -> void:
	update_ui()
	refresh_map()

func skill_line(id: String, speed: float) -> String:
	var d: Dictionary = SKILLS[id]
	var bits: Array = ["%s опыта/с" % ("%.1f" % (xp_mult() * speed)).replace(".", ",")]
	if d.has("out"):
		for k in d["out"]:
			bits.append("%s %s" % [fmt_rate(float(d["out"][k]) * float(S["lv"][id]) * out_mult() * speed), RES_GEN[k]])
	if d.has("cons"):
		for k in d["cons"]:
			bits.append("%s %s" % [fmt_rate(-float(d["cons"][k]) * speed), RES_GEN[k]])
	var t := ", ".join(bits)
	if stalled.has(id):
		t = "не хватает ресурсов — занятие замедлено"
	return t

func update_ui() -> void:
	var r := net_rates()
	for k in RES:
		(res_lbl[k] as Label).text = fmt(S["res"][k])
		(rate_lbl[k] as Label).text = fmt_rate(r[k])
	for l in rank_lbls:
		(l as Label).text = "Ранг: " + rank_name()
	glory_lbl.text = "Знамя Эльдрона · слава %s" % fmt(S["glory"])
	notice_box.visible = String(S["report"]) != ""
	notice_lbl.text = S["report"]
	# карточка «Занятие»
	var sl := slots()
	if sl.size() == 0:
		act_icon.texture = tex("anvil")
		act_name.text = "Ничем не занят"
		(act_bar as Control).set_value(0.0)
		act_info.text = "Нажмите, чтобы выбрать умение."
	else:
		var id: String = sl[0][0]
		act_icon.texture = tex(SKILLS[id]["ic"])
		act_name.text = "%s · ур. %d" % [SKILLS[id]["n"], S["lv"][id]]
		(act_bar as Control).set_value(float(S["xp"].get(id, 0.0)) / xp_need(id))
		var txt := skill_line(id, 1.0)
		if sl.size() > 1:
			var id2: String = sl[1][0]
			txt += "\nСвязь: %s · ур. %d — %s" % [SKILLS[id2]["n"], S["lv"][id2], skill_line(id2, 0.5)]
		act_info.text = txt
	for id in BLD:
		var u: Dictionary = bld_ui[id]
		var cost := bld_cost(id)
		var ok := can_pay(cost)
		(u["name"] as Label).text = "%s · ур. %d" % [BLD[id]["n"], S["bld"][id]]
		(u["cost"] as Label).text = cost_text(cost)
		(u["panel"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if ok else PAPER, INK, 2, 7))
		(u["name"] as Label).add_theme_color_override("font_color", PAPER if ok else INK)
		(u["e"] as Label).add_theme_color_override("font_color", PAPER if ok else MUT)
		(u["cost_box"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if ok else PAPER, PAPER if ok else INK, 2, 6))
		(u["cost"] as Label).add_theme_color_override("font_color", PAPER if ok else INK)
	# страница умений
	if sl.size() > 0:
		craft_hdr.text = "Занятие: " + SKILLS[sl[0][0]]["n"]
	else:
		craft_hdr.text = "Занятие: нет"
	for id in skill_ui:
		var su: Dictionary = skill_ui[id]
		var is_a: bool = S["active"] == id
		var is_s: bool = link_open() and S["second"] == id and not is_a
		var on := is_a
		(su["lbls"][1] as Label).text = "ур. %d" % S["lv"][id]
		(su["bar"] as Control).set_value(float(S["xp"].get(id, 0.0)) / xp_need(id))
		(su["bar"] as Control).set_alt(on)
		(su["panel"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if on else PAPER, INK, 3 if is_s else 2, 6))
		(su["lbls"][0] as Label).add_theme_color_override("font_color", PAPER if on else INK)
		(su["lbls"][1] as Label).add_theme_color_override("font_color", PAPER if on else INK)
		(su["lbls"][2] as Label).add_theme_color_override("font_color", PAPER if on else MUT)
		(su["chip_l"] as Label).text = "Идёт" if is_a else ("Связь" if is_s else "Начать")
		(su["chip_l"] as Label).add_theme_color_override("font_color", PAPER if on else INK)
		(su["chip"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if on else PAPER, PAPER if on else INK, 2, 6))
		(su["link"] as Control).visible = link_open() and not is_a
		(su["link_l"] as Label).text = "снять" if is_s else "связь"
	for m in market_ui:
		var ok2: bool = S["res"][m["give"]] >= m["n"]
		var gm: float = 1.0 + 0.02 * float(S["lv"]["trade"]) if m["get"] == "gold" else 1.0
		(m["lbls"][1] as Label).text = "получите %s %s" % [fmt(m["gn"] * gm), RES_GEN[m["get"]]]
		(m["panel"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if ok2 else PAPER, INK, 2, 8))
		(m["icons"][0] as TextureRect).texture = tex(RES_ICON[m["give"]] + ("_inv" if ok2 else ""))
		(m["icons"][1] as TextureRect).texture = tex(RES_ICON[m["get"]] + ("_inv" if ok2 else ""))
		(m["lbls"][0] as Label).add_theme_color_override("font_color", PAPER if ok2 else INK)
		(m["lbls"][1] as Label).add_theme_color_override("font_color", PAPER if ok2 else MUT)
	if cur_page == 2:
		refresh_map()
