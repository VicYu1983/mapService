package commands;

import Define.Room;

class BatchEditRoomCommand extends ACommand {
	var oldRooms:Map<String, Room> = [];
	var newRooms:Map<String, Room>;

	public function new(mainView, rooms) {
		super(mainView);

		newRooms = rooms;

		for (key => value in newRooms) {
			final oldRoom = mainModel.getRoomByUID(key);
			oldRooms.set(key, oldRoom);
		}
	}

	function doRedo() {
		mainView.appendSystemLog("執行批次修改場所");
		mainModel.editRooms(newRooms);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯批次修改場所");
		mainModel.editRooms(oldRooms);
	}
}
