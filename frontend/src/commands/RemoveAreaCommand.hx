package commands;

import Define.Point;
import Define.Equipment;
import Define.Room;
import Define.Area;

class RemoveAreaCommand extends ACommand {
	private var area:Area = null;

	var removeRoomUIDs:Array<String> = [];
	var removeRooms:Array<Room> = [];
	var removeEquipments:Array<Equipment> = [];
	var removePoints:Array<Point> = [];

	public function new(mainView, uid) {
		super(mainView);

		area = mainModel.getAreaByUID(uid);

		for (index => roomUID in area.rooms) {

			final room = mainModel.getRoomByUID(roomUID);
			removeRooms.push(room);
			removeRoomUIDs.push(roomUID);

			for (index => equipmentUID in room.equipments) {
				final equipment = mainModel.getEquipmentByUID(equipmentUID);
				removeEquipments.push(equipment);

				for (index => point in equipment.points) {
					removePoints.push(mainModel.getPointByUID(point));
				}
			}
		}

		mainView.clearImageContainer();
	}

	function doRedo() {
		mainView.appendSystemLog("執行移除區域，區域UID:" +  area.name);

		mainModel.removeArea(area.uid);
		mainView.clearImageContainer();
	}

	function doUndo() {

		mainView.appendSystemLog("回溯移除區域，區域UID:" +  area.name);

		mainModel.addArea(area, false);
		
		// 需要先更新區域列表再執行其他的回溯
		mainView.updateAreaList();

		mainModel.addRooms(removeRooms);
		mainModel.addEquipments(removeEquipments);
		mainModel.addPoints(removePoints);
	}
}
