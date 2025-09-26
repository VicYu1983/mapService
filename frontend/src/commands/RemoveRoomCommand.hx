package commands;

import Define.Point;
import Define.Equipment;
import Define.Room;

class RemoveRoomCommand extends ACommand {
	var removeRoomUIDs:Array<String> = [];
	var removeRooms:Array<Room> = [];
	var removeEquipments:Array<Equipment> = [];
	var removePoints:Array<Point> = [];

	public function new(mainView) {
		super(mainView);

		for (key => room in mainModel.getRooms()) {
			if (room.focus) {
				removeRooms.push(room);
				removeRoomUIDs.push(key);

				for (index => equipmentUID in room.equipments) {
					final equipment = mainModel.getEquipmentByUID(equipmentUID);
					removeEquipments.push(equipment);

					for (index => point in equipment.points) {
						removePoints.push(mainModel.getPointByUID(point));
					}
				}
			}
		}
	}

	function doRedo() {
		mainView.appendSystemLog("執行移除場所，數量:" + removeRooms.length);

		mainModel.removeRooms(removeRoomUIDs);
	}

	function doUndo() {
		mainView.appendSystemLog("執行移除場所，數量:" + removeRooms.length);

		mainModel.addRooms(removeRooms);
		mainModel.addEquipments(removeEquipments);
		mainModel.addPoints(removePoints);
	}
}
