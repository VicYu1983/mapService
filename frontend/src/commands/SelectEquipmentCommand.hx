package commands;

import Define.Equipment;

class SelectEquipmentCommand extends ACommand {
	var multiMode = false;

	var selectEquipments:Map<String, Equipment> = null;
	var oldEquipments:Map<String, Equipment> = null;

	var lastSelectEquipmentUID = "";

	public function new(mainView, selectEquipments:Map<String, Equipment>, multiMode) {
		super(mainView);

		this.selectEquipments = selectEquipments;
		oldEquipments = mainModel.getEquipments();

		this.multiMode = multiMode;

		// 不能這樣子取最後的選擇，因爲借由list選取的，mainView.tv_equipmentList.selectedItem就不會是null
		// lastSelectEquipmentUID = mainView.tv_equipmentList.selectedItem == null ? "" : mainView.tv_equipmentList.selectedItem.uid;
		lastSelectEquipmentUID = mainModel.lastSelectedEquipmentUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行選擇設備");

		// 非多選模式下，把所有已點選設備取消點選
		if (!multiMode) {
			final equipments = mainModel.getEquipments();
			for (key => value in equipments) {
				value.focus = false;
			}
			mainModel.editEquipments(equipments, false);
		}

		// 選擇當前設備
		for (key => value in selectEquipments) {
			value.focus = true;
		}
		mainModel.editEquipments(selectEquipments, true);

		final selectUID = selectEquipments.keyValueIterator().next().key;
		mainModel.lastSelectedEquipmentUID = selectUID;
	}

	function doUndo() {
		mainView.appendSystemLog("回溯選擇設備");

		// 恢復原來狀態
		mainModel.editEquipments(oldEquipments);

		mainModel.lastSelectedEquipmentUID = lastSelectEquipmentUID;
	}
}
