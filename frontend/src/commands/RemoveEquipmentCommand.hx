package commands;

import Define.Point;
import Define.Equipment;

class RemoveEquipmentCommand extends ACommand {
	var removeEquipmentUIDs:Array<String> = [];
	var removeEquipments:Array<Equipment> = [];
	var removePoints:Array<Point> = [];

	public function new(mainView) {
		super(mainView);

		for (key => value in mainModel.getEquipments()) {
			if (value.focus) {
				removeEquipments.push(value);
				removeEquipmentUIDs.push(key);

				for (index => value in value.points) {
					removePoints.push(mainModel.getPointByUID(value));
				}
			}
		}
	}

	function doRedo() {
		mainView.appendSystemLog("執行移除設備，數量:" + removeEquipments.length);

		mainModel.removeEquipments(removeEquipmentUIDs);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯移除設備，數量:" + removeEquipments.length);

		mainModel.addEquipments(removeEquipments, false);
		mainModel.addPoints(removePoints);
	}
}
