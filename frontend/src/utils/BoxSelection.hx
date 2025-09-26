package utils;

import haxe.ui.containers.Box;

@:build(haxe.ui.ComponentBuilder.build("assets/boxSelection-view.xml"))
class BoxSelection extends Box {
	var duration = 0;

	var mouseDownPos = [0, 0];
	var mouseMovePos = [0, 0];

	var rect = [0, 0, 0, 0];

	public function new() {
		super();

		opacity = 0.2;

		// 不和滑鼠交互
		styleString = "pointer-events: none;";
	}

	public function setDownPos(x, y) {
		duration = 0;
		mouseDownPos[0] = x;
		mouseDownPos[1] = y;
	}

	public function setMovePos(x, y) {
		duration++;

		if (isSelectMode()) {
			mouseMovePos[0] = x;
			mouseMovePos[1] = y;
			drawBox();
		}
	}

	public function getRect() {
		return rect;
	}

	public function isSelectMode() {
		return duration > 5;
	}

	function drawBox() {
		final diffX = mouseMovePos[0] - mouseDownPos[0];
		final diffY = mouseMovePos[1] - mouseDownPos[1];
		final boxWidth = Math.abs(diffX);
		final boxHeight = Math.abs(diffY);

		// 第一象限
		if (diffX > 0 && diffY < 0) {
			left = mouseDownPos[0];
			top = mouseMovePos[1];
		}

		// 第二象限
		if (diffX < 0 && diffY < 0) {
			left = mouseMovePos[0];
			top = mouseMovePos[1];
		}

		// 第三象限
		if (diffX < 0 && diffY > 0) {
			left = mouseMovePos[0];
			top = mouseDownPos[1];
		}

		// 第四象限
		if (diffX > 0 && diffY > 0) {
			left = mouseDownPos[0];
			top = mouseDownPos[1];
		}

		width = boxWidth;
		height = boxHeight;

		rect[0] = Math.floor(left);
		rect[1] = Math.floor(top);
		rect[2] = Math.floor(left + width);
		rect[3] = Math.floor(top + height);
	}
}
