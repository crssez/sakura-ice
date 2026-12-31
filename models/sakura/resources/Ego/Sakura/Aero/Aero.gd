extends Spatial

export(bool) var debug_force_spoiler = false
export(bool) var debug_deceleration = false

const SKIN = preload("res://Ego/Sakura/Aero/Skin.shader")
const PIVOT = Vector3(-2.05, 0.82, 0)
const MOUNT = Vector3(-2.0495, 0.81883, 0.325)
const SAMPLE_TIMEOUT = 0.25
const DOWN_TIME = 0.15
const HOLD_TIME = 1.5

onready var car = get_node("../../..")
onready var blade = $Blade
var skin = ShaderMaterial.new()
var stays = []
var lip = MeshInstance.new()
var travel = 0.0
var hold = 0.0
var clock = 0.0
var previous_rate = -1.0
var elapsed = 1.0
var falling = 0.0
var moving = false
var slowing = false
var simulating = false

func _ready():
    # Blade vertices and the hatch glass use the same closed car coordinates.
    _hatch_lip()
    skin.shader = SKIN
    blade.set_surface_material(2, skin)
    var trim = SpatialMaterial.new()
    trim.flags_unshaded = true
    trim.params_cull_mode = SpatialMaterial.CULL_DISABLED
    trim.albedo_color = Color(0.16, 0.81, 1.0)
    blade.set_surface_material(1, trim)
    var rod = CylinderMesh.new()
    rod.top_radius = 0.013
    rod.bottom_radius = 0.022
    rod.radial_segments = 10
    rod.rings = 0
    rod.height = 1.0
    var metal = SpatialMaterial.new()
    metal.flags_unshaded = true
    metal.albedo_color = Color(0.18, 0.28, 0.39)
    rod.material = metal
    for side in [-1, 1]:
        var stay = MeshInstance.new()
        stay.mesh = rod
        stay.name = "StayLeft" if side < 0 else "StayRight"
        add_child(stay)
        stays.append(stay)
    car.get_node("IceFlare").connect("wheel_sample", self, "_wheel_sample")
    _pose(0.0)

# The moving hatch ends at the glass frame. The painted deck under the blade
# stays on the body, so expose the curved mounting lip when the hatch lifts.
func _hatch_lip():
    var frame = [Vector2(-1.9397,0.8565), Vector2(-1.9362,0.8570),
        Vector2(-1.9275,0.8565), Vector2(-1.9110,0.8583), Vector2(-1.8876,0.8617)]
    var edge = [Vector2(-1.9990,0.8472), Vector2(-1.9971,0.8473),
        Vector2(-1.9942,0.8462), Vector2(-1.9899,0.8454), Vector2(-1.9803,0.8449)]
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    st.set_material(preload("res://Ego/Sakura/M6.tres"))
    for row in range(-4,4):
        for corner in [0,1,3,0,3,2]:
            var i = row + (corner >> 1)
            var p = frame[abs(i)] if (corner & 1) else edge[abs(i)]
            st.add_normal(Vector3(-0.2,0.98,0))
            st.add_uv(Vector2(0.60,0.96))
            st.add_vertex(Vector3(p.x,p.y,i*0.05))
    lip.mesh = st.commit()
    lip.name = "HatchLip"
    lip.visible = false
    add_child(lip)

func _pose(t):
    # Lift the swept tips clear of the deck before applying full pitch.
    var pitch = Basis(Vector3(0, 0, 1), -deg2rad(25.0) * t * (0.6 + 0.4*t))
    blade.transform = Transform(pitch, PIVOT - pitch * PIVOT + Vector3(-0.140, 0.081, 0) * t)
    skin.set_shader_param("travel", t)
    # While seated use the original deck artwork and leave only the blue seam.
    _seated(t == 0.0 and not _hatch_open())
    for i in range(2):
        var stay = stays[i]
        stay.visible = t > 0.025
        if not stay.visible:
            continue
        var anchor = Vector3(MOUNT.x, MOUNT.y, MOUNT.z * (2*i-1))
        var top = blade.transform * (anchor - Vector3.UP * 0.018 * smoothstep(0.0, 0.60, t))
        var bottom = anchor - Vector3.UP * 0.001
        var span = top - bottom
        var tilt = atan2(-span.x, span.y)
        stay.transform = Transform(Basis(Vector3(0,0,1), tilt), (top+bottom)*0.5)
        stay.scale = Vector3(1, span.length(), 1)

func _seated(on_deck):
    var overlay = skin if on_deck else null
    if blade.get_surface_material(0) != overlay:
        blade.set_surface_material(0, overlay)

func _reset_motion():
    previous_rate = -1.0
    elapsed = 1.0
    moving = false
    slowing = false
    falling = 0.0

func _hatch_open():
    return car.trunk_open or abs(get_parent().rotation.z) > 0.0001

func _wheel_sample(rate, interval):
    if not debug_deceleration and not debug_force_spoiler and not _hatch_open():
        _observe(rate, interval)

func _observe(rate, interval):
    # Wheel angle in rad/s, before the flame length limiter. A missing update
    # expires the sample rather than contributing a zero-speed braking event.
    elapsed = 0.0
    moving = rate > (0.30 if moving else 0.65)
    if previous_rate >= 0.0 and moving and interval > 0.0 and interval <= SAMPLE_TIMEOUT:
        var drop = (previous_rate - rate) / interval
        if drop > (0.55 if falling > 0.0 else 2.0):
            falling += interval
        else:
            falling = 0.0
    else:
        falling = 0.0
    previous_rate = rate
    slowing = falling >= DOWN_TIME - 0.00001

func _process(delta):
    lip.visible = abs(get_parent().rotation.z) > 0.005
    if _hatch_open():
        _reset_motion()
        hold = 0.0
        clock = 0.0
        _seated(false)
        if travel > 0.0:
            travel = 0.0
            _pose(0.0)
        return
    if travel == 0.0:
        _seated(true)
    var debug = debug_force_spoiler or debug_deceleration
    if debug != simulating:
        _reset_motion()
        hold = 0.0
        clock = 0.0
        simulating = debug
    elapsed += delta
    if debug_deceleration:
        clock = fmod(clock + delta, 4.8)
        _observe(17.0 * (1.0 - smoothstep(0.5, 1.7, clock)), delta)
    elif elapsed > SAMPLE_TIMEOUT:
        _reset_motion()
    # Side brake lamps double as indicators on the North American rear assembly.
    var braking = car.get_node("Brake_Lights_Center").visible or car.get_node("Brake_Lights_GLOBAL").visible
    if debug_force_spoiler or (moving and (slowing or braking)):
        hold = HOLD_TIME
    else:
        hold = max(0.0, hold - delta)
    var next = min(1.0, travel + delta / 0.4) if hold > 0.0 else max(0.0, travel - delta / 0.8)
    if next != travel:
        travel = next
        _pose(smoothstep(0.0, 1.0, travel))
