package commands;

import utils.Tool;

class ClearSelectPointCommand extends ACommand {
	var oldSelectedPointUIDS = [];
	var lastSelectedPointUID = "";

	public function new(mainView) {
		super(mainView);

		for (key => value in mainModel.getPoints()) {
			value.focus ? oldSelectedPointUIDS.push(value.uid) : null;
		}

		lastSelectedPointUID = mainModel.lastSelectedPointUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行清除選擇點位");

		mainView.tv_pointList.selectedIndex = -1;
		mainModel.lastSelectedPointUID = "";

		final editPoints = mainModel.getPoints();
		for (key => value in editPoints) {
			value.focus = false;
		}
		mainModel.editPoints(editPoints);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯清除選擇點位");

		Tool.selectListByUID(mainView.tv_pointList, lastSelectedPointUID);
		mainModel.lastSelectedPointUID = lastSelectedPointUID;

		final editPoints = mainModel.getPoints();
		for (key => value in editPoints) {
			final needFocus = oldSelectedPointUIDS.indexOf(value.uid) > -1;
			value.focus = needFocus;
		}
		mainModel.editPoints(editPoints);
	}
}
