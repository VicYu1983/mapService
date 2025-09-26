package views;

import utils.Tool;
import Define.Point;
import haxe.ui.events.UIEvent;
import haxe.ui.containers.dialogs.Dialog;

@:build(haxe.ui.ComponentBuilder.build("assets/editPoint-view.xml"))
class EditPointView extends Dialog {
	public static var ON_CONFIRM_CLICK = "ON_CONFIRM_CLICK";

	@:isVar
	public var model(default, set):Map<String, Point>;

	var batchMode = false;

	function set_model(model:Map<String, Point>):Map<String, Point> {
		this.model = model;

		pro_equipment.dataSource.clear();
		final equipmentItems = [{text: "-", uid: ""}];
		for (key => value in MainModel.getInstance().getEquipments()) {
			equipmentItems.push({
				text: value.name,
				uid: value.uid
			});
		}
		pro_equipment.dataSource.data = equipmentItems;

		pro_area.dataSource.clear();
		final areaItems = [];
		for (key => value in MainModel.getInstance().getAreas()) {
			areaItems.push({
				uid: key,
				text: value.name
			});
		}
		pro_area.dataSource.data = areaItems;

		batchMode = (Tool.getMapLength(model) > 1);
		title = batchMode ? "批量編輯點位" : "編輯點位";

		if (batchMode) {
			opt_batch.show();

			var names = "";
			final iter = model.iterator();
			while (iter.hasNext()) {
				final m = iter.next();
				names += m.uid + " " + m.name + "\n";
			}
			lbl_uid.text = "所選點位: \n" + names;
			pro_name.value = "-";
			pro_pos_x.value = 0;
			pro_pos_y.value = 0;
			pro_equipment.value = "";
			pro_area.value = "";
			pro_followEquipment.value = true;
		} else {
			opt_batch.hide();

			final m = model.iterator().next();
			lbl_uid.text = "UID: " + m.uid;
			pro_name.value = m.name;
			pro_pos_x.value = m.x;
			pro_pos_y.value = m.y;
			pro_followEquipment.value = m.followEquipment;

			pro_equipment.value = "-";
			final equipment = MainModel.getInstance().getEquipmentByUID(m.equipmentUID);
			if (equipment != null) {
				// 賦值字串，取值時會是物件
				pro_equipment.value = equipment.name;
			}

			final area = MainModel.getInstance().getAreaByUID(m.areaUID);
			pro_area.value = area.name;
		}

		updateLayerList();
		return model;
	}

	public function new() {
		super();

		btn_confirm.onClick = function(e) {
			final iter = model.iterator();
			var i = 0;
			while (iter.hasNext()) {
				final m = iter.next();

				final needEditName = !batchMode || batchMode && chk_name.value;
				if (needEditName && pro_name.value != "") {
					m.name = StringTools.replace(pro_name.value, "{}", i + "");
					i++;
				}

				final needEditFollow = !batchMode || batchMode && chk_follow.value;
				if (needEditFollow) {
					m.followEquipment = pro_followEquipment.value;
				}

				final needEditPos = !batchMode || batchMode && chk_pos.value;
				if (needEditPos) {
					m.x = pro_pos_x.value;
					m.y = pro_pos_y.value;
				}

				final needEditEquipment = !batchMode || batchMode && chk_equipment.value;
				if (needEditEquipment) {
					m.equipmentUID = pro_equipment.value.uid;
				}

				final needEditArea = !batchMode || batchMode && chk_area.value;
				if (needEditArea) {
					m.areaUID = pro_area.value.uid;
				}

				final needEditLayer = !batchMode || batchMode && chk_layer.value;
				if (needEditLayer) {
					m.layers = [];
					for (i in 0...tv_layerList.dataSource.size) {
						var item = tv_layerList.dataSource.get(i);
						if (item.visible) {
							m.layers.push(item.uid);
						}
					}
				}
			}

			// model.name = pro_name.value;
			// model.x = pro_pos_x.value;
			// model.y = pro_pos_y.value;
			// model.equipmentUID = pro_equipment.value.uid;
			// model.layers = [];
			// for (i in 0...tv_layerList.dataSource.size) {
			// 	var item = tv_layerList.dataSource.get(i);
			// 	if (item.visible) {
			// 		model.layers.push(item.uid);
			// 	}
			// }

			dispatch(new UIEvent(ON_CONFIRM_CLICK, false, model));
			hide();
		};

		// tv_layerList.onClick = onLayerListClick;
	}

	// function onLayerListClick(e) {
	// 	trace(tv_layerList.dataSource);
	// }

	override function show() {
		super.show();

		MainModel.getInstance().isHotkeyEnabled = false;
	}

	override function hide() {
		super.hide();

		MainModel.getInstance().isHotkeyEnabled = true;
	}

	function updateLayerList() {
		var layers = MainModel.getInstance().getLayers();
		// for (index => value in layers) {
		// 	var hasLayer = model.layers.indexOf(value.uid) > -1;

		// 	tv_layerList.dataSource.add({
		// 		uid: value.uid,
		// 		name: value.name,
		// 		visible: hasLayer,
		// 	});
		// }

		if (batchMode) {
			for (index => value in layers) {
				tv_layerList.dataSource.add({
					uid: value.uid,
					name: value.name,
					visible: false,
				});
			}
		} else {
			for (index => value in layers) {
				var hasLayer = model.iterator().next().layers.indexOf(value.uid) > -1;

				tv_layerList.dataSource.add({
					uid: value.uid,
					name: value.name,
					visible: hasLayer,
				});
			}
		}
	}
}
