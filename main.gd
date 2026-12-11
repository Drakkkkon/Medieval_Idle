extends Control
# Medieval Idle — идле-игра в стиле средневековой гравюры.

const INK := Color("1b1611")
const PAPER := Color("d8ccae")
const RED := Color("a8281b")
const MUT := Color("43392b")
const HBarS := preload("res://hbar.gd")
const BarsS := preload("res://bars.gd")
const DotsS := preload("res://dots.gd")

const RES := ["gold", "grain", "iron", "rune"]
const RES_NAME := {"gold": "Золото", "grain": "Зерно", "iron": "Железо", "rune": "Руны"}
const RES_GEN := {"gold": "золота", "grain": "зерна", "iron": "железа", "rune": "рун"}
const RES_SHORT := {"gold": "зол.", "grain": "зерн.", "iron": "жел.", "rune": "рун"}
const RES_ICON := {"gold": "coins", "grain": "wheat", "iron": "iron", "rune": "rune"}

const SKILLS := {
	"knight": {"n": "Рыцарство", "ic": "helmet", "kind": "war", "diff": 1.0, "T": 10.0, "xpa": 9.0, "str": 10.0, "cons": {"grain": 3.0}, "d": "Рыцарство: тренировка воинов. Сила отряда растёт с уровнем, каждые 10 уровней ещё ×1,25. Идёт только когда вы выбрали его занятием; тратит зерно."},
	"archery": {"n": "Стрельба", "ic": "bow", "kind": "war", "diff": 1.1, "T": 10.0, "xpa": 9.0, "str": 7.0, "cons": {"grain": 4.0}, "d": "Стрельба: +7 к силе отряда за уровень, ×1,25 каждые 10 уровней. Тратит зерно."},
	"siege": {"n": "Осадное дело", "ic": "trebuchet", "kind": "war", "diff": 1.4, "T": 12.0, "xpa": 12.0, "str": 16.0, "cons": {"grain": 7.2, "iron": 1.2}, "d": "Осадное дело: +16 к силе отряда за уровень, ×1,25 каждые 10 уровней. Тратит зерно и железо."},
	"forge": {"n": "Ковка", "ic": "anvil", "kind": "res", "diff": 1.0, "T": 8.0, "xpa": 6.0, "out": {"iron": 2.4}, "d": "Ковка: добывает железо. В фоне работает на четверти скорости, в фокусе — на полной. Каждые 10 уровней добыча ×1,3."},
	"farm": {"n": "Земледелие", "ic": "plow", "kind": "res", "diff": 1.0, "T": 5.0, "xpa": 4.5, "out": {"grain": 3.0}, "d": "Земледелие: растит зерно для обучения и походов. В фоне — четверть скорости. Каждые 10 уровней ×1,3."},
	"trade": {"n": "Торговля", "ic": "scales", "kind": "res", "diff": 1.0, "T": 6.0, "xpa": 5.5, "out": {"gold": 5.4}, "d": "Торговля: приносит золото. На 10 уровне цены на рынке ×1,4, на 20 — ещё ×1,4. Каждые 10 уровней добыча ×1,3."},
	"alch": {"n": "Алхимия", "ic": "flask", "kind": "res", "diff": 1.6, "T": 10.0, "xpa": 10.0, "out": {"rune": 0.3}, "cons": {"iron": 2.0}, "d": "Алхимия: превращает железо в руны. В фоне — четверть скорости."},
	"diplo": {"n": "Дипломатия", "ic": "scroll", "kind": "court", "diff": 3.0, "T": 20.0, "xpa": 15.0, "d": "Дипломатия: каждый уровень делает врагов на 0,5% слабее, походы на 3% короче (до 60%). Особые бонусы на 10, 20, 30 уровне. С 5 уровня — связь: второе умение идёт параллельно на половинной скорости."},
	"heraldry": {"n": "Геральдика", "ic": "lion", "kind": "court", "diff": 3.0, "T": 20.0, "xpa": 15.0, "d": "Геральдика: +4% ко всей добыче за уровень."},
	"chron": {"n": "Хроники", "ic": "book", "kind": "court", "diff": 3.0, "T": 20.0, "xpa": 15.0, "d": "Хроники: офлайн-прогресс дольше на 30 минут за уровень (базово 4 часа). На 10 уровне вся добыча ещё ×1,1."},
}
const WAR := ["knight", "archery", "siege"]
const REAR := ["forge", "farm", "trade", "alch"]
const COURT := ["diplo", "heraldry", "chron"]
const BLD := {
	"acad": {"n": "Академия", "ic": "book", "cost": {"gold": 400}, "gr": 1.9, "e": "Обучение быстрее на 8% за ур."},
	"work": {"n": "Мастерские", "ic": "anvil", "cost": {"gold": 300, "iron": 50}, "gr": 1.9, "e": "Добыча умений больше на 8% за ур."},
	"barr": {"n": "Казармы", "ic": "banner", "cost": {"gold": 500, "iron": 80}, "gr": 1.9, "e": "Сила отряда больше на 8% за ур."},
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
const EPI := {
	"mind": {"n": "Острый ум", "ic": "book", "base": 60.0, "d": "+3% опыта за каждое озарение"},
	"labor": {"n": "Тихий труд", "ic": "anvil", "base": 55.0, "d": "Фоновые ремёсла быстрее на 2%"},
	"moon": {"n": "Лунный свет", "ic": "ic_moon", "base": 50.0, "d": "Ночной бонус +2% (сейчас ×1,2)"},
	"crystal": {"n": "Кристальный запас", "ic": "ic_essence", "base": 110.0, "d": "Шанс эссенции +0,5%"},
	"chron": {"n": "Хроника дней", "ic": "hourglass", "base": 60.0, "d": "Офлайн-запас дольше на 20 минут"},
}
const EPI_ORDER := ["mind", "labor", "moon", "crystal", "chron"]
const ACH := [
	{"id": "grain", "n": "Первая добыча", "ic": "wheat", "d": "Накопить 200 зерна", "goal": 200.0, "rw": "gold", "rn": 30.0},
	{"id": "forge", "n": "Кузнец", "ic": "anvil", "d": "Достичь 10 уровня Ковки", "goal": 10.0, "rw": "ins", "rn": 40.0},
	{"id": "gold", "n": "Торговый дом", "ic": "coins", "d": "Накопить 1 000 золота", "goal": 1000.0, "rw": "ins", "rn": 60.0},
	{"id": "won", "n": "Первый поход", "ic": "helmet", "d": "Выиграть один бой", "goal": 1.0, "rw": "ins", "rn": 25.0},
	{"id": "night", "n": "Ночная стража", "ic": "ic_moon", "d": "Играть ночью 10 минут", "goal": 600.0, "rw": "ins", "rn": 30.0},
	{"id": "epi", "n": "Мудрец", "ic": "ic_insight", "d": "Купить 5 озарений", "goal": 5.0, "rw": "ins", "rn": 50.0},
	{"id": "hex", "n": "Владыка земель", "ic": "tab_march", "d": "Владеть пятью гексами", "goal": 5.0, "rw": "gold", "rn": 400.0},
	{"id": "trans", "n": "Вознесение", "ic": "ic_star", "d": "Пройти Трансценденцию", "goal": 1.0, "rw": "ins", "rn": 120.0},
	{"id": "daily", "n": "Дар дня", "ic": "ic_gift", "d": "Забрать дар дня 3 раза", "goal": 3.0, "rw": "gold", "rn": 500.0},
	{"id": "quest", "n": "Следопыт", "ic": "ic_compass", "d": "Завершить 5 поручений", "goal": 5.0, "rw": "ins", "rn": 60.0},
	{"id": "off", "n": "Хранитель хроник", "ic": "hourglass", "d": "Вернуться после 3 часов", "goal": 10800.0, "rw": "ins", "rn": 80.0},
]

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
var epi_ui := {}
var ins_lbl: Label
var ins_rate_lbl: Label
var ach_ui := {}
var ach_cnt: Label
var stat_lbls := {}
var stat_bars: Control
var stat_days: Array = []
var stat_rates := {}
var fx: Control
var ach_t := 0.0
var cfg_ui := {}
var reset_chip: PanelContainer
var reset_armed := false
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
				c.pivot_offset = c.size / 2.0
				create_tween().tween_property(c, "scale", Vector2(0.97, 0.97), 0.06)
			elif c.has_meta("pp") and (ev.global_position - (c.get_meta("pp") as Vector2)).length() < 14.0:
				create_tween().tween_property(c, "scale", Vector2.ONE, 0.1)
				cb.call()
			else:
				create_tween().tween_property(c, "scale", Vector2.ONE, 0.1))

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
			S["stats"]["won"] += 1
			toast("Победа! %s взят. +%s золота, +%d славы" % [TERRAIN[terrain_at(c)]["n"], fmt(gold), int(g)])
		else:
			S["stats"]["lost"] += 1
			toast("Отряд разбит у гекса «%s». Попробуйте усилить армию." % TERRAIN[terrain_at(c)]["n"])
	if changed:
		refresh_all()


func new_state() -> Dictionary:
	return {
		"res": {"gold": 100.0, "grain": 120.0, "iron": 0.0, "rune": 0.0},
		"lv": {"knight": 1, "archery": 1, "siege": 1, "forge": 1, "farm": 1, "trade": 1, "alch": 1, "diplo": 0, "heraldry": 0, "chron": 0},
		"xp": {},
		"bld": {"acad": 0, "work": 0, "barr": 0},
		"cfg": {"scale": 1.0, "fps": 60, "toasts": true, "report": true},
		"ins": 0.0,
		"stars": 0,
		"trans": 0,
		"daily_at": 0.0,
		"q_start": 0.0,
		"q_end": 0.0,
		"q_open": false,
		"epi": {"mind": 0, "labor": 0, "moon": 0, "crystal": 0, "chron": 0},
		"ach": {},
		"stats": {"daily_n": 0, "quest_n": 0, "play": 0.0, "off": 0.0, "best_off": 0.0, "night": 0.0, "won": 0, "lost": 0, "day": 0, "hist": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]},
		"active": "trade",
		"second": "",
		"owned": ["%d,%d" % [HOME.x, HOME.y]],
		"marches": [],
		"glory": 0.0,
		"report": "",
		"last": Time.get_unix_time_from_system(),
	}

var offline_mode := false

func night_m() -> float:
	if offline_mode:
		return 1.0
	var hr: int = Time.get_time_dict_from_system()["hour"]
	return (1.2 + 0.02 * float(S["epi"]["moon"])) if (hr >= 22 or hr < 6) else 1.0

func xp_mult() -> float:
	return (1.0 + 0.08 * float(S["bld"]["acad"])) * night_m() * pow(1.03, float(S["epi"]["mind"])) * star_m()

func out_mult() -> float:
	return (1.0 + 0.04 * float(S["lv"]["heraldry"])) * (1.0 + 0.08 * float(S["bld"]["work"])) * night_m() * star_m() * 1.05

func link_open() -> bool:
	return int(S["lv"]["diplo"]) >= 5

func slots() -> Array:
	var out: Array = []
	if S["active"] != "":
		out.append([S["active"], 1.0])
	if link_open() and S["second"] != "" and S["second"] != S["active"]:
		out.append([S["second"], 0.5])
	return out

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
	apply_cfg()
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
	pages = [build_castle(), build_craft(), build_map(), build_market(), build_settings(), build_epiphany(), build_ach(), build_stats(), build_orders(), build_trans()]
	for p in pages:
		(p as Control).set_anchors_preset(Control.PRESET_FULL_RECT)
		stack.add_child(p)
	col.add_child(build_nav())
	build_toast()
	build_splash()
	show_page(0)
	refresh_all()
	for a in OS.get_cmdline_user_args():
		if a == "--sim":
			var t := 0.0
			for hour in 6:
				for i in 360:
					advance(10.0, false)
				print("h", hour + 1, " res=", S["res"], " lv=", S["lv"])
			get_tree().quit()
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
			S["ins"] = 128.0
			S["stars"] = 3
			S["trans"] = 1
			S["lv"]["trade"] = 31
			S["epi"].merge({"mind": 4, "labor": 2, "moon": 1, "crystal": 3}, true)
			S["ach"] = {"grain": 2, "gold": 1, "won": 2}
			S["stats"].merge({"play": 138000.0, "off": 86700.0, "best_off": 14000.0, "won": 14, "lost": 3, "night": 300.0, "hist": [1200.0, 3400.0, 2800.0, 5200.0, 4100.0, 7600.0, 3900.0]}, true)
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
	var rk := lbl("", 15, false, MUT, true)
	rk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_lbls.append(rk)
	v.add_child(rk)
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
	var medals := hbox(8)
	for m in [["ic_insight", "Эпифании", 5], ["ic_laurel", "Достижения", 6], ["ic_ledger", "Книга", 7]]:
		var mp := box(PAPER, INK, 2, 6)
		mp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var mv := vbox(1)
		var mi := img(m[0], 38)
		mi.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mv.add_child(mi)
		var ml := lbl(m[1], 12, true)
		ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mv.add_child(ml)
		mp.add_child(mv)
		tappable(mp, show_page.bind(int(m[2])))
		medals.add_child(mp)
	v.add_child(medals)
	var medals2 := hbox(8)
	for m in [["ic_compass", "Поручения", 8], ["ic_star", "Вознесение", 9]]:
		var mp := box(PAPER, INK, 2, 6)
		mp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var mh := hbox(6)
		mh.alignment = BoxContainer.ALIGNMENT_CENTER
		mh.add_child(img(m[0], 30))
		var ml := lbl(m[1], 13, true)
		ml.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mh.add_child(ml)
		mp.add_child(mh)
		tappable(mp, show_page.bind(int(m[2])))
		medals2.add_child(mp)
	v.add_child(medals2)
	notice_box = box(INK, INK, 0, 10)
	var nh := hbox(10)
	var hg := img("hourglass_inv", 28, 42)
	hg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nh.add_child(hg)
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
	var e := lbl(skill_effect(id), 11, false, MUT, true)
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
	var hint := lbl("Выберите занятие — оно растёт на полной скорости. Ремёсла «Фон» тоже трудятся, на 25%. Всё идёт и без вас.", 13, false, MUT, true)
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
	skill_info = lbl("Нажмите на умение, чтобы заняться им: оно вырастет быстрее всего. Ремёсла в фоне работают на четверти скорости, прогресс и уровни не теряются.", 14, false, MUT, true)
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
	var n := lbl("Торговля улучшает цену продажи: +2% за уровень, ×1,4 за каждые 10 уровней.", 14, false, MUT, true)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(n)
	return scroll_page(v)


func ms(L: int) -> float:
	return pow(1.3, float(L / 10))

func xp_need(id: String) -> float:
	return 90.0 * float(SKILLS[id]["diff"]) * pow(1.13, float(S["lv"][id]) - 1.0)

func skill_speed(id: String) -> float:
	if S["active"] == id:
		return 1.0
	if link_open() and S["second"] == id:
		return 0.5
	if SKILLS[id]["kind"] == "res":
		return 0.25 * (1.0 + 0.02 * float(S["epi"]["labor"]))
	return 0.0

func out_per_action(id: String, k: String) -> float:
	var L: int = S["lv"][id]
	var ess := 1.0
	if k == "rune":
		ess = (1.0 + 0.10 + 0.005 * float(S["epi"]["crystal"])) * 1.05  # эссенция 10% + хроматическая руна 5%
	return float(SKILLS[id]["out"][k]) * float(L) * ms(L) * out_mult() * ess

func sale_mult() -> float:
	var L: int = S["lv"]["trade"]
	return (1.0 + 0.02 * float(L)) * pow(1.4, float(L / 10))

func strength() -> float:
	var base := 5.0
	for id in WAR:
		var L: int = S["lv"][id]
		base += float(L) * float(SKILLS[id]["str"]) * pow(1.25, float(L / 10))
	base += float(S["lv"]["siege"]) * 1.15 * 0.5    # множитель заклинаний 1,15
	return base * (1.0 + 0.08 * float(S["bld"]["barr"]))

func charm() -> float:
	return minf(0.4, 0.05 * float(S["lv"]["archery"]))

func star_m() -> float:
	return 1.0 + 0.10 * float(S["stars"])

func tile_enemy(c: Vector2i) -> float:
	var t := terrain_at(c)
	var m := 1.0
	if t == "e":
		m = 1.8
	elif t == "h":
		m = 1.4
	m *= maxf(0.3, 1.0 - 0.005 * float(S["lv"]["diplo"]))
	m *= 1.0 - charm()                                # очарование: 5% за ур. лучников, до 40%
	return 8.0 * pow(float(tile_level(c)), 1.7) * m

func net_rates() -> Dictionary:
	var r := passive_rates()
	for id in SKILLS:
		var d: Dictionary = SKILLS[id]
		var sp := skill_speed(id)
		if sp <= 0.0 or stalled.has(id):
			continue
		var T: float = d["T"]
		if d.has("out"):
			for k in d["out"]:
				r[k] += out_per_action(id, k) / T * sp
		if d.has("cons"):
			for k in d["cons"]:
				r[k] -= float(d["cons"][k]) / T * sp
	return r

func advance(dt: float, announce: bool) -> void:
	var g0: float = S["res"]["gold"]
	S["ins"] += ins_rate() / 60.0 * dt
	var pr := passive_rates()
	for k in RES:
		S["res"][k] += pr[k] * dt
	stalled.clear()
	for id in SKILLS:
		var sp := skill_speed(id)
		if sp <= 0.0:
			continue
		var d: Dictionary = SKILLS[id]
		var T: float = d["T"]
		var eff := dt * sp
		if d.has("cons"):
			for k in d["cons"]:
				eff = minf(eff, float(S["res"][k]) / (float(d["cons"][k]) / T))
			if eff < dt * sp - 0.0001:
				stalled[id] = true
			for k in d["cons"]:
				S["res"][k] = maxf(0.0, float(S["res"][k]) - float(d["cons"][k]) / T * eff)
		if eff <= 0.0:
			continue
		if d.has("out"):
			for k in d["out"]:
				S["res"][k] += out_per_action(id, k) / T * eff
		S["xp"][id] = float(S["xp"].get(id, 0.0)) + float(d["xpa"]) / T * eff * xp_mult()
		while S["xp"][id] >= xp_need(id):
			S["xp"][id] -= xp_need(id)
			S["lv"][id] += 1
			if announce:
				toast("%s: уровень %d" % [d["n"], S["lv"][id]])
				flash(0.1)
	stats_tick(dt, float(S["res"]["gold"]) - g0)

func offline_sim(dt: float) -> void:
	var cap := 8.0 * 3600.0 + 1800.0 * float(S["lv"]["chron"]) + 1200.0 * float(S["epi"]["chron"])
	var secs := minf(dt, cap)
	if secs < 30.0:
		return
	var before_res: Dictionary = S["res"].duplicate()
	var before_lv: Dictionary = S["lv"].duplicate()
	offline_mode = true
	var t := 0.0
	while t < secs:
		var step := minf(10.0, secs - t)
		advance(step, false)
		t += step
	offline_mode = false
	S["stats"]["off"] = float(S["stats"]["off"]) + secs
	S["stats"]["best_off"] = maxf(float(S["stats"]["best_off"]), secs)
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
	S["report"] = txt if S["cfg"]["report"] else ""

func skill_effect(id: String) -> String:
	var d: Dictionary = SKILLS[id]
	var T: float = d["T"]
	var L: int = S["lv"][id]
	var bits: Array = []
	if d["kind"] == "war":
		bits.append("сила +%s" % fmt(float(L) * float(d["str"]) * pow(1.25, float(L / 10))))
		for k in d["cons"]:
			bits.append("%s %s/цикл" % [fmt_signed(-float(d["cons"][k])), RES_GEN[k]])
		return "цикл %d с · %s" % [int(T), ", ".join(bits)]
	if d["kind"] == "res":
		for k in d["out"]:
			bits.append("+%s %s" % [fmt1(out_per_action(id, k)), RES_GEN[k]])
		var t := "каждые %d с: %s" % [int(T), ", ".join(bits)]
		if d.has("cons"):
			for k in d["cons"]:
				t += " (−%s %s)" % [fmt1(float(d["cons"][k])), RES_GEN[k]]
		return t
	if id == "diplo":
		return "враги −%s%% · походы −%d%%" % [fmt1(0.5 * L), mini(60, 3 * L)]
	if id == "heraldry":
		return "вся добыча +%d%%" % (4 * L)
	return "офлайн-запас %s" % fmt_time(4.0 * 3600.0 + 1800.0 * L)

func fmt1(v: float) -> String:
	if v >= 100.0:
		return fmt(v)
	return ("%.1f" % v).replace(".", ",")

func fmt_signed(v: float) -> String:
	return ("%s%s" % ["+" if v >= 0 else "−", fmt1(absf(v))])

func skill_line(id: String, speed: float) -> String:
	var d: Dictionary = SKILLS[id]
	var T: float = d["T"]
	var bits: Array = ["%s опыта/с" % fmt1(float(d["xpa"]) / T * xp_mult() * speed)]
	if d.has("out"):
		for k in d["out"]:
			bits.append("%s %s" % [fmt_rate(out_per_action(id, k) / T * speed), RES_GEN[k]])
	if d.has("cons"):
		for k in d["cons"]:
			bits.append("%s %s" % [fmt_rate(-float(d["cons"][k]) / T * speed), RES_GEN[k]])
	var t := ", ".join(bits)
	if stalled.has(id):
		t = "не хватает ресурсов — занятие замедлено"
	return t

func trade(give: String, n: float, get_k: String, gn: float) -> void:
	var m: float = sale_mult() if get_k == "gold" else 1.0
	var cost := {give: n}
	if can_pay(cost):
		pay(cost)
		S["res"][get_k] += gn * m
		float_text("+%s %s" % [fmt(gn * m), RES_GEN[get_k]])
		refresh_all()
	else:
		toast("Не хватает: %s" % RES_GEN[give])

func toast(t: String) -> void:
	if not S["cfg"]["toasts"]:
		return
	toast_lbl.text = t
	toast_box.modulate.a = 1.0
	if toast_tw:
		toast_tw.kill()
	toast_tw = create_tween()
	toast_tw.tween_interval(2.6)
	toast_tw.tween_property(toast_box, "modulate:a", 0.0, 0.5)

func apply_cfg() -> void:
	var c: Dictionary = S["cfg"]
	get_window().content_scale_factor = float(c["scale"])
	Engine.max_fps = int(c["fps"])

func brand() -> Control:
	var v := vbox(3)
	var h := hbox(6)
	var t := lbl("Medieval Idle", 25, true, INK)
	t.add_theme_font_override("font", f_fraktur)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	var gear := box(PAPER, PAPER, 0, 0)
	gear.add_child(img("gear", 40))
	gear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tappable(gear, show_page.bind(4))
	h.add_child(gear)
	v.add_child(h)
	v.add_child(rule())
	return v


# ---------- Озарения, достижения, статистика
func hero_level() -> int:
	var t := 0
	for id in SKILLS:
		t += int(S["lv"][id])
	return t

func ins_rate() -> float:      # очков в минуту
	return 1.0 * (1.0 + 0.02 * float(hero_level()))

func epi_cost(id: String) -> float:
	var n := float(S["epi"][id])
	var b: float = EPI[id]["base"]
	var e := b * pow(1.12, n)
	var cap := b * 2000.0
	if e <= cap:
		return e
	var n0 := log(2000.0) / log(1.12)
	return cap + b * 0.05 * (n - n0)

func epi_total() -> int:
	var t := 0
	for id in EPI:
		t += int(S["epi"][id])
	return t

func buy_epi(id: String) -> void:
	var c := epi_cost(id)
	if float(S["ins"]) < c:
		toast("Не хватает очков озарения")
		return
	S["ins"] -= c
	S["epi"][id] += 1
	float_text("%s · ур. %d" % [EPI[id]["n"], S["epi"][id]])
	flash(0.12)
	update_ui()

func ach_progress(id: String) -> float:
	match id:
		"grain": return float(S["res"]["grain"])
		"forge": return float(S["lv"]["forge"])
		"gold": return float(S["res"]["gold"])
		"won": return float(S["stats"]["won"])
		"night": return float(S["stats"]["night"])
		"epi": return float(epi_total())
		"hex": return float((S["owned"] as Array).size())
		"off": return float(S["stats"]["best_off"])
		"trans": return float(S["trans"])
		"daily": return float(S["stats"]["daily_n"])
		"quest": return float(S["stats"]["quest_n"])
	return 0.0

func check_ach() -> void:
	for a in ACH:
		var st := int(S["ach"].get(a["id"], 0))
		if st == 0 and ach_progress(a["id"]) >= float(a["goal"]):
			S["ach"][a["id"]] = 1
			toast("Достижение: %s" % a["n"])
			flash(0.1)

func claim_ach(id: String) -> void:
	if int(S["ach"].get(id, 0)) != 1:
		return
	for a in ACH:
		if a["id"] == id:
			S["ach"][id] = 2
			if a["rw"] == "gold":
				S["res"]["gold"] += float(a["rn"])
				float_text("+%s золота" % fmt(float(a["rn"])))
			else:
				S["ins"] += float(a["rn"])
				float_text("+%s озарения" % fmt(float(a["rn"])))
	update_ui()

func day_index() -> int:
	return int((Time.get_unix_time_from_system() + 18000.0) / 86400.0)

func stats_tick(dt: float, g_gain: float) -> void:
	var st: Dictionary = S["stats"]
	var d := day_index()
	if int(st["day"]) != d:
		var shift := mini(7, d - int(st["day"])) if int(st["day"]) > 0 else 0
		for i in shift:
			(st["hist"] as Array).pop_front()
			(st["hist"] as Array).append(0.0)
		st["day"] = d
	st["hist"][6] = float(st["hist"][6]) + maxf(0.0, g_gain)
	if not offline_mode:
		st["play"] = float(st["play"]) + dt
		if night_m() > 1.0:
			st["night"] = float(st["night"]) + dt


# ---------- Поручения, дар дня, трансценденция
const DAILY_MS := 57600.0      # 16 ч
const QUEST_CD := 5400.0       # 90 мин
const QUEST_T := 600.0         # 10 мин

func income_per_sec() -> Dictionary:
	return net_rates()

func daily_left() -> float:
	return maxf(0.0, float(S["daily_at"]) + DAILY_MS - Time.get_unix_time_from_system())

func claim_daily() -> void:
	if daily_left() > 0.0:
		return
	var r := net_rates()
	var g := maxf(500.0, float(r["gold"]) * 3600.0)
	S["res"]["gold"] += g
	S["ins"] += 20.0
	S["daily_at"] = Time.get_unix_time_from_system()
	S["stats"]["daily_n"] += 1
	float_text("+%s золота" % fmt(g))
	flash(0.1)
	update_ui()

func quest_state() -> int:   # 0 готово к отправке, 1 в пути, 2 ждёт награду, 3 отдых
	var now := Time.get_unix_time_from_system()
	if float(S["q_end"]) > now:
		return 1
	if float(S["q_end"]) > 0.0 and float(S["q_start"]) > 0.0 and S.get("q_open", false):
		return 2
	if float(S["q_start"]) + QUEST_CD > now:
		return 3
	return 0

func send_quest() -> void:
	if quest_state() != 0:
		return
	var now := Time.get_unix_time_from_system()
	S["q_start"] = now
	S["q_end"] = now + QUEST_T
	S["q_open"] = true
	update_ui()

func claim_quest() -> void:
	if quest_state() != 2:
		return
	var r := net_rates()
	var gold := maxf(120.0, float(r["gold"]) * 1200.0)
	S["res"]["gold"] += gold
	S["res"]["grain"] += maxf(60.0, float(r["grain"]) * 1200.0)
	S["res"]["iron"] += maxf(10.0, float(r["iron"]) * 1200.0)
	S["ins"] += 6.0
	S["q_open"] = false
	S["stats"]["quest_n"] += 1
	float_text("Поручение: +%s золота" % fmt(gold))
	update_ui()

func trans_ready() -> bool:
	return int(S["lv"]["trade"]) >= 25

func trans_gain() -> int:
	return 1 + (int(S["lv"]["trade"]) - 25) / 5

func do_trans() -> void:
	if not trans_ready():
		toast("Нужна Торговля 25 уровня")
		return
	var gain := trans_gain()
	var base := new_state()
	for id in SKILLS:
		S["lv"][id] = base["lv"][id]
		S["xp"][id] = float(S["xp"].get(id, 0.0)) * 0.25     # сохраняется 25% опыта
	S["res"] = base["res"]
	S["bld"] = base["bld"]
	S["owned"] = base["owned"]
	S["marches"] = []
	S["active"] = "trade"
	S["second"] = ""
	S["stars"] += gain
	S["trans"] += 1
	float_text("Трансценденция: +%d ★" % gain)
	flash(0.3)
	save_game()
	refresh_all()
	show_page(0)

func export_save() -> void:
	save_game()
	DisplayServer.clipboard_set(Marshalls.utf8_to_base64(JSON.stringify(S)))
	toast("Сохранение скопировано")

func import_save() -> void:
	var t := DisplayServer.clipboard_get()
	var raw := Marshalls.base64_to_utf8(t.strip_edges())
	var data = JSON.parse_string(raw)
	if not (data is Dictionary) or not data.has("res") or not data.has("lv"):
		toast("В буфере нет сохранения")
		return
	var base := new_state()
	for k in base:
		if data.has(k):
			if base[k] is Dictionary:
				for kk in data[k]:
					base[k][kk] = data[k][kk]
			else:
				base[k] = data[k]
	S = base
	save_game()
	refresh_all()
	toast("Сохранение загружено")

func build_orders() -> Control:
	var v := vbox(9)
	v.add_child(sub_header("Поручения", "ic_compass"))
	v.add_child(section("Дар дня"))
	var p := box(PAPER, INK, 2, 8)
	var h := hbox(10)
	p.add_child(h)
	h.add_child(icon_tile("ic_gift", 50))
	var c := vbox(1)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(lbl("Дар казны", 16, true))
	var d := lbl("Золото за час дохода и очки озарения. Раз в 16 часов.", 12, false, MUT, true)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.add_child(d)
	h.add_child(c)
	var b := box(PAPER, INK, 2, 8)
	b.custom_minimum_size = Vector2(88, 0)
	var bl := lbl("", 13, true)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(bl)
	tappable(b, claim_daily)
	h.add_child(b)
	stat_lbls["d_b"] = b
	stat_lbls["d_l"] = bl
	v.add_child(p)
	v.add_child(section("Экспедиция"))
	var q := box(PAPER, INK, 2, 8)
	var qh := hbox(10)
	q.add_child(qh)
	qh.add_child(icon_tile("ic_compass", 50))
	var qc := vbox(1)
	qc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	qc.add_child(lbl("Разведка границ", 16, true))
	var qd := lbl("10 минут в пути, затем зерно, железо и золото. Новая — через 90 минут.", 12, false, MUT, true)
	qd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	qc.add_child(qd)
	qh.add_child(qc)
	var qb := box(PAPER, INK, 2, 8)
	qb.custom_minimum_size = Vector2(88, 0)
	var ql := lbl("", 13, true)
	ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qb.add_child(ql)
	tappable(qb, func() -> void:
		if quest_state() == 0:
			send_quest()
		else:
			claim_quest())
	qh.add_child(qb)
	stat_lbls["q_b"] = qb
	stat_lbls["q_l"] = ql
	v.add_child(q)
	return scroll_page(v)

func build_trans() -> Control:
	var v := vbox(9)
	v.add_child(sub_header("Трансценденция", "ic_star"))
	var card := box(INK, INK, 0, 12)
	var cv := vbox(3)
	card.add_child(cv)
	var l1 := lbl("Звёзды", 14, false, PAPER)
	cv.add_child(l1)
	var l2 := lbl("", 32, true, PAPER)
	cv.add_child(l2)
	var l3 := lbl("", 12, false, PAPER, true)
	l3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cv.add_child(l3)
	stat_lbls["t2"] = l2
	stat_lbls["t3"] = l3
	v.add_child(card)
	var n := lbl("Каждая звезда даёт +10% к опыту и добыче навсегда. Вознесение сбрасывает уровни, ресурсы, постройки и завоёванные земли. Остаются: озарения, достижения, слава и 25% накопленного опыта.", 13, false, MUT, true)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(n)
	var b := box(PAPER, INK, 2, 12)
	var bl := lbl("", 16, true)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(bl)
	tappable(b, do_trans_confirm)
	stat_lbls["t_b"] = b
	stat_lbls["t_l"] = bl
	v.add_child(b)
	return scroll_page(v)

var trans_armed := false
func do_trans_confirm() -> void:
	if not trans_ready():
		toast("Нужна Торговля 25 уровня")
		return
	if not trans_armed:
		trans_armed = true
		toast("Нажмите ещё раз для вознесения")
		get_tree().create_timer(3.0).timeout.connect(func() -> void: trans_armed = false)
		return
	trans_armed = false
	do_trans()

func refresh_extra() -> void:
	if cur_page == 8:
		var dl := daily_left()
		(stat_lbls["d_l"] as Label).text = "Забрать" if dl <= 0.0 else fmt_time(dl)
		(stat_lbls["d_b"] as PanelContainer).add_theme_stylebox_override("panel", sbox(RED if dl <= 0.0 else Color(0, 0, 0, 0), RED if dl <= 0.0 else MUT, 2, 8))
		(stat_lbls["d_l"] as Label).add_theme_color_override("font_color", PAPER if dl <= 0.0 else MUT)
		var qs := quest_state()
		var now := Time.get_unix_time_from_system()
		var txt := "Отправить"
		if qs == 1:
			txt = fmt_time(float(S["q_end"]) - now)
		elif qs == 2:
			txt = "Забрать"
		elif qs == 3:
			txt = fmt_time(float(S["q_start"]) + QUEST_CD - now)
		(stat_lbls["q_l"] as Label).text = txt
		var hot := qs == 2
		(stat_lbls["q_b"] as PanelContainer).add_theme_stylebox_override("panel", sbox(RED if hot else (INK if qs == 0 else Color(0, 0, 0, 0)), RED if hot else (INK if qs == 0 else MUT), 2, 8))
		(stat_lbls["q_l"] as Label).add_theme_color_override("font_color", PAPER if (hot or qs == 0) else MUT)
	elif cur_page == 9:
		(stat_lbls["t2"] as Label).text = "%d ★" % S["stars"]
		(stat_lbls["t3"] as Label).text = "Бонус +%d%% · вознесений: %d" % [int(S["stars"]) * 10, S["trans"]]
		var ok := trans_ready()
		(stat_lbls["t_l"] as Label).text = ("Вознестись: +%d ★" % trans_gain()) if ok else "Нужна Торговля 25 ур. (сейчас %d)" % S["lv"]["trade"]
		(stat_lbls["t_b"] as PanelContainer).add_theme_stylebox_override("panel", sbox(RED if ok else Color(0, 0, 0, 0), RED if ok else MUT, 2, 12))
		(stat_lbls["t_l"] as Label).add_theme_color_override("font_color", PAPER if ok else MUT)

# ---------- Эффекты
func ensure_fx() -> void:
	if fx == null:
		fx = Control.new()
		fx.set_anchors_preset(Control.PRESET_FULL_RECT)
		fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fx)

func flash(a := 0.16) -> void:
	ensure_fx()
	var r := ColorRect.new()
	r.color = Color(INK.r, INK.g, INK.b, 0.0)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.add_child(r)
	var tw := create_tween()
	tw.tween_property(r, "color:a", a, 0.08)
	tw.tween_property(r, "color:a", 0.0, 0.35)
	tw.tween_callback(r.queue_free)

func float_text(t: String) -> void:
	ensure_fx()
	var l := lbl(t, 20, true, RED)
	l.add_theme_color_override("font_outline_color", PAPER)
	l.add_theme_constant_override("outline_size", 6)
	var vp := get_viewport_rect().size
	l.position = Vector2(vp.x * 0.5 - 90.0, vp.y * 0.42)
	l.custom_minimum_size = Vector2(180, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fx.add_child(l)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 70.0, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 1.1).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)

func pop(c: Control) -> void:
	c.pivot_offset = c.size / 2.0
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2(1.04, 1.04), 0.08)
	tw.tween_property(c, "scale", Vector2.ONE, 0.12)

# ---------- Страницы: Эпифании / Достижения / Книга учёта
func sub_header(title: String, icon: String) -> Control:
	var v := vbox(3)
	var h := hbox(8)
	if icon != "":
		h.add_child(img(icon, 40))
	var a := lbl(title, 26, true, INK)
	a.add_theme_font_override("font", f_fraktur)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(a)
	var back := box(PAPER, INK, 2, 6)
	back.add_child(lbl("Назад", 14, true))
	tappable(back, show_page.bind(0))
	h.add_child(back)
	v.add_child(h)
	v.add_child(rule())
	return v

func build_epiphany() -> Control:
	var v := vbox(9)
	v.add_child(sub_header("Эпифании", ""))
	var card := box(INK, INK, 0, 10)
	var h := hbox(12)
	h.add_child(img("ic_insight_inv", 56))
	var col := vbox(1)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(lbl("Очки озарения", 14, false, PAPER))
	ins_lbl = lbl("0", 32, true, PAPER)
	col.add_child(ins_lbl)
	ins_rate_lbl = lbl("", 12, false, PAPER, true)
	col.add_child(ins_rate_lbl)
	h.add_child(col)
	card.add_child(h)
	v.add_child(card)
	v.add_child(section("Озарения"))
	for id in EPI_ORDER:
		var d: Dictionary = EPI[id]
		var p := box(PAPER, INK, 2, 7)
		var row := hbox(10)
		p.add_child(row)
		row.add_child(icon_tile(d["ic"], 46))
		var c2 := vbox(0)
		c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var t := lbl("", 15, true)
		c2.add_child(t)
		var e := lbl(d["d"], 12, false, MUT, true)
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c2.add_child(e)
		row.add_child(c2)
		var b := box(PAPER, INK, 2, 8)
		b.custom_minimum_size = Vector2(62, 0)
		var bl := lbl("", 14, true)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(bl)
		tappable(b, buy_epi.bind(id))
		row.add_child(b)
		epi_ui[id] = {"t": t, "b": b, "bl": bl, "p": p}
		v.add_child(p)
	var n := lbl("Цена растёт ×1,12 за каждую покупку, а когда вырастет в 2 000 раз — дальше плавно. Озарения сохраняются навсегда.", 12, false, MUT, true)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(n)
	return scroll_page(v)

func build_ach() -> Control:
	var v := vbox(9)
	v.add_child(sub_header("Достижения", "ic_laurel"))
	ach_cnt = lbl("", 15, true)
	v.add_child(ach_cnt)
	for a in ACH:
		var p := box(PAPER, INK, 2, 7)
		var row := hbox(10)
		p.add_child(row)
		var tile := icon_tile(a["ic"], 46)
		row.add_child(tile)
		var c2 := vbox(2)
		c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var t := lbl(a["n"], 15, true)
		c2.add_child(t)
		var e := lbl(a["d"], 12, false, MUT, true)
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c2.add_child(e)
		var bar := HBarS.new()
		bar.custom_minimum_size = Vector2(0, 10)
		c2.add_child(bar)
		row.add_child(c2)
		var b := box(PAPER, INK, 2, 8)
		b.custom_minimum_size = Vector2(76, 0)
		var bl := lbl("", 13, true)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(bl)
		tappable(b, claim_ach.bind(a["id"]))
		row.add_child(b)
		ach_ui[a["id"]] = {"t": t, "e": e, "bar": bar, "b": b, "bl": bl, "p": p}
		v.add_child(p)
	return scroll_page(v)

func build_stats() -> Control:
	var v := vbox(9)
	v.add_child(sub_header("Книга учёта", "ic_ledger"))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	for k in [["play", "Время игры"], ["off", "Офлайн"], ["marches", "Походы"], ["epi", "Озарений"]]:
		var p := box(PAPER, INK, 2, 7)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c := vbox(0)
		c.add_child(lbl(k[1], 12, false, MUT, true))
		var l := lbl("", 17, true)
		c.add_child(l)
		stat_lbls[k[0]] = l
		p.add_child(c)
		g.add_child(p)
	v.add_child(g)
	v.add_child(section("Золото за 7 дней"))
	var bp := box(PAPER, INK, 2, 8)
	var bv := vbox(2)
	stat_bars = BarsS.new()
	bv.add_child(stat_bars)
	var dr := HBoxContainer.new()
	dr.add_theme_constant_override("separation", 0)
	for i in 7:
		var l := lbl("", 12)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dr.add_child(l)
		stat_days.append(l)
	bv.add_child(dr)
	bp.add_child(bv)
	v.add_child(bp)
	v.add_child(section("Доход в час"))
	for k in RES:
		var row := hbox(6)
		row.add_child(img(RES_ICON[k], 24))
		row.add_child(lbl(RES_NAME[k], 15))
		row.add_child(DotsS.new())
		var l := lbl("", 15, true)
		stat_rates[k] = l
		row.add_child(l)
		v.add_child(row)
	var rec := lbl("", 12, false, MUT, true)
	rec.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stat_lbls["rec"] = rec
	v.add_child(rec)
	return scroll_page(v)

func refresh_sub() -> void:
	if cur_page == 5:
		ins_lbl.text = fmt(S["ins"])
		ins_rate_lbl.text = "+%s в минуту, растёт с уровнем героя" % fmt1(ins_rate())
		for id in EPI_ORDER:
			var u: Dictionary = epi_ui[id]
			var c := epi_cost(id)
			(u["t"] as Label).text = "%s · %d" % [EPI[id]["n"], S["epi"][id]]
			(u["bl"] as Label).text = fmt(c)
			var ok: bool = float(S["ins"]) >= c
			(u["b"] as PanelContainer).add_theme_stylebox_override("panel", sbox(PAPER if ok else Color(0, 0, 0, 0), INK if ok else MUT, 2, 8))
			(u["bl"] as Label).add_theme_color_override("font_color", INK if ok else MUT)
	elif cur_page == 6:
		var done := 0
		for a in ACH:
			var id: String = a["id"]
			var st := int(S["ach"].get(id, 0))
			var u: Dictionary = ach_ui[id]
			var pr := ach_progress(id)
			var goal: float = a["goal"]
			if st == 2:
				done += 1
			var hidden: bool = id == "off" and st == 0 and pr <= 0.0
			(u["t"] as Label).text = "???" if hidden else String(a["n"])
			(u["bar"] as Control).set_value(1.0 if st > 0 else pr / goal)
			var bp: PanelContainer = u["b"]
			var bl: Label = u["bl"]
			if st == 2:
				bl.text = "Получено"
				bp.add_theme_stylebox_override("panel", sbox(INK, INK, 2, 8))
				bl.add_theme_color_override("font_color", PAPER)
			elif st == 1:
				bl.text = "Забрать"
				bp.add_theme_stylebox_override("panel", sbox(RED, RED, 2, 8))
				bl.add_theme_color_override("font_color", PAPER)
			else:
				var pv := minf(pr, goal)
				bl.text = "%s / %s" % [fmt(pv), fmt(goal)] if id != "night" and id != "off" else "%d%%" % int(100.0 * pv / goal)
				bp.add_theme_stylebox_override("panel", sbox(Color(0, 0, 0, 0), MUT, 2, 8))
				bl.add_theme_color_override("font_color", MUT)
		ach_cnt.text = "Получено: %d из %d" % [done, ACH.size()]
	elif cur_page == 7:
		var st: Dictionary = S["stats"]
		(stat_lbls["play"] as Label).text = fmt_time(float(st["play"]))
		(stat_lbls["off"] as Label).text = fmt_time(float(st["off"]))
		(stat_lbls["marches"] as Label).text = "%d побед · %d пораж." % [st["won"], st["lost"]]
		(stat_lbls["epi"] as Label).text = str(epi_total())
		stat_bars.set_vals(st["hist"])
		var wd := ["Вс", "Пн", "Вт", "Ср", "Чт", "Пт", "Сб"]
		var now := Time.get_unix_time_from_system() + 18000.0
		for i in 7:
			var dd := Time.get_datetime_dict_from_unix_time(int(now - float(6 - i) * 86400.0))
			(stat_days[i] as Label).text = wd[dd["weekday"]]
		var r := net_rates()
		for k in RES:
			(stat_rates[k] as Label).text = fmt_rate(r[k] * 3600.0).replace("/с", "/ч")
		(stat_lbls["rec"] as Label).text = "Рекорд оффлайна: %s." % fmt_time(float(st["best_off"]))

# ---------- Настройки
func chips_row(key: String, opts: Array) -> Control:
	var h := hbox(6)
	var items: Array = []
	for o in opts:
		var p := box(PAPER, INK, 2, 7)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var l := lbl(o[0], 14, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(l)
		tappable(p, set_cfg.bind(key, o[1]))
		h.add_child(p)
		items.append({"p": p, "l": l, "v": o[1]})
	cfg_ui[key] = items
	return h

func set_cfg(key: String, v) -> void:
	S["cfg"][key] = v
	apply_cfg()
	update_ui()

func opt_block(title: String, sub: String, key: String, opts: Array) -> Control:
	var v := vbox(5)
	v.add_child(lbl(title, 16, true))
	if sub != "":
		var s2 := lbl(sub, 12, false, MUT, true)
		s2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(s2)
	v.add_child(chips_row(key, opts))
	return v

func action_chip(text: String, cb: Callable) -> Control:
	var p := box(PAPER, INK, 2, 10)
	var l := lbl(text, 15, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	tappable(p, cb)
	p.set_meta("l", l)
	return p

func reset_game() -> void:
	if not reset_armed:
		reset_armed = true
		(reset_chip.get_meta("l") as Label).text = "Точно сбросить? Нажмите ещё раз"
		get_tree().create_timer(3.0).timeout.connect(func() -> void:
			reset_armed = false
			(reset_chip.get_meta("l") as Label).text = "Сбросить прогресс")
		return
	var cfg: Dictionary = S["cfg"].duplicate()
	S = new_state()
	S["cfg"] = cfg
	stalled.clear()
	reset_armed = false
	(reset_chip.get_meta("l") as Label).text = "Сбросить прогресс"
	save_game()
	refresh_all()
	toast("Прогресс сброшен")

func build_settings() -> Control:
	var v := vbox(12)
	var head := hbox(6)
	var t := lbl("Настройки", 24, true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var back := box(PAPER, INK, 2, 6)
	back.add_child(lbl("Назад", 14, true))
	tappable(back, show_page.bind(0))
	head.add_child(back)
	v.add_child(head)
	v.add_child(rule())
	v.add_child(section("Графика"))
	v.add_child(opt_block("Масштаб интерфейса", "Крупнее — удобнее на маленьких экранах.", "scale", [["85%", 0.85], ["100%", 1.0], ["115%", 1.15]]))
	v.add_child(opt_block("Частота кадров", "30 кадров экономят батарею — игре больше не нужно.", "fps", [["30", 30], ["60", 60]]))
	v.add_child(section("Сообщения"))
	v.add_child(opt_block("Всплывающие сообщения", "Уровни, победы и поражения в походах.", "toasts", [["Вкл", true], ["Выкл", false]]))
	v.add_child(opt_block("Отчёт после отсутствия", "Что накопилось, пока вас не было.", "report", [["Вкл", true], ["Выкл", false]]))
	v.add_child(section("Данные"))
	v.add_child(action_chip("Сохранить сейчас", func() -> void:
		save_game()
		toast("Сохранено")))
	v.add_child(action_chip("Скопировать сохранение", export_save))
	v.add_child(action_chip("Загрузить из буфера обмена", import_save))
	reset_chip = action_chip("Сбросить прогресс", reset_game)
	v.add_child(reset_chip)
	var info := lbl("Medieval Idle 1.4 · Godot 4.4\nГрафика сжата под экраны HD+ (720×1600): игра легче и быстрее грузится. Прогресс сохраняется сам каждые 5 секунд.", 12, false, MUT, true)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(info)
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
	var pg := pages[i] as Control
	pg.modulate.a = 0.0
	create_tween().tween_property(pg, "modulate:a", 1.0, 0.18)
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
		ach_t += 0.2
		if ach_t >= 1.0:
			ach_t = 0.0
			check_ach()
		update_ui()
	if save_t >= 5.0:
		save_t = 0.0
		save_game()

func refresh_all() -> void:
	update_ui()
	refresh_map()

func update_ui() -> void:
	refresh_sub()
	refresh_extra()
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
		(su["lbls"][2] as Label).text = skill_effect(id)
		(su["bar"] as Control).set_value(float(S["xp"].get(id, 0.0)) / xp_need(id))
		(su["bar"] as Control).set_alt(on)
		(su["panel"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if on else PAPER, INK, 3 if is_s else 2, 6))
		(su["lbls"][0] as Label).add_theme_color_override("font_color", PAPER if on else INK)
		(su["lbls"][1] as Label).add_theme_color_override("font_color", PAPER if on else INK)
		(su["lbls"][2] as Label).add_theme_color_override("font_color", PAPER if on else MUT)
		(su["chip_l"] as Label).text = "Идёт" if is_a else ("Связь" if is_s else ("Фон" if SKILLS[id]["kind"] == "res" else "Начать"))
		(su["chip_l"] as Label).add_theme_color_override("font_color", PAPER if on else INK)
		(su["chip"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if on else PAPER, PAPER if on else INK, 2, 6))
		(su["link"] as Control).visible = link_open() and not is_a
		(su["link_l"] as Label).text = "снять" if is_s else "связь"
	for m in market_ui:
		var ok2: bool = S["res"][m["give"]] >= m["n"]
		var gm: float = sale_mult() if m["get"] == "gold" else 1.0
		(m["lbls"][1] as Label).text = "получите %s %s" % [fmt(m["gn"] * gm), RES_GEN[m["get"]]]
		(m["panel"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if ok2 else PAPER, INK, 2, 8))
		(m["icons"][0] as TextureRect).texture = tex(RES_ICON[m["give"]] + ("_inv" if ok2 else ""))
		(m["icons"][1] as TextureRect).texture = tex(RES_ICON[m["get"]] + ("_inv" if ok2 else ""))
		(m["lbls"][0] as Label).add_theme_color_override("font_color", PAPER if ok2 else INK)
		(m["lbls"][1] as Label).add_theme_color_override("font_color", PAPER if ok2 else MUT)
	for key in cfg_ui:
		for it in cfg_ui[key]:
			var on2: bool = S["cfg"][key] == it["v"]
			(it["p"] as PanelContainer).add_theme_stylebox_override("panel", sbox(INK if on2 else PAPER, INK, 2, 7))
			(it["l"] as Label).add_theme_color_override("font_color", PAPER if on2 else INK)
	if cur_page == 2:
		refresh_map()
