package unitTest.testCase;

import Define.Room;

class RemoveRoomCase extends ATestCase {
    // function getCaseName():String {
    //     return "測試移除場所";
    // }

    var removeRoom:Room;

    function test():Bool {
        removeRoom = mainModel.getRoomByUID(mainView.tv_roomList.selectedItem.uid);
        removeRoom.focus = true;

        mainView.hotkeyCompo.removeRoom(false);

        var room = mainModel.getRoomByUID(removeRoom.uid);
        return room == null;
    }

    function testUndo():Bool {
        final room = mainModel.getRoomByUID(removeRoom.uid);
        return room != null;
    }

    function testRedo():Bool {
        final room = mainModel.getRoomByUID(removeRoom.uid);
        return room == null;
    }
}