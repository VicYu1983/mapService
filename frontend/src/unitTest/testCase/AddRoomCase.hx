package unitTest.testCase;

import js.html.CustomEvent;
import haxe.Exception;
import haxe.ui.events.MouseEvent;

class AddRoomCase extends ATestCase {
	// function getCaseName():String {
	// 	return "測試新增場所";
	// }

	function test():Bool {
        mainView.tv_areaList.selectedIndex = 0;
        
		final mouseEvent = new CustomEvent(MouseEvent.MOUSE_UP, {detail: {x: 0, y: 0}});
		mainView.onBoxPointerContainerMouseUp(mouseEvent);

		return mainView.tv_roomList.dataSource.size == 1;
	}

	function testUndo():Bool {
		return mainView.tv_roomList.dataSource.size == 0;
	}

	function testRedo():Bool {
		return mainView.tv_roomList.dataSource.size == 1;
	}
}
