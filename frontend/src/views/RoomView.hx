package views;

import haxe.ui.events.UIEvent;
import haxe.ui.util.Color;
import Define.Room;
import haxe.ui.containers.Absolute;

@:build(haxe.ui.ComponentBuilder.build("assets/room-view.xml"))
class RoomView extends Absolute {
	public static final ON_CLICK = "ON_CLICK";
	public static final ON_DblCLICK = "ON_DblCLICK";

	@:isVar
	public var model(default, set):Room;

	private final normalColor = Color.fromString("darkred");
	private final focusColor = Color.fromString("red");

	function set_model(model:Room) {
		this.model = model;

		lbl_name.text = model.name;
		// btn_room.text = model.name;
		btn_room.backgroundColor = model.focus ? focusColor : normalColor;
		return model;
	}

	public function new() {
		super();

		btn_room.onClick = function(e) {
			dispatch(new UIEvent(ON_CLICK, false, model));
		}

		btn_room.onDblClick = function(e) {
			dispatch(new UIEvent(ON_DblCLICK, false, model));
		}
	}
}
