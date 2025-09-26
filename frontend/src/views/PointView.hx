package views;

import haxe.ui.containers.VBox;
import haxe.ui.events.UIEvent;
import haxe.ui.containers.HBox;
import Define.Point;
import haxe.ui.util.Color;
import haxe.ui.containers.Absolute;
import haxe.ui.containers.Box;

@:build(haxe.ui.ComponentBuilder.build("assets/point-view.xml"))
class PointView extends VBox {
	public static final ON_CLICK = "ON_CLICK";
	public static final ON_DBLCLICK = "ON_DBLCLICK";

	public static final NORMAL_COLOR = Color.fromString("darkgreen");
	public static final FOCUS_COLOR = Color.fromString("lightgreen");

	@:isVar
	public var model(get, set):Point;

	function get_model():Point {
		return model;
	}

	function set_model(model:Point):Point {
		this.model = model;
		btn_point.tooltip = model.name;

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

		btn_point.backgroundColor = model.focus ? FOCUS_COLOR : NORMAL_COLOR;

		return model;
	}

	public function new() {
		super();

		btn_point.onClick = onBtnPointClick;

		btn_point.onDblClick = onBtnPointDblClick;
	}

	function onBtnPointClick(e) {
		dispatch(new UIEvent(PointView.ON_CLICK, false, model));
	}

	function onBtnPointDblClick(e) {
		dispatch(new UIEvent(PointView.ON_DBLCLICK, false, model));
	}

	public function changeColor(color:Color) {
		btn_point.backgroundColor = color;
	}

	public function showHideBorder(show:Bool) {
		// show ? box_border.show() : box_border.hide();
	}

	public function showHightlight(show:Bool) {
		show ? box_highlight.show() : box_highlight.hide();
	}
}
