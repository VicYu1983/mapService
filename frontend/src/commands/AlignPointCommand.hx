package commands;

import Define.Point;

class AlignPointCommand extends ACommand {
	var editPoints:Map<String, Point> = [];
	var oldPoints:Map<String, Point> = [];

	var horiMode = true;
	var seperateMode = false;

	public function new(mainView, hori = true, seperate = false) {
		super(mainView);

		horiMode = hori;
		seperateMode = seperate;

		for (index => value in mainView.pointViews) {
			if (value.model.focus) {
				oldPoints.set(value.model.uid, mainModel.getPointByUID(value.model.uid));
				editPoints.set(value.model.uid, mainModel.getPointByUID(value.model.uid));
			}
		}
	}

	function doRedo() {
		var minX = 999999;
		var maxX = -999999;
		var minY = 999999;
		var maxY = -999999;

		var total = [0, 0, 0];

		for (key => value in editPoints) {
			if (value.focus) {
				total[0] += value.x;
				total[1] += value.y;
				total[2] += 1;

				minX = Math.floor(Math.min(minX, value.x));
				maxX = Math.floor(Math.max(maxX, value.x));
				minY = Math.floor(Math.min(minY, value.y));
				maxY = Math.floor(Math.max(maxY, value.y));
			}
		}

		var distX = maxX - minX;
		var distY = maxY - minY;
		var stepX = Math.floor(distX / (total[2] - 1));
		var stepY = Math.floor(distY / (total[2] - 1));

		// var index = 0;
		// for (key => value in editPoints) {
		// 	if (horiMode) {
		// 		value.y = Math.floor(total[1] / total[2]);
		// 		if (seperateMode) {
		// 			value.x = stepX * index + minX;
		// 		}
		// 	} else {
		// 		value.x = Math.floor(total[0] / total[2]);
		// 		if (seperateMode) {
		// 			value.y = stepY * index + minY;
		// 		}
		// 	}
		// 	index++;
		// }

		if (seperateMode) {
			final sortEquip:Array<Point> = [];
			for (key => value in editPoints) {
				sortEquip.push(value);
			}

			sortEquip.sort((equipA, equipB) -> {
				if (horiMode)
					return equipA.x - equipB.x;
				else {
					return equipA.y - equipB.y;
				}
			});

			for (index => value in sortEquip) {
				if (horiMode) {
					value.x = stepX * index + minX;
				} else {
					value.y = stepY * index + minY;
				}
				index++;
			}
		} else {
			for (key => value in editPoints) {
				if (horiMode) {
					value.y = Math.floor(total[1] / total[2]);
				} else {
					value.x = Math.floor(total[0] / total[2]);
				}
			}
		}

		mainModel.editPoints(editPoints);
	}

	function doUndo() {
		mainModel.editPoints(oldPoints);
	}
}
