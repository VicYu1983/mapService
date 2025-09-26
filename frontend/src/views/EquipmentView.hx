package views;

import haxe.ui.containers.VBox;
import haxe.ui.events.MouseEvent;
import haxe.ui.events.UIEvent;
import haxe.ui.containers.Box;
import haxe.ui.containers.HBox;
import haxe.ui.util.Color;
import Define.Equipment;
import haxe.ui.containers.Absolute;

@:build(haxe.ui.ComponentBuilder.build("assets/equipment-view.xml"))
class EquipmentView extends VBox {
	public static final ON_CLICK = "ON_CLICK";
	public static final ON_DBLCLICK = "ON_DBLCLICK";

	public static final NORMAL_COLOR = Color.fromString("darkblue");
	public static final FOCUS_COLOR = Color.fromString("lightblue");
	public static final NO_SHOW_COLOR = Color.fromString("gray");

	@:isVar
	public var model(get, set):Equipment;

	function get_model():Equipment {
		return model;
	}

	function set_model(model:Equipment):Equipment {
		this.model = model;
		
		lbl_name.text = model.name;

		box_layer.removeAllComponents();

		for (index => layerUID in model.layers) {
			final layer = MainModel.getInstance().getLayerByUID(layerUID);
			if (layer != null) {
				final box = new Absolute();
				box.width = 5;
				box.height = 5;
				box.backgroundColor = 0;
				box.left = index * 5;
				box_layer.addComponent(box);

				final innerBox = new Box();
				innerBox.width = 3;
				innerBox.height = 3;
				innerBox.backgroundColor = layer.color;
				innerBox.left = 1;
				innerBox.top = 1;
				box.addComponent(innerBox);
			}
		}

		model.meshUID == "" ? lbl_mesh.hide() : lbl_mesh.show();

		btn_equip.backgroundColor = model.focus ? FOCUS_COLOR : NORMAL_COLOR;

		return model;
	}

	public function new() {
		super();

		btn_equip.onClick = onBtnEquipClick;
		btn_equip.onDblClick = onBtnEquipDblClick;

		showHightlight(false);
	}

	function onBtnEquipClick(e:UIEvent) {
		dispatch(new UIEvent(EquipmentView.ON_CLICK, false, model));
	}

	function onBtnEquipDblClick(e:UIEvent) {
		dispatch(new UIEvent(EquipmentView.ON_DBLCLICK, false, model));
	}

	public function changeColor(color:Color) {
		btn_equip.backgroundColor = color;
	}

	public function showHideBorder(show:Bool) {
		// show ? box_border.show() : box_border.hide();
	}

	public function showHightlight(show:Bool) {
		show ? box_highlight.show() : box_highlight.hide();

		// if (!model.focus) {
		// 	btn_equip.backgroundColor = show ? NORMAL_COLOR : NO_SHOW_COLOR;
		// }
	}
}
