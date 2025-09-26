package unitTest.testCase;

import js.html.XMLDocument;
import Define.Point;
import haxe.ui.events.MouseEvent;
import haxe.ui.events.UIEvent;

class EditPointCase extends ATestCase {
	
	var pointName = "";
	var x = 0;
	var y = 0;

	var checkPoints:Map<String, Point> = [];

	public function new(mainView, pointName, x, y) {
		this.pointName = pointName;
		this.x = x;
		this.y = y;

		super(mainView);
	}

	// function getCaseName():String {
	// 	return "測試修改點位";
	// }

	function test():Bool {

		final points = mainModel.getPoints();
		for (key => point in points) {
			if (point.focus) {
				point.name = pointName;
				point.x = x;
				point.y = y;
				checkPoints.set(point.uid, point);
			}
		}

		final event = new UIEvent(MouseEvent.CLICK, false, checkPoints);
		mainView.onEditPointConfirmClick(event);

		return checkSuccess(pointName, x, y);
	}

	function testUndo():Bool {
		return !checkSuccess(pointName, x, y);
	}

	function testRedo():Bool {
		return checkSuccess(pointName, x, y);
	}

	function checkSuccess(checkName, checkX, checkY) {
		final checks = checkPoints;
		for (key => check in checks) {
            final point = mainModel.getPointByUID(key);
			if (point.name != checkName || point.x != checkX || point.y != checkY) {
				return false;
			}
		}
		return true;
	}
}
