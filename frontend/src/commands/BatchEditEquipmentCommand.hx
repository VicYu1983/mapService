package commands;

import Define.Point;
import Define.Equipment;
import Define.EditPointsMode;

class BatchEditEquipmentCommand extends ACommand {
	var oldEquipments:Map<String, Equipment> = [];
	var newEquipments:Map<String, Equipment>;

	var editPointsMode:EditPointsMode;

	public function new(mainView, equipments:Map<String, Equipment>, batchMode:Bool, addPoints:Map<String, Point>, removePoints:Map<String, Point>,
			editPoints:Map<String, Point>) {
		super(mainView);

		newEquipments = equipments;

		editPointsMode = {
			batchMode: batchMode,
			addPoints: addPoints,
			removePoints: removePoints,
			editPoints: editPoints,
			oldEditPoints: []
		};

		// 非批次模式才可以修改points
		if (!editPointsMode.batchMode) {
			for (key => value in editPointsMode.editPoints) {
				final p = mainModel.getPointByUID(key);
				editPointsMode.oldEditPoints.set(key, p);
			}
		}

		for (key => value in newEquipments) {
			final oldEquipment = mainModel.getEquipmentByUID(key);
			oldEquipments.set(key, oldEquipment);
		}
	}

	function doRedo() {
		mainView.appendSystemLog("執行批次修改點位");

		mainModel.editEquipments(newEquipments);

		if (!editPointsMode.batchMode) {
			final removes:Array<String> = [];
			for (key => value in editPointsMode.removePoints) {
				removes.push(key);
			}
			mainModel.removePoints(removes, false);

			final adds:Array<Point> = [];
			for (key => value in editPointsMode.addPoints) {
				adds.push(value);
			}
			mainModel.addPoints(adds, true);

			mainModel.editPoints(editPointsMode.editPoints);
		}
	}

	function doUndo() {
		mainView.appendSystemLog("回溯批次修改點位");
		mainModel.editEquipments(oldEquipments);

		if (!editPointsMode.batchMode) {
			
			final adds:Array<Point> = [];
			for (key => value in editPointsMode.removePoints) {
				adds.push(value);
			}
			mainModel.addPoints(adds, true);

			final removes:Array<String> = [];
			for (key => value in editPointsMode.addPoints) {
				removes.push(key);
			}
			mainModel.removePoints(removes, false);
			
			mainModel.editPoints(editPointsMode.oldEditPoints);
		}
	}
}
