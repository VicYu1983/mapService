package views;

import utils.Tool;
import Define.Point;
import haxe.ui.events.UIEvent;
import Define.Equipment;
import haxe.ui.containers.dialogs.Dialog;

@:build(haxe.ui.ComponentBuilder.build("assets/editEquipment-view.xml"))
class EditEquipmentView extends Dialog {
	public static var ON_CONFIRM_CLICK = "ON_CONFIRM_CLICK";

	@:isVar
	public var model(default, set):Map<String, Equipment>;

	var batchMode = false;

	var oldPoints:Map<String, Point> = [];
	var tempPointList:Map<String, Point> = [];

	function set_model(model:Map<String, Equipment>):Map<String, Equipment> {
		this.model = model;

		pro_room.dataSource.clear();
		pro_room.dataSource.add({
			text: "-",
			uid: ""
		});
		for (key => value in MainModel.getInstance().getRooms()) {
			pro_room.dataSource.add({
				text: value.name,
				uid: value.uid
			});
		}

		batchMode = (Tool.getMapLength(model) > 1);
		title = batchMode ? "批量編輯設備" : "編輯設備";

		if (batchMode) {
			opt_batch.show();
			tv_pointList.hide();

			var names = "";
			final iter = model.iterator();
			while (iter.hasNext()) {
				final m = iter.next();
				names += m.uid + " " + m.name + "\n";
			}
			lbl_uid.text = "所選設備: \n" + names;
			pro_name.value = "-";
			pro_pos_x.value = 0;
			pro_pos_y.value = 0;
			pro_meshUID.value = "-";
			pro_room.value = "";

			// 批次模式無法修改點位
			box_points.hide();
		} else {
			opt_batch.hide();
			tv_pointList.show();

			final m = model.iterator().next();
			lbl_uid.text = "UID: " + m.uid;
			pro_name.value = m.name;
			pro_pos_x.value = m.x;
			pro_pos_y.value = m.y;
			pro_meshUID.value = m.meshUID;

			final room = MainModel.getInstance().getRoomByUID(m.roomUID);
			if (room != null) {
				// 賦值字串，取值時會是物件
				pro_room.value = room.name;
			}

			// tempPointList = m.points;

			for (index => value in m.points) {
				tempPointList.set(value, MainModel.getInstance().getPointByUID(value));
				oldPoints.set(value, MainModel.getInstance().getPointByUID(value));
			}

			box_points.show();
			updatePointsList();
		}
		updateLayerList();

		return model;
	}

	public function new(mainView:MainController) {
		super();

		btn_addPoint.onClick = function(e) {
			final equipment = model.iterator().next();
			final uid = MainModel.getInstance().getUID();
			final name = tf_name.text;
			final point = MainModel.getInstance().generatePoint(uid, name);

			point.equipmentUID = equipment.uid;
			point.followEquipment = true;
			tempPointList.set(uid, point);

			updatePointsList();
		}

		btn_removePoint.onClick = function(e) {
			if (tv_pointList.selectedItem == null) {
				return;
			}
			tempPointList.remove(tv_pointList.selectedItem.uid);

			updatePointsList();
		}

		btn_confirm.onClick = function(e) {
			final iter = model.iterator();
			var i = 0;

			final addPoints:Map<String, Point> = [];
			final editPoints:Map<String, Point> = [];
			final removePoints:Map<String, Point> = [];
			while (iter.hasNext()) {
				final m = iter.next();

				final needEditName = !batchMode || batchMode && chk_name.value;
				if (needEditName && pro_name.value != "") {
					m.name = StringTools.replace(pro_name.value, "{}", i + "");
					i++;
				}

				final needEditPos = !batchMode || batchMode && chk_pos.value;
				if (needEditPos) {
					m.x = pro_pos_x.value;
					m.y = pro_pos_y.value;
				}

				final needEditRoom = !batchMode || batchMode && chk_room.value;
				if (needEditRoom) {
					m.roomUID = pro_room.value.uid;
				}

				final needEditMesh = !batchMode || batchMode && chk_meshUID.value;
				if (needEditMesh) {
					m.meshUID = pro_meshUID.value;
				}

				final needEditPoint = !batchMode;
				if (needEditPoint) {
					// 舊表有，新表沒有：移除
					for (key => value in oldPoints) {
						final point = tempPointList.get(key);
						if (point == null) {
							removePoints.set(key, value);
						}
					}
					// 舊表沒有，新表有：新增
					for (key => value in tempPointList) {
						final point = oldPoints.get(key);
						if (point == null) {
							final item:Dynamic = Tool.getItemFromListByUID(tv_pointList, key);
							final room = MainModel.getInstance().getRoomByUID(m.roomUID);
							if (room == null) {
								value.areaUID = mainView.tv_areaList.selectedItem.uid;
							} else {
								value.areaUID = room.areaUID;
							}
							value.x = m.x;
							value.y = m.y;
							value.equipmentUID = m.uid;
							value.followEquipment = item.follow;
							addPoints.set(key, value);
						}
					}
					// 非移除，非新增：調整
					for (key => value in tempPointList) {
						final isAdd = addPoints.get(key) != null;
						final isRemove = removePoints.get(key) != null;
						if (!isAdd && !isRemove) {
							final item:Dynamic = Tool.getItemFromListByUID(tv_pointList, key);
							value.followEquipment = item.follow;
							editPoints.set(key, value);
						}
					}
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

			dispatch(new UIEvent(ON_CONFIRM_CLICK, false, [model, batchMode, addPoints, removePoints, editPoints]));
			hide();
		};
	}

	override function show() {
		super.show();

		MainModel.getInstance().isHotkeyEnabled = false;
	}

	override function hide() {
		super.hide();

		MainModel.getInstance().isHotkeyEnabled = true;
	}

	function updatePointsList() {
		tv_pointList.dataSource.clear();

		for (key => point in tempPointList) {
			tv_pointList.dataSource.add({
				uid: point.uid,
				name: point.name,
				follow: point.followEquipment
			});
		}
	}

	function updateLayerList() {
		var layers = MainModel.getInstance().getLayers();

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
