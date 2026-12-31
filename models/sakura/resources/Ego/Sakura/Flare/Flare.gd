extends Spatial

const SILL = preload("res://Ego/Sakura/Flare/Sill.shader")
const PLUME = preload("res://Ego/Sakura/Flare/Plume.shader")
const OUTLET = Vector3(-2.228, 0.221, 0.370)
export(bool) var debug_force_flow = false
export(bool) var debug_motion = false
var wheels = []
var previous = {}
var jets = []
var flow = 0.0
var speed = 0.0
var age = 1.0
var last_report = 0.0

func _ready():
    var car = get_parent()
    if car.has_method("get_wheel_rotation_objects"):
        for w in car.get_wheel_rotation_objects():
            if w is Spatial:
                wheels.append(w)
    if wheels.empty():
        for pos in ["LR","RR","LF","RF"]:
            var w = car.get_node_or_null("Spatials/Wheel_"+pos+"_Spatial")
            if w:
                wheels.append(w)
    var strip = ShaderMaterial.new()
    strip.shader = SILL
    for i in range(2):
        var side = 2*i-1
        _panels("IceSill", [[Vector3(1.10,0.012,side*0.45), Vector3(-2.27,0,0), Vector3(0,0,side*1.03)]], strip)
        var outlet = Vector3(OUTLET.x, OUTLET.y, side*OUTLET.z)
        for core in [false,true]:
            var mat = ShaderMaterial.new()
            mat.shader = PLUME
            mat.set_shader_param("phase",1.73 if side==1 else 0.0)
            mat.set_shader_param("core",core)
            mat.render_priority = 2 if core else 3
            var jet = _instance("Core" if core else "Envelope",_tube(core),mat)
            jet.translation = outlet
            jet.visible = false
            jet.extra_cull_margin = 0.18
            jets.append(jet)
    _sample()

func _instance(label, mesh_data, mat):
    var obj = MeshInstance.new()
    obj.name = label + str(get_child_count())
    obj.mesh = mesh_data
    obj.material_override = mat
    obj.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
    add_child(obj)
    return obj

func _panels(label, panels, mat):
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for panel in panels:
        for uv in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
            st.add_uv(uv)
            st.add_vertex(panel[0] + panel[1]*uv.x + panel[2]*uv.y)
    return _instance(label,st.commit(),mat)

# Closed around the exhaust axis, with a common vertex at the tip.
func _tube(core):
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j in range(20):
        for i in range(14):
            for index in [0,1,3,0,3,2]:
                var t = (j+(index & 1))/20.0
                var a = 2.0*PI*(i+(index >> 1))/14.0
                var r = (0.049 if core else 0.065)*(1.0-t)*(1.0+2.4*t)
                st.add_uv(Vector2(t,a))
                st.add_vertex(Vector3(-t*(0.77 if core else 1.0),r*cos(a)*0.87,r*sin(a)*1.12))
    return st.commit()

# Compare complete rotations, ignoring scale. Track factory wheel replacements
# by identity so a newly attached hub starts with zero measured roll.
func _sample():
    var current = {}
    var peak = 0.0
    var source = "idle"
    var axis = Vector3.ZERO
    for w in wheels:
        if not is_instance_valid(w):
            continue
        var front = "_LF_" in w.name or "_RF_" in w.name
        var nodes = [w]
        for child in w.get_children():
            if child is Spatial:
                nodes.append(child)
                for hub in child.get_children():
                    if hub is Spatial:
                        nodes.append(hub)
        for node in nodes:
            var id = node.get_instance_id()
            var basis = node.transform.basis.orthonormalized()
            current[id] = basis
            if not previous.has(id):
                continue
            # Resolve steering in parent space even after the tire has rolled.
            var q = Quat(basis*previous[id].transposed()).normalized()
            var vec = Vector3(q.x,q.y,q.z)
            if front:
                vec.y = 0.0
            var angle = 2.0*atan2(vec.length(),abs(q.w))
            if angle>peak:
                peak = angle
                if debug_motion:
                    source = str(node.get_path())
                    axis = vec.normalized()
    previous = current
    if debug_motion and last_report>=0.5:
        print("IceFlare ",source," axis=",axis," rad=",peak," interval=",age)
        last_report = 0.0
    return peak

func _process(delta):
    age = min(1.0,age+delta)
    last_report += delta
    var angle = _sample()
    if angle>0.0005 and delta>0.0 and delta<0.3:
        if age<=0.25:
            # Angular speed is a visual proxy, never a vehicle speed reading.
            speed = lerp(speed,clamp(angle/age/26.0,0.0,1.0),0.38)
            flow = min(1.0,flow+max(0.5,delta*8.0))
        age = 0.0
    if age>=0.28:
        flow = 0.0
        speed = 0.0
    elif age>0.17:
        flow = min(flow,(0.28-age)/0.11)
    if debug_force_flow:
        flow = 1.0
        speed = 1.0
    for jet in jets:
        jet.visible = flow>0.0
        if jet.visible:
            jet.scale.x = 0.54+0.39*speed
            jet.material_override.set_shader_param("flow",flow)
