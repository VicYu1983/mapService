package commands;

import Define.Point;

class RemovePointCommand extends ACommand {

	var removePointUIDs:Array<String> = [];
	var removePoints:Array<Point> = [];

	public function new(mainView) {
		super(mainView);

		for (key => value in mainModel.getPoints()) {
			if (value.focus) {
				removePoints.push(value);
				removePointUIDs.push(key);
			}
		}
	}

	function doRedo() {
		mainView.appendSystemLog("執行移除點位，數量:" + removePointUIDs.length);

		mainModel.removePoints(removePointUIDs);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯移除點位，數量:" + removePointUIDs.length);

		mainModel.addPoints(removePoints);
	}
}
