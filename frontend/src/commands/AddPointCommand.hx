package commands;

import Define.Point;

class AddPointCommand extends ACommand {
	var points:Array<Point>;
	var lastSelectedPointUID = "";

	public function new(mainView, points:Array<Point>) {
		super(mainView);

		this.points = points;

		lastSelectedPointUID = mainModel.lastSelectedPointUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行新增點位");

		mainModel.addPoints(points);

		for (index => value in points) {
			if (value.focus) {
				mainModel.lastSelectedPointUID = value.uid;
			}
		}
	}

	function doUndo() {
		mainView.appendSystemLog("回溯新增點位");

		final removeUIDS:Array<String> = points.map((p) -> {
			return p.uid;
		});
		mainModel.removePoints(removeUIDS);

		mainModel.lastSelectedPointUID = lastSelectedPointUID;
	}
}
