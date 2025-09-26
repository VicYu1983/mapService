package commands;

import Define.Room;

class AddRoomCommand extends ACommand {
	var rooms:Array<Room>;
	var lastSelectedRoomUID = "";

	public function new(mainView:MainController, rooms:Array<Room>) {
		super(mainView);

		this.rooms = rooms;

		lastSelectedRoomUID = mainModel.lastSelectedRoomUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行新增場所");

		mainModel.addRooms(rooms);

		for (index => value in rooms) {
			if (value.focus) {
				mainModel.lastSelectedRoomUID = value.uid;
			}
		}
	}

	function doUndo() {
		mainView.appendSystemLog("回溯新增場所");

		final roomUIDS = rooms.map((room) -> {
			return room.uid;
		});
		mainModel.removeRooms(roomUIDS);

		mainModel.lastSelectedRoomUID = lastSelectedRoomUID;
	}
}
