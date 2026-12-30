extends Spatial

# All coordinates are relative to Model_3. Only read the existing wheel nodes.
const SILL = preload("res://Ego/Sakura/Flare/Sill.shader")
const PLUME = preload("res://Ego/Sakura/Flare/Plume.shader")
const OUTLET = Vector3(-2.35, 0.221, 0.38)
const SEGMENTS = 32
var wheels = []
var axes = []
var jets = []
var flow = 0.0
var sample_age = 1.0
var coast = 0.0

func _ready():
    for side in [-1, 1]:
        var wheel = get_parent().get_node_or_null("Spatials/Wheel_" + ("LR" if side == -1 else "RR") + "_Spatial")
        if wheel:
            wheels.append(wheel)
            axes.append(wheel.transform.basis.x.normalized())
        var outlet = Vector3(OUTLET.x, OUTLET.y, side*OUTLET.z)
        _tip(outlet)
        var ground = ShaderMaterial.new()
        ground.shader = SILL
        _panels("IceSill", [[Vector3(1.10,0.012,side*0.74), Vector3(-2.27,0,0), Vector3(0,0,side*0.74)]], ground)
        var smoke = ShaderMaterial.new()
        smoke.shader = PLUME
        smoke.set_shader_param("phase", 1.73 if side == 1 else 0.0)
        var trail = Vector3(-1.03,0.078,side*0.038)
        var plume = _panels("Vapor", [[outlet-Vector3(0,0.225,0),trail,Vector3(0,0.45,0)], [outlet-Vector3(0,0,0.225),trail,Vector3(0,0,0.45)]], smoke)
        plume.visible = false
        jets.append(plume)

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

func _tip(origin):
    # Outer barrel, bevel, brushed lip, shadowed bore and recessed back.
    var rings = [[0.245,0.094,0.16],[0.022,0.094,0.42],[0.0,0.086,0.94],[0.0,0.073,0.65],[0.012,0.067,0.16],[0.049,0.064,0.045],[0.05,0.0,0.012]]
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(SEGMENTS):
        for j in range(rings.size()-1):
            for index in [0,1,3,0,3,2]:
                var ring = rings[j + (index & 1)]
                var theta = 2.0*PI*(i+(index >> 1))/SEGMENTS
                var k = ring[2]*(0.68+0.30*cos(theta))
                st.add_color(Color(k*0.81,k*0.93,k,1.0))
                st.add_vertex(origin+Vector3(ring[0],ring[1]*cos(theta)*0.86,ring[1]*sin(theta)*1.16))
    var metal = SpatialMaterial.new()
    metal.flags_unshaded = true
    metal.vertex_color_use_as_albedo = true
    metal.params_cull_mode = SpatialMaterial.CULL_DISABLED
    _instance("Titanium",st.commit(),metal)

func _process(delta):
    var turn = 0.0
    for i in range(wheels.size()):
        if not is_instance_valid(wheels[i]):
            continue
        var axis = wheels[i].transform.basis.x.normalized()
        turn = max(turn,axis.distance_to(axes[i]))
        axes[i] = axis
    coast = max(0.0,coast-delta)
    # Updates can arrive less frequently than the render frames.
    # Require two distinct rotation samples to ignore a single wheel replacement.
    sample_age = min(sample_age + delta, 1.0)
    if delta > 0.0 and delta < 0.3 and turn > max(0.0009,delta*0.14):
        if sample_age < 0.26:
            coast = max(0.16, sample_age*1.5)
        sample_age = 0.0
    var next_flow = min(1.0,flow+delta*6.0) if coast > 0.0 else max(0.0,flow-delta*4.0)
    if next_flow == flow:
        return
    flow = next_flow
    for jet in jets:
        jet.visible = flow > 0.0
        jet.scale.x = 0.45+0.55*flow
        jet.translation.x = OUTLET.x*(1.0-jet.scale.x)
        jet.material_override.set_shader_param("flow",flow)
