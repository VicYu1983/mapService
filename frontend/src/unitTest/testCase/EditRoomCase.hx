package unitTest.testCase;

import Define.Room;
import haxe.ui.events.UIEvent;

class EditRoomCase extends ATestCase {
	// function getCaseName():String {
	// 	return "測試修改場所";
	// }
	function test():Bool {
		var room = mainModel.getRoomByUID(mainView.tv_roomList.selectedItem.uid);
		room.x = 300;
		room.y = 300;

		final models:Map<String, Room> = [];
		models.set(room.uid, room);

		final event = new UIEvent(haxe.ui.events.MouseEvent.CLICK, false, models);
		mainView.onEditRoomViewBtnConfirmClick(event);

		return room.x == 300 && room.y == 300;
	}

	function testUndo():Bool {
		final room = mainModel.getRoomByUID(mainView.tv_roomList.selectedItem.uid);
		return room.x == 0 && room.y == 0;
	}

	function testRedo():Bool {
		final room = mainModel.getRoomByUID(mainView.tv_roomList.selectedItem.uid);
		return room.x == 300 && room.y == 300;
	}
}
