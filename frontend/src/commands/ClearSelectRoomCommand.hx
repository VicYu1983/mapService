package commands;

import utils.Tool;

class ClearSelectRoomCommand extends ACommand {
	var oldSelectedRoomUIDS = [];

	public function new(mainView) {
		super(mainView);

		for (key => value in mainModel.getRooms()) {
			value.focus ? oldSelectedRoomUIDS.push(value.uid) : null;
		}
	}

	function doRedo() {
        mainView.appendSystemLog("執行清除選擇場所");

		mainView.tv_roomList.selectedIndex = -1;

		final editRooms = mainModel.getRooms();
		for (key => value in editRooms) {
			value.focus = false;
		}
		mainModel.editRooms(editRooms);
	}

	function doUndo() {
        mainView.appendSystemLog("回溯清除選擇場所");

		if (oldSelectedRoomUIDS.length > 0) {
			Tool.selectListByUID(mainView.tv_roomList, oldSelectedRoomUIDS[0]);
		}

		final editRooms = mainModel.getRooms();
		for (key => value in editRooms) {
			final needFocus = oldSelectedRoomUIDS.indexOf(value.uid) > -1;
			value.focus = needFocus;
		}
		mainModel.editRooms(editRooms);
	}
}
