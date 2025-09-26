package commands;

import haxe.Timer;
import haxe.ui.containers.TableView;

class SelectAreaCommand extends ACommand {
	var selectUID = "";
	var lastSelectedAreaUID = "";

	var lastSelectedRoomUID = "";
	var lastSelectedEquipmentUID = "";

	public function new(mainView) {
		super(mainView);

		selectUID = mainView.tv_areaList.selectedItem.uid;
		lastSelectedAreaUID = mainModel.lastSelectedAreaUID;
		lastSelectedRoomUID = mainModel.lastSelectedRoomUID;
		lastSelectedEquipmentUID = mainModel.lastSelectedEquipmentUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行選擇區域，區域UID:" + selectUID);

		// redo和undo都要重新記錄一次最後點擊
		mainModel.lastSelectedAreaUID = selectUID;
		mainModel.lastSelectedRoomUID = "";
		mainModel.lastSelectedEquipmentUID = "";
	}

	function doUndo() {
		mainView.appendSystemLog("回溯選擇區域，區域UID:" + lastSelectedAreaUID);

		// redo和undo都要重新記錄一次最後點擊
		mainModel.lastSelectedAreaUID = lastSelectedAreaUID;
		mainModel.lastSelectedRoomUID = lastSelectedRoomUID;
		mainModel.lastSelectedEquipmentUID = lastSelectedEquipmentUID;
	}

}
