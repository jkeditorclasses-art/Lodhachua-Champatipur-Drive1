extends Node
## Attach this helper as a child of the main scene after installing the Godot AdMob plugin.
## Add the plugin's AdMob node to the same scene and set admob_node_path in the Inspector.

@export var admob_node_path: NodePath
@export var banner_ad_unit_id: String = "ca-app-pub-3047891402152601/4197381716"
@export var show_banner_on_top: bool = true

@onready var admob_node: Node = get_node_or_null(admob_node_path)

func _ready() -> void:
    if OS.get_name() != "Android":
        return

    if admob_node == null:
        push_warning("AdMob node not found. Install/enable the Godot AdMob Android plugin and assign admob_node_path.")
        return

    # Keep test mode enabled during development. Do not switch to real ads
    # until the app is correctly configured, reviewed, and ready for release.
    admob_node.set("is_real", false)
    admob_node.set("banner_on_top", show_banner_on_top)
    admob_node.set("banner_size", "BANNER")
    admob_node.set("banner_id", banner_ad_unit_id)

    if admob_node.has_method("load_banner"):
        admob_node.call("load_banner")
    else:
        push_warning("The installed AdMob plugin does not expose load_banner(). Check its version/API.")

func hide_banner() -> void:
    if admob_node != null and admob_node.has_method("hide_banner"):
        admob_node.call("hide_banner")

func show_banner() -> void:
    if admob_node != null and admob_node.has_method("show_banner"):
        admob_node.call("show_banner")
