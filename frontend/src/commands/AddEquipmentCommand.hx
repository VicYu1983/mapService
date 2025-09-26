package commands;

import Define.Equipment;

class AddEquipmentCommand extends ACommand {
	var equipments:Array<Equipment>;
	var lastSelectedEquipmentUID:String;

	public function new(mainView, equipments:Array<Equipment>) {
		super(mainView);

		this.equipments = equipments;

		lastSelectedEquipmentUID = mainModel.lastSelectedEquipmentUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行新增設備");

		mainModel.addEquipments(equipments);

		for (index => value in equipments) {
			if (value.focus) {
				mainModel.lastSelectedEquipmentUID = value.uid;
			}
		}
	}

	function doUndo() {
		mainView.appendSystemLog("回溯新增設備");

		final removeUIDS:Array<String> = equipments.map((e) -> {
			return e.uid;
		});
		mainModel.removeEquipments(removeUIDS);

		mainModel.lastSelectedEquipmentUID = lastSelectedEquipmentUID;
	}
}
