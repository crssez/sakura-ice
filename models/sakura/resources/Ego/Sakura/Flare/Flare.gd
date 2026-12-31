extends Spatial

signal wheel_sample(rate, interval)

const SILL = preload("res://Ego/Sakura/Flare/Sill.shader")
const PLUME = preload("res://Ego/Sakura/Flare/Plume.shader")
const OUTLET = Vector3(-2.228, 0.221, 0.370)
export(bool) var debug_force_flow = false
export(bool) var debug_motion = false
export(bool) var debug_acceleration = false
const SPARK = preload("res://Ego/Sakura/Flare/Spark.shader")
const BANDS = preload("res://Ego/Sakura/Flare/Bands.shader")
var banks = []
var bands = []
var spark_mat = ShaderMaterial.new()
var burst_left = 0.0
var cooldown = 0.0
var rise = 0.0
var clock = 0.0
var was_sim = false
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
    spark_mat.shader = SPARK
    spark_mat.render_priority = 5
    var streak = _streak_mesh()
    var rings = _bands_mesh()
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
        var rim = ShaderMaterial.new()
        rim.shader = BANDS
        rim.render_priority = 4
        rim.set_shader_param("phase",0.11*side)
        var band = _instance("Bands",rings,rim)
        band.translation = outlet
        band.visible = false
        band.extra_cull_margin = 1.5
        bands.append(band)
        _bank(outlet,streak,false)
        _bank(outlet,streak,true)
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

# Crossed, velocity-aligned quads stay visible from either side.
func _streak_mesh():
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    st.set_material(spark_mat)
    for across in [Vector3.RIGHT, Vector3(0,0,1)]:
        for i in [0,1,3,0,3,2]:
            var uv = Vector2(i & 1,i >> 1)
            st.add_uv(uv)
            st.add_vertex(across * (uv.x-0.5)*0.014 + Vector3.UP * (uv.y-0.5)*0.118)
    return st.commit()

func _bank(outlet, geometry, extra):
    var p = CPUParticles.new()
    p.name = ("Burst" if extra else "Sparks") + str(banks.size())
    p.emitting = false
    p.visible = false
    p.mesh = geometry
    p.local_coords = true
    p.translation = outlet
    p.direction = Vector3(-1,0,0)
    p.flag_align_y = true
    p.gravity = Vector3(0,0.48,0)
    p.emission_shape = CPUParticles.EMISSION_SHAPE_SPHERE
    p.emission_sphere_radius = 0.065
    p.spread = 13.0 if extra else 10.0
    p.initial_velocity = 3.6 if extra else 2.85
    p.initial_velocity_random = 0.4
    p.scale_amount_random = 0.35
    p.amount = 36 if extra else 28
    p.lifetime = 0.36
    p.lifetime_randomness = 0.28
    p.randomness = 0.38
    p.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
    p.extra_cull_margin = 1.5
    add_child(p)
    banks.append(p)

# UV.y selects one of three Mach rings, the wave or the nozzle glow.
func _bands_mesh():
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for kind in range(5):
        for view in [-1.0,1.0]:
            for i in range(24):
                for j in [0,1,3,0,3,2]:
                    var a = 2.0*PI*(i+(j >> 1))/24.0
                    st.add_uv(Vector2(j & 1,kind))
                    st.add_vertex(Vector3(view,cos(a),sin(a)))
    return st.commit()

func _effects(delta, previous_speed):
    var sim = debug_acceleration or debug_force_flow
    if sim:
        clock = fmod(clock+delta,1.8)
        flow = 1.0
        speed = 1.0 if debug_force_flow else 0.14+0.83*smoothstep(0.35,0.60,clock)
    elif was_sim:
        flow = 0.0
        speed = 0.0
        age = 1.0
        clock = 0.0
    was_sim = sim
    var active = flow>0.0
    burst_left = max(0.0,burst_left-delta)
    cooldown = max(0.0,cooldown-delta)
    # Integrate the rise over a short window instead of differentiating frame jitter.
    rise = max(0.0,rise+speed-previous_speed-delta*0.62)
    if not active:
        rise = 0.0
        burst_left = 0.0
        cooldown = 0.0
    elif cooldown<=0.0 and (rise>0.14 or debug_force_flow):
        burst_left = 0.4
        cooldown = 0.85
        rise = 0.0
    if cooldown>0.0:
        rise = 0.0
    var boost = smoothstep(0.0,0.29,burst_left)
    var reach = (0.54+0.39*speed)*(1.0+0.27*boost)
    for i in range(banks.size()):
        var p = banks[i]
        var enabled = active and (i%2==0 or burst_left>0.0 or debug_force_flow)
        if enabled != p.visible:
            p.visible = enabled
            if enabled:
                p.restart()
            else:
                p.emitting = false
    if active:
        spark_mat.set_shader_param("flow",flow)
    for band in bands:
        band.visible = active
        if active:
            band.material_override.set_shader_param("reach",reach)
            band.material_override.set_shader_param("flow",flow)
            band.material_override.set_shader_param("shock",1.0-burst_left/0.4)
    return reach

func _process(delta):
    var previous_speed = speed
    age = min(1.0,age+delta)
    last_report += delta
    var angle = _sample()
    if angle>0.0005 and delta>0.0 and delta<0.3:
        if age<=0.25:
            emit_signal("wheel_sample",angle/age,age)
            # Angular speed is a visual proxy, never a vehicle speed reading.
            speed = lerp(speed,clamp(angle/age/26.0,0.0,1.0),0.38)
            flow = min(1.0,flow+max(0.5,delta*8.0))
        age = 0.0
    if age>=0.28:
        flow = 0.0
        speed = 0.0
    elif age>0.17:
        flow = min(flow,(0.28-age)/0.11)
    var reach = _effects(delta,previous_speed)
    for jet in jets:
        jet.visible = flow>0.0
        if jet.visible:
            jet.scale.x = reach
            jet.material_override.set_shader_param("flow",flow)
