package commands;

import utils.Tool;

class ClearSelectEquipmentCommand extends ACommand {
	var oldSelectedEquipmentUIDS = [];
	var lastSelectedEquipmentUID = "";

	public function new(mainView) {
		super(mainView);

		for (key => value in mainModel.getEquipments()) {
			value.focus ? oldSelectedEquipmentUIDS.push(value.uid) : null;
		}
		lastSelectedEquipmentUID = mainModel.lastSelectedEquipmentUID;
	}

	function doRedo() {
        mainView.appendSystemLog("執行清除選擇設備");

		mainView.tv_equipmentList.selectedIndex = -1;
		mainModel.lastSelectedEquipmentUID = "";

		final editEquipments = mainModel.getEquipments();
		for (key => value in editEquipments) {
			value.focus = false;
		}
		mainModel.editEquipments(editEquipments);
	}

	function doUndo() {
        mainView.appendSystemLog("回溯清除選擇設備");

		Tool.selectListByUID(mainView.tv_equipmentList, lastSelectedEquipmentUID);
		mainModel.lastSelectedEquipmentUID = lastSelectedEquipmentUID;

		final editEquipments = mainModel.getEquipments();
		for (key => value in editEquipments) {
			final needFocus = oldSelectedEquipmentUIDS.indexOf(value.uid) > -1;
			value.focus = needFocus;
		}
		mainModel.editEquipments(editEquipments);
	}
}
