package commands;

import haxe.ui.util.Color;

class ChangeEditModeCommand extends ACommand {
	var selectPageId = 0;
	var lastSelectedPage = 0;

	public function new(mainView, selectPageId:Int) {
		super(mainView);

		this.selectPageId = selectPageId;
		lastSelectedPage = mainModel.lastSelectedPage;
	}

	function doRedo() {
		mainView.appendSystemLog("執行切換模式");

		mainModel.lastSelectedPage = selectPageId;
		updateOpts(selectPageId);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯切換模式");

		mainModel.lastSelectedPage = lastSelectedPage;
		updateOpts(lastSelectedPage);
	}

	function updateOpts(page) {
		if(mainModel.isRoomPage()){
			mainView.opt_equipmentMode.value = false;
			mainView.opt_roomMode.value = true;
			mainView.opt_pointMode.value = false;

			mainView.box_editBar.backgroundColor = Color.fromString("darkred");
		}
		if(mainModel.isEquipmentPage()){
			mainView.opt_equipmentMode.value = true;
			mainView.opt_roomMode.value = false;
			mainView.opt_pointMode.value = false;

			mainView.box_editBar.backgroundColor = Color.fromString("darkblue");
		}
		if(mainModel.isPointPage()){
			mainView.opt_equipmentMode.value = false;
			mainView.opt_roomMode.value = false;
			mainView.opt_pointMode.value = true;

			mainView.box_editBar.backgroundColor = Color.fromString("darkgreen");
		}
		mainView.resetEquipmentPointViews();
		mainView.resetRoomViews();
	}
}
