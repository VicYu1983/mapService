package commands;

import Define.Point;

class SelectPointCommand extends ACommand {
	var multiMode = false;

	var selectPoints:Map<String, Point> = null;
	var oldPoints:Map<String, Point> = null;

	var lastSelectPointUID = "";

	public function new(mainView, selectPoints:Map<String, Point>, multiMode) {
		super(mainView);

		this.selectPoints = selectPoints;
		oldPoints = mainModel.getPoints();

		this.multiMode = multiMode;

		// 不能這樣子取最後的選擇，因爲借由list選取的，mainView.tv_equipmentList.selectedItem就不會是null
		// lastSelectPointUID = mainView.tv_pointList.selectedItem == null ? "" : mainView.tv_pointList.selectedItem.uid;
		lastSelectPointUID = mainModel.lastSelectedPointUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行選擇點位");

		// 非多選模式下，把所有已點選點位取消點選
		if (!multiMode) {
			final points = mainModel.getPoints();
			for (key => value in points) {
				value.focus = false;
			}
			mainModel.editPoints(points, false);
		}

		// 選擇當前點位
		for (key => value in selectPoints) {
			value.focus = true;
		}
		mainModel.editPoints(selectPoints, true);

		final selectUID = selectPoints.keyValueIterator().next().key;
		mainModel.lastSelectedPointUID = selectUID;
	}

	function doUndo() {
		mainView.appendSystemLog("回溯選擇點位");

		// 恢復原來狀態
		mainModel.editPoints(oldPoints);

		mainModel.lastSelectedPointUID = lastSelectPointUID;
	}
}
