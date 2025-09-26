package commands;

import Define.Point;

class BatchEditPointCommand extends ACommand {
	var oldPoints:Map<String, Point> = [];
	var newPoints:Map<String, Point>;

	public function new(mainView, points) {
		super(mainView);

		newPoints = points;

		for (key => value in newPoints) {
			final oldPoint = mainModel.getPointByUID(key);
			oldPoints.set(key, oldPoint);
		}
	}

	function doRedo() {
		mainView.appendSystemLog("執行批次修改點位");
		mainModel.editPoints(newPoints);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯批次修改點位");
		mainModel.editPoints(oldPoints);
	}
}
