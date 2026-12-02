extends Node3D

const ROAD_W := 14.0
const SW_W := 3.0
var LEN := 700.0

var car: Node3D
var cam: Camera3D
var speed := 0.0
var yaw := 0.0
var steer := 0.0
var in_left := false
var in_right := false
var in_gas := false
var in_brake := false
var rng := RandomNumberGenerator.new()
var hud: Label
var wallet_l: Label
var area_l: Label
var status_l: Label
var req_l: Label
var offer_l: Label
var nm_l: Label
var pk_l: Label
var dr_l: Label
var st_l: Label
const PAX_NAMES := ["أحمد", "محمد", "منى", "سارة", "يوسف", "هدى", "كريم", "نور", "ياسمين", "عمر"]
var base_fare := 0
var offer := 0
var panel: PanelContainer
var wallet := 0
var trips_done := 0
var state := "wait"   # wait, offer, pickup, drop
var wait_t := 2.0
var pick_z := 0.0
var drop_z := 0.0
var fare := 0
var marker: MeshInstance3D
var fuel := 100.0
var damage := 0.0
var trip_damage := 0.0
var ratings: Array = []
var traffic: Array = []
var checkpoints: Array = []
var cp_done := {}
const NS_X := 170.0
var CROSS := [-190.0, -480.0]
var drop_x := 0.0
var trip_n := 0
var prev_pos := Vector3.ZERO
var lic_exp := 22
const LIC_FEE := 600
const LIC_DAYS := 20
var cp_stop := false
var cp_speeding := false
var cp_panel: PanelContainer
var cp_l: Label
var cp_b1: Button
var cp_b2: Button
var cp_phase := 0
var msg_t := 0.0
var fuel_l: Label
var dmg_l: Label
var msg_l: Label
var repair_b: Button
var broken := false
var sun: DirectionalLight3D
var env: Environment
var skym: ProceduralSkyMaterial
var tod := 0.35
var weather := 0
var weather_t := 40.0
var tod_l: Label
var head_l: SpotLight3D
var rain: CPUParticles3D
var day_only := false
var day := 1
var happiness := 70
var goal := 50000
var xp := 0
var ups := {}
var hub: Control
var rig: Node3D
var rig_pivot: Node3D
var rig_wheel: Node3D
var rig_hands: Array = []
var rig_arms: Array = []
var rig_speed: Label3D
var rig_needle_s: Node3D
var rig_needle_r: Node3D
var cockpit := false
var dash: ColorRect
var hub_content: Control
var hub_wallet: Label
var hub_tab := "garage"
var tab_btns := {}
var ctl_nodes: Array = []
var touches := {}
var wheel_idx := -1
var wheel_a0 := 0.0
var wheel_rot := 0.0
const WHEEL_LIM := 1.9
const GAS_RECT := Rect2(1070, 480, 190, 220)
const BRAKE_RECT := Rect2(880, 540, 160, 160)
var wheel_c := Vector2(190, 585)
const UP_T := {
	"engine": ["تيربو للموتور", "+12% سرعة قصوى"],
	"tires": ["إطارات رياضية", "+15% تسارع"],
	"ac": ["تكييف وراديو", "بقشيش أكتر من الركاب"],
	"tank": ["عدّاد توفير", "-30% استهلاك بنزين"],
}
const UPS := {
	"engine": {"name": "تيربو للموتور (+12% سرعة)", "price": 3000},
	"tires": {"name": "إطارات رياضية (+15% تسارع)", "price": 2000},
	"ac": {"name": "تكييف وراديو (بقشيش أكتر)", "price": 1500},
	"tank": {"name": "عدّاد توفير (-30% بنزين)", "price": 2500},
}
func _mult_speed() -> float:
	return 1.12 if ups.has("engine") else 1.0
func _mult_acc() -> float:
	return 1.15 if ups.has("tires") else 1.0
var level := 1
var streak5 := 0
var ach := {}
var save_t := 0.0
const SAVE_PATH := "user://cairo_save.cfg"
var fam_panel: PanelContainer
var fam_l: Label
var goal_b: ProgressBar
var goal_l: Label
const RENT := 100
const FOOD := 60
const CARS := {
	"q_taxi": {"name": "فيرونا تاكسي", "price": 15000, "top": 30.0, "acc": 11.0},
	"q_car": {"name": "لانوس سيدان", "price": 26000, "top": 33.0, "acc": 12.5},
	"q_car2": {"name": "بي إم دبليو", "price": 48000, "top": 36.0, "acc": 13.5},
	"q_sport": {"name": "عربية سبورت", "price": 85000, "top": 44.0, "acc": 17.0},
	"q_suv": {"name": "سيدان عائلية", "price": 62000, "top": 38.0, "acc": 14.0},
}
const CAR_ORDER := ["q_taxi", "q_car", "q_car2", "q_suv", "q_sport"]
var cars_owned := ["q_suv"]
var car_id := "q_suv"
var car_model: Node3D
var top_speed := 38.0
var accel := 14.0
var debt_left := 0
var debt_daily := 0
var gar_panel: PanelContainer
var gar_vb: VBoxContainer
var audio: AudioStreamPlayer
var apb: AudioStreamGeneratorPlayback
var eng_ph := 0.0
var horn_ph := 0.0
var horn_t := 0.0
var door_t := 0.0
var crash_t := 0.0
var siren_ph := 0.0
var siren_on := false
var ach_panel: PanelContainer
var ach_l: Label
const ACH_NAMES := {"t1": "أول رحلة", "t10": "10 رحلات", "t50": "50 رحلة", "s5": "5 رحلات بـ 5 نجوم", "car": "أول عربية جديدة", "w10k": "10000 جنيه في المحفظة"}
var radio_on := false
var radio_t := 0.0
var note_i := 0
var note_ph := 0.0
const SCALE := [293.66, 311.13, 369.99, 392.0, 440.0, 466.16, 554.37, 587.33]
const TUNE := [0, 2, 4, 3, 5, 4, 2, 1, 0, 2, 4, 7, 5, 4, 2, 0]
var pax: Node3D
var pax_shirt: StandardMaterial3D
var pick_side := 1.0
var pax_t := 0.0
const TRAFFIC_MODELS := ["q_taxi", "q_car", "q_car2", "q_sport"]

class WShield extends Control:
	var main: Node
	var drops: Array = []
	var wt := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(d: float) -> void:
		visible = main != null and main.cockpit and main.weather == 1
		if not visible:
			return
		wt += d
		if drops.size() < 90 and randf() < 0.9:
			drops.append([randf() * 1280.0, randf() * 480.0, 2.0 + randf() * 4.0, 0.0])
		var ang := _wang()
		var piv := Vector2(640.0, 720.0)
		var keep: Array = []
		for dr in drops:
			var p := Vector2(float(dr[0]), float(dr[1]))
			var a := (p - piv).angle()
			if abs(a - ang) < 0.07 and (p - piv).length() < 640.0:
				continue
			dr[3] = float(dr[3]) + d
			if float(dr[2]) > 4.5:
				dr[1] = float(dr[1]) + d * 18.0
			keep.append(dr)
		drops = keep
		queue_redraw()
	func _wang() -> float:
		var ph := fmod(wt * 1.1, 2.0)
		var k := ph if ph < 1.0 else 2.0 - ph
		return lerpf(-2.9, -0.25, k)
	func _draw() -> void:
		for dr in drops:
			var p := Vector2(float(dr[0]), float(dr[1]))
			var r: float = float(dr[2])
			draw_circle(p, r, Color(0.8, 0.88, 1.0, 0.28))
			draw_circle(p + Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color(1, 1, 1, 0.55))
		var ang := _wang()
		var piv := Vector2(640.0, 720.0)
		var tip := piv + Vector2(cos(ang), sin(ang)) * 600.0
		draw_line(piv, tip, Color(0.03, 0.03, 0.04, 0.95), 7.0)
		draw_line(piv + (tip - piv) * 0.25, tip, Color(0.12, 0.12, 0.14, 0.95), 4.0)

class MiniMap extends Control:
	var main: Node
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if main == null or main.car == null:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.05, 0.08, 0.8))
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.4, 0.42, 0.5, 0.9), false, 2.0)
		var mid := size.x / 2.0
		clip_contents = true
		var cz: float = main.car.position.z
		var cx: float = main.car.position.x
		var sc := 0.32
		var py := size.y * 0.72
		var rd := Color(0.5, 0.52, 0.58)
		var rw: float = float(main.ROAD_W) * sc
		var lenz: float = main.LEN
		var p0 := Vector2(mid + (0.0 - cx) * sc, py + (30.0 - cz) * sc)
		var p1 := Vector2(mid + (0.0 - cx) * sc, py + (-lenz - cz) * sc)
		draw_line(p0, p1, rd, rw)
		var c0: float = main.CROSS[0]
		var c1: float = main.CROSS[1]
		var nx: float = main.NS_X
		for zc in main.CROSS:
			var za: float = zc
			draw_line(Vector2(mid + (0.0 - cx) * sc, py + (za - cz) * sc), Vector2(mid + (nx - cx) * sc, py + (za - cz) * sc), rd, rw)
		draw_line(Vector2(mid + (nx - cx) * sc, py + (c0 - cz) * sc), Vector2(mid + (nx - cx) * sc, py + (c1 - cz) * sc), rd, rw)
		for cpz in main.checkpoints:
			var yc: float = py + (float(cpz) - cz) * sc
			draw_rect(Rect2(Vector2(mid + (0.0 - cx) * sc - 4, yc - 4), Vector2(8, 8)), Color(0.55, 0.3, 1.0))
		for t in main.traffic:
			var n: Node3D = t["n"]
			draw_circle(Vector2(mid + (n.position.x - cx) * sc, py + (n.position.z - cz) * sc), 2.5, Color(1.0, 0.35, 0.3))
		var has_t := false
		var tp := Vector2.ZERO
		if main.state == "pickup":
			tp = Vector2(0.0, main.pick_z)
			has_t = true
		elif main.state == "drop":
			tp = Vector2(main.drop_x, main.drop_z)
			has_t = true
		if has_t:
			var gp := Vector2(mid + (tp.x - cx) * sc, py + (tp.y - cz) * sc)
			gp = Vector2(clampf(gp.x, 10.0, size.x - 10.0), clampf(gp.y, 10.0, size.y - 10.0))
			draw_circle(gp, 6.0, Color(1.0, 0.85, 0.2))
			draw_arc(gp, 9.0, 0.0, TAU, 16, Color(1.0, 0.85, 0.2, 0.6), 2.0)
		draw_set_transform(Vector2(mid, py), -main.yaw, Vector2.ONE)
		draw_colored_polygon(PackedVector2Array([Vector2(0, -8), Vector2(5, 6), Vector2(-5, 6)]), Color(0.35, 0.75, 1.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
const AREAS := ["الزمالك", "وسط البلد", "جاردن سيتي", "مدينة نصر", "المعادي", "مصر الجديدة", "التجمع الخامس", "الدقي", "المهندسين", "6 أكتوبر", "العباسية", "شبرا"]

class Ico extends Control:
	var btn: Button
	var kind := ""
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var c := size / 2.0
		var w := Color(1, 1, 1, 0.95)
		if kind == "day":
			var col := Color(1.0, 0.82, 0.25)
			draw_circle(c, 9.0, col)
			for i in 8:
				var a := float(i) * TAU / 8.0
				draw_line(c + Vector2(cos(a), sin(a)) * 14.0, c + Vector2(cos(a), sin(a)) * 20.0, col, 3.0)
		elif kind == "radio":
			draw_rect(Rect2(c + Vector2(-16, -6), Vector2(9, 12)), w)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -6), c + Vector2(2, -15), c + Vector2(2, 15), c + Vector2(-8, 6)]), w)
			draw_arc(c + Vector2(2, 0), 8.0, -0.9, 0.9, 12, w, 3.0)
			draw_arc(c + Vector2(2, 0), 15.0, -0.9, 0.9, 12, w, 3.0)
		elif kind == "menu":
			for i in 2:
				for j in 2:
					draw_rect(Rect2(c + Vector2(-16.0 + float(i) * 18.0, -16.0 + float(j) * 18.0), Vector2(14, 14)), w)
		else:
			draw_rect(Rect2(c + Vector2(-18, -10), Vector2(36, 24)), w, false, 3.0)
			draw_rect(Rect2(c + Vector2(-8, -16), Vector2(16, 6)), w)
			draw_circle(c + Vector2(0, 2), 7.0, w)

class Ctl extends Control:
	var main: Node
	var kind := ""
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if main == null:
			return
		if kind == "wheel":
			var c := size / 2.0
			var r: float = size.x / 2.0 - 25.0
			draw_circle(c, r + 14.0, Color(0, 0, 0, 0.28))
			draw_set_transform(c, main.wheel_rot, Vector2.ONE)
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 56, Color(0.1, 0.11, 0.14, 0.95), 24.0)
			draw_arc(Vector2.ZERO, r + 8.0, 0.0, TAU, 56, Color(0.45, 0.48, 0.55, 0.9), 3.0)
			draw_arc(Vector2.ZERO, r - 8.0, 0.0, TAU, 56, Color(0.3, 0.32, 0.38, 0.9), 2.0)
			var sp := Color(0.14, 0.15, 0.19, 0.95)
			draw_line(Vector2.ZERO, Vector2(-r, 0), sp, 15.0)
			draw_line(Vector2.ZERO, Vector2(r, 0), sp, 15.0)
			draw_line(Vector2.ZERO, Vector2(0, r), sp, 15.0)
			draw_circle(Vector2.ZERO, 32.0, Color(0.18, 0.2, 0.26))
			draw_arc(Vector2.ZERO, 32.0, 0.0, TAU, 24, Color(0.55, 0.58, 0.65), 3.0)
			draw_rect(Rect2(-7, -r - 12, 14, 24), Color(1.0, 0.78, 0.2))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			var held: bool = main.touches.values().has(kind) or (kind == "gas" and main.in_gas)
			var sb := StyleBoxFlat.new()
			var base := Color(0.16, 0.17, 0.2)
			var off := 0.0
			if held:
				base = base.lightened(0.15)
				off = 6.0
			sb.bg_color = base
			sb.border_color = Color(0.6, 0.62, 0.68) if kind == "gas" else Color(0.85, 0.3, 0.28)
			sb.set_border_width_all(4)
			sb.set_corner_radius_all(18)
			var rr := Rect2(Vector2(0, off), size - Vector2(0, off))
			draw_style_box(sb, rr)
			var n := 6 if kind == "gas" else 4
			for i in n:
				var y: float = rr.position.y + 22.0 + float(i) * (rr.size.y - 44.0) / float(n - 1)
				draw_line(Vector2(18, y), Vector2(size.x - 18, y), Color(0.55, 0.57, 0.62, 0.8), 6.0)
			var lbl := "GAS" if kind == "gas" else "BRAKE"
			draw_string(ThemeDB.fallback_font, Vector2(0, rr.position.y - 6.0), lbl, HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color(1, 1, 1, 0.8))

func _ready() -> void:
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	get_viewport().msaa_3d = Viewport.MSAA_4X
	get_viewport().scaling_3d_scale = 1.0
	if OS.get_cmdline_user_args().has("shot"):
		LEN = 260.0
		CROSS = [-60.0, -200.0]
		RenderingServer.directional_shadow_atlas_set_size(1024, true)
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	print("t0 ", Time.get_ticks_msec())
	rng.seed = 7
	_env()
	_ground()
	_buildings()
	_side_streets()
	_car()
	_mk_marker()
	_ui()
	_traffic_init()
	_xp_init()
	_tl_build()
	_xt_init()
	_checkpoints_init()
	_lamps()
	_clutter()
	_landmarks()
	_crosswalks()
	_peds_init()
	_weather_nodes()
	_mk_pax()
	_audio_init()
	_style_hud()
	_build_rig()
	if not OS.get_cmdline_user_args().has("shot"):
		_load_game()
	print("ready ", Time.get_ticks_msec())
	if OS.get_cmdline_user_args().has("shot"):
		_shot_setup()

func _env() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	skym = ProceduralSkyMaterial.new()
	skym.sky_top_color = Color(0.16, 0.38, 0.8)
	skym.sky_horizon_color = Color(0.72, 0.84, 0.95)
	skym.ground_horizon_color = Color(0.72, 0.8, 0.88)
	skym.ground_bottom_color = Color(0.35, 0.35, 0.36)
	skym.sun_angle_max = 25.0
	sky.sky_material = skym
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.84, 0.88)
	env.ambient_light_energy = 0.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.82, 0.92)
	env.fog_density = 0.0026
	env.fog_sky_affect = 0.6
	env.fog_aerial_perspective = 0.4
	env.ssao_enabled = true
	env.ssao_radius = 2.0
	env.ssao_intensity = 2.5
	env.ssil_enabled = false
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.95
	env.adjustment_contrast = 1.12
	env.adjustment_brightness = 0.97
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 62, 0)
	sun.light_energy = 1.7
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 180.0
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.0
	add_child(sun)

var lamp_glows: Array = []
func _lamps() -> void:
	var pole_m := StandardMaterial3D.new()
	pole_m.albedo_color = Color(0.25, 0.26, 0.28)
	pole_m.roughness = 0.6
	var head_m := StandardMaterial3D.new()
	head_m.albedo_color = Color(1.0, 0.85, 0.55)
	head_m.emission_enabled = true
	head_m.emission = Color(1.0, 0.8, 0.5)
	head_m.emission_energy_multiplier = 4.0
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.85, 0.55, 0.55))
	grad.set_color(1, Color(1, 0.8, 0.5, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128
	gt.height = 128
	grad.set_color(0, Color(1, 0.85, 0.55, 0.75))
	var pool_m := StandardMaterial3D.new()
	pool_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pool_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pool_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pool_m.albedo_texture = gt
	var zz := 60.0
	var i := 0
	while zz > -LEN:
		var side := 1.0 if i % 2 == 0 else -1.0
		var root := Node3D.new()
		root.position = Vector3(side * (ROAD_W / 2 + 1.2), 0, zz)
		var pole := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.09
		pm.bottom_radius = 0.12
		pm.height = 6.4
		pm.material = pole_m
		pole.mesh = pm
		pole.position.y = 3.2
		root.add_child(pole)
		var arm := MeshInstance3D.new()
		var am := BoxMesh.new()
		am.size = Vector3(1.6, 0.12, 0.12)
		am.material = pole_m
		arm.mesh = am
		arm.position = Vector3(-side * 0.7, 6.3, 0)
		root.add_child(arm)
		var head := MeshInstance3D.new()
		var hm := BoxMesh.new()
		hm.size = Vector3(0.7, 0.16, 0.3)
		hm.material = head_m
		head.mesh = hm
		head.position = Vector3(-side * 1.35, 6.2, 0)
		root.add_child(head)
		var pool := MeshInstance3D.new()
		var pl := PlaneMesh.new()
		pl.size = Vector2(12, 12)
		pl.material = pool_m
		pool.mesh = pl
		pool.position = Vector3(-side * 1.6, 0.03, 0)
		pool.visible = false
		root.add_child(pool)
		lamp_glows.append(pool)
		if i % 3 == 0:
			var om := OmniLight3D.new()
			om.position = Vector3(-side * 1.35, 6.0, 0)
			om.light_color = Color(1.0, 0.82, 0.55)
			om.light_energy = 1.4
			om.omni_range = 14.0
			om.shadow_enabled = false
			om.visible = false
			root.add_child(om)
			lamp_glows.append(om)
		add_child(root)
		zz -= 55.0
		i += 1

var peds: Array = []
func _crosswalks() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.93, 0.93, 0.9)
	m.roughness = 0.8
	var zc := -40.0
	while zc > -LEN + 30.0:
		for k in 9:
			_plane(0.6, 3.2, Vector3(-ROAD_W / 2 + 1.0 + float(k) * 1.5, 0.014, zc), m)
		zc -= 150.0

const BUILD := "b37"
const PPL := ["mm_casual_2", "mm_casual_hoodie", "mm_suit", "mm_worker", "mm_farmer", "mw_casual", "mm_casual_2", "mw_casual", "mm_casual_hoodie"]

func _person(nm: String, anim: String) -> Node3D:
	var ps = load("res://assets/ppl/%s.glb" % nm)
	var n := Node3D.new()
	if ps == null:
		return n
	var m: Node3D = ps.instantiate()
	m.scale = Vector3(1.0, 1.0, 1.0)
	n.add_child(m)
	_tint_person(m)
	var ap := _find_ap(m)
	if ap != null:
		var an: Animation = ap.get_animation(anim)
		if an != null:
			an.loop_mode = Animation.LOOP_LINEAR
		ap.play(anim)
		ap.speed_scale = 0.9 + rng.randf() * 0.3
	return n

const SKINS := [Color(0.82, 0.6, 0.44), Color(0.7, 0.5, 0.35), Color(0.6, 0.42, 0.3), Color(0.88, 0.68, 0.52)]
const SHIRTS := [Color(0.85, 0.85, 0.82), Color(0.2, 0.35, 0.6), Color(0.65, 0.2, 0.2), Color(0.25, 0.5, 0.35), Color(0.85, 0.7, 0.3), Color(0.35, 0.3, 0.45), Color(0.9, 0.9, 0.9), Color(0.55, 0.4, 0.28)]

func _tint_person(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var skin: Color = SKINS[rng.randi() % SKINS.size()]
		var shirt: Color = SHIRTS[rng.randi() % SHIRTS.size()]
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i)
			if mat is StandardMaterial3D:
				var nm: String = mat.resource_name
				var m2 := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				if nm == "Skin" or nm == "Skin_Darker":
					m2.albedo_color = skin
				elif nm == "Hair" or nm == "Hair_Brown" or nm == "Hair_Blond":
					m2.albedo_color = Color(0.06, 0.045, 0.04)
				elif nm == "White" or nm == "LightBlue" or nm == "Purple" or nm == "Orange" or nm == "Red_Dark":
					m2.albedo_color = shirt
				mi.set_surface_override_material(i, m2)
	for c in n.get_children():
		_tint_person(c)

func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r != null:
			return r
	return null

func _peds_init() -> void:
	for i in 18:
		var n := _person(PPL[i % PPL.size()], "Walk")
		var side := 1.0 if i % 2 == 0 else -1.0
		n.position = Vector3(side * (ROAD_W / 2 + 1.6), 0.0, rng.randf_range(-LEN + 40.0, 60.0))
		add_child(n)
		peds.append({"n": n, "v": rng.randf_range(0.8, 1.3) * (1.0 if rng.randf() < 0.5 else -1.0), "t": rng.randf() * 6.0})

var xwalk: Array = []
var xp_busy := false

func _xp_init() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.93, 0.93, 0.9)
	mat.roughness = 0.8
	var i := 0
	for zc0 in CROSS:
		var zw: float = float(zc0) + 5.5
		for k in 9:
			_plane(0.6, 3.2, Vector3(-ROAD_W / 2 + 1.0 + float(k) * 1.5, 0.016, zw), mat)
		for j in 3:
			var n := _person(PPL[(i * 2 + 1) % PPL.size()], "Walk")
			var side := 1.0 if j % 2 == 0 else -1.0
			var sx := side * (ROAD_W / 2 + 1.2)
			n.position = Vector3(sx, 0.0, zw + (float(j) - 1.0) * 0.9)
			add_child(n)
			xwalk.append({"n": n, "sx": sx, "dir": -side, "state": 0, "z": zw})
			i += 1

func _xp_step(dt: float) -> void:
	xp_busy = false
	var ph := fmod(tl_t, 26.0)
	var red_started := ph >= 15.4
	for p in xwalk:
		var n: Node3D = p["n"]
		var st: int = p["state"]
		var sx: float = p["sx"]
		var dirx: float = p["dir"]
		if st == 0:
			n.rotation.y = 0.0
			if red_started and tl_state == 0 and randf() < 0.5 * dt * 3.0:
				p["state"] = 1
		elif st == 1:
			n.position.x += dirx * 1.9 * dt
			n.rotation.y = PI / 2.0 * dirx
			xp_busy = xp_busy or abs(n.position.x) < ROAD_W / 2 + 0.5
			if abs(n.position.x) > ROAD_W / 2 + 1.1 and sign(n.position.x) == sign(dirx):
				p["state"] = 0
				p["sx"] = n.position.x
				p["dir"] = -dirx
		var dz: float = abs(car.position.z - n.position.z)
		var dx: float = abs(car.position.x - n.position.x)
		if int(p["state"]) == 1 and dz < 2.4 and dx < 1.7 and abs(speed) > 2.0:
			wallet -= 800
			_crash(14.0)
			_say("صدمت مشاة! غرامة 800 جنيه")
			speed *= 0.2
			p["state"] = 0
			n.position.x = sx
			p["sx"] = sx
			if tl_state != 2:
				_pol_start()

func _peds_step(dt: float) -> void:
	for p in peds:
		var n: Node3D = p["n"]
		p["t"] = float(p["t"]) + dt
		n.position.z += float(p["v"]) * dt
		n.rotation.y = PI if float(p["v"]) < 0.0 else 0.0
		if n.position.z > 70.0:
			n.position.z = -LEN + 40.0
		elif n.position.z < -LEN + 30.0:
			n.position.z = 60.0

func _landmarks() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.82, 0.76, 0.62)
	stone.roughness = 0.8
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.9, 0.7, 0.2)
	gold.metallic = 0.8
	gold.roughness = 0.3
	gold.emission_enabled = true
	gold.emission = Color(0.9, 0.6, 0.1)
	gold.emission_energy_multiplier = 0.6
	var z := -100.0
	var k := 2
	while z > -LEN + 20.0:
		var side := 1.0 if k % 2 == 0 else -1.0
		var x: float = side * (ROAD_W / 2 + SW_W + 5.0)
		if k % 3 == 2:
			# street arch over the road
			for sx in [-1.0, 1.0]:
				var pil := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(1.4, 11.0, 1.4)
				bm.material = stone
				pil.mesh = bm
				pil.position = Vector3(sx * (ROAD_W / 2 + 0.8), 5.5, z)
				add_child(pil)
			var top := MeshInstance3D.new()
			var tm := BoxMesh.new()
			tm.size = Vector3(ROAD_W + 3.6, 1.6, 1.8)
			tm.material = stone
			top.mesh = tm
			top.position = Vector3(0, 11.2, z)
			add_child(top)
			var lab := Label3D.new()
			lab.text = AREAS[k % AREAS.size()]
			lab.font_size = 90
			lab.pixel_size = 0.012
			lab.modulate = Color(0.15, 0.1, 0.05)
			lab.position = Vector3(0, 11.2, z + 0.95)
			add_child(lab)
			var lab2 := lab.duplicate()
			lab2.position = Vector3(0, 11.2, z - 0.95)
			lab2.rotation_degrees.y = 180.0
			add_child(lab2)
		else:
			# minaret
			var sh := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.9
			cm.bottom_radius = 1.3
			cm.height = 26.0
			cm.material = stone
			sh.mesh = cm
			sh.position = Vector3(x, 13.0, z)
			add_child(sh)
			var bal := MeshInstance3D.new()
			var bc := CylinderMesh.new()
			bc.top_radius = 1.7
			bc.bottom_radius = 1.3
			bc.height = 0.8
			bc.material = stone
			bal.mesh = bc
			bal.position = Vector3(x, 22.0, z)
			add_child(bal)
			var cap := MeshInstance3D.new()
			var cc := CylinderMesh.new()
			cc.top_radius = 0.02
			cc.bottom_radius = 1.0
			cc.height = 3.4
			cc.material = gold
			cap.mesh = cc
			cap.position = Vector3(x, 27.7, z)
			add_child(cap)
		z -= 300.0
		k += 1

func _clutter() -> void:
	var cone_m := StandardMaterial3D.new()
	cone_m.albedo_color = Color(0.95, 0.35, 0.08)
	cone_m.roughness = 0.6
	var bag_m := StandardMaterial3D.new()
	bag_m.albedo_color = Color(0.12, 0.13, 0.15)
	bag_m.roughness = 0.95
	var box_m := StandardMaterial3D.new()
	box_m.albedo_color = Color(0.55, 0.42, 0.25)
	box_m.roughness = 0.9
	var cone_mesh := CylinderMesh.new()
	cone_mesh.top_radius = 0.03
	cone_mesh.bottom_radius = 0.22
	cone_mesh.height = 0.6
	cone_mesh.material = cone_m
	for i in 46:
		var kind := rng.randi_range(0, 2)
		var mi := MeshInstance3D.new()
		if kind == 0:
			mi.mesh = cone_mesh
			mi.position.y = 0.3
		elif kind == 1:
			var sm := SphereMesh.new()
			sm.radius = 0.35
			sm.height = 0.5
			sm.material = bag_m
			mi.mesh = sm
			mi.position.y = 0.22
			mi.scale = Vector3(1, 0.75, 1)
		else:
			var bm3 := BoxMesh.new()
			bm3.size = Vector3(0.5, 0.4, 0.45)
			bm3.material = box_m
			mi.mesh = bm3
			mi.position.y = 0.2
			mi.rotation_degrees.y = rng.randf_range(0.0, 90.0)
		var side2 := 1.0 if rng.randf() < 0.5 else -1.0
		var x := side2 * (ROAD_W / 2 + rng.randf_range(0.6, 2.4))
		if rng.randf() < 0.18:
			x = side2 * rng.randf_range(ROAD_W / 2 - 2.0, ROAD_W / 2 - 0.7)
		mi.position.x = x
		mi.position.z = rng.randf_range(-LEN + 40.0, 60.0)
		add_child(mi)

func _weather_nodes() -> void:
	head_l = SpotLight3D.new()
	head_l.position = Vector3(0, 1.1, -2.2)
	head_l.spot_range = 42.0
	head_l.spot_angle = 38.0
	head_l.light_energy = 9.0
	head_l.light_color = Color(1.0, 0.95, 0.8)
	head_l.shadow_enabled = false
	head_l.visible = false
	car.add_child(head_l)
	var tail := OmniLight3D.new()
	tail.position = Vector3(0, 1.0, 2.4)
	tail.light_color = Color(1.0, 0.12, 0.1)
	tail.light_energy = 1.4
	tail.omni_range = 5.5
	tail.visible = false
	tail.name = "tail_l"
	car.add_child(tail)
	rain = CPUParticles3D.new()
	rain.amount = 700
	rain.lifetime = 0.7
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(25, 1, 35)
	rain.direction = Vector3(0, -1, 0)
	rain.initial_velocity_min = 28.0
	rain.initial_velocity_max = 34.0
	rain.gravity = Vector3(0, -9.8, 0)
	rain.fixed_fps = 30
	var bm := BoxMesh.new()
	bm.size = Vector3(0.03, 0.55, 0.03)
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.75, 0.82, 0.95, 0.5)
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.material = rm
	rain.mesh = bm
	rain.position = Vector3(0, 14, -10)
	rain.emitting = false
	car.add_child(rain)

func _daynight(dt: float) -> void:
	var elev0: float = sin((tod - 0.25) * TAU)
	var spd := 1.0
	if elev0 < 0.0:
		spd = 2.4
	if day_only and elev0 < 0.15:
		spd = 8.0
	var old_tod := tod
	tod = fmod(tod + dt / 240.0 * spd, 1.0)
	if tod < old_tod:
		_new_day()
	weather_t -= dt
	if weather_t <= 0.0:
		weather_t = 50.0
		var w := rng.randi_range(0, 4)
		var nw := 0 if w <= 1 else (1 if w <= 3 else 2)
		if day_only and nw == 2:
			nw = 0
		if nw != weather:
			weather = nw
			_say(["الجو صاف دلوقتي", "المطر بدأ يشتّي!", "شبورة تقيلة، بالراحة"][weather])
	var elev: float = sin((tod - 0.25) * TAU)
	var dl := clampf(elev * 1.6 + 0.15, 0.0, 1.0)
	var dusk := clampf(1.0 - abs(elev - 0.05) * 2.4, 0.0, 1.0)
	sun.rotation_degrees = Vector3(-lerpf(8.0, 65.0, clampf(elev, 0.06, 1.0)), 62, 0)
	sun.light_energy = lerpf(0.7, 1.7, dl)
	sun.light_color = Color(1.0, 0.95, 0.85)
	if elev <= 0.0:
		sun.light_color = Color(0.6, 0.7, 0.95)
	sun.light_color = sun.light_color.lerp(Color(1.0, 0.55, 0.3), dusk * 0.85 * (1.0 if elev > -0.05 else 0.0))
	skym.sky_top_color = Color(0.16, 0.38, 0.8).lerp(Color(0.05, 0.08, 0.16), 1.0 - dl)
	skym.sky_horizon_color = Color(0.72, 0.84, 0.95).lerp(Color(0.12, 0.14, 0.24), 1.0 - dl)
	skym.sky_horizon_color = skym.sky_horizon_color.lerp(Color(1.0, 0.45, 0.18), dusk * 0.9 * (1.0 if elev > -0.08 else 0.0))
	skym.ground_horizon_color = Color(0.72, 0.8, 0.88).lerp(Color(0.07, 0.08, 0.14), 1.0 - dl)
	env.ambient_light_energy = lerpf(0.75, 0.6, dl)
	var wet: float = 1.0 if weather == 1 else 0.0
	for rm in road_mats:
		var rmm: StandardMaterial3D = rm
		rmm.roughness = lerpf(rmm.roughness, 0.22 if wet > 0.5 else 0.55, 0.02)
		rmm.metallic_specular = lerpf(rmm.metallic_specular, 1.0 if wet > 0.5 else 0.5, 0.02)
		rmm.albedo_color = rmm.albedo_color.lerp(Color(0.5, 0.5, 0.55) if wet > 0.5 else Color(0.8, 0.8, 0.82), 0.02)
	var fog_c: Color = Color(0.74, 0.82, 0.92).lerp(Color(0.1, 0.12, 0.18), 1.0 - dl)
	var w_eff := weather
	if day_only and w_eff == 2:
		w_eff = 0
	if w_eff == 2:
		fog_c = fog_c.lerp(Color(0.55, 0.58, 0.62), 0.6 * dl + 0.2)
	fog_c = fog_c.lerp(Color(1.0, 0.6, 0.38), dusk * 0.5)
	env.ambient_light_color = Color(0.82, 0.84, 0.88).lerp(Color(1.0, 0.7, 0.55), dusk * 0.5)
	env.glow_intensity = 0.5 + dusk * 0.5
	env.fog_light_color = fog_c
	env.fog_density = 0.0026 + (0.005 if w_eff == 1 else (0.022 if w_eff == 2 else 0.0))
	env.tonemap_exposure = lerpf(1.2, 1.0, dl)
	var night := dl < 0.35
	head_l.visible = night
	(car.get_node("tail_l") as OmniLight3D).visible = night
	for g in lamp_glows:
		g.visible = night
	for g2 in night_glows:
		g2.visible = night
	rain.emitting = w_eff == 1
	var hh := int(tod * 24.0) % 24
	tod_l.text = "%02d:00  %s" % [hh, ["صاف", "مطر", "شبورة"][w_eff]]

var _mc := {}
func _fix(n: Node) -> void:
	if OS.get_cmdline_user_args().has("nofix"):
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m is StandardMaterial3D:
				var d: StandardMaterial3D
				if _mc.has(m):
					d = _mc[m]
				else:
					d = (m as StandardMaterial3D).duplicate() as StandardMaterial3D
					d.vertex_color_use_as_albedo = false
					d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
					_mc[m] = d
				mi.set_surface_override_material(i, d)
	for c in n.get_children():
		_fix(c)

func _tex(p: String) -> Texture2D:
	return load(p) as Texture2D

func _plane(w: float, l: float, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, l)
	mi.mesh = pm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)

func _ground() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex("res://assets/tex/asphalt_02_diff.jpg")
	m.normal_enabled = true
	m.normal_texture = _tex("res://assets/tex/asphalt_02_nor_gl.jpg")
	m.roughness_texture = _tex("res://assets/tex/asphalt_02_rough.jpg")
	m.uv1_scale = Vector3(ROAD_W / 4.0, LEN / 4.0, 1)
	m.albedo_color = Color(0.8, 0.8, 0.82)
	m.roughness = 0.55
	m.metallic = 0.12
	m.metallic_specular = 0.7
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_plane(ROAD_W, LEN + 200, Vector3(0, 0, -LEN * 0.5 + 100), m)
	# lane markings
	var mk := StandardMaterial3D.new()
	mk.albedo_color = Color(0.95, 0.95, 0.9)
	mk.roughness = 0.7
	var y := StandardMaterial3D.new()
	y.albedo_color = Color(0.95, 0.75, 0.1)
	y.roughness = 0.7
	_plane(0.18, LEN + 200, Vector3(-0.2, 0.012, -LEN * 0.5 + 100), y)
	_plane(0.18, LEN + 200, Vector3(0.2, 0.012, -LEN * 0.5 + 100), y)
	var z := 90.0
	while z > -LEN:
		for sx in [-3.5, 3.5]:
			_plane(0.15, 3.0, Vector3(sx, 0.012, z), mk)
		z -= 6.0
	for sx in [-ROAD_W / 2 + 0.3, ROAD_W / 2 - 0.3]:
		_plane(0.15, LEN + 200, Vector3(sx, 0.012, -LEN * 0.5 + 100), mk)
	# sidewalks from kit
	var sw: PackedScene = load("res://assets/kit/Sidewalk_Straight_3m.gltf")
	var zz := 100.0
	while zz > -LEN:
		for s in [-1, 1]:
			if s > 0 and _in_gap(zz, 1.6):
				continue
			var n: Node3D = sw.instantiate()
			n.position = Vector3(s * (ROAD_W / 2 + 1.5), 0.0, zz)
			n.rotation_degrees.y = 90 if s > 0 else -90
			_fix(n)
			add_child(n)
		zz -= 3.0
	# earth behind
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.32, 0.3, 0.27)
	dm.roughness = 1.0
	_plane(700, LEN + 400, Vector3(150, -0.2, -LEN * 0.5), dm)

var night_glows: Array = []
var _signs := [
	["كشري التحرير", Color(0.75, 0.12, 0.1)],
	["صيدلية", Color(0.05, 0.5, 0.25)],
	["مقهى", Color(0.45, 0.25, 0.1)],
	["سوبر ماركت", Color(0.1, 0.35, 0.8)],
	["موبايل شوب", Color(0.6, 0.1, 0.6)],
	["فرن بلدي", Color(0.8, 0.55, 0.1)],
	["عصير قصب", Color(0.1, 0.6, 0.55)],
	["كوافير", Color(0.85, 0.4, 0.55)],
	["بقالة", Color(0.35, 0.55, 0.1)],
	["مطعم", Color(0.7, 0.2, 0.15)]]
var _awn_cols := [Color(0.8, 0.15, 0.12), Color(0.1, 0.45, 0.25), Color(0.12, 0.3, 0.75), Color(0.85, 0.65, 0.1), Color(0.5, 0.2, 0.5)]

func _buildings() -> void:
	var names := ["Building_Large_2", "Building_Medium_2_001", "Building_Small_1"]
	var ps: Array = []
	for n in names:
		ps.append(load("res://assets/kit/%s.gltf" % n))
	var widths := [20.6, 15.0, 12.5]
	# shared decor resources
	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3(4.5, 0.95, 0.22)
	var awn_mesh := BoxMesh.new()
	awn_mesh.size = Vector3(5.0, 0.1, 1.7)
	var shop_mesh := PlaneMesh.new()
	shop_mesh.size = Vector2(4.4, 2.2)
	var win_mesh := PlaneMesh.new()
	win_mesh.size = Vector2(0.95, 1.25)
	var slab_mesh := BoxMesh.new()
	slab_mesh.size = Vector3(2.6, 0.15, 1.1)
	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3(2.6, 0.7, 0.08)
	var slab_m := StandardMaterial3D.new()
	slab_m.albedo_color = Color(0.6, 0.58, 0.55)
	var shop_m := StandardMaterial3D.new()
	shop_m.albedo_color = Color(1.0, 0.85, 0.6)
	shop_m.emission_enabled = true
	shop_m.emission = Color(1.0, 0.8, 0.5)
	shop_m.emission_energy_multiplier = 2.5
	shop_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var win_m := StandardMaterial3D.new()
	win_m.albedo_color = Color(1.0, 0.9, 0.65)
	win_m.emission_enabled = true
	win_m.emission = Color(1.0, 0.85, 0.55)
	win_m.emission_energy_multiplier = 3.0
	win_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ac_ps: PackedScene = load("res://assets/kit/Prop_ACUnit.gltf")
	var sign_mats: Array = []
	var awn_mats: Array = []
	for s in _signs:
		var sm2 := StandardMaterial3D.new()
		var sc: Color = s[1]
		sm2.albedo_color = Color.from_hsv(sc.h, sc.s * 0.55, sc.v * 0.55)
		sm2.roughness = 0.6
		sm2.emission_enabled = true
		sm2.emission = sm2.albedo_color
		sm2.emission_energy_multiplier = 0.5
		sign_mats.append(sm2)
	for c in _awn_cols:
		var am2 := StandardMaterial3D.new()
		am2.albedo_color = Color.from_hsv(c.h, c.s * 0.6, c.v * 0.7)
		am2.roughness = 0.95
		awn_mats.append(am2)
	for side in [-1, 1]:
		var z := 90.0
		while z > -LEN:
			var i := rng.randi() % 3
			var w: float = widths[i]
			if side > 0:
				var adj := false
				for zc0 in CROSS:
					var zc: float = zc0
					if z <= zc + 8.0 and z > zc - 8.0:
						z = zc - 8.0
						adj = true
						break
					if z > zc + 8.0 and z - w < zc + 8.0:
						z -= 1.0
						adj = true
						break
				if adj:
					continue
			var b: Node3D = ps[i].instantiate()
			var cz := z - w * 0.5
			b.position = Vector3(side * (ROAD_W / 2 + SW_W), 0, cz)
			# facade faces +z in the model, depth toward -z
			b.rotation_degrees.y = 90 if side < 0 else -90
			b.scale = Vector3(1.0, rng.randf_range(0.85, 1.4), 1.0)
			_fix(b)
			add_child(b)
			# street-level decor at the facade line
			var fx: float = side * (ROAD_W / 2 + SW_W - 0.25)
			var ry: float = -90.0 if side > 0 else 90.0
			var zone := int(abs(cz) / 300.0)
			var si := (zone * 3 + rng.randi() % 4) % _signs.size()
			var sign := MeshInstance3D.new()
			sign.mesh = sign_mesh
			sign.material_override = sign_mats[si]
			sign.position = Vector3(fx, 3.6, cz)
			add_child(sign)
			var lab := Label3D.new()
			lab.text = _signs[si][0]
			lab.font_size = 64
			lab.pixel_size = 0.010
			lab.modulate = Color(0.95, 0.93, 0.85)
			lab.position = Vector3(fx - side * 0.25, 3.62, cz)
			lab.rotation_degrees.y = ry
			add_child(lab)
			var awn := MeshInstance3D.new()
			awn.mesh = awn_mesh
			awn.material_override = awn_mats[(zone + rng.randi() % 2) % awn_mats.size()]
			awn.position = Vector3(fx - side * 0.55, 2.75, cz)
			awn.rotation_degrees.z = side * 16.0
			add_child(awn)
			var shop := MeshInstance3D.new()
			shop.mesh = shop_mesh
			shop.material_override = shop_m
			shop.position = Vector3(fx, 1.35, cz)
			shop.rotation_degrees.y = ry
			add_child(shop)
			night_glows.append(shop)
			# lit windows upstairs
			for k in rng.randi_range(2, 4):
				var win := MeshInstance3D.new()
				win.mesh = win_mesh
				win.material_override = win_m
				win.position = Vector3(fx, rng.randf_range(5.0, 15.0), cz + rng.randf_range(-w * 0.35, w * 0.35))
				win.rotation_degrees.y = ry
				add_child(win)
				night_glows.append(win)
			# AC unit
			if ac_ps != null and rng.randf() < 0.7:
				var ac: Node3D = ac_ps.instantiate()
				ac.position = Vector3(fx, rng.randf_range(4.0, 9.0), cz + rng.randf_range(-w * 0.3, w * 0.3))
				ac.rotation_degrees.y = ry
				_fix(ac)
				add_child(ac)
			# balcony
			if rng.randf() < 0.5:
				var by := rng.randf_range(6.0, 12.0)
				var bz := cz + rng.randf_range(-w * 0.25, w * 0.25)
				var slab := MeshInstance3D.new()
				slab.mesh = slab_mesh
				slab.material_override = slab_m
				slab.position = Vector3(fx - side * 0.5, by, bz)
				add_child(slab)
				var rail := MeshInstance3D.new()
				rail.mesh = rail_mesh
				rail.material_override = slab_m
				rail.position = Vector3(fx - side * 1.0, by + 0.4, bz)
				add_child(rail)
			z -= w + 0.2

func _in_gap(z: float, pad: float) -> bool:
	for zc in CROSS:
		if abs(z - float(zc)) < 7.0 + pad:
			return true
	return false

var road_mats: Array = []

func _road_mat(w: float, l: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex("res://assets/tex/asphalt_02_diff.jpg")
	m.normal_enabled = true
	m.normal_texture = _tex("res://assets/tex/asphalt_02_nor_gl.jpg")
	m.roughness_texture = _tex("res://assets/tex/asphalt_02_rough.jpg")
	m.uv1_scale = Vector3(w / 4.0, l / 4.0, 1)
	m.albedo_color = Color(0.8, 0.8, 0.82)
	m.roughness = 0.55
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	road_mats.append(m)
	return m

func _row(base: Vector3, along: Vector3, length: float, facing: Vector3, ps: Array, widths: Array) -> void:
	var sc := 0.0
	var ry := rad_to_deg(atan2(facing.x, facing.z))
	var shop_m := StandardMaterial3D.new()
	shop_m.albedo_color = Color(1.0, 0.85, 0.6)
	shop_m.emission_enabled = true
	shop_m.emission = Color(1.0, 0.8, 0.5)
	shop_m.emission_energy_multiplier = 2.5
	shop_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var shop_mesh := PlaneMesh.new()
	shop_mesh.size = Vector2(4.4, 2.2)
	while true:
		var i := rng.randi() % 3
		var w: float = widths[i]
		if sc + w > length:
			break
		var p := base + along * (sc + w * 0.5)
		var b: Node3D = ps[i].instantiate()
		b.position = p
		b.rotation_degrees.y = ry
		b.scale = Vector3(1.0, rng.randf_range(0.85, 1.4), 1.0)
		_fix(b)
		add_child(b)
		var shop := MeshInstance3D.new()
		shop.mesh = shop_mesh
		shop.material_override = shop_m
		shop.position = p - facing * 0.25 + Vector3(0, 1.35, 0)
		shop.rotation_degrees.y = ry - 90.0 + 90.0
		add_child(shop)
		night_glows.append(shop)
		var lab := Label3D.new()
		var si := rng.randi() % _signs.size()
		lab.text = _signs[si][0]
		lab.font_size = 64
		lab.pixel_size = 0.010
		var sc2: Color = _signs[si][1]
		lab.modulate = Color.from_hsv(sc2.h, sc2.s * 0.3, 0.95)
		lab.position = p - facing * 0.3 + Vector3(0, 3.6, 0)
		lab.rotation_degrees.y = ry
		add_child(lab)
		sc += w + 0.2

func _side_streets() -> void:
	var m1 := _road_mat(ROAD_W, NS_X)
	var m2 := _road_mat(ROAD_W, LEN)
	var mk := StandardMaterial3D.new()
	mk.albedo_color = Color(0.93, 0.93, 0.9)
	mk.roughness = 0.8
	var yl := StandardMaterial3D.new()
	yl.albedo_color = Color(0.95, 0.75, 0.1)
	var c0: float = CROSS[0]
	var c1: float = CROSS[1]
	for zc0 in CROSS:
		var zc: float = zc0
		var x0 := 5.0
		var x1 := NS_X + 7.0
		_plane(x1 - x0, ROAD_W, Vector3((x0 + x1) * 0.5, 0.02, zc), m1)
		for dz in [-0.2, 0.2]:
			_plane(x1 - 9.0, 0.18, Vector3((9.0 + x1) * 0.5, 0.03, zc + dz), yl)
		for k in 9:
			_plane(3.0, 0.6, Vector3(11.0, 0.03, zc - 6.0 + float(k) * 1.5), mk)
		# sidewalks along the cross street
		var sw: PackedScene = load("res://assets/kit/Sidewalk_Straight_3m.gltf")
		var xx := 10.5
		while xx < NS_X - 8.0:
			for sd in [-1, 1]:
				var n: Node3D = sw.instantiate()
				n.position = Vector3(xx, 0.0, zc + sd * 8.5)
				n.rotation_degrees.y = 180.0 if sd < 0 else 0.0
				_fix(n)
				add_child(n)
			xx += 3.0
	var zm := (c0 + c1) * 0.5
	var zl := c0 - c1 + ROAD_W
	_plane(ROAD_W, zl, Vector3(NS_X, 0.024, zm), _road_mat(ROAD_W, zl))
	for dx in [-0.2, 0.2]:
		_plane(0.18, zl - 14.0, Vector3(NS_X + dx, 0.034, zm), yl)
	var sw2: PackedScene = load("res://assets/kit/Sidewalk_Straight_3m.gltf")
	var zz := c0 - 8.0
	while zz > c1 + 8.0:
		for sd in [-1, 1]:
			var n2: Node3D = sw2.instantiate()
			n2.position = Vector3(NS_X + sd * 8.5, 0.0, zz)
			n2.rotation_degrees.y = -90.0 if sd < 0 else 90.0
			_fix(n2)
			add_child(n2)
		zz -= 3.0
	# buildings
	var names := ["Building_Large_2", "Building_Medium_2_001", "Building_Small_1"]
	var ps: Array = []
	for n in names:
		ps.append(load("res://assets/kit/%s.gltf" % n))
	var widths := [20.6, 15.0, 12.5]
	for zc0 in CROSS:
		var zc: float = zc0
		_row(Vector3(28.0, 0, zc - 10.5), Vector3(1, 0, 0), NS_X - 56.0, Vector3(0, 0, 1), ps, widths)
		_row(Vector3(28.0, 0, zc + 10.5), Vector3(1, 0, 0), NS_X - 56.0, Vector3(0, 0, -1), ps, widths)
	var ln := c0 - c1 - 70.0
	_row(Vector3(NS_X - 10.5, 0, c0 - 35.0), Vector3(0, 0, -1), ln, Vector3(1, 0, 0), ps, widths)
	_row(Vector3(NS_X + 10.5, 0, c0 - 35.0), Vector3(0, 0, -1), ln, Vector3(-1, 0, 0), ps, widths)

func _on_road(p: Vector3) -> bool:
	if abs(p.x) <= ROAD_W / 2 - 1.2:
		return true
	for zc in CROSS:
		if abs(p.z - float(zc)) <= ROAD_W / 2 - 1.2 and p.x >= -1.0 and p.x <= NS_X + ROAD_W / 2 - 1.2:
			return true
	if abs(p.x - NS_X) <= ROAD_W / 2 - 1.2 and p.z <= float(CROSS[0]) + 5.8 and p.z >= float(CROSS[1]) - 5.8:
		return true
	return false

func _nav_hint() -> String:
	var x := car.position.x
	var z := car.position.z
	var c0: float = CROSS[0]
	if abs(x) < 9.0 and z > c0 + 6.0:
		return "كمّل مستقيم. لف يمين عند أول تقاطع: %d م" % int(z - c0)
	if abs(x) < 9.0 and z > c0 - 22.0:
		return "لف يمين هنا ↱"
	if abs(x) < 9.0:
		return "فاتك التقاطع! ارجع"
	if x < NS_X - 9.0:
		return "كمّل لآخر الشارع ثم لف شمال ↰ : %d م" % int(NS_X - x)
	return ""

func _paint(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i)
			if m is StandardMaterial3D:
				print("MAT ", m.resource_name, " ", (m as StandardMaterial3D).albedo_color)
				if m.resource_name.findn("white") >= 0 or (m as StandardMaterial3D).albedo_color.is_equal_approx(Color(1,1,1,1)):
					(m as StandardMaterial3D).albedo_color = Color(0.05, 0.12, 0.35)
					(m as StandardMaterial3D).metallic = 0.7
					(m as StandardMaterial3D).roughness = 0.25
	for c in n.get_children():
		_paint(c)

func _car() -> void:
	car = Node3D.new()
	add_child(car)
	car_pivot = Node3D.new()
	car.add_child(car_pivot)
	_mount_car(car_id)
	car.position = Vector3(3.5, 0, 80)
	cam = Camera3D.new()
	cam.fov = 62
	cam.far = 600
	add_child(cam)
	cam.current = true

func _ui() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	hud = Label.new()
	hud.position = Vector2(560, 20)
	hud.add_theme_font_size_override("font_size", 40)
	cl.add_child(hud)
	wallet_l = Label.new()
	wallet_l.position = Vector2(30, 20)
	wallet_l.add_theme_font_size_override("font_size", 30)
	cl.add_child(wallet_l)
	area_l = Label.new()
	area_l.position = Vector2(480, 80)
	area_l.add_theme_font_size_override("font_size", 28)
	cl.add_child(area_l)
	status_l = Label.new()
	status_l.position = Vector2(380, 215)
	status_l.add_theme_font_size_override("font_size", 26)
	cl.add_child(status_l)
	_outline(wallet_l)
	_outline(area_l)
	_outline(status_l)
	_outline(hud)
	fuel_l = Label.new()
	fuel_l.position = Vector2(30, 66)
	fuel_l.add_theme_font_size_override("font_size", 24)
	_outline(fuel_l)
	cl.add_child(fuel_l)
	dmg_l = Label.new()
	dmg_l.position = Vector2(30, 100)
	dmg_l.add_theme_font_size_override("font_size", 24)
	_outline(dmg_l)
	cl.add_child(dmg_l)
	tod_l = Label.new()
	tod_l.position = Vector2(30, 134)
	tod_l.add_theme_font_size_override("font_size", 24)
	_outline(tod_l)
	cl.add_child(tod_l)
	var day_b := Button.new()
	day_b.text = "نهار دائم"
	day_b.position = Vector2(30, 170)
	day_b.size = Vector2(220, 56)
	day_b.add_theme_font_size_override("font_size", 22)
	day_b.toggle_mode = true
	day_b.toggled.connect(func(on: bool): day_only = on)
	cl.add_child(day_b)
	fam_panel = PanelContainer.new()
	fam_panel.position = Vector2(270, 160)
	fam_panel.custom_minimum_size = Vector2(370, 0)
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.06, 0.07, 0.1, 0.92)
	fsb.border_color = Color(0.25, 0.27, 0.32)
	fsb.set_border_width_all(5)
	fsb.set_corner_radius_all(24)
	fsb.content_margin_left = 16
	fsb.content_margin_right = 16
	fsb.content_margin_top = 14
	fsb.content_margin_bottom = 14
	fam_panel.add_theme_stylebox_override("panel", fsb)
	var vbf := VBoxContainer.new()
	vbf.add_theme_constant_override("separation", 8)
	fam_panel.add_child(vbf)
	fam_l = Label.new()
	fam_l.add_theme_font_size_override("font_size", 24)
	fam_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbf.add_child(fam_l)
	var send_b := Button.new()
	send_b.text = "ابعت 200 جنيه للعيلة"
	send_b.add_theme_font_size_override("font_size", 22)
	send_b.pressed.connect(_send_home)
	vbf.add_child(send_b)
	fam_panel.visible = false
	cl.add_child(fam_panel)
	gar_panel = PanelContainer.new()
	gar_panel.position = Vector2(270, 70)
	gar_panel.custom_minimum_size = Vector2(560, 0)
	gar_panel.add_theme_stylebox_override("panel", fsb)
	gar_vb = VBoxContainer.new()
	gar_vb.add_theme_constant_override("separation", 6)
	gar_panel.add_child(gar_vb)
	gar_panel.visible = false
	cl.add_child(gar_panel)
	var radio_b := Button.new()
	radio_b.text = "راديو"
	radio_b.position = Vector2(30, 240)
	radio_b.size = Vector2(220, 56)
	radio_b.add_theme_font_size_override("font_size", 22)
	radio_b.toggle_mode = true
	goal_l = Label.new()
	goal_l.position = Vector2(340, 470)
	goal_l.add_theme_font_size_override("font_size", 22)
	_outline(goal_l)
	cl.add_child(goal_l)
	goal_b = ProgressBar.new()
	goal_b.position = Vector2(340, 500)
	goal_b.size = Vector2(280, 18)
	goal_b.show_percentage = false
	cl.add_child(goal_b)
	radio_b.toggled.connect(func(on: bool): radio_on = on)
	cl.add_child(radio_b)
	var horn_b := Button.new()
	horn_b.text = "بوق"
	horn_b.position = Vector2(645, 420)
	horn_b.size = Vector2(130, 80)
	horn_b.add_theme_font_size_override("font_size", 28)
	horn_b.pressed.connect(func(): horn_t = 0.5)
	cl.add_child(horn_b)
	ach_panel = PanelContainer.new()
	ach_panel.position = Vector2(270, 90)
	ach_panel.custom_minimum_size = Vector2(420, 0)
	ach_panel.add_theme_stylebox_override("panel", fsb)
	ach_l = Label.new()
	ach_l.add_theme_font_size_override("font_size", 24)
	ach_panel.add_child(ach_l)
	ach_panel.visible = false
	cl.add_child(ach_panel)
	var ws := WShield.new()
	ws.main = self
	ws.size = Vector2(1280, 720)
	cl.add_child(ws)
	var mm := MiniMap.new()
	mm.main = self
	mm.position = Vector2(690, 20)
	mm.size = Vector2(150, 210)
	cl.add_child(mm)
	msg_l = Label.new()
	msg_l.position = Vector2(300, 190)
	msg_l.add_theme_font_size_override("font_size", 32)
	msg_l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	_outline(msg_l)
	cl.add_child(msg_l)
	repair_b = Button.new()
	repair_b.text = "ورشة (300)"
	repair_b.position = Vector2(500, 300)
	repair_b.size = Vector2(240, 80)
	repair_b.add_theme_font_size_override("font_size", 30)
	repair_b.pressed.connect(_repair)
	repair_b.visible = false
	cl.add_child(repair_b)
	panel = PanelContainer.new()
	panel.position = Vector2(905, 20)
	panel.custom_minimum_size = Vector2(340, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.09, 0.98)
	sb.border_color = Color(0.32, 0.34, 0.4)
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(38)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 7)
	panel.add_child(vb)
	var sbar := HBoxContainer.new()
	vb.add_child(sbar)
	var ol := _mk_label("● متصل", 15, Color(0.3, 0.9, 0.5), HORIZONTAL_ALIGNMENT_LEFT)
	ol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sbar.add_child(ol)
	sbar.add_child(_mk_label("كابتن القاهرة", 15, Color(0.7, 0.75, 0.85), HORIZONTAL_ALIGNMENT_RIGHT))
	req_l = _mk_label("طلب رحلة جديد", 26, Color(1.0, 0.82, 0.25), HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(req_l)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 10)
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(prow)
	var av := Panel.new()
	av.custom_minimum_size = Vector2(46, 46)
	av.add_theme_stylebox_override("panel", _card_style(Color(0.25, 0.45, 0.8), Color(0.6, 0.75, 1.0), 23, 2))
	prow.add_child(av)
	nm_l = _mk_label("", 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER)
	prow.add_child(nm_l)
	var rcard := PanelContainer.new()
	rcard.add_theme_stylebox_override("panel", _card_style(Color(0.1, 0.12, 0.18), Color(0.25, 0.3, 0.42), 16, 2))
	vb.add_child(rcard)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	rcard.add_child(rv)
	pk_l = _mk_label("", 20, Color(0.55, 1.0, 0.65), HORIZONTAL_ALIGNMENT_LEFT)
	rv.add_child(pk_l)
	dr_l = _mk_label("", 20, Color(1.0, 0.5, 0.45), HORIZONTAL_ALIGNMENT_LEFT)
	rv.add_child(dr_l)
	st_l = _mk_label("", 17, Color(0.7, 0.75, 0.85), HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(st_l)
	var pr := HBoxContainer.new()
	pr.alignment = BoxContainer.ALIGNMENT_CENTER
	pr.add_theme_constant_override("separation", 8)
	vb.add_child(pr)
	var bm := Button.new()
	bm.text = "−"
	bm.custom_minimum_size = Vector2(64, 56)
	bm.pressed.connect(func(): _bump(-10))
	pr.add_child(bm)
	_skin_btn(bm, Color(0.7, 0.25, 0.2), 36)
	offer_l = Label.new()
	offer_l.custom_minimum_size = Vector2(150, 0)
	offer_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	offer_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	offer_l.add_theme_font_size_override("font_size", 34)
	offer_l.add_theme_color_override("font_color", Color(0.3, 1.0, 0.5))
	pr.add_child(offer_l)
	var bp := Button.new()
	bp.text = "+"
	bp.custom_minimum_size = Vector2(64, 56)
	bp.pressed.connect(func(): _bump(10))
	pr.add_child(bp)
	_skin_btn(bp, Color(0.2, 0.6, 0.3), 36)
	var ba := Button.new()
	ba.text = "اقبل الرحلة"
	ba.custom_minimum_size = Vector2(0, 58)
	ba.pressed.connect(_accept)
	vb.add_child(ba)
	_skin_btn(ba, Color(0.15, 0.65, 0.35), 26)
	var br := Button.new()
	br.text = "رفض"
	br.custom_minimum_size = Vector2(0, 42)
	br.pressed.connect(_decline)
	vb.add_child(br)
	_skin_btn(br, Color(0.28, 0.3, 0.38), 20)
	cl.add_child(panel)
	panel.visible = false
	ctl_nodes = []
	var cw := Ctl.new()
	cw.main = self
	cw.kind = "wheel"
	cw.position = wheel_c - Vector2(150, 150)
	cw.size = Vector2(300, 300)
	cw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(cw)
	ctl_nodes.append(cw)
	for k in ["gas", "brake"]:
		var cp2 := Ctl.new()
		cp2.main = self
		cp2.kind = k
		var rc: Rect2 = GAS_RECT if k == "gas" else BRAKE_RECT
		cp2.position = rc.position
		cp2.size = rc.size
		cp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cl.add_child(cp2)
		ctl_nodes.append(cp2)
	var menu_b := Button.new()
	menu_b.text = "القائمة"
	menu_b.position = Vector2(30, 310)
	menu_b.size = Vector2(220, 60)
	_skin_btn(menu_b, Color(0.2, 0.45, 0.85), 26)
	menu_b.pressed.connect(func(): _open_hub("garage"))
	cl.add_child(menu_b)
	var cam_b := Button.new()
	cam_b.text = "كاميرا"
	cam_b.position = Vector2(30, 380)
	cam_b.size = Vector2(220, 56)
	_skin_btn(cam_b, Color(0.14, 0.17, 0.25), 22)
	cam_b.pressed.connect(_toggle_cam)
	cl.add_child(cam_b)
	dash = ColorRect.new()
	dash.color = Color(0.03, 0.03, 0.04, 0.96)
	dash.position = Vector2(0, 690)
	dash.size = Vector2(1280, 30)
	dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dash.visible = false
	cl.add_child(dash)
	cl.move_child(dash, 0)
	_build_hub(cl)
	_build_cp(cl)
	_icon_bar(cl)
	var bl := Label.new()
	bl.text = "build " + BUILD
	bl.position = Vector2(560, 692)
	bl.size = Vector2(160, 24)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.add_theme_font_size_override("font_size", 16)
	bl.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(bl)

func _outline(l: Label) -> void:
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	l.add_theme_constant_override("outline_size", 8)

func _btn(cl: CanvasLayer, t: String, p: Vector2, k: String) -> void:
	var b := Button.new()
	b.text = t
	b.position = p
	b.size = Vector2(140, 130)
	b.add_theme_font_size_override("font_size", 56)
	b.button_down.connect(func(): _inp(k, true))
	b.button_up.connect(func(): _inp(k, false))
	cl.add_child(b)

func _inp(k: String, v: bool) -> void:
	match k:
		"left": in_left = v
		"right": in_right = v
		"gas": in_gas = v
		"brake": in_brake = v

const KMAP := {
	"q_taxi": ["t_sedan", 4.7, Color(0.93, 0.93, 0.9)],
	"q_car": ["t_sedan", 4.7, Color(0.5, 0.52, 0.56)],
	"q_car2": ["t_sedan", 4.7, Color(0.4, 0.02, 0.05)],
	"q_suv": ["t_sedan", 4.7, Color(0.04, 0.12, 0.38)]}
var car_pivot: Node3D
var shot_cam := false
var cam_off := Vector3.ZERO
var wheels: Array = []
var wheel_spin := 0.0
var brake_mats: Array = []
var head_lights: Array = []
var pitch := 0.0
var pitch_v := 0.0
var roll := 0.0
var roll_v := 0.0
var bounce := 0.0
var bounce_v := 0.0
var last_speed := 0.0
var lacc := 0.0
var shake_t := 0.0
var last_yaw := 0.0
var yaw_rate := 0.0
var rpm := 900.0
var gear := 1

func _load_car(n: String) -> Node3D:
	if KMAP.has(n):
		var info: Array = KMAP[n]
		var ps2 = load("res://assets/cars/%s.glb" % info[0])
		if ps2 != null:
			var k: Node3D = ps2.instantiate()
			var holder := Node3D.new()
			holder.name = "carh"
			holder.add_child(k)
			var bb := _aabb(k, Transform3D.IDENTITY)
			var L: float = maxf(bb.size.z, bb.size.x)
			var sc: float = float(info[1]) / maxf(L, 0.1)
			k.scale = Vector3(sc, sc, sc)
			_tevy_mats(k, info[2])
			return holder
	var ps = load("res://assets/cars/%s.glb" % n)
	if ps == null:
		return null
	var m: Node3D = ps.instantiate()
	_fix(m)
	return m

func _tevy_mats(n: Node, paint: Color) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m is StandardMaterial3D:
				var d := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				var nm := String(m.resource_name)
				if nm == "paint":
					d.albedo_color = paint
					d.metallic = 0.6
					d.roughness = 0.28
					d.clearcoat_enabled = true
					d.clearcoat = 1.0
					d.clearcoat_roughness = 0.05
				elif nm == "glass":
					d.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					d.albedo_color = Color(0.05, 0.07, 0.09, 0.42)
					d.roughness = 0.04
					d.metallic = 0.3
				elif nm == "lamp_red" or nm == "light_rear":
					d.emission_enabled = true
					d.emission = Color(1.0, 0.04, 0.02)
					d.emission_energy_multiplier = 0.7
					brake_pending.append(d)
				mi.set_surface_override_material(i, d)
	for c in n.get_children():
		_tevy_mats(c, paint)

var brake_pending: Array = []

func _aabb(n: Node, t: Transform3D) -> AABB:
	var r := AABB()
	var first := true
	if n is MeshInstance3D and not String(n.name).begins_with("wheel"):
		var mi := n as MeshInstance3D
		r = t * mi.get_aabb()
		first = false
	for c in n.get_children():
		if c is Node3D:
			var cb := _aabb(c, t * (c as Node3D).transform)
			if cb.size != Vector3.ZERO:
				r = cb if first else r.merge(cb)
				first = false
	return r

func _find_nodes(n: Node, out: Array) -> void:
	if String(n.name).begins_with("wheel_") and not String(n.name).ends_with("_mesh"):
		out.append(n)
	for c in n.get_children():
		_find_nodes(c, out)

func _style_body(n: Node) -> void:
	if n is MeshInstance3D and not String(n.name).begins_with("wheel"):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i)
			if m == null:
				m = mi.mesh.surface_get_material(i)
			if m is StandardMaterial3D:
				var d := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				d.metallic = 0.45
				d.metallic_specular = 0.8
				d.roughness = 0.32
				d.clearcoat_enabled = true
				d.clearcoat = 1.0
				d.clearcoat_roughness = 0.06
				d.rim_enabled = true
				d.rim = 0.15
				d.rim_tint = 0.6
				mi.set_surface_override_material(i, d)
	for c in n.get_children():
		_style_body(c)

func _mount_car(id: String) -> void:
	if car_model != null:
		car_pivot.remove_child(car_model)
		car_model.queue_free()
	wheels.clear()
	brake_mats.clear()
	head_lights.clear()
	brake_pending.clear()
	var m := _load_car(id)
	if m == null:
		m = _load_car("q_suv")
	m.rotation_degrees.y = 180.0
	if not KMAP.has(id):
		_style_body(m)
	car_pivot.add_child(m)
	car_model = m
	var ws: Array = []
	_find_nodes(m, ws)
	for w in ws:
		var wn: Node3D = w
		var gb: Basis = m.global_transform.basis.inverse() * wn.global_transform.basis
		var par := wn.get_parent() as Node3D
		var fr := String(wn.name).begins_with("wheel_F")
		wheels.append({"n": wn, "rest": wn.transform.basis, "front": fr, "sg": 1.0 if gb.x.x > 0.0 else -1.0, "steer": par if (fr and String(par.name).begins_with("steer")) else null})
	if KMAP.has(id):
		var L: float = float(KMAP[id][1])
		brake_mats = brake_pending.duplicate()
		brake_pending.clear()
		for sx in [-1.0, 1.0]:
			var sl := SpotLight3D.new()
			sl.rotation_degrees.y = 180.0
			sl.position = Vector3(sx * 0.62, 0.68, L * 0.5 - 0.1)
			sl.spot_range = 45.0
			sl.spot_angle = 38.0
			sl.spot_attenuation = 0.7
			sl.light_energy = 2.0
			sl.light_color = Color(1.0, 0.95, 0.85)
			m.add_child(sl)
			head_lights.append(sl)

func _traffic_init() -> void:
	var lanes := [-5.25, -1.75, 1.75, 5.25]
	for i in 16:
		var name: String = TRAFFIC_MODELS[i % TRAFFIC_MODELS.size()]
		var m := _load_car(name)
		if m == null:
			continue
		var root := Node3D.new()
		var lane: float = lanes[i % 4]
		var oncoming := lane < 0.0
		m.rotation_degrees.y = 0.0 if oncoming else 180.0
		root.add_child(m)
		root.position = Vector3(lane, 0, 40.0 - float(i) * 38.0)
		add_child(root)
		traffic.append({"n": root, "v": rng.randf_range(6.0, 13.0), "on": oncoming, "lane": lane})

var tl_pz := 0.0
var tl_t := 0.0
var tl_heads: Array = []
var tl_lines: Array = []
var tl_mats: Array = []
var tl_state := 0
var tl_fined: Dictionary = {}

func _tl_color_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.25
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 0.15
	return m

func _tl_build() -> void:
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.12, 0.13, 0.14)
	dark.metallic = 0.6
	dark.roughness = 0.5
	for zc0 in CROSS:
		var zl: float = float(zc0) + 9.0
		tl_lines.append(zl)
		var px := ROAD_W / 2.0 + 0.6
		var pole := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.1
		pm.bottom_radius = 0.13
		pm.height = 6.0
		pole.mesh = pm
		pole.material_override = dark
		pole.position = Vector3(px, 3.0, zl)
		add_child(pole)
		var arm := MeshInstance3D.new()
		var am := BoxMesh.new()
		am.size = Vector3(px - 3.0, 0.12, 0.12)
		arm.mesh = am
		arm.material_override = dark
		arm.position = Vector3((px + 3.0) * 0.5, 5.7, zl)
		add_child(arm)
		var heads: Array = []
		for hx in [3.5, px]:
			var hb := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.7, 1.9, 0.5)
			hb.mesh = bm
			hb.material_override = dark
			hb.position = Vector3(hx, 5.0 if hx < px - 0.1 else 4.6, zl)
			add_child(hb)
			var lamps: Array = []
			for k in range(3):
				var sp := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = 0.24
				sm.height = 0.48
				sp.mesh = sm
				var col: Color = [Color(1, 0.1, 0.05), Color(1, 0.7, 0.05), Color(0.1, 1, 0.25)][k]
				sp.material_override = _tl_color_mat(col)
				sp.position = Vector3(0, 0.62 - float(k) * 0.62, 0.3)
				hb.add_child(sp)
				lamps.append(sp)
			heads.append(lamps)
		tl_heads.append(heads)

func _tl_phase() -> int:
	var p := fmod(tl_t, 26.0)
	if p < 12.0:
		return 2
	if p < 15.0:
		return 1
	return 0

func _tl_step(dt: float) -> void:
	tl_t += dt
	tl_state = _tl_phase()
	for heads in tl_heads:
		for lamps in heads:
			for k in range(3):
				var sp: MeshInstance3D = lamps[k]
				var m: StandardMaterial3D = sp.material_override
				m.emission_energy_multiplier = 6.0 if k == tl_state else 0.08
	for t in traffic:
		if t["on"]:
			continue
		var n: Node3D = t["n"]
		for zl0 in tl_lines:
			var zl: float = zl0
			if (tl_state != 2 or xp_busy) and n.position.z > zl - 0.5 and n.position.z < zl + 14.0:
				if not t.has("v0"):
					t["v0"] = t["v"]
				t["v"] = 0.0 if n.position.z < zl + 6.0 else float(t["v0"]) * 0.4
		if t.has("v0") and (tl_state == 2 or true):
			var free := true
			for zl1 in tl_lines:
				var zz: float = zl1
				if (tl_state != 2 or xp_busy) and n.position.z > zz - 0.5 and n.position.z < zz + 14.0:
					free = false
			if free:
				t["v"] = t["v0"]
	var cz := car.position.z
	var pz := tl_pz
	tl_pz = cz
	for zl2 in tl_lines:
		var zz2: float = zl2
		if pz > zz2 and cz <= zz2 and tl_state != 2 and abs(speed) > 3.0 and not tl_fined.has(zz2):
			tl_fined[zz2] = true
			if tl_state == 0:
				wallet -= 100
				_say("قطعت الإشارة الحمرا! غرامة 100 جنيه")
				_pol_start()
		if cz > zz2 + 40.0:
			tl_fined.erase(zz2)

var xt: Array = []

func _xt_init() -> void:
	var i := 0
	for zc0 in CROSS:
		var zc: float = zc0
		for j in 2:
			var name: String = TRAFFIC_MODELS[(i + 3) % TRAFFIC_MODELS.size()]
			var m := _load_car(name)
			i += 1
			if m == null:
				continue
			var root := Node3D.new()
			m.rotation_degrees.y = -90.0
			root.add_child(m)
			root.position = Vector3(NS_X - 20.0 - float(j) * 55.0, 0, zc - 1.75)
			add_child(root)
			xt.append({"n": root, "v": 9.0 + float(j) * 2.0, "z": zc})

func _xt_step(dt: float) -> void:
	for t in xt:
		var n: Node3D = t["n"]
		var go := tl_state == 0 or n.position.x > 20.0 or n.position.x < 8.5
		var pz: float = abs(car.position.z - n.position.z)
		var pdx: float = n.position.x - car.position.x
		if pz < 3.5 and pdx > 0.0 and pdx < 7.0:
			go = false
		if go:
			n.position.x -= float(t["v"]) * dt
		if n.position.x < -6.5:
			n.position.x = NS_X + 2.0

var pol: Node3D = null
var pol_state := 0
var pol_t := 0.0
var pol_v := 0.0
var pol_l1: OmniLight3D
var pol_l2: OmniLight3D
var pol_bar1: MeshInstance3D
var pol_bar2: MeshInstance3D

func _pol_start() -> void:
	if pol != null:
		return
	var m := _load_car("q_sport")
	if m == null:
		return
	pol = Node3D.new()
	m.rotation_degrees.y = 180.0
	pol.add_child(m)
	var mk := func(col: Color, x: float) -> MeshInstance3D:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 0.18, 0.3)
		b.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 4.0
		b.material_override = mat
		b.position = Vector3(x, 1.45, 0.0)
		return b
	pol_bar1 = mk.call(Color(1, 0.05, 0.05), -0.3)
	pol_bar2 = mk.call(Color(0.1, 0.25, 1.0), 0.3)
	pol.add_child(pol_bar1)
	pol.add_child(pol_bar2)
	pol_l1 = OmniLight3D.new()
	pol_l1.light_color = Color(1, 0.1, 0.1)
	pol_l1.omni_range = 14.0
	pol_l1.position = Vector3(-0.3, 1.8, 0)
	pol.add_child(pol_l1)
	pol_l2 = OmniLight3D.new()
	pol_l2.light_color = Color(0.2, 0.3, 1.0)
	pol_l2.omni_range = 14.0
	pol_l2.position = Vector3(0.3, 1.8, 0)
	pol.add_child(pol_l2)
	pol.position = Vector3(car.position.x, 0, car.position.z + 70.0)
	add_child(pol)
	pol_state = 1
	pol_t = 0.0
	pol_v = maxf(abs(speed), 12.0)
	_say("🚨 الشرطة وراك! وقف على جنب")

func _pol_end() -> void:
	if pol != null:
		pol.queue_free()
	pol = null
	pol_state = 0

func _pol_step(dt: float) -> void:
	if pol == null:
		return
	pol_t += dt
	var fl := sin(pol_t * 14.0) > 0.0
	pol_l1.light_energy = 6.0 if fl else 0.3
	pol_l2.light_energy = 0.3 if fl else 6.0
	(pol_bar1.material_override as StandardMaterial3D).emission_energy_multiplier = 5.0 if fl else 0.3
	(pol_bar2.material_override as StandardMaterial3D).emission_energy_multiplier = 0.3 if fl else 5.0
	var gap: float = pol.position.z - car.position.z
	if pol_state == 1:
		var target_v: float = clampf(abs(speed) + 6.0 + gap * 0.25, 8.0, 40.0)
		pol_v = move_toward(pol_v, target_v, 14.0 * dt)
		if gap > 9.0:
			pol.position.z -= pol_v * dt
		else:
			pol.position.z = car.position.z + 9.0
		pol.position.x = lerpf(pol.position.x, car.position.x, 1.5 * dt)
		if gap < 14.0 and abs(speed) < 2.0:
			pol_state = 2
			pol_t = 0.0
			wallet -= 150
			_say("وقفت للشرطي. غرامة 150 جنيه، اتفضل كمّل")
		elif pol_t > 25.0:
			wallet -= 400
			_say("هربت من الشرطة! غرامة 400 جنيه")
			_pol_end()
		elif gap < 11.0 and abs(speed) > 12.0 and int(pol_t * 2.0) % 6 == 0:
			speed *= 0.97
	elif pol_state == 2:
		if pol_t > 3.5:
			_pol_end()

func _traffic_step(dt: float) -> void:
	var cz := car.position.z
	for t in traffic:
		var n: Node3D = t["n"]
		var dir := 1.0 if t["on"] else -1.0
		var slow := 1.0
		for u in traffic:
			if u["n"] == n or u["on"] != t["on"] or u["lane"] != t["lane"] or int(u.get("turn", 0)) != 0:
				continue
			var ahead: float = (u["n"].position.z - n.position.z) * dir
			if ahead > 0.0 and ahead < 16.0:
				slow = minf(slow, clampf((ahead - 7.0) / 9.0, 0.0, 1.0))
		var tn: int = int(t.get("turn", 0))
		if tn != 0:
			_tcar_turn(t, dt)
			continue
		var pz0: float = n.position.z
		n.position.z += dir * t["v"] * slow * dt
		if (not t["on"]) and float(t["lane"]) > 5.0:
			for zc0 in CROSS:
				var zt: float = float(zc0) + 8.75
				if pz0 > zt and n.position.z <= zt and rng.randf() < 0.4:
					t["turn"] = 1
					t["h"] = 0.0
					t["zc"] = float(zc0)
		# recycle
		if (not t["on"]) and n.position.z > cz + 70.0:
			n.position.z = cz - rng.randf_range(250.0, 330.0)
		if (t["on"]) and n.position.z > cz + 70.0:
			n.position.z = cz - rng.randf_range(250.0, 330.0)
		# slow down behind slower traffic is skipped; collision with player
		var dz: float = abs(n.position.z - cz)
		var dx: float = abs(n.position.x - car.position.x)
		if dz < 4.6 and dx < 2.0 and not broken:
			var rel: float = abs(speed) + (float(t["v"]) if t["on"] else 0.0)
			_crash(rel)
			n.position.z -= 10.0
			speed = minf(speed, t["v"] * 0.6) if not t["on"] else speed * 0.2

func _tcar_turn(t: Dictionary, dt: float) -> void:
	var n: Node3D = t["n"]
	var sp: float = minf(float(t["v"]), 6.5)
	var h: float = t["h"]
	if int(t["turn"]) == 1:
		h -= dt * sp / 7.0
		if h <= -PI * 0.5:
			h = -PI * 0.5
			t["turn"] = 2
			n.position.z = float(t["zc"]) + 1.75
		t["h"] = h
		n.rotation.y = h
	var d := Vector3(-sin(h), 0.0, -cos(h))
	n.position += d * sp * dt
	# yield: do not recycle until far from the player
	if n.position.x > NS_X + 90.0 or n.position.distance_to(car.position) > 260.0:
		t["turn"] = 0
		t["h"] = 0.0
		n.rotation.y = 0.0
		n.position = Vector3(float(t["lane"]), 0.0, car.position.z - rng.randf_range(250.0, 330.0))

var fx_smoke: CPUParticles3D = null
var fx_spark: CPUParticles3D = null

func _fx_mk(amount: int, life: float, rad: float, col: Color, unshaded: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.local_coords = false
	var sm := SphereMesh.new()
	sm.radius = rad
	sm.height = rad * 2.0
	sm.radial_segments = 8
	sm.rings = 4
	var mt := StandardMaterial3D.new()
	mt.albedo_color = col
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if col.a < 1.0:
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.material = mt
	p.mesh = sm
	return p

func _fx_step(dt: float) -> void:
	if car == null:
		return
	if fx_smoke == null:
		fx_smoke = _fx_mk(40, 2.0, 0.3, Color(0.35, 0.35, 0.35, 0.6), true)
		fx_smoke.direction = Vector3(0, 1, 0)
		fx_smoke.spread = 22.0
		fx_smoke.initial_velocity_min = 2.5
		fx_smoke.initial_velocity_max = 4.0
		fx_smoke.gravity = Vector3(0, 0.6, 0)
		fx_smoke.scale_amount_min = 0.6
		fx_smoke.scale_amount_max = 2.4
		fx_smoke.position = Vector3(0, 1.1, -1.2)
		fx_smoke.emitting = false
		car.add_child(fx_smoke)
		fx_spark = _fx_mk(30, 0.5, 0.05, Color(1.0, 0.75, 0.2, 1.0), true)
		fx_spark.direction = Vector3(0, 0.6, -1)
		fx_spark.spread = 70.0
		fx_spark.initial_velocity_min = 4.0
		fx_spark.initial_velocity_max = 9.0
		fx_spark.gravity = Vector3(0, -12, 0)
		fx_spark.one_shot = true
		fx_spark.explosiveness = 1.0
		fx_spark.position = Vector3(0, 0.6, -1.8)
		fx_spark.emitting = false
		car.add_child(fx_spark)
	var on := damage > 35.0
	if on != fx_smoke.emitting:
		fx_smoke.emitting = on
	if on:
		var f := clampf((damage - 35.0) / 65.0, 0.0, 1.0)
		var g := 0.55 - 0.45 * f
		var mt: StandardMaterial3D = (fx_smoke.mesh as SphereMesh).material
		mt.albedo_color = Color(g, g, g, 0.5)

func _sparks_burst(d: float) -> void:
	if fx_spark == null:
		return
	fx_spark.restart()
	fx_spark.emitting = true

func _crash(rel: float) -> void:
	var d := clampf(rel * 1.2, 4.0, 40.0)
	crash_t = 0.35
	shake_t = 0.45
	pitch_v += 1.2
	roll_v += (rng.randf() - 0.5) * 3.0
	bounce_v += 1.5
	damage += d
	trip_damage += d
	_sparks_burst(d)
	_say("حادث! الضرر %d%%" % int(minf(damage, 100.0)))
	if damage >= 100.0:
		broken = true
		speed = 0.0
		repair_b.visible = true
		_say("العربية عطلانة. اضغط ورشة")

func _checkpoints_init() -> void:
	var z := -140.0
	while z > -LEN + 60:
		checkpoints.append(z)
		var pm := _load_car("q_car2")
		if pm != null:
			var r := Node3D.new()
			r.add_child(pm)
			var bar := MeshInstance3D.new()
			var bm2 := BoxMesh.new()
			bm2.size = Vector3(0.9, 0.12, 0.25)
			bar.mesh = bm2
			var bmat := StandardMaterial3D.new()
			bmat.albedo_color = Color(0.1, 0.2, 1.0)
			bmat.emission_enabled = true
			bmat.emission = Color(0.2, 0.3, 1.0)
			bmat.emission_energy_multiplier = 3.0
			bar.material_override = bmat
			bar.position = Vector3(0, 1.45, 0)
			r.add_child(bar)
			pm.rotation_degrees.y = 180.0
			r.position = Vector3(6.2, 0, z - 4.0)
			add_child(r)
		var cone := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.05
		cm.bottom_radius = 0.28
		cm.height = 0.7
		cone.mesh = cm
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color(1.0, 0.4, 0.05)
		cone.material_override = mt
		for k in 3:
			var c2 := cone.duplicate()
			c2.position = Vector3(4.2, 0.35, z + 4.0 - k * 2.0)
			add_child(c2)
		z -= 260.0

func _checkpoint_step() -> void:
	if cp_stop:
		return
	var cz := car.position.z
	for z in checkpoints:
		if cp_done.has(z):
			continue
		if cz < z and abs(car.position.x) < 8.0:
			cp_done[z] = true
			cp_stop = true
			cp_phase = 0
			cp_speeding = abs(speed) > 17.0
			cp_l.text = "🚔 الشرطي: قف على جنب!\nرخصتك وورق العربية لو سمحت"
			cp_b1.text = "اعرض الرخصة"
			cp_b2.text = "كمّل وهرب (غرامة 300)"
			cp_b2.visible = true
			cp_panel.visible = true
			touches.clear()
			wheel_idx = -1

func _cp_a() -> void:
	if cp_phase == 1:
		cp_panel.visible = false
		cp_stop = false
		return
	cp_phase = 1
	var t := ""
	if day > lic_exp:
		wallet -= 400
		t = "الرخصة منتهية من يوم %d!\nغرامة 400 جنيه. جدّدها من القائمة > العيلة" % lic_exp
	elif cp_speeding:
		wallet -= 150
		t = "الرخصة سليمة، بس سرعتك عالية.\nمخالفة سرعة 150 جنيه"
	else:
		t = "الرخصة تمام. اتفضل يا كابتن\nسواقة آمنة!"
		_gain_xp(5)
	cp_l.text = t
	cp_b1.text = "تمام، كمّل"
	cp_b2.visible = false

func _cp_b() -> void:
	wallet -= 300
	_say("هربت من الكمين! غرامة 300 جنيه")
	cp_panel.visible = false
	cp_stop = false

func _lic_renew() -> void:
	if wallet < LIC_FEE:
		_say("محتاج %d جنيه لتجديد الرخصة" % LIC_FEE)
		return
	wallet -= LIC_FEE
	lic_exp = maxi(day, lic_exp) + LIC_DAYS
	_say("تم تجديد الرخصة لحد يوم %d" % lic_exp)
	if hub != null and hub.visible:
		_hub_refresh()

func _build_cp(cl: CanvasLayer) -> void:
	cp_panel = PanelContainer.new()
	cp_panel.position = Vector2(340, 170)
	cp_panel.custom_minimum_size = Vector2(600, 0)
	cp_panel.add_theme_stylebox_override("panel", _card_style(Color(0.05, 0.07, 0.14, 0.97), Color(0.3, 0.45, 1.0), 26, 4))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	cp_panel.add_child(v)
	cp_l = _mk_label("", 28, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER)
	cp_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(cp_l)
	cp_b1 = _mk_btn("", Color(0.15, 0.55, 0.9), 26)
	cp_b1.custom_minimum_size = Vector2(0, 62)
	cp_b1.pressed.connect(_cp_a)
	v.add_child(cp_b1)
	cp_b2 = _mk_btn("", Color(0.6, 0.22, 0.2), 22)
	cp_b2.pressed.connect(_cp_b)
	v.add_child(cp_b2)
	cp_panel.visible = false
	cl.add_child(cp_panel)

func _toggle_ach() -> void:
	ach_panel.visible = not ach_panel.visible
	if ach_panel.visible:
		fam_panel.visible = false
		gar_panel.visible = false
		var t := "الإنجازات (%d/%d)\n" % [ach.size(), ACH_NAMES.size()]
		for k in ACH_NAMES:
			t += "%s  %s\n" % ["✓" if ach.has(k) else "○", ACH_NAMES[k]]
		ach_l.text = t

func _gain_xp(v: int) -> void:
	xp += v
	while xp >= level * 60:
		xp -= level * 60
		level += 1
		_say("ترقية! مستوى %d" % level)

func _unlock(id: String, txt: String) -> void:
	if ach.has(id):
		return
	ach[id] = true
	_gain_xp(40)
	_say("إنجاز: " + txt)

func _check_ach() -> void:
	if trips_done >= 1:
		_unlock("t1", "أول رحلة")
	if trips_done >= 10:
		_unlock("t10", "10 رحلات")
	if trips_done >= 50:
		_unlock("t50", "50 رحلة")
	if streak5 >= 5:
		_unlock("s5", "5 رحلات بـ 5 نجوم")
	if cars_owned.size() > 1:
		_unlock("car", "أول عربية جديدة")
	if wallet >= 10000:
		_unlock("w10k", "10000 جنيه في المحفظة")

func _save_game() -> void:
	var c := ConfigFile.new()
	c.set_value("g", "wallet", wallet)
	c.set_value("g", "day", day)
	c.set_value("g", "cars_owned", cars_owned)
	c.set_value("g", "car_id", car_id)
	c.set_value("g", "debt_left", debt_left)
	c.set_value("g", "debt_daily", debt_daily)
	c.set_value("g", "happiness", happiness)
	c.set_value("g", "goal", goal)
	c.set_value("g", "trips", trips_done)
	c.set_value("g", "ratings", ratings)
	c.set_value("g", "xp", xp)
	c.set_value("g", "level", level)
	c.set_value("g", "ach", ach)
	c.set_value("g", "ups", ups)
	c.set_value("g", "lic", lic_exp)
	c.save(SAVE_PATH)

func _load_game() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE_PATH) != OK:
		return
	wallet = c.get_value("g", "wallet", wallet)
	day = c.get_value("g", "day", day)
	cars_owned = c.get_value("g", "cars_owned", cars_owned)
	debt_left = c.get_value("g", "debt_left", 0)
	debt_daily = c.get_value("g", "debt_daily", 0)
	happiness = c.get_value("g", "happiness", happiness)
	goal = c.get_value("g", "goal", goal)
	trips_done = c.get_value("g", "trips", 0)
	ratings = c.get_value("g", "ratings", [])
	xp = c.get_value("g", "xp", 0)
	level = c.get_value("g", "level", 1)
	ach = c.get_value("g", "ach", {})
	ups = c.get_value("g", "ups", {})
	lic_exp = c.get_value("g", "lic", 22)
	var cid: String = c.get_value("g", "car_id", "q_suv")
	if CARS.has(cid) and cid != "q_suv":
		_select_car(cid)
	_say("تم تحميل اللعبة المحفوظة")

func _new_day() -> void:
	day += 1
	var cost := RENT + FOOD
	wallet -= cost
	happiness = maxi(0, happiness - 15)
	var msg := "يوم %d: إيجار وأكل -%d جنيه" % [day, cost]
	if day == lic_exp + 1:
		msg += " · رخصتك خلصت! جدّدها (%d)" % LIC_FEE
	elif lic_exp - day in [1, 2, 3] and day <= lic_exp:
		msg += " · الرخصة بتخلص بعد %d يوم" % (lic_exp - day + 1)
	if debt_left > 0:
		var p := mini(debt_daily, debt_left)
		debt_left -= p
		wallet -= p
		msg += " · قسط العربية -%d (باقي %d)" % [p, debt_left]
	if wallet < 0:
		msg += " · عليك ديون!"
	_say(msg)
	if happiness < 30:
		status_l.text = "العيلة زعلانة، ابعت فلوس"

func _send_home() -> void:
	_send_amt(200)

func _send_amt(a: int) -> void:
	if wallet < a:
		_say("مش معاك %d جنيه كفاية" % a)
		return
	wallet -= a
	happiness = mini(100, happiness + int(a * 0.125))
	_say("بعتت %d جنيه للعيلة" % a)
	_update_fam()
	if hub != null and hub.visible:
		_hub_refresh()

func _update_fam() -> void:
	if goal_l == null:
		return
	goal_l.text = "هدف الشقة: %d / %d جنيه" % [maxi(wallet, 0), goal]
	goal_b.max_value = goal
	goal_b.value = clampi(wallet, 0, goal)

func _toggle_garage() -> void:
	gar_panel.visible = not gar_panel.visible
	if gar_panel.visible:
		fam_panel.visible = false
		_garage_refresh()

func _garage_refresh() -> void:
	if hub != null and hub.visible and hub_tab == "garage":
		_hub_refresh()

func _input(ev: InputEvent) -> void:
	if hub != null and hub.visible:
		return
	if cp_stop:
		return
	if ev is InputEventScreenTouch:
		var idx: int = ev.index
		if ev.pressed:
			var p: Vector2 = ev.position
			if p.distance_to(wheel_c) < 150.0 and wheel_idx == -1:
				wheel_idx = idx
				wheel_a0 = (p - wheel_c).angle()
				touches[idx] = "wheel"
			elif GAS_RECT.has_point(p):
				touches[idx] = "gas"
			elif BRAKE_RECT.has_point(p):
				touches[idx] = "brake"
		else:
			if wheel_idx == idx:
				wheel_idx = -1
			touches.erase(idx)
	elif ev is InputEventScreenDrag:
		var di: int = ev.index
		if di == wheel_idx:
			var dp: Vector2 = ev.position
			var a: float = (dp - wheel_c).angle()
			wheel_rot = clampf(wrapf(a - wheel_a0, -PI, PI), -WHEEL_LIM, WHEEL_LIM)

func _style_hud() -> void:
	for ch in get_children():
		if ch is CanvasLayer:
			for b in ch.get_children():
				if b is Button:
					var t: String = b.text
					if t == "نهار دائم" or t == "راديو":
						_skin_btn(b, Color(0.14, 0.17, 0.25), 22)
					elif t == "بوق":
						_skin_btn(b, Color(0.8, 0.5, 0.1), 28)
					elif t.begins_with("ورشة"):
						_skin_btn(b, Color(0.75, 0.25, 0.2), 30)

func _icon_bar(cl: CanvasLayer) -> void:
	var order := {"نهار دائم": "day", "راديو": "radio", "القائمة": "menu", "كاميرا": "cam"}
	var i := 0
	for nm in ["نهار دائم", "راديو", "كاميرا", "القائمة"]:
		for b in cl.get_children():
			if b is Button and b.text == nm:
				var k: String = order[nm]
				b.text = ""
				b.position = Vector2(30.0 + float(i) * 76.0, 168.0)
				b.size = Vector2(64, 64)
				b.custom_minimum_size = Vector2(64, 64)
				var base := Color(0.1, 0.12, 0.18, 0.88)
				b.add_theme_stylebox_override("normal", _card_style(base, Color(0.45, 0.5, 0.62, 0.9), 32, 2))
				b.add_theme_stylebox_override("hover", _card_style(base, Color(0.45, 0.5, 0.62, 0.9), 32, 2))
				var acc := Color(0.2, 0.45, 0.85, 0.95)
				b.add_theme_stylebox_override("pressed", _card_style(acc, Color(1, 1, 1, 0.9), 32, 2))
				var ic := Ico.new()
				ic.kind = k
				ic.btn = b
				ic.size = Vector2(64, 64)
				ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
				b.add_child(ic)
				i += 1

func _dial_tex(is_speed: bool) -> ImageTexture:
	var n := 160
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c := Vector2(n / 2.0, n / 2.0)
	for y in n:
		for x in n:
			var p := Vector2(x, y) - c
			var r := p.length() / (n / 2.0)
			var col := Color(0, 0, 0, 0)
			if r < 1.0:
				col = Color(0.02, 0.03, 0.04, 1.0)
				if r > 0.93:
					col = Color(0.6, 0.62, 0.66, 1.0)
				else:
					var ang := rad_to_deg(atan2(p.x, -p.y))
					var a2 := ang + 135.0
					if a2 >= 0.0 and a2 <= 270.0 and r > 0.72:
						var step := 270.0 / (10.0 if not is_speed else 10.0)
						var m := fmod(a2, step)
						if m < 2.5 or m > step - 2.5:
							col = Color(0.85, 0.95, 1.0, 1.0)
						elif r > 0.82 and fmod(a2, step / 2.0) < 1.6:
							col = Color(0.5, 0.6, 0.7, 1.0)
					if not is_speed and a2 > 200.0 and a2 < 270.0 and r > 0.72 and r < 0.8:
						col = Color(0.9, 0.15, 0.1, 1.0)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _build_rig() -> void:
	rig = Node3D.new()
	rig.visible = false
	cam.add_child(rig)
	cam.near = 0.05
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.07, 0.07, 0.09)
	dm.roughness = 1.0
	dm.metallic_specular = 0.0
	dm.albedo_color = Color(0.1, 0.1, 0.115)
	dm.roughness = 0.55
	dm.metallic = 0.1
	dm.metallic_specular = 0.5
	var dash := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.0, 0.22, 0.55)
	bm.material = dm
	dash.mesh = bm
	dash.position = Vector3(0, -0.75, -0.78)
	dash.rotation_degrees.x = 9.0
	rig.add_child(dash)
	var pad := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.17
	pm.bottom_radius = 0.17
	pm.height = 1.96
	pm.material = dm
	pad.mesh = pm
	pad.rotation_degrees.z = 90.0
	pad.position = Vector3(0, -0.62, -0.82)
	pad.scale = Vector3(1.0, 1.0, 1.5)
	rig.add_child(pad)
	var hood := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(1.55, 0.05, 1.6)
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.04, 0.12, 0.38)
	hmat.metallic = 0.6
	hmat.roughness = 0.28
	hmat.clearcoat_enabled = true
	hmat.clearcoat = 1.0
	hm.material = hmat
	hood.mesh = hm
	hood.position = Vector3(0, -0.66, -1.9)
	hood.rotation_degrees.x = 3.0
	rig.add_child(hood)
	# pillars and roof header frame the view
	var pm2 := StandardMaterial3D.new()
	pm2.albedo_color = Color(0.06, 0.06, 0.07)
	pm2.roughness = 0.9
	for sx in [-1.0, 1.0]:
		var pil := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(0.06, 1.5, 0.1)
		pb.material = pm2
		pil.mesh = pb
		pil.position = Vector3(sx * 1.2, 0.2, -0.9)
		pil.rotation_degrees = Vector3(0, sx * 25.0, sx * -22.0)
		rig.add_child(pil)
	var roof := MeshInstance3D.new()
	var rb := BoxMesh.new()
	rb.size = Vector3(2.2, 0.06, 0.7)
	rb.material = pm2
	roof.mesh = rb
	roof.position = Vector3(0, 1.0, -0.6)
	rig.add_child(roof)
	var mir := MeshInstance3D.new()
	var mb := BoxMesh.new()
	mb.size = Vector3(0.26, 0.07, 0.03)
	var mmt := StandardMaterial3D.new()
	mmt.albedo_color = Color(0.55, 0.62, 0.7)
	mmt.metallic = 1.0
	mmt.roughness = 0.1
	mb.material = mmt
	mir.mesh = mb
	mir.position = Vector3(0.0, 0.62, -0.8)
	rig.add_child(mir)
	# vents
	var vm := StandardMaterial3D.new()
	vm.albedo_color = Color(0.03, 0.03, 0.035)
	var chrome := StandardMaterial3D.new()
	chrome.albedo_color = Color(0.7, 0.72, 0.76)
	chrome.metallic = 1.0
	chrome.roughness = 0.2
	for vx in [-0.62, 0.62, 0.0]:
		var vc := MeshInstance3D.new()
		var vb := BoxMesh.new()
		vb.size = Vector3(0.2, 0.07, 0.02)
		vb.material = chrome
		vc.mesh = vb
		vc.position = Vector3(vx * 1.2, -0.5, -0.72)
		vc.rotation_degrees.x = 14.0
		rig.add_child(vc)
		for k in 4:
			var sl := MeshInstance3D.new()
			var sb2 := BoxMesh.new()
			sb2.size = Vector3(0.17, 0.006, 0.022)
			sb2.material = vm
			sl.mesh = sb2
			sl.position = Vector3(vx * 1.2, -0.5 + (float(k) - 1.5) * 0.015, -0.708)
			sl.rotation_degrees.x = 14.0
			rig.add_child(sl)
	# centre screen
	var scr := MeshInstance3D.new()
	var scm := QuadMesh.new()
	scm.size = Vector2(0.24, 0.13)
	var scmat := StandardMaterial3D.new()
	scmat.albedo_color = Color(0.03, 0.08, 0.12)
	scmat.emission_enabled = true
	scmat.emission = Color(0.1, 0.35, 0.5)
	scmat.emission_energy_multiplier = 0.9
	scm.material = scmat
	scr.mesh = scm
	scr.position = Vector3(0.0, -0.52, -0.72)
	scr.rotation_degrees = Vector3(-18.0, -12.0, 0.0)
	rig.add_child(scr)
	# analog dials
	for di in 2:
		var dx: float = -0.2 if di == 0 else 0.2
		var dq := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.2, 0.2)
		var qmat := StandardMaterial3D.new()
		qmat.albedo_texture = _dial_tex(di == 0)
		qmat.emission_enabled = true
		qmat.emission_texture = qmat.albedo_texture
		qmat.emission_energy_multiplier = 1.2
		qm.material = qmat
		dq.mesh = qm
		dq.position = Vector3(dx * 1.25, -0.33, -0.8)
		dq.rotation_degrees.x = 24.0
		rig.add_child(dq)
		var np := Node3D.new()
		np.position = Vector3(dx * 1.25, -0.33, -0.795)
		np.rotation_degrees.x = 24.0
		rig.add_child(np)
		var nd := MeshInstance3D.new()
		var nb := BoxMesh.new()
		nb.size = Vector3(0.005, 0.07, 0.002)
		var nmat := StandardMaterial3D.new()
		nmat.albedo_color = Color(1.0, 0.25, 0.1)
		nmat.emission_enabled = true
		nmat.emission = Color(1.0, 0.25, 0.1)
		nb.material = nmat
		nd.mesh = nb
		nd.position = Vector3(0, 0.03, 0)
		np.add_child(nd)
		if di == 0:
			rig_needle_s = np
		else:
			rig_needle_r = np
	rig_speed = Label3D.new()
	rig_speed.pixel_size = 0.00045
	rig_speed.font_size = 96
	rig_speed.modulate = Color(0.5, 1.0, 0.9)
	rig_speed.position = Vector3(0, -0.33, -0.79)
	rig_speed.rotation_degrees.x = 24.0
	rig_speed.no_depth_test = true
	rig.add_child(rig_speed)
	rig_pivot = Node3D.new()
	rig_pivot.position = Vector3(0, -0.3, -0.62)
	rig_pivot.rotation_degrees.x = -66.0
	rig.add_child(rig_pivot)
	rig_wheel = Node3D.new()
	rig_pivot.add_child(rig_wheel)
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.05, 0.05, 0.06)
	wm.roughness = 0.5
	var tor := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.18
	tm.outer_radius = 0.22
	tm.material = wm
	tor.mesh = tm
	rig_wheel.add_child(tor)
	for a in [0.0, 2.1, 4.19]:
		var sp := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.18, 0.02, 0.035)
		sb.material = wm
		sp.mesh = sb
		sp.position = Vector3(cos(a) * 0.09, 0, sin(a) * 0.09)
		sp.rotation.y = -a
		rig_wheel.add_child(sp)
	var hub3 := MeshInstance3D.new()
	var hs := CylinderMesh.new()
	hs.top_radius = 0.06
	hs.bottom_radius = 0.06
	hs.height = 0.03
	hs.material = wm
	hub3.mesh = hs
	rig_wheel.add_child(hub3)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.78, 0.58, 0.42)
	var sleeve := StandardMaterial3D.new()
	sleeve.albedo_color = Color(0.22, 0.33, 0.55)
	for sx in [-1.0, 1.0]:
		var h := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.05
		sm.height = 0.09
		sm.material = skin
		h.mesh = sm
		h.position = Vector3(sx * 0.2, 0.02, 0.0)
		rig_wheel.add_child(h)
		rig_hands.append(h)
		var arm := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.042
		cy.bottom_radius = 0.05
		cy.height = 1.0
		cy.material = sleeve
		arm.mesh = cy
		rig.add_child(arm)
		rig_arms.append(arm)

func _rig_update() -> void:
	rig_wheel.rotation.y = wheel_rot
	rig_speed.text = "%d" % int(abs(speed) * 3.6)
	if rig_needle_s != null:
		rig_needle_s.rotation_degrees.z = -(-135.0 + clampf(abs(speed) * 3.6 / 200.0, 0.0, 1.0) * 270.0)
		rig_needle_r.rotation_degrees.z = -(-135.0 + clampf((rpm - 800.0) / 6200.0, 0.0, 1.0) * 270.0)
	for i in 2:
		var h: Node3D = rig_hands[i]
		var hp: Vector3 = rig_pivot.transform * (rig_wheel.transform * h.position)
		var sx := -1.0 if i == 0 else 1.0
		var sh := Vector3(sx * 0.32, -0.75, 0.15)
		var arm: MeshInstance3D = rig_arms[i]
		var d := hp - sh
		(arm.mesh as CylinderMesh).height = d.length()
		arm.position = (hp + sh) / 2.0
		var up := d.normalized()
		var rgt := up.cross(Vector3.FORWARD).normalized()
		if rgt.length() < 0.1:
			rgt = Vector3.RIGHT
		var fw := rgt.cross(up).normalized()
		arm.basis = Basis(rgt, up, fw)

func _card_style(bg: Color, border: Color, radius: int, bw: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb

func _skin_btn(b: Button, col: Color, fs: int) -> void:
	b.add_theme_stylebox_override("normal", _card_style(col, col.lightened(0.25), 14, 2))
	b.add_theme_stylebox_override("hover", _card_style(col.lightened(0.12), col.lightened(0.4), 14, 2))
	b.add_theme_stylebox_override("pressed", _card_style(col.darkened(0.25), Color(1, 1, 1, 0.8), 14, 3))
	b.add_theme_stylebox_override("disabled", _card_style(Color(0.2, 0.21, 0.25), Color(0.3, 0.31, 0.36), 14, 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(0.55, 0.57, 0.62))

func _mk_btn(t: String, col: Color, fs: int) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 46)
	_skin_btn(b, col, fs)
	return b

func _mk_label(t: String, fs: int, col: Color, al: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = al as HorizontalAlignment
	return l

func _mk_bar(v: float, col: Color, h: int) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.min_value = 0.0
	pb.max_value = 1.0
	pb.value = clampf(v, 0.0, 1.0)
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(0, h)
	var bgs := StyleBoxFlat.new()
	bgs.bg_color = Color(0.2, 0.22, 0.28)
	bgs.set_corner_radius_all(h / 2)
	var fs := StyleBoxFlat.new()
	fs.bg_color = col
	fs.set_corner_radius_all(h / 2)
	pb.add_theme_stylebox_override("background", bgs)
	pb.add_theme_stylebox_override("fill", fs)
	return pb

func _stat_row(t: String, v: float, col: Color) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	var l := _mk_label(t, 16, Color(0.7, 0.75, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	l.custom_minimum_size = Vector2(60, 0)
	hb.add_child(l)
	var pb := _mk_bar(v, col, 12)
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(pb)
	return hb

func _build_hub(cl: CanvasLayer) -> void:
	hub = Control.new()
	hub.size = Vector2(1280, 720)
	hub.process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.045, 0.055, 0.085)
	bg.size = Vector2(1280, 720)
	hub.add_child(bg)
	var top := ColorRect.new()
	top.color = Color(0.08, 0.1, 0.15)
	top.size = Vector2(1280, 96)
	hub.add_child(top)
	var back := _mk_btn("رجوع للقيادة", Color(0.75, 0.25, 0.2), 24)
	back.position = Vector2(30, 20)
	back.size = Vector2(230, 56)
	back.pressed.connect(_close_hub)
	hub.add_child(back)
	hub_wallet = _mk_label("", 22, Color(1.0, 0.85, 0.3), HORIZONTAL_ALIGNMENT_LEFT)
	hub_wallet.position = Vector2(280, 28)
	hub.add_child(hub_wallet)
	var tabs := [["garage", "الجراج"], ["family", "العيلة"], ["ach", "الإنجازات"]]
	var x := 1250.0
	for t in tabs:
		var tb := _mk_btn(t[1], Color(0.16, 0.2, 0.3), 26)
		tb.size = Vector2(190, 56)
		x -= 200.0
		tb.position = Vector2(x, 20)
		tb.pressed.connect(_hub_set.bind(t[0]))
		hub.add_child(tb)
		tab_btns[t[0]] = tb
	hub_content = Control.new()
	hub_content.position = Vector2(50, 114)
	hub_content.size = Vector2(1180, 590)
	hub.add_child(hub_content)
	hub.visible = false
	cl.add_child(hub)

func _open_hub(tab: String) -> void:
	hub_tab = tab
	touches.clear()
	wheel_idx = -1
	hub.visible = true
	for c in ctl_nodes:
		c.visible = false
	if not OS.get_cmdline_user_args().has("shot"):
		get_tree().paused = true
	_hub_refresh()

func _close_hub() -> void:
	hub.visible = false
	get_tree().paused = false
	for c in ctl_nodes:
		c.visible = true

func _set_car_vis(n: Node, v: bool) -> void:
	if n is GeometryInstance3D:
		n.visible = v
	for c in n.get_children():
		_set_car_vis(c, v)

func _toggle_cam() -> void:
	cockpit = not cockpit
	_set_car_vis(car, not cockpit)
	dash.visible = false
	rig.visible = cockpit
	ctl_nodes[0].modulate.a = 0.3 if cockpit else 1.0
	cam.fov = 85.0 if cockpit else 62.0

func _hub_set(t: String) -> void:
	hub_tab = t
	_hub_refresh()

func _hub_refresh() -> void:
	for c in hub_content.get_children():
		hub_content.remove_child(c)
		c.queue_free()
	hub_wallet.text = "%d جنيه · م%d · يوم %d" % [wallet, level, day]
	for k in tab_btns:
		_skin_btn(tab_btns[k], Color(0.2, 0.45, 0.85) if k == hub_tab else Color(0.16, 0.2, 0.3), 26)
	if hub_tab == "garage":
		_hub_garage()
	elif hub_tab == "family":
		_hub_family()
	else:
		_hub_ach()

func _preview(id: String) -> SubViewportContainer:
	var svc := SubViewportContainer.new()
	svc.custom_minimum_size = Vector2(190, 100)
	svc.stretch = true
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_2X
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	svc.add_child(sv)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.17, 0.2, 0.3)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(1, 1, 1)
	e.ambient_light_energy = 0.75
	we.environment = e
	sv.add_child(we)
	var dl := DirectionalLight3D.new()
	dl.rotation_degrees = Vector3(-38, -35, 0)
	dl.light_energy = 1.3
	sv.add_child(dl)
	var cam3 := Camera3D.new()
	cam3.fov = 30.0
	var cpos := Vector3(3.6, 1.7, 4.4)
	cam3.transform = Transform3D(Basis.looking_at(Vector3(0, 0.7, 0) - cpos, Vector3.UP), cpos)
	sv.add_child(cam3)
	cam3.current = true
	var m := _load_car(id)
	if m != null:
		sv.add_child(m)
	return svc

func _car_card(id: String) -> PanelContainer:
	var info: Dictionary = CARS[id]
	var owned: bool = id in cars_owned
	var active: bool = id == car_id
	var border := Color(0.25, 0.3, 0.42)
	if active:
		border = Color(1.0, 0.8, 0.25)
	elif owned:
		border = Color(0.3, 0.8, 0.5)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(218, 0)
	pc.add_theme_stylebox_override("panel", _card_style(Color(0.1, 0.12, 0.18), border, 18, 3 if (active or owned) else 2))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	v.add_child(_preview(id))
	v.add_child(_mk_label(info["name"], 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(_stat_row("السرعة", float(info["top"]) * _mult_speed() / 50.0, Color(0.3, 0.7, 1.0)))
	v.add_child(_stat_row("التسارع", float(info["acc"]) * _mult_acc() / 20.0, Color(1.0, 0.6, 0.25)))
	if active:
		v.add_child(_mk_label("بتسوقها دلوقتي", 20, Color(1.0, 0.8, 0.25), HORIZONTAL_ALIGNMENT_CENTER))
	elif owned:
		var b := _mk_btn("اسوق", Color(0.85, 0.62, 0.12), 22)
		b.pressed.connect(_select_car.bind(id))
		v.add_child(b)
	else:
		var price: int = info["price"]
		v.add_child(_mk_label("%d جنيه" % price, 22, Color(0.5, 1.0, 0.6), HORIZONTAL_ALIGNMENT_CENTER))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		v.add_child(hb)
		var b1 := _mk_btn("كاش", Color(0.2, 0.62, 0.35), 20)
		b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b1.disabled = wallet < price
		b1.pressed.connect(_buy_car.bind(id, false))
		hb.add_child(b1)
		var b2 := _mk_btn("قسط", Color(0.2, 0.45, 0.85), 20)
		b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b2.disabled = wallet < int(price * 0.3)
		b2.pressed.connect(_buy_car.bind(id, true))
		hb.add_child(b2)
	return pc

func _up_card(uid: String) -> PanelContainer:
	var u: Dictionary = UPS[uid]
	var t: Array = UP_T[uid]
	var have: bool = ups.has(uid)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(278, 0)
	pc.add_theme_stylebox_override("panel", _card_style(Color(0.1, 0.12, 0.18), Color(0.3, 0.8, 0.5) if have else Color(0.25, 0.3, 0.42), 16, 3 if have else 2))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	v.add_child(_mk_label(t[0], 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(_mk_label(t[1], 18, Color(0.6, 0.85, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	if have:
		v.add_child(_mk_label("مركّب ✓", 22, Color(0.5, 1.0, 0.6), HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var price: int = u["price"]
		var b := _mk_btn("ركّب  ·  %d جنيه" % price, Color(0.2, 0.62, 0.35), 20)
		b.disabled = wallet < price
		b.pressed.connect(_buy_up.bind(uid))
		v.add_child(b)
	return pc

func _hub_garage() -> void:
	var v := VBoxContainer.new()
	v.size = Vector2(1180, 580)
	v.add_theme_constant_override("separation", 8)
	hub_content.add_child(v)
	v.add_child(_mk_label("السيارات", 26, Color(0.7, 0.8, 1.0), HORIZONTAL_ALIGNMENT_RIGHT))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)
	for id in CAR_ORDER:
		row.add_child(_car_card(id))
	v.add_child(_mk_label("التطويرات", 26, Color(0.7, 0.8, 1.0), HORIZONTAL_ALIGNMENT_RIGHT))
	var urow := HBoxContainer.new()
	urow.add_theme_constant_override("separation", 12)
	v.add_child(urow)
	for uid in UPS:
		urow.add_child(_up_card(uid))

func _hub_family() -> void:
	var hb := HBoxContainer.new()
	hb.size = Vector2(1180, 500)
	hb.add_theme_constant_override("separation", 16)
	hub_content.add_child(hb)
	var avg := 0.0
	if ratings.size() > 0:
		for r in ratings:
			avg += float(r)
		avg /= float(ratings.size())
	var mood := "مبسوطين"
	var mcol := Color(0.4, 0.9, 0.5)
	if happiness < 30:
		mood = "زعلانين منك"
		mcol = Color(1.0, 0.4, 0.35)
	elif happiness < 60:
		mood = "مستنيين منك"
		mcol = Color(1.0, 0.8, 0.3)
	var c1 := PanelContainer.new()
	c1.custom_minimum_size = Vector2(570, 0)
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c1.add_theme_stylebox_override("panel", _card_style(Color(0.1, 0.12, 0.18), Color(0.3, 0.36, 0.5), 22, 2))
	hb.add_child(c1)
	var v1 := VBoxContainer.new()
	v1.add_theme_constant_override("separation", 12)
	c1.add_child(v1)
	v1.add_child(_mk_label("العيلة", 36, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER))
	v1.add_child(_mk_label("مراتك وولادك الاتنين", 22, Color(0.7, 0.8, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	v1.add_child(_mk_label("السعادة %d%% · %s" % [happiness, mood], 28, mcol, HORIZONTAL_ALIGNMENT_CENTER))
	v1.add_child(_mk_bar(float(happiness) / 100.0, mcol, 26))
	var cost := RENT + FOOD
	var line := "مصاريف كل يوم: إيجار %d + أكل %d" % [RENT, FOOD]
	if debt_left > 0:
		line += " + قسط %d" % mini(debt_daily, debt_left)
		cost += mini(debt_daily, debt_left)
	v1.add_child(_mk_label(line, 20, Color(0.75, 0.78, 0.85), HORIZONTAL_ALIGNMENT_CENTER))
	v1.add_child(_mk_label("الإجمالي %d جنيه يومياً" % cost, 22, Color(1.0, 0.8, 0.3), HORIZONTAL_ALIGNMENT_CENTER))
	var sb1 := _mk_btn("ابعت 200 جنيه للعيلة", Color(0.2, 0.62, 0.35), 24)
	sb1.custom_minimum_size = Vector2(0, 64)
	sb1.disabled = wallet < 200
	sb1.pressed.connect(_send_amt.bind(200))
	v1.add_child(sb1)
	var sb2 := _mk_btn("ابعت 500 جنيه للعيلة", Color(0.2, 0.45, 0.85), 24)
	sb2.custom_minimum_size = Vector2(0, 64)
	sb2.disabled = wallet < 500
	sb2.pressed.connect(_send_amt.bind(500))
	v1.add_child(sb2)
	var c2 := PanelContainer.new()
	c2.custom_minimum_size = Vector2(570, 0)
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c2.add_theme_stylebox_override("panel", _card_style(Color(0.1, 0.12, 0.18), Color(0.3, 0.36, 0.5), 22, 2))
	hb.add_child(c2)
	var v2 := VBoxContainer.new()
	v2.add_theme_constant_override("separation", 12)
	c2.add_child(v2)
	v2.add_child(_mk_label("هدف الشقة", 36, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER))
	v2.add_child(_mk_label("%d / %d جنيه" % [maxi(wallet, 0), goal], 30, Color(1.0, 0.85, 0.3), HORIZONTAL_ALIGNMENT_CENTER))
	v2.add_child(_mk_bar(float(maxi(wallet, 0)) / float(goal), Color(1.0, 0.75, 0.2), 26))
	v2.add_child(_mk_label("باقي %d جنيه" % maxi(goal - wallet, 0), 22, Color(0.75, 0.78, 0.85), HORIZONTAL_ALIGNMENT_CENTER))
	v2.add_child(_mk_label("الرحلات: %d" % trips_done, 24, Color(0.7, 0.8, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	v2.add_child(_mk_label("متوسط التقييم: %.1f ★" % avg, 24, Color(0.7, 0.8, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	v2.add_child(_mk_label("اليوم رقم %d · مستوى %d" % [day, level], 24, Color(0.7, 0.8, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	var xpb := _mk_bar(float(xp) / float(level * 60), Color(0.3, 0.7, 1.0), 16)
	v2.add_child(xpb)
	var expired := day > lic_exp
	v2.add_child(_mk_label(("الرخصة منتهية!" if expired else "الرخصة سارية لحد يوم %d" % lic_exp), 24, Color(1.0, 0.4, 0.35) if expired else Color(0.5, 1.0, 0.6), HORIZONTAL_ALIGNMENT_CENTER))
	var lb := _mk_btn("جدّد الرخصة  ·  %d جنيه" % LIC_FEE, Color(0.2, 0.45, 0.85), 22)
	lb.disabled = wallet < LIC_FEE
	lb.pressed.connect(_lic_renew)
	v2.add_child(lb)

func _ach_progress(k: String) -> float:
	match k:
		"t1":
			return float(trips_done) / 1.0
		"t10":
			return float(trips_done) / 10.0
		"t50":
			return float(trips_done) / 50.0
		"s5":
			return float(streak5) / 5.0
		"car":
			return float(cars_owned.size() - 1)
		"w10k":
			return float(maxi(wallet, 0)) / 10000.0
	return 0.0

func _hub_ach() -> void:
	var g := GridContainer.new()
	g.columns = 3
	g.size = Vector2(1180, 500)
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 16)
	hub_content.add_child(g)
	for k in ACH_NAMES:
		var done: bool = ach.has(k)
		var pc := PanelContainer.new()
		pc.custom_minimum_size = Vector2(376, 150)
		pc.add_theme_stylebox_override("panel", _card_style(Color(0.1, 0.12, 0.18), Color(1.0, 0.8, 0.25) if done else Color(0.25, 0.3, 0.42), 18, 3 if done else 2))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		pc.add_child(v)
		v.add_child(_mk_label(ACH_NAMES[k], 26, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER))
		if done:
			v.add_child(_mk_label("تم ✓", 24, Color(1.0, 0.8, 0.25), HORIZONTAL_ALIGNMENT_CENTER))
		else:
			v.add_child(_mk_label("لسه", 22, Color(0.6, 0.63, 0.7), HORIZONTAL_ALIGNMENT_CENTER))
			v.add_child(_mk_bar(_ach_progress(k), Color(0.3, 0.7, 1.0), 14))
		g.add_child(pc)

func _buy_up(uid: String) -> void:
	var price: int = UPS[uid]["price"]
	if wallet < price:
		_say("محتاج %d جنيه للتطوير ده" % price)
		return
	wallet -= price
	ups[uid] = true
	_select_car(car_id)
	_say("اتركّب: " + UPS[uid]["name"])

func _buy_car(id: String, installments: bool) -> void:
	var info: Dictionary = CARS[id]
	var price: int = info["price"]
	if installments:
		var down := int(price * 0.3)
		if wallet < down:
			_say("المقدم %d جنيه، مش معاك كفاية" % down)
			return
		wallet -= down
		debt_left = price - down
		debt_daily = int(ceil(float(debt_left) / 5.0))
		_say("اشتريت %s بالتقسيط! مقدم %d" % [info["name"], down])
	else:
		if wallet < price:
			_say("محتاج %d جنيه للعربية دي" % price)
			return
		wallet -= price
		_say("مبروك! اشتريت %s كاش" % info["name"])
	cars_owned.append(id)
	_select_car(id)
	_check_ach()

func _select_car(id: String) -> void:
	car_id = id
	top_speed = float(CARS[id]["top"]) * _mult_speed()
	accel = float(CARS[id]["acc"]) * _mult_acc()
	_mount_car(id)
	_garage_refresh()

func _car_dynamics(dt: float, braking: bool) -> void:
	lacc = lerpf(lacc, (speed - last_speed) / maxf(dt, 0.001), 1.0 - exp(-6.0 * dt))
	last_speed = speed
	yaw_rate = lerpf(yaw_rate, (yaw - last_yaw) / maxf(dt, 0.001), 1.0 - exp(-8.0 * dt))
	last_yaw = yaw
	# spring-damper body motion
	var tp: float = clampf(lacc * 0.0045, -0.07, 0.07)
	var tr: float = clampf(-yaw_rate * speed * 0.0042, -0.09, 0.09)
	pitch_v += ((tp - pitch) * 90.0 - pitch_v * 9.0) * dt
	pitch += pitch_v * dt
	roll_v += ((tr - roll) * 80.0 - roll_v * 8.0) * dt
	roll += roll_v * dt
	var rough: float = clampf(abs(speed) / 25.0, 0.0, 1.0)
	bounce_v += ((0.0 - bounce) * 140.0 - bounce_v * 11.0) * dt
	bounce_v += (rng.randf() - 0.5) * 0.9 * rough
	bounce += bounce_v * dt
	if car_pivot != null:
		car_pivot.rotation = Vector3(pitch, 0.0, roll)
		car_pivot.position.y = bounce * 0.5
	# wheels
	wheel_spin += speed * dt / 0.36
	for w in wheels:
		var wn: Node3D = w["n"]
		var rb: Basis = w["rest"]
		var st: float = (steer * 0.55) if w["front"] else 0.0
		if w["steer"] != null:
			(w["steer"] as Node3D).basis = Basis(Vector3.UP, st)
			wn.basis = rb * Basis(Vector3.RIGHT, wheel_spin * float(w["sg"]))
		else:
			wn.basis = Basis(Vector3.UP, st) * rb * Basis(Vector3.RIGHT, wheel_spin * float(w["sg"]))
	# lights
	var brk := braking and speed > 0.5
	for bmat in brake_mats:
		var mm: StandardMaterial3D = bmat
		mm.emission_energy_multiplier = 4.0 if (brk or cp_stop) else 0.6
	var ne: float = clampf((1.8 - sun.light_energy) * 5.0, 1.0, 8.0)
	for hl in head_lights:
		(hl as SpotLight3D).light_energy = ne
	shake_t = maxf(0.0, shake_t - dt)
	# gearbox model for the engine sound
	var tsp: float = maxf(top_speed, 1.0)
	var gs: float = tsp / 5.0
	gear = clampi(int(abs(speed) / gs) + 1, 1, 5)
	var inGear: float = fmod(abs(speed), gs) / gs
	if abs(speed) >= tsp * 0.999:
		inGear = 1.0
	var tgt: float = 1100.0 + (gear * 0.0 + inGear) * 3600.0 + (500.0 if in_gas else 0.0)
	rpm = lerpf(rpm, tgt, 1.0 - exp(-10.0 * dt))

func _audio_init() -> void:
	audio = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.3
	audio.stream = gen
	audio.volume_db = -6.0
	add_child(audio)
	audio.play()
	apb = audio.get_stream_playback()

func _audio_fill() -> void:
	if apb == null:
		return
	var n: int = apb.get_frames_available()
	if n <= 0:
		return
	var sr := 22050.0
	var eng_f: float = rpm / 60.0 * 2.0
	var load_g: float = 0.12 + (0.1 if in_gas else 0.0)
	for i in n:
		var s := 0.0
		eng_ph += eng_f / sr
		if eng_ph > 1.0:
			eng_ph -= 1.0
		var saw: float = eng_ph * 2.0 - 1.0
		s += (sin(eng_ph * TAU) * 0.55 + sin(eng_ph * 2.0 * TAU) * 0.3 + sin(eng_ph * 3.0 * TAU) * 0.18 + saw * 0.12) * load_g
		s += (rng.randf() - 0.5) * 0.02
		if horn_t > 0.0:
			horn_ph += 420.0 / sr
			if horn_ph > 1.0:
				horn_ph -= 1.0
			s += sin(horn_ph * TAU) * 0.16 + sin(horn_ph * 1.25 * TAU) * 0.08
		if siren_on:
			var sf := 700.0 + 300.0 * sin(Time.get_ticks_msec() * 0.006)
			siren_ph += sf / sr
			if siren_ph > 1.0:
				siren_ph -= 1.0
			s += sin(siren_ph * TAU) * 0.05
		if crash_t > 0.0:
			s += (rng.randf() - 0.5) * crash_t * 1.8
		if door_t > 0.0:
			s += sin(door_t * 60.0 * TAU) * door_t * 1.6
		if radio_on:
			note_ph += SCALE[TUNE[note_i]] / sr
			if note_ph > 1.0:
				note_ph -= 1.0
			var env: float = clampf(radio_t / 0.35, 0.0, 1.0)
			s += sin(note_ph * TAU) * 0.09 * env + sin(note_ph * 0.5 * TAU) * 0.04 * env
		apb.push_frame(Vector2(s, s))
	var dt := float(n) / sr
	horn_t = maxf(0.0, horn_t - dt)
	door_t = maxf(0.0, door_t - dt)
	crash_t = maxf(0.0, crash_t - dt)
	if radio_on:
		radio_t -= dt
		if radio_t <= 0.0:
			radio_t = 0.35
			note_i = (note_i + 1) % TUNE.size()

func _say(t: String) -> void:
	msg_l.text = t
	msg_t = 3.5

func _repair() -> void:
	if not broken:
		return
	var cost := 300
	wallet -= cost
	damage = 0.0
	broken = false
	repair_b.visible = false
	_say("اتصلحت العربية -%d جنيه" % cost)

func _stations(cz: float) -> void:
	# fuel station every 800 m: stop within 20 m at slow speed to refuel
	var k := roundf((80.0 - cz) / 800.0)
	var sz := 80.0 - k * 800.0 - 400.0
	if k >= 0 and abs(cz - sz) < 20.0 and abs(speed) < 3.0 and fuel < 95.0:
		var liters := 95.0 - fuel
		var cost := int(liters * 0.35)
		fuel = 100.0
		wallet -= cost
		_say("تموين بنزين -%d جنيه" % cost)

func _area(z: float) -> String:
	var i := int(maxf(0.0, 80.0 - z) / 110.0) % AREAS.size()
	return AREAS[i]

func _mk_pax() -> void:
	pax_shirt = StandardMaterial3D.new()
	pax = _person("mm_suit", "Walk")
	pax.visible = false
	add_child(pax)

func _walk_pax(from: Vector3, to: Vector3, a: float) -> void:
	pax.position = from.lerp(to, a)
	if (to - from).length() > 0.1:
		var d := (to - from).normalized()
		pax.rotation.y = atan2(d.x, d.z)

func _mk_marker() -> void:
	marker = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1.4
	c.bottom_radius = 1.4
	c.height = 14.0
	marker.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.1, 1.0, 0.4, 0.35)
	m.emission_enabled = true
	m.emission = Color(0.1, 1.0, 0.4)
	m.emission_energy_multiplier = 1.5
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override = m
	marker.visible = false
	add_child(marker)

func _offer() -> void:
	var cz := car.position.z
	trip_n += 1
	drop_x = 0.0
	var d := 0.0
	if abs(car.position.x) > 8.0:
		car.position = Vector3(0, car.position.y, cz)
		yaw = 0.0
	if trip_n % 2 == 0:
		var c0: float = CROSS[0]
		var c1: float = CROSS[1]
		pick_z = c0 + rng.randf_range(50.0, 110.0)
		drop_z = rng.randf_range(c1 + 45.0, c0 - 45.0)
		drop_x = NS_X
		if cz < pick_z + 40.0:
			car.position = Vector3(0, car.position.y, c0 + 180.0)
			yaw = 0.0
			speed = 0.0
		d = (pick_z - c0) + NS_X + (c0 - drop_z)
	else:
		pick_z = cz - rng.randf_range(60.0, 180.0)
		drop_z = pick_z - rng.randf_range(150.0, 380.0)
		if drop_z < float(CROSS[1]) + 60.0 or drop_z < -LEN + 30:
			pick_z = 20.0
			drop_z = -250.0
			car.position.z = 70.0
		d = pick_z - drop_z
	base_fare = int(25.0 + d * 0.45)
	offer = base_fare
	fare = base_fare
	nm_l.text = "%s   ★ %.1f" % [PAX_NAMES[rng.randi() % PAX_NAMES.size()], 4.2 + rng.randf() * 0.8]
	pk_l.text = "●  من: %s" % _area(pick_z)
	dr_l.text = "●  إلى: %s" % _area(drop_z)
	st_l.text = "%d م · حوالي %d دقيقة · السعر المقترح %d" % [int(d), maxi(1, int(d / 220.0)), base_fare]
	offer_l.text = "%d جنيه" % offer
	panel.visible = true
	panel.position.y = 760.0
	create_tween().tween_property(panel, "position:y", 20.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	state = "offer"

func _bump(v: int) -> void:
	if state != "offer":
		return
	offer = clampi(offer + v, int(base_fare * 0.5), int(base_fare * 2.0))
	offer_l.text = "%d جنيه" % offer

func _accept() -> void:
	if state != "offer":
		return
	var p := 1.0
	if offer > base_fare:
		p = clampf(1.0 - float(offer - base_fare) / (base_fare * 0.6), 0.03, 1.0)
	if rng.randf() > p:
		status_l.text = "الراكب رفض السعر %d. جرّب أقل" % offer
		offer = maxi(base_fare, int(offer * 0.85))
		offer_l.text = "%d جنيه" % offer
		return
	fare = offer
	panel.visible = false
	state = "pickup"
	pick_side = 1.0 if rng.randf() < 0.5 else -1.0
	pax_shirt.albedo_color = Color.from_hsv(rng.randf(), 0.55, 0.85)
	pax.position = Vector3(pick_side * 8.2, 0, pick_z)
	pax.rotation_degrees.y = 90.0 if pick_side > 0 else -90.0
	pax.visible = true
	marker.visible = true
	(marker.material_override as StandardMaterial3D).emission = Color(0.1, 1.0, 0.4)
	marker.position = Vector3(3.5, 7.0, pick_z)

func _decline() -> void:
	if state != "offer":
		return
	panel.visible = false
	state = "wait"
	wait_t = 2.0

func _trip(dt: float) -> void:
	var cz := car.position.z
	area_l.text = _area(cz)
	var avg := 0.0
	for r in ratings:
		avg += r
	if ratings.size() > 0:
		avg /= ratings.size()
	wallet_l.text = "المحفظة: %d جنيه · رحلات: %d · ★ %.1f" % [wallet, trips_done, avg]
	save_t += get_physics_process_delta_time()
	if save_t > 20.0 and not OS.get_cmdline_user_args().has("shot"):
		save_t = 0.0
		_save_game()
	match state:
		"wait":
			status_l.text = "بنستنى طلب جديد..."
			wait_t -= dt
			if wait_t <= 0.0:
				_offer()
		"offer":
			status_l.text = "طلب جديد"
		"pickup":
			var d: float = abs(cz - pick_z)
			status_l.text = "روح للراكب: %d م" % int(d)
			if d < 9.0 and abs(speed) < 9.0:
				state = "board"
				pax_t = 0.0
				door_t = 0.2
		"board":
			status_l.text = "الراكب بيركب..."
			pax_t += dt
			var a := clampf(pax_t / 1.4, 0.0, 1.0)
			_walk_pax(Vector3(pick_side * 8.2, 0, pick_z), car.position + Vector3(pick_side * 1.7, 0, 0), a)
			if a >= 1.0:
				pax.visible = false
				state = "drop"
				_say("الراكب ركب")
				marker.position = Vector3(drop_x + 3.5, 7.0, drop_z)
				(marker.material_override as StandardMaterial3D).emission = Color(0.2, 0.6, 1.0)
		"drop":
			var d2: float = abs(cz - drop_z)
			if drop_x > 0.0:
				d2 = Vector2(cz - drop_z, car.position.x - drop_x).length()
			status_l.text = "وصّل الراكب: %d م" % int(d2)
			if drop_x > 0.0:
				var hint := _nav_hint()
				if hint != "":
					status_l.text = hint
			if d2 < 9.0 and abs(speed) < 9.0:
				state = "unboard"
				pax_t = 0.0
				door_t = 0.2
				pax.position = car.position + Vector3(pick_side * 1.7, 0, 0)
				pax.visible = true
		"unboard":
			status_l.text = "الراكب بينزل..."
			pax_t += dt
			var a2 := clampf(pax_t / 1.4, 0.0, 1.0)
			_walk_pax(car.position + Vector3(pick_side * 1.7, 0, 0), Vector3(drop_x + pick_side * 8.2, 0, drop_z), a2)
			if a2 >= 1.0:
				pax.visible = false
				var rt := clampi(5 - int(trip_damage / 12.0), 1, 5)
				var tip := 0
				if rt >= 4 and rng.randf() < (0.8 if ups.has("ac") else 0.5):
					tip = int(fare * 0.1)
				ratings.append(rt)
				trip_damage = 0.0
				wallet += fare + tip
				trips_done += 1
				_say("تقييم %d ★  +%d بقشيش" % [rt, tip])
				_gain_xp(10 + rt * 4)
				streak5 = streak5 + 1 if rt == 5 else 0
				_check_ach()
				marker.visible = false
				status_l.text = "وصلنا ✓ +%d جنيه" % fare
				state = "wait"
				wait_t = 3.0

func _shot_setup() -> void:
	tod = 0.75
	weather = 1
	if OS.get_cmdline_user_args().has("day"):
		tod = 0.4
		weather = 0
	if OS.get_cmdline_user_args().has("dusk"):
		tod = 0.725
		weather = 0
	weather_t = 999.0
	car.position.z = -10.0
	wallet = 1240
	happiness = 65
	day = 3
	level = 4
	xp = 95
	trips_done = 12
	fam_panel.visible = false
	ach["t1"] = true
	ach["t10"] = true
	_update_fam()
	var ua := OS.get_cmdline_user_args()
	if ua.has("ppl"):
		for i in 6:
			var pn: Node3D = peds[i]["n"]
			pn.position = Vector3((ROAD_W / 2 + 1.6) * (1.0 if i % 2 == 0 else -1.0) * 0.8, 0, car.position.z - 9.0 - float(i) * 2.2)
	if ua.has("offer"):
		_offer()
		panel.position.y = 20.0
	if ua.has("xp"):
		tl_t = 17.0
		var xi := 0
		for p in xwalk:
			p["state"] = 1
			p["n"].position.x = -4.0 + float(xi) * 2.2
			xi += 1
	if ua.has("tt"):
		var c0t: float = CROSS[0]
		var pp2 := Vector3(-3.0, 0, c0t + 70.0)
		car.position = pp2
		prev_pos = pp2
		shot_cam = true
		cam.position = Vector3(3.0, 7.0, c0t + 24.0)
		cam.look_at(Vector3(18.0, 0.5, c0t + 2.0))
		cam.fov = 60.0
		var pz1: float = c0t + 14.0
		var k := 0
		for t in traffic:
			if bool(t["on"]) or k >= 3:
				continue
			t["zc"] = pz1 - 14.0
			t["turn"] = 1 if k == 0 else 2
			t["h"] = -0.7 if k == 0 else -PI * 0.5
			t["n"].rotation.y = t["h"]
			t["n"].position = Vector3(9.0, 0, c0t + 5.0) if k == 0 else Vector3(14.0 + 9.0 * float(k), 0, c0t + 1.75)
			k += 1
	if ua.has("dmg"):
		damage = 72.0
		_fx_step(0.0)
		fx_smoke.preprocess = 2.0
		fx_smoke.emitting = true
		fx_smoke.restart()
		fx_smoke.emitting = true
		_sparks_burst(30.0)
		fx_spark.preprocess = 0.12
		fx_spark.restart()
	if ua.has("pol"):
		_pol_start()
		if pol != null:
			pol.position.z = car.position.z - 16.0
			pol_state = 2
			pol_t = -100.0
			pol.position.x = 3.0
	if ua.has("cock"):
		_toggle_cam()
	if ua.has("cp"):
		cp_stop = true
		cp_l.text = "🚔 الشرطي: قف على جنب!\nرخصتك وورق العربية لو سمحت"
		cp_b1.text = "اعرض الرخصة"
		cp_b2.text = "كمّل وهرب (غرامة 300)"
		cp_panel.visible = true
	if ua.has("seq"):
		state = "drop"
		drop_x = NS_X
		drop_z = float(CROSS[1]) + 60.0
		pax.visible = false
		marker.visible = true
		marker.position = Vector3(drop_x + 3.5, 7.0, drop_z)
		var c0: float = CROSS[0]
		var pp := Vector3(0, 0, c0 + 60.0)
		var yw := 0.0
		if ua.has("tl"):
			pp = Vector3(3.5, 0, c0 + (13.0 if ua.has("xp") else 24.0))
		elif ua.has("t1"):
			pp = Vector3(1.0, 0, c0 + 2.0)
			yw = -0.6
		elif ua.has("t2"):
			pp = Vector3(NS_X - 90.0, 0, c0 + 1.8)
			yw = -PI / 2.0
		elif ua.has("t3"):
			pp = Vector3(NS_X - 1.8, 0, c0 - 5.0)
			yw = 0.5
		elif ua.has("t4"):
			pp = Vector3(NS_X + 1.8, 0, c0 - 60.0)
			yw = 0.0
		car.position = pp
		prev_pos = pp
		yaw = yw
		car.rotation.y = yw
		var fw := Vector3(-sin(yw), 0, -cos(yw))
		cam.position = pp - fw * 7.5 + Vector3(0, 2.8, 0)
		_nav_hint()
	if ua.has("car3q"):
		shot_cam = true
		for a in ua:
			if String(a).begins_with("cid_"):
				_mount_car(String(a).substr(4))
		state = "none"
		in_gas = false
		car.position = Vector3(0, 0, -20)
		car.rotation.y = 0.0
		cam.position = Vector3(4.2, 1.5, -15.0)
		cam.look_at(Vector3(0, 0.7, -20))
		cam.fov = 40.0
	if ua.has("hubg"):
		_open_hub("garage")
	elif ua.has("hubf"):
		_open_hub("family")
	elif ua.has("huba"):
		_open_hub("ach")

func _physics_process(dt: float) -> void:
	var l := in_left or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var r := in_right or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var g := in_gas or touches.values().has("gas") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var b := in_brake or touches.values().has("brake") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
	if cp_stop:
		g = false
		b = true
		if speed > 0.5:
			speed -= 18.0 * dt
	if g:
		var frac := clampf(speed / maxf(top_speed, 1.0), 0.0, 1.0)
		speed += accel * dt * (1.2 - 1.0 * pow(frac, 1.6)) if speed >= 0.0 else 30.0 * dt
	elif b:
		if speed > 0.3:
			speed -= 28.0 * dt
		elif speed < -0.3:
			speed += 28.0 * dt
		else:
			speed = speed - 8.0 * dt
	else:
		speed = move_toward(speed, 0.0, (2.5 + abs(speed) * 0.18) * dt)
	speed = clampf(speed, -6.0, top_speed)
	if broken or fuel <= 0.0:
		speed = move_toward(speed, 0.0, 20.0 * dt)
	if wheel_idx == -1:
		wheel_rot = lerpf(wheel_rot, 0.0, 1.0 - exp(-9.0 * dt))
	var target: float = -wheel_rot / WHEEL_LIM
	if abs(target) < 0.05:
		target = 0.0
	if l:
		target = 1.0
	if r:
		target = -1.0
	steer = lerpf(steer, target, 1.0 - exp(-12.0 * dt))
	var rate: float = 1.3 / (1.0 + abs(speed) / 14.0)
	yaw += steer * dt * rate * clampf(abs(speed) / 4.0, 0.0, 1.0) * sign(speed)
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	car.position += fwd * speed * dt
	if not _on_road(car.position):
		var tryx := Vector3(prev_pos.x, 0, car.position.z)
		var tryz := Vector3(car.position.x, 0, prev_pos.z)
		if _on_road(tryx):
			car.position = Vector3(prev_pos.x, car.position.y, car.position.z)
		elif _on_road(tryz):
			car.position = Vector3(car.position.x, car.position.y, prev_pos.z)
		else:
			car.position = Vector3(prev_pos.x, car.position.y, prev_pos.z)
		speed *= 0.85
	prev_pos = car.position
	car.rotation.y = yaw
	_car_dynamics(dt, b)
	if cockpit:
		_rig_update()
		var rt := Vector3(cos(yaw), 0, -sin(yaw))
		cam.position = car.position - rt * 0.45 + Vector3(0, 1.3, 0) + fwd * 0.3
		cam.look_at(cam.position + fwd * 10.0 + rt * steer * 1.5 + Vector3(0, -0.15, 0))
	elif not shot_cam:
		var sf: float = clampf(abs(speed) / maxf(top_speed, 1.0), 0.0, 1.0)
		var want := -fwd * (6.6 + sf * 1.8) + Vector3(0, 2.4 + sf * 0.35, 0)
		if cam_off == Vector3.ZERO:
			cam_off = want
		cam_off = cam_off.lerp(want, 1.0 - exp(-4.5 * dt))
		cam.position = car.position + cam_off
		cam.look_at(car.position + fwd * 6.0 + Vector3(0, 1.0, 0))
		cam.fov = lerpf(cam.fov, 60.0 + sf * 16.0 + (3.0 if lacc > 4.0 else 0.0), 1.0 - exp(-3.0 * dt))
		if shake_t > 0.0:
			cam.position += Vector3(rng.randf() - 0.5, rng.randf() - 0.5, 0.0) * shake_t * 0.6
	hud.text = "%d" % int(abs(speed) * 3.6)
	_trip(dt)
	_daynight(dt)
	_peds_step(dt)
	_traffic_step(dt)
	_fx_step(dt)
	_xp_step(dt)
	_tl_step(dt)
	_pol_step(dt)
	_xt_step(dt)
	_checkpoint_step()
	_stations(car.position.z)
	fuel = maxf(0.0, fuel - abs(speed) * dt * (0.0084 if ups.has("tank") else 0.012))
	fuel_l.text = "بنزين %d%% · مستوى %d (%d/%d)" % [int(fuel), level, xp, level * 60]
	dmg_l.text = "ضرر %d%%" % int(minf(damage, 100.0))
	_update_fam()
	if wallet >= goal:
		goal *= 2
		_say("مبروك! حققت هدفك! هدف جديد: %d جنيه" % goal)
	if fuel <= 0.0 and not broken:
		_say("البنزين خلص!")
	msg_t -= dt
	if msg_t <= 0.0 and state != "wait" and msg_l.text != "":
		msg_l.text = ""
	if car.position.z < -LEN + 40 and state == "wait":
		car.position.z = 80

var _fr := 0
func _process(_d: float) -> void:
	siren_on = false
	for cpz in checkpoints:
		if abs(float(cpz) - car.position.z) < 70.0:
			siren_on = true
	_audio_fill()
	if OS.get_cmdline_user_args().has("shot"):
		_fr += 1
		if _fr == 4 and state == "wait" and not OS.get_cmdline_user_args().has("offer") and not OS.get_cmdline_user_args().has("seq") and not OS.get_cmdline_user_args().has("car3q"):
			_offer()
		if _fr == 5 and not OS.get_cmdline_user_args().has("offer") and not OS.get_cmdline_user_args().has("seq") and not OS.get_cmdline_user_args().has("car3q"):
			pick_z = car.position.z - 30.0
			_accept()
		if _fr == 2 and not OS.get_cmdline_user_args().has("seq") and not OS.get_cmdline_user_args().has("car3q"):
			in_gas = true
		if _fr == 29:
			print("DBG car ", car.global_position, " cam ", cam.global_position, " wheels ", wheels.size(), " model ", car_model, " vis ", car.visible, car_pivot.global_position)
		if _fr == 30:
			var img := get_viewport().get_texture().get_image()
			img.save_png("/tmp/gshot.png")
			get_tree().quit()
