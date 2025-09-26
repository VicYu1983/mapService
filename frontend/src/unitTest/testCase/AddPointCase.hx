package unitTest.testCase;

import js.html.CustomEvent;
import haxe.ui.events.MouseEvent;

class AddPointCase extends ATestCase {
	// function getCaseName():String {
	// 	return "測試新增點位";
	// }

	var oldSize = 0;

	function test():Bool {
		oldSize = mainView.tv_pointList.dataSource.size;

		final mouseEvent = new CustomEvent(MouseEvent.MOUSE_UP, {detail: {x: 0, y: 0}});
		mainView.onBoxPointerContainerMouseUp(mouseEvent);

		return mainView.tv_pointList.dataSource.size == (oldSize + 1);
	}

	function testUndo():Bool {
		return mainView.tv_pointList.dataSource.size == oldSize;
	}

	function testRedo():Bool {
		return mainView.tv_pointList.dataSource.size == (oldSize + 1);
	}
}
