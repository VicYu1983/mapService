package commands;

import Define.Room;

class SelectRoomCommand extends ACommand {
	var multiMode = false;

	var selectRooms:Map<String, Room> = null;
	var oldRooms:Map<String, Room> = null;

	var lastSelectRoomUID = "";

	public function new(mainView, selectRooms:Map<String, Room>, multiMode) {
		super(mainView);

		this.selectRooms = selectRooms;
		oldRooms = mainModel.getRooms();

		this.multiMode = multiMode;

		// 不能這樣子取最後的選擇，因爲借由list選取的，mainView.tv_equipmentList.selectedItem就不會是null
		// lastSelectRoomUID = mainView.tv_roomList.selectedItem == null ? "" : mainView.tv_roomList.selectedItem.uid;
		lastSelectRoomUID = mainModel.lastSelectedRoomUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行選擇場所");

		// 非多選模式下，把所有已點選點位取消點選
		if (!multiMode) {
			final rooms = mainModel.getRooms();
			for (key => value in rooms) {
				value.focus = false;
			}
			mainModel.editRooms(rooms, false);
		}

		// 選擇當前點位
		for (key => value in selectRooms) {
			value.focus = true;
		}
		mainModel.editRooms(selectRooms, true);

		final selectUID = selectRooms.keyValueIterator().next().key;
		mainModel.lastSelectedRoomUID = selectUID;
	}

	function doUndo() {
		mainView.appendSystemLog("回溯選擇場所");

		// 恢復原來狀態
		mainModel.editRooms(oldRooms);

		mainModel.lastSelectedRoomUID = lastSelectRoomUID;
	}
}
