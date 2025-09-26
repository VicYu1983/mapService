package views;

import haxe.ui.events.UIEvent;
import Define.Layer;
import haxe.ui.containers.dialogs.Dialog;

@:build(haxe.ui.ComponentBuilder.build("assets/editLayer-view.xml"))
class EditLayerView extends Dialog {
	public static var ON_CONFIRM_CLICK = "ON_CONFIRM_CLICK";

	@:isVar
	public var model(default, set):Layer;

	function set_model(model:Layer):Layer {
		this.model = model;

		lbl_uid.text = "UID: " + model.uid;
		txt_name.text = model.name;
        txt_describe.text = model.describe;
        cp_color.currentColor = model.color;
		return model;
	}

	public function new() {
		super();

		btn_confirm.onClick = function(e) {
			var cloneModel = MainModel.getInstance().getLayerByUID(model.uid);
			cloneModel.color = cp_color.currentColor;
			cloneModel.name = txt_name.text;
			cloneModel.describe = txt_describe.text;
			dispatch(new UIEvent(ON_CONFIRM_CLICK, false, cloneModel));
            hide();
		}
	}

	override function show() {
		super.show();

		MainModel.getInstance().isHotkeyEnabled = false;
	}

	override function hide() {
		super.hide();

		MainModel.getInstance().isHotkeyEnabled = true;
	}
}
