package commands;

class EditAreaCommand extends ACommand {
	var newArea:Define.Area = null;
	var oldArea:Define.Area = null;

	public function new(mainView, newArea, oldArea) {
		super(mainView);

		this.newArea = newArea;
		this.oldArea = oldArea;
	}

	function doRedo() {
		mainView.appendSystemLog("執行編輯區域");

		mainModel.editArea(newArea);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯編輯區域");

		mainModel.editArea(oldArea);
	}
}
