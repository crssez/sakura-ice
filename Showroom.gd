extends Spatial
var anim
var orbit = 0.9
var distance = 7.8
func _ready():
    anim = find_player($Roadster)
    var names = ["Wheel Roll", "Steering", "Door Left", "Door Right", "Front Trunk", "Rear Hatch", "Charge Port"]
    var ui = CanvasLayer.new()
    add_child(ui)
    var row = HBoxContainer.new()
    row.rect_position = Vector2(16,16)
    ui.add_child(row)
    for i in range(names.size()):
        var button = Button.new()
        button.text = names[i]
        row.add_child(button)
        button.connect("pressed",self,"play_animation",[names[i]])
    update_camera()
func find_player(node):
    if node is AnimationPlayer:
        return node
    for child in node.get_children():
        var result = find_player(child)
        if result:
            return result
    return null
func play_animation(clip):
    if anim and anim.has_animation(clip):
        anim.play(clip)
func update_camera():
    $Camera.translation = Vector3(sin(orbit)*distance,2.5,cos(orbit)*distance)
    $Camera.look_at(Vector3(0,0.6,0),Vector3.UP)
func _unhandled_input(event):
    if event is InputEventMouseMotion and event.button_mask & BUTTON_MASK_LEFT:
        orbit -= event.relative.x * .008
        update_camera()
