package commands;

import Define.Point;
import Define.Equipment;
import Define.Layer;

class RemoveLayerCommand extends ACommand {
	var removeLayer:Layer = null;

	var equipmentHasLayer:Map<String, Equipment> = [];
	var pointHasLayer:Map<String, Point> = [];

	public function new(mainView, layer) {
		super(mainView);
		removeLayer = mainModel.getLayerByUID(layer.uid);
	}

	function doRedo() {
		mainView.appendSystemLog("執行移除標簽，標簽:" + removeLayer.name);

		// 搜集當前有這個layer的標簽
		var equipments = mainModel.getEquipments();
		for (key => equipment in equipments) {
			var hasLayer = equipment.layers.indexOf(removeLayer.uid) > -1;
			if (hasLayer) {
				equipmentHasLayer.set(equipment.uid, mainModel.getEquipmentByUID(equipment.uid));
			}
		}

		// 搜集當前有這個layer的標簽
		var points = mainModel.getPoints();
		for (key => point in points) {
			var hasLayer = point.layers.indexOf(removeLayer.uid) > -1;
			if (hasLayer) {
				pointHasLayer.set(point.uid, mainModel.getPointByUID(point.uid));
			}
		}

		mainModel.removeLayerByUID(removeLayer.uid);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯移除標簽，標簽:" + removeLayer.name);

		mainModel.addLayer(removeLayer);

		mainModel.editEquipments(equipmentHasLayer);
		mainModel.editPoints(pointHasLayer);
	}
}
