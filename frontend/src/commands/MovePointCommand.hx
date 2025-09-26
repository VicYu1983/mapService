package commands;

import views.PointView;
import Define.Point;

class MovePointCommand extends ACommand {
	var editPoints:Map<String, Point> = [];
	var oldPoints:Map<String, Point> = [];
	var dir = 0;
	var distance = 1;

	public function new(mainView, dir = 0, distance = 1) {
		super(mainView);

		this.dir = dir;
		this.distance = distance;

		for (index => value in mainView.pointViews) {
			if (value.model.focus) {
				editPoints.set(value.model.uid, mainModel.getPointByUID(value.model.uid));
				oldPoints.set(value.model.uid, mainModel.getPointByUID(value.model.uid));
			}
		}
	}

	function doRedo() {
		for (key => value in editPoints) {
			if (value.focus) {
				switch (dir) {
					case 0:
						value.y -= this.distance;
					case 1:
						value.x += this.distance;
					case 2:
						value.y += this.distance;
					case 3:
						value.x -= this.distance;
				}
			}
		}
		mainModel.editPoints(editPoints);
	}

	function doUndo() {
		mainModel.editPoints(oldPoints);
	}
}
